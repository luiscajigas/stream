import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const DragonBallCharacterExplorerApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Dragon Ball Character Explorer'), findsOneWidget);
    expect(find.text('Siguiente personaje'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsWidgets);
  });
}
