import 'dart:async';

import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/order_status.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class OrderRepository extends BaseRepository {
  OrderRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static final List<OrderModel> _mockOrders = [
    OrderModel(
      id: 'o_first',
      uid: 'demo_student_aiken',
      items: [
        const OrderItemModel(
          itemId: 'c1',
          title: 'Coca-Cola Zero 0.5L',
          price: 450,
          qty: 2,
          imageUrl:
              'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?q=80&w=200',
          category: 'beverages',
        ),
      ],
      totalPrice: 900,
      status: OrderStatus.ready.value,
      createdAtMillis: DateTime.now()
          .subtract(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    ),
  ];

  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  Stream<List<OrderModel>> streamOrdersForUser(String uid, {int limit = 100}) {
    if (AuthService.useMock) {
      late StreamController<List<OrderModel>> controller;
      StreamSubscription? sub;
      controller = StreamController<List<OrderModel>>(
        onListen: () {
          final userOrders = _mockOrders.where((x) => x.uid == uid).toList()
            ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));
          controller.add(userOrders.take(limit).toList());
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              final updatedOrders =
                  _mockOrders.where((x) => x.uid == uid).toList()..sort(
                    (a, b) => b.createdAtMillis.compareTo(a.createdAtMillis),
                  );
              controller.add(updatedOrders.take(limit).toList());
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
      _firestore.orders().where('uid', isEqualTo: uid).snapshots().map((snap) {
        final orders = snap.docs.map((d) => d.data()).toList()
          ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));
        return List<OrderModel>.unmodifiable(orders.take(limit));
      }),
      operation: 'stream orders',
    );
  }

  Stream<OrderModel?> streamOrder(String id) {
    if (AuthService.useMock) {
      late StreamController<OrderModel?> controller;
      StreamSubscription? sub;
      controller = StreamController<OrderModel?>(
        onListen: () {
          final order = _mockOrderById(id);
          controller.add(order);
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              controller.add(_mockOrderById(id));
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
      _firestore.orders().doc(id).snapshots().map((d) {
        if (!d.exists) return null;
        return d.data();
      }),
      operation: 'stream order',
    );
  }

  static OrderModel? _mockOrderById(String id) {
    for (final order in _mockOrders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<String> createOrder({
    required String uid,
    required List<OrderItemModel> items,
    required int totalPrice,
  }) async {
    if (AuthService.useMock) {
      final orderId = 'o_${DateTime.now().millisecondsSinceEpoch}';
      final newOrder = OrderModel(
        id: orderId,
        uid: uid,
        items: items,
        totalPrice: totalPrice,
        status: OrderStatus.preparing.value,
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      );
      _mockOrders.add(newOrder);
      _mockChangeNotifier.add(null);
      return orderId;
    }

    final doc = await guardFuture(
      _firestore.orders().add(
        OrderModel(
          id: '',
          uid: uid,
          items: items,
          totalPrice: totalPrice,
          status: OrderStatus.preparing.value,
          createdAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      ),
      operation: 'create order',
    );
    return doc.id;
  }

  Future<void> updateStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    if (AuthService.useMock) {
      final idx = _mockOrders.indexWhere((x) => x.id == orderId);
      if (idx != -1) {
        final currentOrder = _mockOrders[idx];
        _mockOrders[idx] = OrderModel(
          id: currentOrder.id,
          uid: currentOrder.uid,
          items: currentOrder.items,
          totalPrice: currentOrder.totalPrice,
          status: status.value,
          createdAtMillis: currentOrder.createdAtMillis,
        );
        _mockChangeNotifier.add(null);
      }
      return;
    }

    await guardFuture(
      _firestore.orders().doc(orderId).update({'status': status.value}),
      operation: 'update order status',
    );
  }

  Future<void> cancelOrder(String orderId) async {
    if (AuthService.useMock) {
      _mockOrders.removeWhere((x) => x.id == orderId);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.orders().doc(orderId).delete(),
      operation: 'cancel order',
    );
  }
}
