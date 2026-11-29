// lib/models/item_model.dart

import 'dart:convert';
import 'package:equatable/equatable.dart';

enum ItemStatus { safe, warning, urgent }

class ItemModel extends Equatable {
  final String id;
  final String name;
  final String quantityDescription;
  final int expectedDays;
  final String location;
  /// Quantity measured at lastRefreshedAt (or createdAt).
  final double? quantity;
  /// Consumption in the same units per day, when known.
  final double? dailyUsage;
  final DateTime createdAt;
  final bool notificationsEnabled;
  final int warningThresholdDays;
  final int urgentThresholdDays;
  final DateTime? lastRefreshedAt;
  final String? notes;

  const ItemModel({
    required this.id,
    required this.name,
    this.quantityDescription = '',
    required this.expectedDays,
    this.location = '',
    this.quantity,
    this.dailyUsage,
    required this.createdAt,
    this.notificationsEnabled = true,
    this.warningThresholdDays = 10,
    this.urgentThresholdDays = 3,
    this.lastRefreshedAt,
    this.notes,
  });

  // ─── SQLite serialization ───────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantityDescription': quantityDescription,
      'expectedDays': expectedDays,
      'location': location,
      'quantity': quantity,
      'dailyUsage': dailyUsage,
      'createdAt': createdAt.toIso8601String(),
      'notificationsEnabled': notificationsEnabled ? 1 : 0,
      'warningThresholdDays': warningThresholdDays,
      'urgentThresholdDays': urgentThresholdDays,
      'lastRefreshedAt': lastRefreshedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory ItemModel.fromJson(String source) =>
      ItemModel.fromMap(jsonDecode(source) as Map<String, dynamic>);

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    final rawNotifications = map['notificationsEnabled'];
    final bool notifications = rawNotifications is bool
        ? rawNotifications
        : ((rawNotifications as int? ?? 1) == 1);

    return ItemModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      quantityDescription: map['quantityDescription'] as String? ?? '',
      expectedDays: (map['expectedDays'] as num?)?.toInt() ?? 0,
      location: (map['location'] as String? ?? '').trim(),
      quantity: (map['quantity'] as num?)?.toDouble(),
      dailyUsage: (map['dailyUsage'] as num?)?.toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      notificationsEnabled: notifications,
      warningThresholdDays: (map['warningThresholdDays'] as num?)?.toInt() ?? 10,
      urgentThresholdDays: (map['urgentThresholdDays'] as num?)?.toInt() ?? 3,
      lastRefreshedAt: map['lastRefreshedAt'] != null
          ? DateTime.parse(map['lastRefreshedAt'] as String)
          : null,
      notes: map['notes'] as String?,
    );
  }

  // ─── Domain logic ───────────────────────────────────────────────────────────

  static const int maxForecastDays = 365000;

  /// Whole-day forecast, rounded up to avoid declaring stock empty early.
  /// Null means that a numeric forecast cannot be calculated.
  static int? forecastDays(double? quantity, double? dailyUsage) {
    if (quantity == null || !quantity.isFinite || quantity < 0) return null;
    if (quantity == 0) return 0;
    if (dailyUsage == null || !dailyUsage.isFinite || dailyUsage <= 0) {
      return null;
    }
    final days = quantity / dailyUsage;
    if (!days.isFinite || days > maxForecastDays) return null;
    return days.ceil();
  }

  int get depletionDays => forecastDays(quantity, dailyUsage) ?? expectedDays;

  /// Infer the observed average consumption from two measured stock levels.
  /// No assumption is made that stock was empty at the refill.
  double? inferDailyUsage({required double remaining, required DateTime at}) {
    final previous = quantity;
    final elapsed = calendarDaysBetween(lastRefreshedAt ?? createdAt, at);
    if (previous == null || !previous.isFinite || !remaining.isFinite ||
        remaining < 0 || remaining >= previous || elapsed <= 0) return null;
    final rate = (previous - remaining) / elapsed;
    return rate.isFinite && rate > 0 ? rate : null;
  }

  static int calendarDaysBetween(DateTime start, DateTime end) =>
      DateTime.utc(end.year, end.month, end.day)
          .difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  double? estimatedQuantityAt(DateTime now) {
    final stock = quantity;
    if (stock == null) return null;
    if (stock == 0) return 0;
    final rate = dailyUsage;
    if (rate == null || !rate.isFinite || rate <= 0) return null;
    final days = calendarDaysBetween(lastRefreshedAt ?? createdAt, now);
    final estimate = stock - rate * (days < 0 ? 0 : days);
    return estimate < 0 ? 0 : estimate;
  }

  DateTime get expectedExpiryDate {
    final base = lastRefreshedAt ?? createdAt;
    
    // Written this way to avoid DST-related issues.
    return DateTime(
      base.year,
      base.month,
      base.day + depletionDays,
      base.hour,
      base.minute,
      base.second,
      base.millisecond,
      base.microsecond,
    );
  }

  int remainingDaysAt(DateTime now) {
    return calendarDaysBetween(now, expectedExpiryDate);
  }

  int get remainingDays => remainingDaysAt(DateTime.now());

  ItemStatus statusAt(DateTime now) {
    final days = remainingDaysAt(now);
    if (days <= urgentThresholdDays) return ItemStatus.urgent;
    if (days <= warningThresholdDays) return ItemStatus.warning;
    return ItemStatus.safe;
  }

  ItemStatus get status => statusAt(DateTime.now());

  ItemModel copyWith({
    String? id,
    String? name,
    String? quantityDescription,
    int? expectedDays,
    String? location,
    double? quantity,
    double? dailyUsage,
    bool clearQuantity = false,
    bool clearDailyUsage = false,
    DateTime? createdAt,
    bool? notificationsEnabled,
    int? warningThresholdDays,
    int? urgentThresholdDays,
    DateTime? lastRefreshedAt,
    String? notes,
    bool clearLastRefreshedAt = false,
    bool clearNotes = false,
  }) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      quantityDescription: quantityDescription ?? this.quantityDescription,
      expectedDays: expectedDays ?? this.expectedDays,
      location: location ?? this.location,
      quantity: clearQuantity ? null : (quantity ?? this.quantity),
      dailyUsage: clearDailyUsage ? null : (dailyUsage ?? this.dailyUsage),
      createdAt: createdAt ?? this.createdAt,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      warningThresholdDays: warningThresholdDays ?? this.warningThresholdDays,
      urgentThresholdDays: urgentThresholdDays ?? this.urgentThresholdDays,
      lastRefreshedAt: clearLastRefreshedAt
          ? null
          : (lastRefreshedAt ?? this.lastRefreshedAt),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        quantityDescription,
        expectedDays,
        location,
        quantity,
        dailyUsage,
        createdAt,
        notificationsEnabled,
        warningThresholdDays,
        urgentThresholdDays,
        lastRefreshedAt,
        notes,
      ];

  @override
  bool get stringify => true;
}