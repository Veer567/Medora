import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/logging/app_logger.dart';
import '../../../data/database/app_database.dart';
import '../../../data/firebase/firebase_bootstrap.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_view_model.dart';
import 'family_models.dart';
import 'family_sync_payload.dart';

/// Abstraction over optional Firebase Auth, Firestore, Cloud Functions & FCM so
/// guest mode, offline tests, and widget tests work without network access.
abstract class FamilyGateway {
  Stream<AccountSession?> authStateChanges();
  AccountSession? get currentSession;

  Future<AccountSession?> signInWithGoogle();
  Future<void> signOut();
  Future<DeleteAccountResult> deleteAccountAndCloudData();

  Stream<List<CareLink>> watchLinksForUser(String uid);
  Future<FamilyInvite> createInvite({
    required String creatorName,
    required bool shareMedicineNames,
    String creatorPhone = '',
  });
  Future<CareLink> acceptInvite({
    required String code,
    required String caregiverName,
    String caregiverPhone = '',
  });
  Future<void> revokeLink(String linkId);
  Future<void> setShareMedicineNames(String linkId, bool share);
  Future<void> setLateThreshold(String linkId, int minutes);
  Future<void> sendNudge(String linkId);
  Future<void> syncPatientStatus({
    required String patientUid,
    required TodayView view,
    required List<DoseEvent> doses,
    required List<Medicine> medicines,
    required DateTime now,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  });
}

final familyGatewayProvider = Provider<FamilyGateway>((Ref ref) {
  return FirebaseFamilyGateway();
});

final accountSessionProvider = StreamProvider<AccountSession?>((Ref ref) {
  final FamilyGateway gateway = ref.watch(familyGatewayProvider);
  return gateway.authStateChanges();
});

final careLinksStreamProvider = StreamProvider<List<CareLink>>((Ref ref) {
  final FamilyGateway gateway = ref.watch(familyGatewayProvider);
  final AccountSession? session = ref.watch(accountSessionProvider).value;
  if (session == null) {
    return Stream<List<CareLink>>.value(const <CareLink>[]);
  }
  return gateway.watchLinksForUser(session.uid);
});

class FirebaseFamilyGateway implements FamilyGateway {
  static const String _inviteAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static bool _googleInitialized = false;

  bool get _ready => FirebaseBootstrap.isReady;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseFunctions get _functions => FirebaseFunctions.instance;

  Future<void> _ensureGoogleInit() async {
    if (!kIsWeb && !_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
  }

  AccountSession? _mapUser(User? user) {
    if (user == null) return null;
    return AccountSession(
      uid: user.uid,
      displayName: (user.displayName ?? '').trim().isEmpty
          ? 'MediRem User'
          : user.displayName!.trim(),
      email: (user.email ?? '').trim(),
      signedInAt: user.metadata.lastSignInTime,
    );
  }

  @override
  AccountSession? get currentSession =>
      _ready ? _mapUser(_auth.currentUser) : null;

  @override
  Stream<AccountSession?> authStateChanges() {
    if (!_ready) {
      return Stream<AccountSession?>.value(null);
    }
    return _auth.authStateChanges().map(_mapUser);
  }

  @override
  Future<AccountSession?> signInWithGoogle() async {
    if (!_ready) {
      final bool ok = await FirebaseBootstrap.initializeBestEffort();
      if (!ok) return null;
    }

    final UserCredential cred;
    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      await _ensureGoogleInit();
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      cred = await _auth.signInWithCredential(credential);
    }

    final User? user = cred.user;
    if (user == null) return null;
    await _registerUserProfileAndToken(user);
    return _mapUser(user);
  }

  Future<void> _registerUserProfileAndToken(User user) async {
    String? fcmToken;
    try {
      if (!kIsWeb) {
        await FirebaseMessaging.instance.requestPermission();
        fcmToken = await FirebaseMessaging.instance.getToken();
      }
    } catch (_) {
      fcmToken = null;
    }

    final String rawDisplay = (user.displayName ?? 'MediRem User').trim();
    final String safeDisplay = rawDisplay.isEmpty
        ? 'MediRem User'
        : rawDisplay.substring(0, min(40, rawDisplay.length));
    await _db.collection('users').doc(user.uid).set(<String, dynamic>{
      'displayName': safeDisplay,
      'updatedAt': FieldValue.serverTimestamp(),
      if (fcmToken != null && fcmToken.isNotEmpty)
        'fcmTokens': FieldValue.arrayUnion(<String>[fcmToken]),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> signOut() async {
    if (!_ready) return;
    final User? current = _auth.currentUser;
    if (current != null) {
      try {
        if (!kIsWeb) {
          final String? token = await FirebaseMessaging.instance.getToken();
          if (token != null && token.isNotEmpty) {
            await _db.collection('users').doc(current.uid).set(
              <String, dynamic>{
                'displayName': (current.displayName ?? 'MediRem User')
                    .trim()
                    .padRight(1)
                    .substring(
                      0,
                      min(
                        40,
                        (current.displayName ?? 'MediRem User').trim().length,
                      ),
                    ),
                'fcmTokens': FieldValue.arrayRemove(<String>[token]),
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );
          }
        }
      } catch (e) {
        AppLogger.info('Token removal failed on signOut: ${e.runtimeType}');
      }
    }
    try {
      if (!kIsWeb && _googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }

  @override
  Future<DeleteAccountResult> deleteAccountAndCloudData() async {
    if (!_ready || _auth.currentUser == null) {
      return const DeleteAccountResult(
        deleted: false,
        message: 'No signed-in account found.',
      );
    }
    final User user = _auth.currentUser!;

    // Spec §3.17: require recent authentication before permanent deletion.
    final DateTime? lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn != null &&
        DateTime.now().difference(lastSignIn) > const Duration(minutes: 5)) {
      try {
        if (kIsWeb) {
          await user.reauthenticateWithPopup(GoogleAuthProvider());
        } else {
          await _ensureGoogleInit();
          final GoogleSignInAccount googleUser = await GoogleSignIn.instance
              .authenticate();
          final GoogleSignInAuthentication googleAuth =
              googleUser.authentication;
          await user.reauthenticateWithCredential(
            GoogleAuthProvider.credential(idToken: googleAuth.idToken),
          );
        }
      } catch (_) {
        return const DeleteAccountResult(
          deleted: false,
          requiresReauth: true,
          message: 'Please sign in again to confirm deleting your account.',
        );
      }
    }

    try {
      final HttpsCallable callable = _functions.httpsCallable(
        'deleteAccountAndCloudData',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
      );
      await callable.call<Map<String, dynamic>>(<String, dynamic>{});
    } on FirebaseFunctionsException catch (e) {
      // Fallback cleanup if Cloud Functions haven't been deployed yet on Spark.
      if (e.code == 'not-found' || e.code == 'unavailable') {
        await _clientSideFallbackCloudDelete(user);
      } else {
        return DeleteAccountResult(
          deleted: false,
          message: e.message ?? 'Could not complete account deletion.',
        );
      }
    } catch (_) {
      await _clientSideFallbackCloudDelete(user);
    }

    try {
      if (!kIsWeb && _googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    try {
      await _auth.signOut();
    } catch (_) {}

    return const DeleteAccountResult(deleted: true);
  }

  Future<void> _clientSideFallbackCloudDelete(User user) async {
    final String uid = user.uid;
    final QuerySnapshot<Map<String, dynamic>> asPatient = await _db
        .collection('care_links')
        .where('patientUid', isEqualTo: uid)
        .get();
    final QuerySnapshot<Map<String, dynamic>> asCaregiver = await _db
        .collection('care_links')
        .where('caregiverUid', isEqualTo: uid)
        .get();
    final WriteBatch batch = _db.batch();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> d
        in asPatient.docs) {
      batch.delete(d.reference);
    }
    for (final QueryDocumentSnapshot<Map<String, dynamic>> d
        in asCaregiver.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_db.collection('users').doc(uid));
    await batch.commit();
    await user.delete();
  }

  @override
  Stream<List<CareLink>> watchLinksForUser(String uid) {
    if (!_ready) return Stream<List<CareLink>>.value(const <CareLink>[]);

    return Stream<List<CareLink>>.multi((
      MultiStreamController<List<CareLink>> controller,
    ) {
      List<CareLink> patientLinks = const <CareLink>[];
      List<CareLink> caregiverLinks = const <CareLink>[];

      void emitMerged() {
        if (controller.isClosed) return;
        final Map<String, CareLink> byId = <String, CareLink>{
          for (final CareLink l in patientLinks) l.id: l,
          for (final CareLink l in caregiverLinks) l.id: l,
        };
        final List<CareLink> merged =
            byId.values.where((CareLink l) => l.isActive).toList()..sort(
              (CareLink a, CareLink b) => (b.createdAt ?? DateTime(2000))
                  .compareTo(a.createdAt ?? DateTime(2000)),
            );
        controller.add(merged);
      }

      final StreamSubscription<QuerySnapshot<Map<String, dynamic>>> subA = _db
          .collection('care_links')
          .where('patientUid', isEqualTo: uid)
          .snapshots()
          .listen((QuerySnapshot<Map<String, dynamic>> snap) {
            patientLinks = snap.docs.map(_fromDoc).toList(growable: false);
            emitMerged();
          }, onError: (_) => emitMerged());

      final StreamSubscription<QuerySnapshot<Map<String, dynamic>>> subB = _db
          .collection('care_links')
          .where('caregiverUid', isEqualTo: uid)
          .snapshots()
          .listen((QuerySnapshot<Map<String, dynamic>> snap) {
            caregiverLinks = snap.docs.map(_fromDoc).toList(growable: false);
            emitMerged();
          }, onError: (_) => emitMerged());

      controller.onCancel = () async {
        await subA.cancel();
        await subB.cancel();
      };
    });
  }

  CareLink _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final Map<String, dynamic> summary =
        (data['traySummary'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final List<dynamic> rawSlots =
        (summary['slots'] as List<dynamic>?) ?? const <dynamic>[];
    final bool allowNames = data['shareMedicineNames'] as bool? ?? false;

    return CareLink(
      id: doc.id,
      patientUid: data['patientUid'] as String? ?? '',
      caregiverUid: data['caregiverUid'] as String? ?? '',
      patientName: data['patientName'] as String? ?? 'Family member',
      caregiverName: data['caregiverName'] as String? ?? 'Caregiver',
      patientPhone: data['patientPhone'] as String? ?? '',
      caregiverPhone: data['caregiverPhone'] as String? ?? '',
      shareMedicineNames: allowNames,
      lateThresholdMinutes:
          (data['lateThresholdMinutes'] as num?)?.toInt() ?? 15,
      status: data['status'] as String? ?? 'active',
      lastDoseLoggedLabel: summary['lastDoseLoggedLabel'] as String? ?? '',
      overdueSlotLabel: summary['overdueSlotLabel'] as String? ?? '',
      overdueTimeLabel: summary['overdueTimeLabel'] as String? ?? '',
      overdueMinutes: (summary['overdueMinutes'] as num?)?.toInt() ?? 0,
      overdueMedicineName: allowNames
          ? summary['overdueMedicineName'] as String?
          : null,
      slots: rawSlots
          .whereType<Map<String, dynamic>>()
          .map(FamilyTraySlotStatus.fromMap)
          .toList(growable: false),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  @override
  Future<FamilyInvite> createInvite({
    required String creatorName,
    required bool shareMedicineNames,
    String creatorPhone = '',
  }) async {
    final AccountSession? session = currentSession;
    if (!_ready || session == null) {
      throw StateError('Sign in to create an invite.');
    }
    final Random rng = Random.secure();
    final String code = List<String>.generate(
      6,
      (_) => _inviteAlphabet[rng.nextInt(_inviteAlphabet.length)],
    ).join();
    final DateTime expiresAt = DateTime.now().add(const Duration(hours: 24));

    await _db.collection('invites').doc(code).set(<String, dynamic>{
      'creatorUid': session.uid,
      'creatorName': creatorName.trim().isEmpty
          ? session.displayName
          : creatorName.trim(),
      'creatorPhone': creatorPhone.trim(),
      'shareMedicineNames': shareMedicineNames,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'redeemedByUid': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return FamilyInvite(
      code: code,
      creatorUid: session.uid,
      creatorName: creatorName.trim().isEmpty
          ? session.displayName
          : creatorName.trim(),
      creatorPhone: creatorPhone.trim(),
      shareMedicineNames: shareMedicineNames,
      expiresAt: expiresAt,
    );
  }

  @override
  Future<CareLink> acceptInvite({
    required String code,
    required String caregiverName,
    String caregiverPhone = '',
  }) async {
    final AccountSession? session = currentSession;
    if (!_ready || session == null) {
      throw StateError('Sign in to accept an invite.');
    }
    final String cleanCode = code.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (cleanCode.length < 6 || cleanCode.length > 8) {
      throw const FormatException('Invite codes are 6 to 8 characters.');
    }

    try {
      final HttpsCallable callable = _functions.httpsCallable(
        'acceptCareInvite',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 15)),
      );
      final HttpsCallableResult<Map<String, dynamic>> res = await callable
          .call<Map<String, dynamic>>(<String, dynamic>{
            'code': cleanCode,
            'caregiverName': caregiverName.trim(),
            'caregiverPhone': caregiverPhone.trim(),
          });
      final String linkId = res.data['linkId'] as String? ?? '';
      if (linkId.isNotEmpty) {
        final DocumentSnapshot<Map<String, dynamic>> doc = await _db
            .collection('care_links')
            .doc(linkId)
            .get();
        if (doc.exists) return _fromDoc(doc);
      }
    } on FirebaseFunctionsException catch (e) {
      if (e.code != 'not-found' && e.code != 'unavailable') {
        rethrow;
      }
    }

    // Fallback direct transaction when Cloud Functions aren't deployed yet.
    final DocumentReference<Map<String, dynamic>> inviteRef = _db
        .collection('invites')
        .doc(cleanCode);
    final DocumentSnapshot<Map<String, dynamic>> inviteSnap = await inviteRef
        .get();
    if (!inviteSnap.exists) {
      throw StateError('Invite code not found or expired.');
    }
    final Map<String, dynamic> data = inviteSnap.data()!;
    final String creatorUid = data['creatorUid'] as String? ?? '';
    if (creatorUid.isEmpty || creatorUid == session.uid) {
      throw StateError('You cannot link to your own invite.');
    }
    final Timestamp? exp = data['expiresAt'] as Timestamp?;
    if (exp != null && exp.toDate().isBefore(DateTime.now())) {
      throw StateError('This invite code has expired.');
    }
    if (data['redeemedByUid'] != null) {
      throw StateError('This invite code has already been used.');
    }

    final String linkId = '${creatorUid}_${session.uid}';
    final DocumentReference<Map<String, dynamic>> linkRef = _db
        .collection('care_links')
        .doc(linkId);
    final CareLink created = CareLink(
      id: linkId,
      patientUid: creatorUid,
      caregiverUid: session.uid,
      patientName: data['creatorName'] as String? ?? 'Family member',
      caregiverName: caregiverName.trim().isEmpty
          ? session.displayName
          : caregiverName.trim(),
      patientPhone: data['creatorPhone'] as String? ?? '',
      caregiverPhone: caregiverPhone.trim(),
      shareMedicineNames: data['shareMedicineNames'] as bool? ?? false,
      lateThresholdMinutes: 15,
      status: 'active',
      createdAt: DateTime.now(),
    );

    await _db.runTransaction((Transaction tx) async {
      tx.set(linkRef, <String, dynamic>{
        'patientUid': created.patientUid,
        'caregiverUid': created.caregiverUid,
        'patientName': created.patientName,
        'caregiverName': created.caregiverName,
        'patientPhone': created.patientPhone,
        'caregiverPhone': created.caregiverPhone,
        'shareMedicineNames': created.shareMedicineNames,
        'lateThresholdMinutes': 15,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(inviteRef, <String, dynamic>{'redeemedByUid': session.uid});
    });

    return created;
  }

  @override
  Future<void> revokeLink(String linkId) async {
    if (!_ready) return;
    await _db.collection('care_links').doc(linkId).delete();
  }

  @override
  Future<void> setShareMedicineNames(String linkId, bool share) async {
    if (!_ready) return;
    final DocumentReference<Map<String, dynamic>> ref = _db
        .collection('care_links')
        .doc(linkId);
    final Map<String, dynamic> updates = <String, dynamic>{
      'shareMedicineNames': share,
    };
    if (!share) {
      // Immediately strip any previously synced medicine name from cloud doc.
      updates['traySummary.overdueMedicineName'] = FieldValue.delete();
    }
    await ref.update(updates);
  }

  @override
  Future<void> setLateThreshold(String linkId, int minutes) async {
    if (!_ready) return;
    if (minutes != 10 && minutes != 15 && minutes != 30) {
      throw ArgumentError('Threshold must be 10, 15, or 30 minutes.');
    }
    await _db.collection('care_links').doc(linkId).update(<String, dynamic>{
      'lateThresholdMinutes': minutes,
    });
  }

  @override
  Future<void> sendNudge(String linkId) async {
    if (!_ready) return;
    final HttpsCallable callable = _functions.httpsCallable(
      'sendCaregiverNudge',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 12)),
    );
    await callable.call<Map<String, dynamic>>(<String, dynamic>{
      'linkId': linkId,
    });
  }

  @override
  Future<void> syncPatientStatus({
    required String patientUid,
    required TodayView view,
    required List<DoseEvent> doses,
    required List<Medicine> medicines,
    required DateTime now,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  }) async {
    if (!_ready) return;
    final QuerySnapshot<Map<String, dynamic>> links = await _db
        .collection('care_links')
        .where('patientUid', isEqualTo: patientUid)
        .where('status', isEqualTo: 'active')
        .get();
    if (links.docs.isEmpty) return;

    final WriteBatch batch = _db.batch();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in links.docs) {
      final bool allowNames =
          doc.data()['shareMedicineNames'] as bool? ?? false;
      final PatientTraySyncPayload payload = PatientTraySyncPayload.fromLocal(
        view: view,
        doses: doses,
        medicines: medicines,
        shareMedicineNames: allowNames,
        now: now,
        dayStartMinutes: dayStartMinutes,
      );
      final Map<String, dynamic> updateData = <String, dynamic>{
        'traySummary': payload.toMap(shareMedicineNames: allowNames),
      };
      batch.update(doc.reference, updateData);
    }
    await batch.commit();
  }
}
