import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kerk_dichtbij/favorite_churches_controller.dart';
import 'package:kerk_dichtbij/main.dart';

void main() {
  testWidgets('home toont beide websites en Bewaarde pagina’s', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final favorites = FavoriteChurchesController(preferences);

    await tester.pumpWidget(MyApp(favorites: favorites));
    await tester.pump();

    expect(find.text('Kerkomroep'), findsOneWidget);
    expect(find.text('Kerkdienstgemist'), findsOneWidget);
    expect(find.text("Bewaarde pagina's"), findsOneWidget);
  });

  testWidgets('D-pad verplaatst focus tussen knoppen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final favorites = FavoriteChurchesController(preferences);

    await tester.pumpWidget(MyApp(favorites: favorites));
    await tester.pump();

    final initialFocus = FocusManager.instance.primaryFocus;
    expect(initialFocus, isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNot(same(initialFocus)));
  });
}
