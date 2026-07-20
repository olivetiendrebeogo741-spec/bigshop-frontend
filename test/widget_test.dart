import 'package:flutter_test/flutter_test.dart';

import 'package:bigshop/main.dart';

void main() {
  testWidgets('BigShopApp builds without throwing', (WidgetTester tester) async {
    await tester.pumpWidget(const BigShopApp());
    await tester.pump();

    expect(find.text('BigShop'), findsOneWidget);
  });
}
