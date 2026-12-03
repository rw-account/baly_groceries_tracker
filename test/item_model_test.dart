import 'package:flutter_test/flutter_test.dart';
import 'package:baly_groceries_tracker/models/item_model.dart';

void main() {
  final start = DateTime(2026, 3, 25);
  ItemModel item({double? quantity = 12, double? usage = 2}) => ItemModel(
    id: 'milk', name: 'Milk', location: 'Fridge', expectedDays: 99,
    createdAt: start, lastRefreshedAt: start, quantity: quantity, dailyUsage: usage,
  );

  test('numeric depletion overrides legacy expected days', () {
    final milk = item();
    expect(milk.depletionDays, 6);
    expect(milk.expectedExpiryDate, DateTime(2026, 3, 31));
    expect(milk.remainingDaysAt(DateTime(2026, 3, 29)), 2);
    expect(milk.estimatedQuantityAt(DateTime(2026, 3, 29)), 4);
    expect(milk.estimatedQuantityAt(DateTime(2026, 4, 1)), 0);
  });

  test('fractional duration rounds up, zero stock depletes now', () {
    expect(ItemModel.forecastDays(5, 2), 3);
    expect(ItemModel.forecastDays(0, null), 0);
    expect(ItemModel.forecastDays(1, 0), isNull);
    expect(ItemModel.forecastDays(1, double.nan), isNull);
    expect(ItemModel.forecastDays(-1, 2), isNull);
    expect(ItemModel.forecastDays(1, 1e-20), isNull);
  });

  test('infer usage from a partial or empty refill', () {
    final milk = item(usage: null);
    final refillDate = DateTime(2026, 3, 30);
    expect(milk.inferDailyUsage(remaining: 2, at: refillDate), 2);
    expect(milk.inferDailyUsage(remaining: 0, at: refillDate), closeTo(2.4, 1e-9));
    expect(milk.inferDailyUsage(remaining: 12, at: refillDate), isNull);
    expect(milk.inferDailyUsage(remaining: 15, at: refillDate), isNull);
    expect(milk.inferDailyUsage(remaining: -1, at: refillDate), isNull);
    expect(milk.inferDailyUsage(remaining: 0, at: start), isNull);
    expect(milk.inferDailyUsage(remaining: 0, at: DateTime(2026, 3, 24)), isNull);
    expect(item(quantity: null).inferDailyUsage(remaining: 0, at: refillDate), isNull);
  });

  test('legacy rows and logs remain readable', () {
    final old = item(quantity: null, usage: null).toMap()
      ..remove('quantity')..remove('dailyUsage')..remove('location');
    final restored = ItemModel.fromMap(old);
    expect(restored.location, '');
    expect(restored.quantity, isNull);
    expect(restored.dailyUsage, isNull);
    expect(restored.depletionDays, 99);
    expect(restored.estimatedQuantityAt(start), isNull);
  });

  test('numeric fields round trip through database map and history JSON', () {
    final milk = item();
    expect(ItemModel.fromMap(milk.toMap()), milk);
    expect(ItemModel.fromJson(milk.toJson()), milk);
    expect(milk.copyWith(location: 'Pantry').location, 'Pantry');
    expect(milk.copyWith(clearDailyUsage: true).dailyUsage, isNull);
    expect(milk.copyWith(quantity: 0).depletionDays, 0);
  });
}
