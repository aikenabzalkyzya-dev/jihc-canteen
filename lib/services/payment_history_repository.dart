import 'dart:async';

import '../models/payment_history_model.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class PaymentHistoryRepository extends BaseRepository {
  PaymentHistoryRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static final List<PaymentHistoryModel> _mockPayments = [
    PaymentHistoryModel(
      id: 'tx_1',
      userId: 'demo_student_aiken',
      amount: 70500.0,
      baseAmount: 78000.0,
      refundApplied: 7500.0,
      dateMillis: DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch,
      reference: 'JIHC-TX-982463',
      status: 'Completed',
      planType: 'Dormitory Plan',
    ),
    PaymentHistoryModel(
      id: 'tx_2',
      userId: 'demo_student_aiken',
      amount: 63200.0,
      baseAmount: 68000.0,
      refundApplied: 4800.0,
      dateMillis: DateTime.now()
          .subtract(const Duration(days: 31))
          .millisecondsSinceEpoch,
      reference: 'JIHC-TX-104825',
      status: 'Completed',
      planType: 'Normal Plan',
    ),
  ];

  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  Stream<List<PaymentHistoryModel>> streamForUser(
    String userId, {
    int limit = 60,
  }) {
    if (AuthService.useMock) {
      late StreamController<List<PaymentHistoryModel>> controller;
      StreamSubscription? sub;
      controller = StreamController<List<PaymentHistoryModel>>(
        onListen: () {
          final sorted = _mockPayments.where((x) => x.userId == userId).toList()
            ..sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
          controller.add(sorted.take(limit).toList());
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              final updated =
                  _mockPayments.where((x) => x.userId == userId).toList()
                    ..sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
              controller.add(updated.take(limit).toList());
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
      _firestore
          .paymentHistory()
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .limit(limit)
          .snapshots()
          .map(
            (snap) => snap.docs.map((d) => d.data()).toList(growable: false),
          ),
      operation: 'stream payment history',
    );
  }

  Future<void> create(PaymentHistoryModel model) async {
    if (AuthService.useMock) {
      _mockPayments.add(model);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.paymentHistory().doc(model.id).set(model),
      operation: 'create payment history',
    );
  }
}
