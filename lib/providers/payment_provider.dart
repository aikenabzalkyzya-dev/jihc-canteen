import 'package:flutter/material.dart';

enum StudentType {
  normal, // 68,000₸ (Mon-Fri only)
  dormitory, // 78,000₸ (Mon-Sun including weekends)
}

enum PaymentStatus { paid, pending, unpaid }

class PaymentProvider extends ChangeNotifier {
  StudentType _studentType = StudentType.normal;
  int _holidaysCount = 3;
  int _skippedDaysCount = 2;
  PaymentStatus _status = PaymentStatus.paid;
  DateTime _billingMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static const double baseNormalFee = 68000.0;
  static const double baseDormFee = 78000.0;
  static const int mealsPerDay = 3;

  StudentType get studentType => _studentType;
  int get holidaysCount => _holidaysCount;
  int get skippedDaysCount => _skippedDaysCount;
  PaymentStatus get status => _status;
  DateTime get billingMonth => _billingMonth;

  void setStudentType(StudentType type) {
    if (_studentType == type) return;
    _studentType = type;
    _clampDayCounts();
    notifyListeners();
  }

  void setHolidaysCount(int count) {
    _holidaysCount = count.clamp(0, totalMealDays).toInt();
    _clampSkippedDays();
    notifyListeners();
  }

  void setSkippedDaysCount(int count) {
    _skippedDaysCount = count.clamp(0, maxSkippedDays).toInt();
    notifyListeners();
  }

  void setPaymentStatus(PaymentStatus newStatus) {
    if (_status == newStatus) return;
    _status = newStatus;
    notifyListeners();
  }

  void setBillingMonth(DateTime month) {
    final next = DateTime(month.year, month.month);
    if (_billingMonth.year == next.year && _billingMonth.month == next.month) {
      return;
    }
    _billingMonth = next;
    _clampDayCounts();
    notifyListeners();
  }

  double get basePayment =>
      _studentType == StudentType.normal ? baseNormalFee : baseDormFee;

  double get dailyMealRate {
    final days = totalMealDays;
    if (days == 0) return 0;
    return basePayment / days;
  }

  double get holidayRefund => effectiveHolidaysCount * dailyMealRate;

  double get skippedRefund => effectiveSkippedDaysCount * dailyMealRate;

  double get totalRefund => holidayRefund + skippedRefund;

  double get finalPayableAmount {
    final amt = basePayment - totalRefund;
    return amt < 0 ? 0 : amt;
  }

  int get totalMealDays {
    final daysInMonth = DateTime(
      _billingMonth.year,
      _billingMonth.month + 1,
      0,
    ).day;
    var count = 0;
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_billingMonth.year, _billingMonth.month, day);
      if (_isMealDay(date)) count++;
    }
    return count;
  }

  int get weekendsInMonth {
    final daysInMonth = DateTime(
      _billingMonth.year,
      _billingMonth.month + 1,
      0,
    ).day;
    var count = 0;
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_billingMonth.year, _billingMonth.month, day);
      if (_isWeekend(date)) count++;
    }
    return count;
  }

  int get effectiveHolidaysCount =>
      _holidaysCount.clamp(0, totalMealDays).toInt();

  int get maxSkippedDays =>
      (totalMealDays - effectiveHolidaysCount).clamp(0, totalMealDays).toInt();

  int get effectiveSkippedDaysCount =>
      _skippedDaysCount.clamp(0, maxSkippedDays).toInt();

  int get activeMealDaysLeft {
    return totalMealDays - effectiveHolidaysCount - effectiveSkippedDaysCount;
  }

  int get mealsRemaining {
    return activeMealDaysLeft * mealsPerDay;
  }

  void reset() {
    _studentType = StudentType.normal;
    _holidaysCount = 3;
    _skippedDaysCount = 2;
    _status = PaymentStatus.paid;
    _billingMonth = DateTime(DateTime.now().year, DateTime.now().month);
    notifyListeners();
  }

  bool _isMealDay(DateTime date) {
    if (_studentType == StudentType.dormitory) return true;
    return !_isWeekend(date);
  }

  bool _isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }

  void _clampDayCounts() {
    _holidaysCount = _holidaysCount.clamp(0, totalMealDays).toInt();
    _clampSkippedDays();
  }

  void _clampSkippedDays() {
    _skippedDaysCount = _skippedDaysCount.clamp(0, maxSkippedDays).toInt();
  }
}
