import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Light, dark or follow the phone. The same for riders and drivers (FDR-0003 proposal).
enum Appearance {
  light('Light', Icons.light_mode_outlined, ThemeMode.light),
  dark('Dark', Icons.dark_mode_outlined, ThemeMode.dark),
  system('Match phone', Icons.brightness_auto_outlined, ThemeMode.system);

  const Appearance(this.label, this.icon, this.mode);
  final String label;
  final IconData icon;
  final ThemeMode mode;
}

/// Remembers the chosen appearance on this phone. Starts light until the saved choice is read.
class AppearanceController extends Notifier<Appearance> {
  static const _key = 'sr_appearance';
  FlutterSecureStorage get _store => ref.read(appearanceStorageProvider);

  @override
  Appearance build() {
    Future.microtask(_load);
    return Appearance.light;
  }

  Future<void> _load() async {
    try {
      final saved = await _store.read(key: _key);
      final match = Appearance.values.where((a) => a.name == saved);
      if (match.isNotEmpty) state = match.first;
    } catch (_) {
      // Unreadable storage keeps the default; the choice can be made again in Settings.
    }
  }

  Future<void> choose(Appearance a) async {
    state = a;
    try {
      await _store.write(key: _key, value: a.name);
    } catch (_) {}
  }
}

final appearanceStorageProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());
final appearanceProvider = NotifierProvider<AppearanceController, Appearance>(AppearanceController.new);
