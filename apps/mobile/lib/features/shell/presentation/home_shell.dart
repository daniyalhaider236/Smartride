import 'package:flutter/material.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../availability/presentation/driver_home_tab.dart';
import '../../commute/presentation/rider_home_tab.dart';
import '../../rides/presentation/rides_tab.dart';
import '../../trips/presentation/driver_trips_tab.dart';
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
            const DriverTripsTab(),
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
