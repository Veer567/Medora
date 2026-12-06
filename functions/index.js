const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { FieldValue, Timestamp, getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

const db = getFirestore();

/**
 * Atomically redeems an invite code and creates an active CareLink.
 * Prevents invite code enumeration from the client.
 */
exports.acceptCareInvite = onCall(async (request) => {
  const auth = request.auth;
  if (!auth) {
    throw new HttpsError("unauthenticated", "Sign in to accept an invite.");
  }

  const rawCode = String(request.data?.code ?? "").toUpperCase().replace(/[^A-Z0-9]/g, "");
  if (rawCode.length < 6 || rawCode.length > 8) {
    throw new HttpsError("invalid-argument", "Invite code must be 6 to 8 characters.");
  }

  const caregiverName = String(request.data?.caregiverName ?? auth.token?.name ?? "Caregiver")
    .trim()
    .slice(0, 40);
  const caregiverPhone = String(request.data?.caregiverPhone ?? "").trim().slice(0, 24);

  const inviteRef = db.collection("invites").doc(rawCode);
  const linkId = await db.runTransaction(async (tx) => {
    const snap = await tx.get(inviteRef);
    if (!snap.exists) {
      throw new HttpsError("not-found", "Invite code not found.");
    }
    const data = snap.data() || {};
    if (data.redeemedByUid) {
      throw new HttpsError("already-exists", "Invite code already used.");
    }
    if (data.expiresAt && data.expiresAt.toDate() < new Date()) {
      throw new HttpsError("deadline-exceeded", "Invite code expired.");
    }
    const creatorUid = String(data.creatorUid || "");
    if (!creatorUid || creatorUid === auth.uid) {
      throw new HttpsError("failed-precondition", "Cannot accept your own invite.");
    }

    const id = `${creatorUid}_${auth.uid}`;
    const linkRef = db.collection("care_links").doc(id);
    tx.set(linkRef, {
      patientUid: creatorUid,
      caregiverUid: auth.uid,
      patientName: String(data.creatorName || "Family member").slice(0, 40),
      caregiverName: caregiverName || "Caregiver",
      patientPhone: String(data.creatorPhone || "").slice(0, 24),
      caregiverPhone,
      shareMedicineNames: Boolean(data.shareMedicineNames),
      lateThresholdMinutes: 15,
      status: "active",
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.update(inviteRef, { redeemedByUid: auth.uid });
    return id;
  });

  return { linkId };
});

/**
 * Sends a caregiver "nudge" FCM notification to the linked patient's devices.
 * Rate-limited to once every 5 minutes per link.
 */
exports.sendCaregiverNudge = onCall(async (request) => {
  const auth = request.auth;
  if (!auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const linkId = String(request.data?.linkId ?? "").trim();
  if (!linkId) {
    throw new HttpsError("invalid-argument", "linkId is required.");
  }

  const linkRef = db.collection("care_links").doc(linkId);
  const linkSnap = await linkRef.get();
  if (!linkSnap.exists) {
    throw new HttpsError("not-found", "Family link not found.");
  }

  const link = linkSnap.data() || {};
  if (link.status !== "active" || link.caregiverUid !== auth.uid) {
    throw new HttpsError("permission-denied", "Only the linked caregiver can send a nudge.");
  }

  const lastNudgeAt = link.lastNudgeAt?.toDate?.();
  if (lastNudgeAt && Date.now() - lastNudgeAt.getTime() < 5 * 60 * 1000) {
    throw new HttpsError("resource-exhausted", "Please wait a few minutes before nudging again.");
  }

  const patientDoc = await db.collection("users").doc(link.patientUid).get();
  const tokens = Array.isArray(patientDoc.data()?.fcmTokens)
    ? patientDoc.data().fcmTokens.filter((t) => typeof t === "string" && t.length > 0)
    : [];

  await linkRef.update({ lastNudgeAt: FieldValue.serverTimestamp() });

  if (tokens.length > 0) {
    await getMessaging().sendEachForMulticast({
      tokens,
      notification: {
        title: "Friendly check-in from family",
        body: `${String(link.caregiverName || "Family")} sent a reminder nudge.`,
      },
      data: {
        kind: "nudge",
        linkId,
      },
      android: { priority: "high" },
    });
  }

  return { sent: tokens.length > 0 };
});

/**
 * Checks active family links every 5 minutes and pushes a late-dose FCM
 * alert to caregivers when a dose exceeds the configured threshold (10/15/30m).
 * Never includes medicine names unless shareMedicineNames === true.
 */
exports.checkOverdueDoses = onSchedule("every 5 minutes", async () => {
  const snap = await db.collection("care_links").where("status", "==", "active").get();
  if (snap.empty) return;

  for (const doc of snap.docs) {
    const link = doc.data() || {};
    const summary = link.traySummary || {};
    const overdueMins = Number(summary.overdueMinutes || 0);
    const threshold = Number(link.lateThresholdMinutes || 15);
    const slotKey = String(summary.overdueTimeLabel || "");

    if (!slotKey || overdueMins < threshold || link.lastAlertedSlotKey === slotKey) {
      continue;
    }

    const caregiverDoc = await db.collection("users").doc(link.caregiverUid).get();
    const tokens = Array.isArray(caregiverDoc.data()?.fcmTokens)
      ? caregiverDoc.data().fcmTokens.filter((t) => typeof t === "string" && t.length > 0)
      : [];

    const allowNames = Boolean(link.shareMedicineNames);
    const bodyLabel =
      allowNames && summary.overdueMedicineName
        ? `${String(summary.overdueMedicineName)} is ${overdueMins} min overdue.`
        : `A scheduled dose is ${overdueMins} min overdue.`;

    if (tokens.length > 0) {
      await getMessaging().sendEachForMulticast({
        tokens,
        notification: {
          title: `${String(link.patientName || "Family")}'s dose is late`,
          body: bodyLabel,
        },
        data: {
          kind: "late_dose",
          linkId: doc.id,
        },
        android: { priority: "high" },
      });
    }

    await doc.ref.update({ lastAlertedSlotKey: slotKey });
  }
});

/**
 * Permanently deletes all cloud data for the signed-in user (profile,
 * push tokens, invites, and care links), notifies linked family members
 * that the link ended, and deletes the Firebase Auth account (Spec §3.17).
 * Local device medicines, history, and .mrbackup files remain untouched.
 */
exports.deleteAccountAndCloudData = onCall(async (request) => {
  const auth = request.auth;
  if (!auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const uid = auth.uid;

  const [asPatient, asCaregiver, myInvites] = await Promise.all([
    db.collection("care_links").where("patientUid", "==", uid).get(),
    db.collection("care_links").where("caregiverUid", "==", uid).get(),
    db.collection("invites").where("creatorUid", "==", uid).get(),
  ]);

  const partnerUids = new Set();
  for (const d of asPatient.docs) {
    const cg = d.data()?.caregiverUid;
    if (cg) partnerUids.add(cg);
  }
  for (const d of asCaregiver.docs) {
    const pt = d.data()?.patientUid;
    if (pt) partnerUids.add(pt);
  }

  // Inform linked family members via FCM without leaking health details.
  for (const partnerUid of partnerUids) {
    try {
      const partnerSnap = await db.collection("users").doc(partnerUid).get();
      const tokens = Array.isArray(partnerSnap.data()?.fcmTokens)
        ? partnerSnap.data().fcmTokens.filter((t) => typeof t === "string" && t.length > 0)
        : [];
      if (tokens.length > 0) {
        await getMessaging().sendEachForMulticast({
          tokens,
          notification: {
            title: "Family link ended",
            body: "A linked family member deleted their MediRem account.",
          },
          data: { kind: "link_ended" },
        });
      }
    } catch (_) {
      // Best-effort notification.
    }
  }

  const batch = db.batch();
  batch.delete(db.collection("users").doc(uid));
  for (const d of asPatient.docs) batch.delete(d.reference);
  for (const d of asCaregiver.docs) batch.delete(d.reference);
  for (const d of myInvites.docs) batch.delete(d.reference);
  await batch.commit();

  await getAuth().deleteUser(uid);
  return { deleted: true };
});

