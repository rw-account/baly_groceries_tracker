import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:baly_groceries_tracker/l10n/app_localizations.dart';
import 'package:baly_groceries_tracker/models/item_model.dart';
import 'package:baly_groceries_tracker/screens/home/widgets/items_list.dart';

void main() {
  testWidgets('locations are closed initially and expand independently', (tester) async {
    final now = DateTime.now();
    ItemModel item(String id, String name, String location) => ItemModel(
      id: id, name: name, location: location, expectedDays: 20, createdAt: now,
    );
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: ItemsList(items: [
        item('1', 'Rice', 'Pantry'),
        item('2', 'Pasta', ' pantry '),
        item('3', 'Milk', 'Fridge'),
        item('4', 'Soap', ''),
      ], onItemTap: (_) {})),
    ));
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Fridge'), findsOneWidget);
    expect(find.text('Unassigned location'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);
    expect(find.text('Milk'), findsNothing);
    await tester.tap(find.text('Pantry'));
    await tester.pumpAndSettle();
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Pasta'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
    await tester.tap(find.text('Pantry').first);
    await tester.pumpAndSettle();
    expect(find.text('Rice'), findsNothing);
  });
}
