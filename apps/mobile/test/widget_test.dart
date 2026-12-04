import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/app/app.dart';

void main() {
  testWidgets('app starts on the splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartRideApp()));
    await tester.pumpAndSettle();
    expect(find.text('SmartRide'), findsOneWidget);
  });
}
