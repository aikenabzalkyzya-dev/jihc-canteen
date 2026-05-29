import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class UserRepository extends BaseRepository {
  UserRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  static AppUser? _demoUser;

  static AppUser get demoUser {
    return _demoUser ??= AppUser(
      uid: 'demo_student_aiken',
      fullName: 'Aiken Balkhybek',
      email: 'student@jihc.edu.kz',
      studentId: '098026374894',
      photoUrl: null,
      imageUrl: null,
      subscriptionPlan: 'Dormitory Student',
      mealsLeft: 84,
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static void updateDemoUserSubscription(String plan, int meals) {
    _demoUser = AppUser(
      uid: demoUser.uid,
      fullName: demoUser.fullName,
      email: demoUser.email,
      studentId: demoUser.studentId,
      photoUrl: demoUser.photoUrl,
      imageUrl: demoUser.imageUrl,
      subscriptionPlan: plan,
      mealsLeft: meals,
      createdAtMillis: demoUser.createdAtMillis,
    );
  }

  DocumentReference<AppUser> _doc(String uid) => _firestore.users().doc(uid);

  Stream<AppUser?> streamUser(String uid) {
    if (AuthService.useMock) {
      return Stream.value(demoUser);
    }
    return guardStream(
      _doc(uid).snapshots().map((snap) {
        if (!snap.exists) return null;
        return snap.data();
      }),
      operation: 'stream user',
    );
  }

  Future<void> ensureUserDoc({
    required String uid,
    required String email,
    required String fullName,
    required String studentId,
    String? photoUrl,
  }) async {
    if (AuthService.useMock) {
      _demoUser = AppUser(
        uid: uid,
        fullName: fullName,
        email: email,
        studentId: studentId,
        photoUrl: photoUrl ?? demoUser.photoUrl,
        imageUrl: photoUrl ?? demoUser.imageUrl,
        subscriptionPlan: demoUser.subscriptionPlan,
        mealsLeft: demoUser.mealsLeft,
        createdAtMillis: demoUser.createdAtMillis,
      );
      return;
    }

    final normalizedFullName = fullName.trim();
    final normalizedStudentId = studentId.trim();
    final normalizedEmail = email.trim();
    final normalizedPhotoUrl = photoUrl?.trim();

    await guardFuture(
      _firestore.db.runTransaction((transaction) async {
        final userDoc = _firestore.db.collection('users').doc(uid);
        final snapshot = await transaction.get(userDoc);
        final data = <String, Object?>{
          'uid': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        };

        if (normalizedEmail.isNotEmpty) data['email'] = normalizedEmail;
        if (normalizedFullName.isNotEmpty) {
          data['fullName'] = normalizedFullName;
        }
        if (normalizedStudentId.isNotEmpty) {
          data['studentId'] = normalizedStudentId;
        }
        if (normalizedPhotoUrl != null && normalizedPhotoUrl.isNotEmpty) {
          data['photoUrl'] = normalizedPhotoUrl;
          data['imageUrl'] = normalizedPhotoUrl;
        }

        if (!snapshot.exists) {
          data['fullName'] = normalizedFullName.isNotEmpty
              ? normalizedFullName
              : 'Student';
          data['email'] = normalizedEmail;
          data['studentId'] = normalizedStudentId;
          data['subscriptionPlan'] = null;
          data['mealsLeft'] = 0;
          data['createdAt'] = FieldValue.serverTimestamp();
        }

        transaction.set(userDoc, data, SetOptions(merge: true));
      }),
      operation: 'ensure user document',
    );
  }

  Future<void> updateProfile({
    required String uid,
    String? fullName,
    String? studentId,
    String? photoUrl,
  }) async {
    if (AuthService.useMock) {
      _demoUser = AppUser(
        uid: uid,
        fullName: fullName ?? demoUser.fullName,
        email: demoUser.email,
        studentId: studentId ?? demoUser.studentId,
        photoUrl: photoUrl ?? demoUser.photoUrl,
        imageUrl: photoUrl ?? demoUser.imageUrl,
        subscriptionPlan: demoUser.subscriptionPlan,
        mealsLeft: demoUser.mealsLeft,
        createdAtMillis: demoUser.createdAtMillis,
      );
      return;
    }
    final data = <String, Object?>{};
    data['uid'] = uid;
    data['updatedAt'] = FieldValue.serverTimestamp();
    if (fullName != null) data['fullName'] = fullName;
    if (studentId != null) data['studentId'] = studentId;
    if (photoUrl != null) {
      data['photoUrl'] = photoUrl;
      data['imageUrl'] = photoUrl;
    }
    if (data.isEmpty) return;
    await guardFuture(
      _firestore.db
          .collection('users')
          .doc(uid)
          .set(data, SetOptions(merge: true)),
      operation: 'update profile',
    );
  }

  Future<void> saveUserImageUrl({
    required String uid,
    required String imageUrl,
  }) async {
    if (AuthService.useMock) {
      _demoUser = AppUser(
        uid: uid,
        fullName: demoUser.fullName,
        email: demoUser.email,
        studentId: demoUser.studentId,
        photoUrl: imageUrl,
        imageUrl: imageUrl,
        subscriptionPlan: demoUser.subscriptionPlan,
        mealsLeft: demoUser.mealsLeft,
        createdAtMillis: demoUser.createdAtMillis,
      );
      return;
    }

    await guardFuture(
      _firestore.db.collection('users').doc(uid).set({
        'uid': uid,
        'imageUrl': imageUrl,
        'photoUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)),
      operation: 'save user image url',
    );
  }
}
