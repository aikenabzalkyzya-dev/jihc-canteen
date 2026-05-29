import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';
import 'order_item_model.dart';
import 'order_status.dart';

class OrderModel {
  const OrderModel({
    required this.id,
    required this.uid,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.createdAtMillis,
  });

  final String id;
  final String uid;
  final List<OrderItemModel> items;
  final int totalPrice;
  final String status;
  final int createdAtMillis;
  OrderStatus get statusEnum => OrderStatus.fromRaw(status);

  Map<String, Object?> toMap() => {
    'uid': uid,
    'items': items.map((e) => e.toMap()).toList(growable: false),
    'totalPrice': totalPrice,
    'status': status,
    'createdAt': createdAtMillis,
  };

  static OrderModel fromMap(String id, Map<String, Object?> data) {
    final rawItems = (data['items'] as List?) ?? const [];
    return OrderModel(
      id: id,
      uid: parseString(data['uid']),
      items: rawItems
          .whereType<Map<Object?, Object?>>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .map(OrderItemModel.fromMap)
          .toList(),
      totalPrice: parseInt(data['totalPrice']),
      status: OrderStatus.fromRaw(parseString(data['status'])).value,
      createdAtMillis: parseMillis(data['createdAt']),
    );
  }

  static OrderModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return OrderModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(OrderModel model, SetOptions? _) {
    return model.toMap();
  }
}
