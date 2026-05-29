import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firestore/firestore_parsers.dart';

class PaymentHistoryModel {
  const PaymentHistoryModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.baseAmount,
    required this.refundApplied,
    required this.dateMillis,
    required this.reference,
    required this.status,
    required this.planType,
  });

  final String id;
  final String userId;
  final double amount;
  final double baseAmount;
  final double refundApplied;
  final int dateMillis;
  final String reference;
  final String status;
  final String planType;

  Map<String, Object?> toMap() => {
    'userId': userId,
    'amount': amount,
    'baseAmount': baseAmount,
    'refundApplied': refundApplied,
    'date': dateMillis,
    'reference': reference,
    'status': status,
    'planType': planType,
  };

  static PaymentHistoryModel fromMap(String id, Map<String, Object?> data) {
    return PaymentHistoryModel(
      id: id,
      userId: parseString(data['userId']),
      amount: parseDouble(data['amount']),
      baseAmount: parseDouble(data['baseAmount']),
      refundApplied: parseDouble(data['refundApplied']),
      dateMillis: parseMillis(data['date']),
      reference: parseString(data['reference']),
      status: parseString(data['status'], fallback: 'Completed'),
      planType: parseString(data['planType'], fallback: 'Dormitory Plan'),
    );
  }

  static PaymentHistoryModel fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    SnapshotOptions? _,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return PaymentHistoryModel.fromMap(doc.id, Map<String, Object?>.from(data));
  }

  static Map<String, Object?> toFirestore(
    PaymentHistoryModel model,
    SetOptions? _,
  ) {
    return model.toMap();
  }
}
