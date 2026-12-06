const assert = require("assert");
const fs = require("fs");
const path = require("path");
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const { Timestamp } = require("firebase/firestore");

const PROJECT_ID = "medirem-rules-test";

describe("MediRem Firestore Security Rules", function () {
  let testEnv;

  before(async () => {
    const rules = fs.readFileSync(
      path.resolve(__dirname, "../../firestore.rules"),
      "utf8"
    );
    testEnv = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: { rules },
    });
  });

  after(async () => {
    if (testEnv) await testEnv.cleanup();
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  it("denies all unauthenticated reads and writes", async () => {
    const anonDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(anonDb.collection("users").doc("u1").get());
    await assertFails(anonDb.collection("invites").doc("ABC123").get());
    await assertFails(anonDb.collection("care_links").doc("u1_u2").get());
  });

  it("isolates users/{uid} to owner only", async () => {
    const aliceDb = testEnv.authenticatedContext("alice").firestore();
    const bobDb = testEnv.authenticatedContext("bob").firestore();

    await assertSucceeds(
      aliceDb.collection("users").doc("alice").set({
        displayName: "Alice",
        fcmTokens: ["tok-1"],
        updatedAt: Timestamp.now(),
      })
    );
    await assertFails(bobDb.collection("users").doc("alice").get());
    await assertFails(
      bobDb.collection("users").doc("alice").set({
        displayName: "Hacked",
        fcmTokens: [],
        updatedAt: Timestamp.now(),
      })
    );
  });

  it("blocks listing invites and enforces invite validation", async () => {
    const aliceDb = testEnv.authenticatedContext("alice").firestore();
    const bobDb = testEnv.authenticatedContext("bob").firestore();
    const future = Timestamp.fromDate(new Date(Date.now() + 3600 * 1000));

    await assertSucceeds(
      aliceDb.collection("invites").doc("ABCD23").set({
        creatorUid: "alice",
        creatorName: "Alice",
        creatorPhone: "",
        shareMedicineNames: false,
        expiresAt: future,
        redeemedByUid: null,
        createdAt: Timestamp.now(),
      })
    );

    // Attackers cannot enumerate active invite codes.
    await assertFails(bobDb.collection("invites").get());
    // Creator cannot redeem own invite.
    await assertFails(
      aliceDb.collection("invites").doc("ABCD23").update({ redeemedByUid: "alice" })
    );
    // Another signed-in user can redeem once.
    await assertSucceeds(
      bobDb.collection("invites").doc("ABCD23").update({ redeemedByUid: "bob" })
    );
    // Cannot redeem twice.
    await assertFails(
      testEnv
        .authenticatedContext("charlie")
        .firestore()
        .collection("invites")
        .doc("ABCD23")
        .update({ redeemedByUid: "charlie" })
    );
  });

  it("enforces care_links least privilege, threshold validation, and medicine-name privacy", async () => {
    const aliceDb = testEnv.authenticatedContext("alice").firestore();
    const bobDb = testEnv.authenticatedContext("bob").firestore();
    const eveDb = testEnv.authenticatedContext("eve").firestore();

    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection("care_links").doc("alice_bob").set({
        patientUid: "alice",
        caregiverUid: "bob",
        patientName: "Alice",
        caregiverName: "Bob",
        patientPhone: "",
        caregiverPhone: "",
        shareMedicineNames: false,
        lateThresholdMinutes: 15,
        status: "active",
        createdAt: Timestamp.now(),
      });
    });

    // Unrelated user Eve cannot read or delete.
    await assertFails(eveDb.collection("care_links").doc("alice_bob").get());
    await assertFails(eveDb.collection("care_links").doc("alice_bob").delete());

    // Caregiver Bob can change lateThresholdMinutes to 10/15/30, NOT 5.
    await assertSucceeds(
      bobDb.collection("care_links").doc("alice_bob").update({ lateThresholdMinutes: 30 })
    );
    await assertFails(
      bobDb.collection("care_links").doc("alice_bob").update({ lateThresholdMinutes: 5 })
    );

    // Caregiver Bob CANNOT grant himself medicine names or forge traySummary.
    await assertFails(
      bobDb.collection("care_links").doc("alice_bob").update({ shareMedicineNames: true })
    );
    await assertFails(
      bobDb.collection("care_links").doc("alice_bob").update({
        traySummary: { overdueMinutes: 99 },
      })
    );

    // Patient Alice CANNOT store overdueMedicineName when shareMedicineNames is false.
    await assertFails(
      aliceDb.collection("care_links").doc("alice_bob").update({
        traySummary: {
          lastDoseLoggedLabel: "8:05 AM",
          overdueMedicineName: "Metformin",
        },
      })
    );

    // Patient Alice CAN update status without medicine names when sharing is off.
    await assertSucceeds(
      aliceDb.collection("care_links").doc("alice_bob").update({
        traySummary: {
          lastDoseLoggedLabel: "8:05 AM",
          overdueMinutes: 10,
        },
      })
    );

    // Either side can revoke/delete.
    await assertSucceeds(bobDb.collection("care_links").doc("alice_bob").delete());
  });
});

