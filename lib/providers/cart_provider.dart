import 'package:flutter/foundation.dart';

import '../models/canteen_item.dart';
import '../models/order_item_model.dart';

class CartLine {
  const CartLine({required this.item, required this.qty});

  final CanteenItemModel item;
  final int qty;

  int get lineTotal => item.price * qty;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartLine> _lines = {};

  List<CartLine> get lines => _lines.values.toList(growable: false);

  bool get isEmpty => _lines.isEmpty;

  int get totalPrice =>
      _lines.values.fold(0, (sum, line) => sum + line.lineTotal);

  void add(CanteenItemModel item) {
    final existing = _lines[item.id];
    if (existing == null) {
      _lines[item.id] = CartLine(item: item, qty: 1);
    } else {
      _lines[item.id] = CartLine(item: item, qty: existing.qty + 1);
    }
    notifyListeners();
  }

  void removeOne(String itemId) {
    final existing = _lines[itemId];
    if (existing == null) return;
    if (existing.qty <= 1) {
      _lines.remove(itemId);
    } else {
      _lines[itemId] = CartLine(item: existing.item, qty: existing.qty - 1);
    }
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }

  List<Map<String, Object?>> toOrderItems() {
    return toOrderItemModels().map((e) => e.toMap()).toList(growable: false);
  }

  List<OrderItemModel> toOrderItemModels() {
    return _lines.values
        .map(
          (l) => OrderItemModel(
            itemId: l.item.id,
            title: l.item.title,
            price: l.item.price,
            qty: l.qty,
            imageUrl: l.item.imageUrl,
            category: l.item.category,
          ),
        )
        .toList(growable: false);
  }
}
