import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:f4_danhba/main.dart';

void main() {
  testWidgets('Tìm theo số điện thoại rồi mở đúng liên hệ', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byTooltip('Tìm liên hệ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pumpAndSettle();
    final result = find.widgetWithText(ListTile, '0912345678');
    expect(result, findsOneWidget);
    expect(find.text('0901234567'), findsNothing);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(find.byType(ContactDetailPage), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
  });
}
