import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/app/app.dart';
import 'package:smartride/features/auth/application/session_controller.dart';
import 'package:smartride/features/splash/presentation/splash_screen.dart';

class _FakeSession extends SessionController {
  @override
  SessionState build() => const SignedOut();
}

void main() {
  testWidgets('signed-out user lands on the welcome screen', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [sessionProvider.overrideWith(_FakeSession.new)],
      child: const SmartRideApp(registerForPush: false),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Same route. Shared seats. Every day.'), findsOneWidget); // still on the opening screen
    expect(find.text('Continue with phone number'), findsNothing);
    await tester.pump(introDuration);
    await tester.pumpAndSettle();
    expect(find.text('Continue with phone number'), findsOneWidget);
  });
}
