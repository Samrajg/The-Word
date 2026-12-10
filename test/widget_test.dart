import 'package:flutter_test/flutter_test.dart';

import 'package:the_word/main.dart';

void main() {
  testWidgets('Starter screen displays English and Tamil titles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TheWordApp());

    expect(find.text('The Word'), findsOneWidget);
    expect(find.text('வார்த்தை'), findsOneWidget);
  });
}
