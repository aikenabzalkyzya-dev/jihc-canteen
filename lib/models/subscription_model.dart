import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class SubscriptionModel {
  const SubscriptionModel({
    required this.uid,
    required this.currentPlan,
    required this.mealsLeft,
    required this.expiresAtMillis,
  });

  final String uid;
  final String currentPlan;
  final int mealsLeft;
  final int expiresAtMillis;

  Map<String, Object?> toMap() => {
    'currentPlan': currentPlan,
    'mealsLeft': mealsLeft,
    'expiresAt': expiresAtMillis,
  };

  static SubscriptionModel fromMap(String uid, Map<String, Object?> data) {
    return SubscriptionModel(
      uid: uid,
      currentPlan: parseString(data['currentPlan'], fallback: 'None'),
      mealsLeft: parseInt(data['mealsLeft']),
      expiresAtMillis: parseMillis(data['expiresAt']),
    );
  }

  static SubscriptionModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return SubscriptionModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(
    SubscriptionModel model,
    SetOptions? _,
  ) {
    return model.toMap();
  }
}
