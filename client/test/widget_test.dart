import 'package:flutter_test/flutter_test.dart';
import 'package:queue_less/main.dart';
import 'package:queue_less/theme/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('QueueLess app launch and splash smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify QueueLess branding is shown on splash
    expect(find.text(AppStrings.logo), findsOneWidget);
    expect(find.text(AppStrings.network), findsOneWidget);

    // Advance timer past splash duration
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
  });
}
