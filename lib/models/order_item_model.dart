import '../core/firestore/firestore_parsers.dart';

class OrderItemModel {
  const OrderItemModel({
    required this.itemId,
    required this.title,
    required this.price,
    required this.qty,
    required this.imageUrl,
    required this.category,
  });

  final String itemId;
  final String title;
  final int price;
  final int qty;
  final String? imageUrl;
  final String category;

  Map<String, Object?> toMap() => {
    'itemId': itemId,
    'title': title,
    'price': price,
    'qty': qty,
    'imageUrl': imageUrl,
    'category': category,
  };

  factory OrderItemModel.fromMap(Map<String, Object?> data) {
    return OrderItemModel(
      itemId: parseString(data['itemId']),
      title: parseString(data['title']),
      price: parseInt(data['price']),
      qty: parseInt(data['qty'], fallback: 1),
      imageUrl: parseNullableString(data['imageUrl']),
      category: parseString(data['category']),
    );
  }
}
