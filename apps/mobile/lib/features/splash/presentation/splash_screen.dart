import 'package:flutter/material.dart';

/// Temporary first screen proving the app builds and routes.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const path = '/';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(child: Text('SmartRide', semanticsLabel: 'SmartRide')),
      ),
    );
  }
}
