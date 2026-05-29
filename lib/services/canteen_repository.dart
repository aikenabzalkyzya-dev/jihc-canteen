import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/canteen_item.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class CanteenRepository extends BaseRepository {
  CanteenRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static final List<CanteenItemModel> _mockProducts = [
    const CanteenItemModel(
      id: 'c1',
      title: 'Coca-Cola Zero 0.5L',
      price: 450,
      imageUrl:
          'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?q=80&w=200',
      category: 'beverages',
      description: 'Cold zero-sugar cola for a quick refresh between classes.',
      stock: 45,
    ),
    const CanteenItemModel(
      id: 'c2',
      title: 'Aura Still Mineral Water 0.5L',
      price: 300,
      imageUrl:
          'https://images.unsplash.com/photo-1608885898957-a559228e8749?q=80&w=200',
      category: 'beverages',
      description:
          'Still mineral water, light and simple for everyday hydration.',
      stock: 60,
    ),
    const CanteenItemModel(
      id: 'c3',
      title: 'FuseTea Peach 0.5L',
      price: 500,
      imageUrl:
          'https://images.unsplash.com/photo-1556881286-fc6915169721?q=80&w=200',
      category: 'beverages',
      description: 'Peach iced tea with a soft sweet taste and chilled finish.',
      stock: 30,
    ),
    const CanteenItemModel(
      id: 'c9',
      title: 'Iced Americano 0.4L',
      price: 900,
      imageUrl:
          'https://images.unsplash.com/photo-1517701604599-bb29b565090c?q=80&w=200',
      category: 'beverages',
      description: 'Fresh espresso over ice for long study days.',
      stock: 18,
    ),
    const CanteenItemModel(
      id: 'c4',
      title: 'Lays Classic Salted Chips',
      price: 750,
      imageUrl:
          'https://images.unsplash.com/photo-1566478431375-7f4492f2b2f4?q=80&w=200',
      category: 'snacks',
      description: 'Crispy salted potato chips in a quick single-serve pack.',
      stock: 25,
    ),
    const CanteenItemModel(
      id: 'c5',
      title: 'Snickers Chocolate Bar',
      price: 400,
      imageUrl:
          'https://images.unsplash.com/photo-1581798459219-318e76aecc7b?q=80&w=200',
      category: 'snacks',
      description:
          'Chocolate bar with caramel and peanuts for a sweet energy boost.',
      stock: 50,
    ),
    const CanteenItemModel(
      id: 'c6',
      title: 'Oreo Original Cookies',
      price: 600,
      imageUrl:
          'https://images.unsplash.com/photo-1558961317-5f2f97ad77ce?q=80&w=200',
      category: 'snacks',
      description: 'Classic cocoa sandwich cookies with vanilla cream.',
      stock: 40,
    ),
    const CanteenItemModel(
      id: 'c10',
      title: 'Banana Protein Bar',
      price: 850,
      imageUrl:
          'https://images.unsplash.com/photo-1622484212110-a4c177625e56?q=80&w=200',
      category: 'snacks',
      description: 'Soft protein bar with banana flavor for after training.',
      stock: 22,
    ),
    const CanteenItemModel(
      id: 'c7',
      title: 'Fresh Butter Croissant',
      price: 550,
      imageUrl:
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=200',
      category: 'bakery',
      description: 'Flaky butter croissant baked fresh in the morning.',
      stock: 15,
    ),
    const CanteenItemModel(
      id: 'c8',
      title: 'Double Chocolate Muffin',
      price: 650,
      imageUrl:
          'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?q=80&w=200',
      category: 'bakery',
      description: 'Soft muffin packed with dark chocolate chips.',
      stock: 12,
    ),
    const CanteenItemModel(
      id: 'c11',
      title: 'Chicken Sandwich',
      price: 1200,
      imageUrl:
          'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?q=80&w=200',
      category: 'bakery',
      description:
          'Toasted sandwich with chicken, cheese, lettuce, and light sauce.',
      stock: 16,
    ),
  ];

  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  Stream<List<CanteenItemModel>> streamAll() {
    if (AuthService.useMock) {
      late StreamController<List<CanteenItemModel>> controller;
      StreamSubscription? sub;
      controller = StreamController<List<CanteenItemModel>>(
        onListen: () {
          controller.add(List.unmodifiable(_mockProducts));
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              controller.add(List.unmodifiable(_mockProducts));
            }
          });
        },
        onCancel: () {
          sub?.cancel();
          controller.close();
        },
      );
      return controller.stream;
    }

    return guardStream(
      _firestore.canteenProducts().snapshots().map((snap) {
        final products = snap.docs.map((d) => d.data()).toList();
        if (products.isEmpty) {
          products.addAll(_mockProducts);
        }
        products.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        return List<CanteenItemModel>.unmodifiable(products);
      }),
      operation: 'stream canteen products',
    );
  }

  Future<void> create(CanteenItemModel item) async {
    if (AuthService.useMock) {
      final newItem = CanteenItemModel(
        id: item.id.isEmpty
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : item.id,
        title: item.title,
        price: item.price,
        imageUrl: item.imageUrl,
        category: item.category,
        description: item.description,
        stock: item.stock,
      );
      _mockProducts.add(newItem);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.canteenProducts().add(item),
      operation: 'create canteen product',
    );
  }

  Future<void> update(CanteenItemModel item) async {
    if (AuthService.useMock) {
      final idx = _mockProducts.indexWhere((x) => x.id == item.id);
      if (idx != -1) {
        _mockProducts[idx] = item;
        _mockChangeNotifier.add(null);
      }
      return;
    }

    await guardFuture(
      _firestore
          .canteenProducts()
          .doc(item.id)
          .set(item, SetOptions(merge: true)),
      operation: 'update canteen product',
    );
  }

  Future<void> delete(String id) async {
    if (AuthService.useMock) {
      _mockProducts.removeWhere((x) => x.id == id);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.canteenProducts().doc(id).delete(),
      operation: 'delete canteen product',
    );
  }
}
