import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/core/theme/appearance.dart';
import 'package:smartride/features/safety/data/emergency_contacts_repository.dart';
import 'package:smartride/features/settings/presentation/settings_page.dart';

void main() {
  Future<ProviderContainer> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    // No server in a widget test: the emergency contacts card gets an empty list.
    final container = ProviderContainer(overrides: [emergencyContactsProvider.overrideWith((ref) async => const [])]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: SettingsPage())),
    ));
    await tester.pump();
    return container;
  }

  testWidgets('appearance can be switched to dark and to match phone', (tester) async {
    final container = await pumpSettings(tester);
    expect(container.read(appearanceProvider), Appearance.light);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(container.read(appearanceProvider), Appearance.dark);
    expect(container.read(appearanceProvider).mode, ThemeMode.dark);
    await tester.tap(find.text('Match phone'));
    await tester.pump();
    expect(container.read(appearanceProvider).mode, ThemeMode.system);
  });

  testWidgets('delete stays disabled until DELETE is typed', (tester) async {
    await pumpSettings(tester);
    await tester.ensureVisible(find.text('Delete my account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    FilledButton button() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Delete'));
    expect(button().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pump();
    expect(button().onPressed, isNotNull);
    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsNothing);
  });
}
