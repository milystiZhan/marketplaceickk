import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:dz_1_marketplace/main.dart';

void main() {
  testWidgets('Marketplace home screen renders', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MarketplaceApp());
    await tester.pump();

    expect(find.text('Категории'), findsOneWidget);
    expect(find.text('Рекомендации'), findsOneWidget);
    expect(find.text('Наушники Beats by Dre'), findsWidgets);
    expect(find.text('Очки Prada'), findsWidgets);
  });
}
