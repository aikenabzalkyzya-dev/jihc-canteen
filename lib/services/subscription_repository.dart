import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/subscription_model.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';
import 'user_repository.dart';

class SubscriptionRepository extends BaseRepository {
  SubscriptionRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static SubscriptionModel? _mockSubscription;
  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  static SubscriptionModel get mockSubscription {
    return _mockSubscription ??= SubscriptionModel(
      uid: 'demo_student_aiken',
      currentPlan: 'Dormitory Plan',
      mealsLeft: 84,
      expiresAtMillis: DateTime.now()
          .add(const Duration(days: 30))
          .millisecondsSinceEpoch,
    );
  }

  DocumentReference<SubscriptionModel> _doc(String uid) =>
      _firestore.subscriptions().doc(uid);

  Stream<SubscriptionModel?> streamForUser(String uid) {
    if (AuthService.useMock) {
      late StreamController<SubscriptionModel?> controller;
      StreamSubscription? sub;
      controller = StreamController<SubscriptionModel?>(
        onListen: () {
          controller.add(mockSubscription);
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              controller.add(mockSubscription);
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
      _doc(uid).snapshots().map((d) {
        if (!d.exists) return null;
        return d.data();
      }),
      operation: 'stream subscription',
    );
  }

  Future<void> setPlan({
    required String uid,
    required String plan,
    required int mealsLeft,
    required int expiresAtMillis,
  }) async {
    if (AuthService.useMock) {
      _mockSubscription = SubscriptionModel(
        uid: uid,
        currentPlan: plan,
        mealsLeft: mealsLeft,
        expiresAtMillis: expiresAtMillis,
      );
      _mockChangeNotifier.add(null);

      // Mirror on UserRepository
      UserRepository.updateDemoUserSubscription(plan, mealsLeft);
      return;
    }

    await guardFuture(
      _doc(uid).set(
        SubscriptionModel(
          uid: uid,
          currentPlan: plan,
          mealsLeft: mealsLeft,
          expiresAtMillis: expiresAtMillis,
        ),
        SetOptions(merge: true),
      ),
      operation: 'set subscription plan',
    );

    // mirror in users doc for easy access
    await guardFuture(
      _firestore.db.collection('users').doc(uid).set({
        'subscriptionPlan': plan,
        'mealsLeft': mealsLeft,
      }, SetOptions(merge: true)),
      operation: 'mirror subscription on user',
    );
  }
}
