import 'package:built_collection/built_collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/shell/presentation/home_shell.dart';
import 'package:smartride_api/smartride_api.dart';

User _user(Role role) => User((b) => b
  ..id = 'u1'
  ..displayName = 'Ayesha'
  ..phoneVerified = true
  ..roles = ListBuilder<Role>([Role.rider, if (role == Role.driver) Role.driver])
  ..activeRole = role
  ..isNew = false
  ..hasDriverProfile = role == Role.driver);

void main() {
  Future<List<ShellPage>> openMenu(WidgetTester tester, Role role) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final picked = <ShellPage>[];
    final key = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          key: key,
          endDrawer: AppMenu(user: _user(role), current: ShellPage.home, onSelect: picked.add),
          body: const SizedBox(),
        ),
      ),
    ));
    key.currentState!.openEndDrawer();
    await tester.pumpAndSettle();
    return picked;
  }

  testWidgets('rider menu lists the pages and opens Settings', (tester) async {
    final picked = await openMenu(tester, Role.rider);
    for (final label in ['Home', 'Rides', 'Account', 'Settings', 'Sign out', 'Rider mode']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(picked, [ShellPage.settings]);
    expect(find.text('Sign out'), findsNothing); // menu closed
  });

  testWidgets('driver menu says Trips instead of Rides', (tester) async {
    await openMenu(tester, Role.driver);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Rides'), findsNothing);
    expect(find.text('Driver mode'), findsOneWidget);
  });
}
