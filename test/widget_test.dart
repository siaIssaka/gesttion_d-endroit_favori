
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestion_endroits_favori/main.dart';

void main() {
  testWidgets(
    'L application affiche la page principale',
    (WidgetTester tester) async {

      // Initialiser l'application avec Riverpod
      await tester.pumpWidget(
        const ProviderScope(
          child: MonApplication(),
        ),
      );

      // Vérifier le titre de la page principale
      expect(
        find.text('Mes endroits préférés'),
        findsOneWidget,
      );
    },
  );
}
