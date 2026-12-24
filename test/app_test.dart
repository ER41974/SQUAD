import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:family_hub/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> launch(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('fr');
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const FamilyHubApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addMilk(WidgetTester tester) async {
    await tester.tap(find.text('Courses').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle liste'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Marché');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lait');
    await tester.tap(find.byTooltip('Ajouter'));
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('créer une liste, la retrouver sur l’accueil', (tester) async {
    await launch(tester);
    await addMilk(tester);
    expect(selectedTab(tester), 1);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 0);
    expect(find.text('Marché'), findsOneWidget);
    expect(find.text('Lait'), findsOneWidget);
  });

  testWidgets('supprimer un article puis annuler', (tester) async {
    await launch(tester);
    await addMilk(tester);
    await tester.tap(find.byTooltip('Supprimer Lait'));
    await tester.pumpAndSettle();
    expect(find.text('Lait'), findsNothing);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Lait'), findsOneWidget);
  });

  testWidgets('petit écran et texte agrandi : aucun débordement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(tester);
    await addMilk(tester);
    await tester.tap(find.text('Albums').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter un album'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    expect(find.text('Donne un nom'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
