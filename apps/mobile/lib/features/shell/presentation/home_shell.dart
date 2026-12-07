import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../../auth/application/session_controller.dart';
import '../../availability/presentation/driver_home_tab.dart';
import '../../commute/presentation/rider_home_tab.dart';
import '../../rides/presentation/rides_tab.dart';
import '../../settings/presentation/settings_page.dart';
import '../../trips/presentation/driver_trips_tab.dart';
import 'account_tab.dart';

/// A place in the app reachable from the menu.
enum ShellPage { home, rides, account, settings }

/// Signed-in frame: brand top bar with a menu button at the top right that opens the side menu (owner request
/// 2026-12-07, replacing the bottom tab bar). Riders and drivers share the same look; light or dark is chosen in
/// Settings (FDR-0003 proposal).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});
  final User user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  ShellPage _page = ShellPage.home;

  void _go(ShellPage p) => setState(() => _page = p);

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.user.activeRole == Role.driver;
    final first = widget.user.displayName ?? '';
    final body = switch (_page) {
      ShellPage.home => isDriver
          ? DriverHomeTab(firstName: first)
          : RiderHomeTab(firstName: first, below: const [NextChoiceCard()]),
      ShellPage.rides => isDriver ? const DriverTripsTab() : const RidesTab(),
      ShellPage.account => AccountTab(user: widget.user),
      ShellPage.settings => const SettingsPage(),
    };
    return PopScope(
      // Back from any page returns to Home before leaving the app.
      canPop: _page == ShellPage.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(ShellPage.home);
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: Tokens.spaceXl,
          title: const _Wordmark(),
          actions: [
            Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.only(right: Tokens.spaceLg),
                child: _MenuButton(onTap: () => Scaffold.of(context).openEndDrawer()),
              ),
            ),
          ],
        ),
        endDrawer: AppMenu(user: widget.user, current: _page, onSelect: _go),
        body: SafeArea(top: false, child: KeyedSubtree(key: ValueKey(_page), child: body)),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const BrandMark(),
      const SizedBox(width: Tokens.spaceSm),
      Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'Smart'),
          TextSpan(text: 'Ride', style: TextStyle(color: c.primary == Brand.teal ? Brand.teal : Brand.mint)),
        ]),
        style: t.titleMedium!.copyWith(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.4),
      ),
    ]);
  }
}

/// The menu button: a rounded tile with three bars, top right of every signed-in page.
class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      button: true,
      label: 'Open menu',
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusInner),
          side: BorderSide(color: c.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Tokens.radiusInner),
          onTap: onTap,
          child: SizedBox.square(
            dimension: Tokens.sizeTouchMin,
            child: Icon(Icons.menu_rounded, color: c.text, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Side menu, sliding in from the right: who you are, where you can go, and sign out.
class AppMenu extends ConsumerWidget {
  const AppMenu({super.key, required this.user, required this.current, required this.onSelect});
  final User user;
  final ShellPage current;
  final void Function(ShellPage) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final isDriver = user.activeRole == Role.driver;
    final name = user.displayName ?? 'SmartRide user';
    void pick(ShellPage p) {
      Navigator.of(context).pop();
      onSelect(p);
    }

    Widget item(ShellPage p, IconData icon, IconData activeIcon, String label, String hint) {
      final on = p == current;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd, vertical: Tokens.spaceXxs),
        child: Material(
          color: on ? c.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(Tokens.radiusInner),
          child: InkWell(
            borderRadius: BorderRadius.circular(Tokens.radiusInner),
            onTap: () => pick(p),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd, vertical: Tokens.spaceMd),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: on ? c.primary : c.card,
                    borderRadius: BorderRadius.circular(Tokens.radiusInner),
                    border: Border.all(color: on ? c.primary : c.border),
                  ),
                  child: Icon(on ? activeIcon : icon, color: on ? c.onPrimary : c.text, size: 22),
                ),
                const SizedBox(width: Tokens.spaceMd),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label, style: t.labelLarge!.copyWith(color: on ? c.primary : c.text)),
                    Text(hint, style: t.labelSmall),
                  ]),
                ),
                if (on) Icon(Icons.chevron_right_rounded, color: c.primary),
              ]),
            ),
          ),
        ),
      );
    }

    return Drawer(
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header: the person, their mode, and a car.
          Container(
            margin: const EdgeInsets.all(Tokens.spaceMd),
            height: 172,
            decoration: BoxDecoration(gradient: Brand.gradient, borderRadius: BorderRadius.circular(Tokens.radiusCard)),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Positioned(
                right: -18,
                bottom: 6,
                child: Car3D(width: 168, color: const Color(0xFFF2F4F7), passengers: isDriver ? 3 : 1),
              ),
              Padding(
                padding: const EdgeInsets.all(Tokens.spaceLg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Brand.mint,
                    child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                        style: t.titleMedium!.copyWith(color: Brand.ink, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: Tokens.spaceSm),
                  Text(name, style: t.titleMedium!.copyWith(color: Colors.white), maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: Tokens.spaceXxs),
                  Text(isDriver ? 'Driver mode' : 'Rider mode',
                      style: t.labelSmall!.copyWith(color: Brand.mint, letterSpacing: 0.4)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: Tokens.spaceSm),
          item(ShellPage.home, Icons.home_outlined, Icons.home_rounded, 'Home',
              isDriver ? 'Your route and matching' : 'Your commute and next ride'),
          item(ShellPage.rides, Icons.route_outlined, Icons.route_rounded, isDriver ? 'Trips' : 'Rides',
              isDriver ? 'Riders on your coming trips' : 'This week: travel or skip'),
          item(ShellPage.account, Icons.person_outline_rounded, Icons.person_rounded, 'Account',
              'Profile and rider or driver mode'),
          item(ShellPage.settings, Icons.settings_outlined, Icons.settings_rounded, 'Settings',
              'Appearance and your account'),
          const Spacer(),
          Divider(indent: Tokens.spaceXl, endIndent: Tokens.spaceXl, color: c.border),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Tokens.spaceXl),
            leading: Icon(Icons.logout_rounded, color: c.textMuted),
            title: Text('Sign out', style: t.labelLarge),
            onTap: () {
              Navigator.of(context).pop();
              ref.read(sessionProvider.notifier).signOut();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, 0, Tokens.spaceXl, Tokens.spaceLg),
            child: Text('SmartRide · Lahore recurring carpools', style: t.labelSmall),
          ),
        ]),
      ),
    );
  }
}
