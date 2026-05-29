import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/canteen_item.dart';
import '../models/menu_item.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/payment_history_model.dart';
import '../models/subscription_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? db}) : _customDb = db;

  final FirebaseFirestore? _customDb;

  FirebaseFirestore get db => _db;

  FirebaseFirestore get _db {
    final db = _customDb;
    if (db != null) return db;
    return FirebaseFirestore.instance;
  }

  CollectionReference<AppUser> users() {
    return _db
        .collection('users')
        .withConverter<AppUser>(
          fromFirestore: AppUser.fromFirestore,
          toFirestore: AppUser.toFirestore,
        );
  }

  CollectionReference<MenuItemModel> mealMenus() {
    return _db
        .collection('meal_menus')
        .withConverter<MenuItemModel>(
          fromFirestore: MenuItemModel.fromFirestore,
          toFirestore: MenuItemModel.toFirestore,
        );
  }

  CollectionReference<CanteenItemModel> canteenProducts() {
    return _db
        .collection('canteen_products')
        .withConverter<CanteenItemModel>(
          fromFirestore: CanteenItemModel.fromFirestore,
          toFirestore: CanteenItemModel.toFirestore,
        );
  }

  CollectionReference<OrderModel> orders() {
    return _db
        .collection('orders')
        .withConverter<OrderModel>(
          fromFirestore: OrderModel.fromFirestore,
          toFirestore: OrderModel.toFirestore,
        );
  }

  CollectionReference<SubscriptionModel> subscriptions() {
    return _db
        .collection('subscriptions')
        .withConverter<SubscriptionModel>(
          fromFirestore: SubscriptionModel.fromFirestore,
          toFirestore: SubscriptionModel.toFirestore,
        );
  }

  CollectionReference<PaymentHistoryModel> paymentHistory() {
    return _db
        .collection('payment_history')
        .withConverter<PaymentHistoryModel>(
          fromFirestore: PaymentHistoryModel.fromFirestore,
          toFirestore: PaymentHistoryModel.toFirestore,
        );
  }

  CollectionReference<NotificationModel> notifications() {
    return _db
        .collection('notifications')
        .withConverter<NotificationModel>(
          fromFirestore: NotificationModel.fromFirestore,
          toFirestore: NotificationModel.toFirestore,
        );
  }
}
