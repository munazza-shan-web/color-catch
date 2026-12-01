import 'package:color_catch/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('contact and gameplay open from the home screen', (tester) async {
    await tester.pumpWidget(const ColorCatch());
    expect(find.text('Color Catch'), findsOneWidget);
    await tester.tap(find.text('Contact Us'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Direct email support'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(find.text('Score 0  |  Lives 3'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
