import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/core/widgets/app_button.dart';

Widget _wrap(Widget child, {ThemeData? theme}) =>
    MaterialApp(theme: theme ?? AppTheme.rider(), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('tap calls onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(AppButton(label: 'Confirm', onPressed: () => taps++)));
    await tester.tap(find.text('Confirm'));
    expect(taps, 1);
  });

  testWidgets('loading shows spinner, ignores taps and keeps height', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(AppButton(label: 'Confirm', loading: true, onPressed: () => taps++)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Confirm'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
    expect(tester.getSize(find.byType(AnimatedContainer)).height, 54);
  });

  testWidgets('disabled is translucent and announced as disabled', (tester) async {
    await tester.pumpWidget(_wrap(const AppButton(label: 'Save', onPressed: null)));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
    final s = tester.getSemantics(find.byType(AppButton));
    expect(s.flagsCollection.isEnabled.toString(), contains("isFalse"));
  });

  testWidgets('touch target is at least 48 dp and works in driver night theme', (tester) async {
    await tester.pumpWidget(_wrap(AppButton(label: 'SOS', variant: AppButtonVariant.sos, onPressed: () {}),
        theme: AppTheme.driverNight()));
    expect(tester.getSize(find.byType(AnimatedContainer)).height, greaterThanOrEqualTo(48));
  });
}
