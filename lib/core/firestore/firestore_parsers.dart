import 'package:cloud_firestore/cloud_firestore.dart';

String parseString(Object? value, {String fallback = ''}) {
  if (value is String) return value;
  return fallback;
}

int parseInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return fallback;
}

double parseDouble(Object? value, {double fallback = 0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return fallback;
}

bool parseBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  return fallback;
}

int parseMillis(Object? value, {int fallback = 0}) {
  if (value is Timestamp) return value.millisecondsSinceEpoch;
  if (value is DateTime) return value.millisecondsSinceEpoch;
  return parseInt(value, fallback: fallback);
}

String? parseNullableString(Object? value) {
  if (value == null) return null;
  if (value is String && value.isNotEmpty) return value;
  return null;
}
