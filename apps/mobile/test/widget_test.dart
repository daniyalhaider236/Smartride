import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/app/app.dart';
import 'package:smartride/features/auth/application/session_controller.dart';

class _FakeSession extends SessionController {
  @override
  SessionState build() => const SignedOut();
}

void main() {
  testWidgets('signed-out user lands on the welcome screen', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [sessionProvider.overrideWith(_FakeSession.new)],
      child: const SmartRideApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Continue with phone number'), findsOneWidget);
  });
}
