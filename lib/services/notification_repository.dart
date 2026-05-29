import 'dart:async';

import '../models/notification_model.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class NotificationRepository extends BaseRepository {
  NotificationRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static final List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: 'n1',
      title: 'Welcome to JIHC Canteen! 🚀',
      body:
          'Enjoy your cashless smart cafeteria experience. Skip long queues and preorder your healthy lunch early!',
      createdAtMillis: DateTime.now()
          .subtract(const Duration(days: 3))
          .millisecondsSinceEpoch,
    ),
    NotificationModel(
      id: 'n2',
      title: 'Holiday Refund Applied 💰',
      body:
          'A smart refund of 1,500₸ has been credited to your invoice for the Constitution Day college closure.',
      createdAtMillis: DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch,
    ),
    NotificationModel(
      id: 'n3',
      title: 'New Menu Alert! 🥞',
      body:
          'Check out today\'s special Futuristic Protein Pancakes in the Breakfast menu section now.',
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    ),
  ];

  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  Stream<List<NotificationModel>> streamAll() {
    if (AuthService.useMock) {
      late StreamController<List<NotificationModel>> controller;
      StreamSubscription? sub;
      controller = StreamController<List<NotificationModel>>(
        onListen: () {
          final sorted = List<NotificationModel>.from(_mockNotifications)
            ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));
          controller.add(sorted);
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              final updated = List<NotificationModel>.from(
                _mockNotifications,
              )..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));
              controller.add(updated);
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
          .notifications()
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snap) => snap.docs.map((d) => d.data()).toList(growable: false),
          ),
      operation: 'stream notifications',
    );
  }

  Future<void> addMockNotification(String title, String body) async {
    if (AuthService.useMock) {
      _mockNotifications.add(
        NotificationModel(
          id: 'n_${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          body: body,
          createdAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      _mockChangeNotifier.add(null);
    }
  }
}
