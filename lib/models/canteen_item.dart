import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class CanteenItemModel {
  final int stock;
  const CanteenItemModel({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.description = '',
    this.stock = 0,
  });

  final String id;
  final String title;
  final int price;
  final String? imageUrl;
  final String category;
  final String description;

  Map<String, Object?> toMap() => {
    'title': title,
    'price': price,
    'imageUrl': imageUrl,
    'category': category,
    'description': description,
    'stock': stock,
  };

  static CanteenItemModel fromMap(String id, Map<String, Object?> data) {
    return CanteenItemModel(
      id: id,
      title: parseString(data['title']),
      price: parseInt(data['price']),
      imageUrl: parseNullableString(data['imageUrl']),
      category: parseString(data['category']),
      description: parseString(data['description']),
      stock: parseInt(data['stock']),
    );
  }

  static CanteenItemModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return CanteenItemModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(
    CanteenItemModel model,
    SetOptions? _,
  ) {
    return model.toMap();
  }
}
