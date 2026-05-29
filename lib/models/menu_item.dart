import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String category; // breakfast/lunch/dinner
  final String title;
  final String description;
  final int price;
  final String? imageUrl;

  Map<String, Object?> toMap() => {
    'category': category,
    'title': title,
    'description': description,
    'price': price,
    'imageUrl': imageUrl,
  };

  static MenuItemModel fromMap(String id, Map<String, Object?> data) {
    return MenuItemModel(
      id: id,
      category: parseString(data['category']),
      title: parseString(data['title']),
      description: parseString(data['description']),
      price: parseInt(data['price']),
      imageUrl: parseNullableString(data['imageUrl']),
    );
  }

  static MenuItemModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return MenuItemModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(MenuItemModel model, SetOptions? _) {
    return model.toMap();
  }
}
