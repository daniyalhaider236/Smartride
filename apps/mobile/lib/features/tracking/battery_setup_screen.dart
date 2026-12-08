import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/form_page.dart';
import 'background_service.dart';

final deviceSettingsProvider = Provider<DeviceSettings>((_) => const DeviceSettings());

/// Shown at most once per app run before a trip starts (ADR-0003 §2.2 onboarding gate).
final batteryGateShownProvider = StateProvider<bool>((_) => false);

/// What the phone currently allows.
class TrackingReadiness {
  const TrackingReadiness({required this.batteryExempt, required this.notifications, required this.maker});
  final bool batteryExempt;
  final bool notifications;
  final String maker;
}

final trackingReadinessProvider = FutureProvider.autoDispose<TrackingReadiness>((ref) async {
  final d = ref.watch(deviceSettingsProvider);
  return TrackingReadiness(
    batteryExempt: await d.ignoringBatteryOptimizations.catchError((_) => true),
    notifications: await d.notificationsAllowed.catchError((_) => true),
    maker: await d.manufacturer().catchError((_) => ''),
  );
});

/// Makers whose phones are known to stop background apps unless SmartRide is allowed to auto-start.
const _strictMakers = {'xiaomi', 'redmi', 'poco', 'oppo', 'realme', 'vivo', 'huawei', 'honor', 'infinix', 'tecno',
    'itel', 'oneplus', 'samsung'};

/// "Keep trip tracking reliable": the settings that let GPS sharing run with the screen off (Task-4.5).
class BatterySetupScreen extends ConsumerWidget {
  const BatterySetupScreen({super.key});

  static Future<void> open(BuildContext context) {
    final theme = Theme.of(context);
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => Theme(data: theme, child: const BatterySetupScreen())));
  }

  /// Opens the screen before a trip when battery optimisation still applies, once per app run.
  static Future<void> offerBeforeTrip(BuildContext context, WidgetRef ref) async {
    if (ref.read(batteryGateShownProvider)) return;
    ref.read(batteryGateShownProvider.notifier).state = true;
    final exempt = await ref.read(deviceSettingsProvider).ignoringBatteryOptimizations.catchError((_) => true);
    if (!exempt && context.mounted) await open(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(deviceSettingsProvider);
    final ready = ref.watch(trackingReadinessProvider);
    void recheck() => ref.invalidate(trackingReadinessProvider);
    final r = ready.valueOrNull;
    return FormPage(
      title: 'Keep trip tracking reliable',
      subtitle: 'During a trip SmartRide shares your location every few seconds, also with the screen off. '
          'Some phones stop apps in the background to save battery. These settings prevent that.',
      action: AppButton(label: 'Done', onPressed: () => Navigator.of(context).pop()),
      children: [
        if (r == null)
          const Center(child: Padding(padding: EdgeInsets.all(Tokens.spaceXl), child: CircularProgressIndicator()))
        else ...[
          _Step(
            title: 'Battery optimisation',
            done: r.batteryExempt,
            doneText: 'SmartRide may run in the background.',
            todoText: 'Allow SmartRide to run in the background during trips.',
            button: 'Allow',
            onTap: () async {
              await d.requestBatteryExemption().catchError((_) => false);
              recheck();
            },
          ),
          const SizedBox(height: Tokens.spaceMd),
          _Step(
            title: 'Trip notification',
            done: r.notifications,
            doneText: 'You will see a notification while your location is shared.',
            todoText: 'Allow notifications so you can see when your location is being shared.',
            button: 'Allow',
            onTap: () async {
              await d.requestNotifications().catchError((_) => false);
              recheck();
            },
          ),
          if (_strictMakers.contains(r.maker)) ...[
            const SizedBox(height: Tokens.spaceMd),
            _Step(
              title: 'Auto-start and background activity',
              done: null,
              todoText: 'Your phone has its own setting that can still stop SmartRide. On the page that opens, '
                  'allow SmartRide to auto-start or run in the background (on Samsung: remove it from Sleeping apps).',
              button: 'Open phone settings',
              onTap: () => d.openAutostartSettings().catchError((_) {}),
            ),
          ],
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.done, this.doneText = '', required this.todoText,
      required this.button, required this.onTap});
  final String title;
  final bool? done; // null: the app cannot tell
  final String doneText;
  final String todoText;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final ok = done == true;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(ok ? Icons.check_circle : Icons.battery_alert, color: ok ? c.successText : c.warningText),
          const SizedBox(width: Tokens.spaceMd),
          Expanded(child: Text(title, style: t.titleMedium)),
        ]),
        const SizedBox(height: Tokens.spaceSm),
        Text(ok ? doneText : todoText, style: t.bodySmall),
        if (!ok) ...[
          const SizedBox(height: Tokens.spaceMd),
          AppButton(label: button, variant: AppButtonVariant.secondary, height: Tokens.sizeButtonSecondary,
              onPressed: onTap),
        ],
      ]),
    );
  }
}
