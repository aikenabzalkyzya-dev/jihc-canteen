import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAtMillis,
  });

  final String id;
  final String title;
  final String body;
  final int createdAtMillis;

  Map<String, Object?> toMap() => {
    'title': title,
    'body': body,
    'createdAt': createdAtMillis,
  };

  static NotificationModel fromMap(String id, Map<String, Object?> data) {
    return NotificationModel(
      id: id,
      title: parseString(data['title']),
      body: parseString(data['body']),
      createdAtMillis: parseMillis(data['createdAt']),
    );
  }

  static NotificationModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return NotificationModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(
    NotificationModel model,
    SetOptions? _,
  ) {
    return model.toMap();
  }
}
