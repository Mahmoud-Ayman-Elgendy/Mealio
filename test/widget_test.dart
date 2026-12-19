import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('push and pushNamed display the profile data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Show Data (push)'));
    await tester.pumpAndSettle();

    expect(find.text('Name: Abdelrahman BArakat'), findsOneWidget);
    expect(find.text('Age: 20'), findsOneWidget);
    expect(find.text('Level: 3'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Data (pushNamed)'));
    await tester.pumpAndSettle();

    expect(find.text('Name: Abdelrahman BArakat'), findsOneWidget);
    expect(find.text('Age: 20'), findsOneWidget);
    expect(find.text('Level: 3'), findsOneWidget);
  });
}
