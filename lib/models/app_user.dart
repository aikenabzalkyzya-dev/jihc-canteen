import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.studentId,
    required this.photoUrl,
    required this.imageUrl,
    required this.subscriptionPlan,
    required this.mealsLeft,
    required this.createdAtMillis,
  });

  final String uid;
  final String fullName;
  final String email;
  final String studentId;
  final String? photoUrl;
  final String? imageUrl;
  final String? subscriptionPlan;
  final int mealsLeft;
  final int createdAtMillis;

  Map<String, Object?> toMap() => {
    'uid': uid,
    'fullName': fullName,
    'email': email,
    'studentId': studentId,
    'photoUrl': photoUrl,
    'imageUrl': imageUrl ?? photoUrl,
    'subscriptionPlan': subscriptionPlan,
    'mealsLeft': mealsLeft,
    'createdAt': createdAtMillis,
  };

  static AppUser fromMap(String uid, Map<String, Object?> data) {
    return AppUser(
      uid: uid,
      fullName: parseString(data['fullName']),
      email: parseString(data['email']),
      studentId: parseString(data['studentId']),
      photoUrl: parseNullableString(data['photoUrl']),
      imageUrl:
          parseNullableString(data['imageUrl']) ??
          parseNullableString(data['photoUrl']),
      subscriptionPlan: parseNullableString(data['subscriptionPlan']),
      mealsLeft: parseInt(data['mealsLeft']),
      createdAtMillis: parseMillis(data['createdAt']),
    );
  }

  static AppUser fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppUser.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(AppUser user, SetOptions? _) {
    return user.toMap();
  }
}
