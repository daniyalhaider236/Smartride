import 'package:flutter/material.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../availability/presentation/driver_home_tab.dart';
import '../../commute/presentation/rider_home_tab.dart';
import '../../rides/presentation/rides_tab.dart';
import 'account_tab.dart';

/// Bottom-tab shell. Riders get the light theme, drivers the night theme (FDR-0002).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});
  final User user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.user.activeRole == Role.driver;
    final first = widget.user.displayName ?? '';
    final tabs = isDriver
        ? [
            DriverHomeTab(firstName: first),
            const _Placeholder(title: 'Trips', line: 'Your matched riders will appear here after 10:15 PM.'),
            AccountTab(user: widget.user),
          ]
        : [
            RiderHomeTab(firstName: first, below: const [NextChoiceCard()]),
            const RidesTab(),
            AccountTab(user: widget.user),
          ];
    return Theme(
      data: isDriver ? AppTheme.driverNight() : AppTheme.rider(),
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(child: tabs[_tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(
                  icon: const Icon(Icons.route_outlined), selectedIcon: const Icon(Icons.route), label: isDriver ? 'Trips' : 'Rides'),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.line});
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(Tokens.spaceXl),
      children: [
        Text(title, style: t.headlineMedium),
        const SizedBox(height: Tokens.spaceXxl),
        AppCard(child: Text(line, style: t.bodyMedium!.copyWith(color: AppColors.of(context).textMuted))),
      ],
    );
  }
}
