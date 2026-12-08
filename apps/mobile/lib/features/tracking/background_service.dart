import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Keeps the app process alive while a driver shares GPS (ADR-0003 §2.2, Task-4.5).
abstract class TripKeepAlive {
  Future<bool> start();
  Future<void> stop();
}

/// Android foreground service of type `location` with a sticky notification. It runs no work of its own: it
/// keeps the process, and so the main isolate's GPS stream and upload timer, running with the app in the
/// background or the screen locked, and holds a partial wake lock.
class ForegroundKeepAlive implements TripKeepAlive {
  static bool _initialised = false;

  static void _init() {
    if (_initialised) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'smartride_trip',
        channelName: 'Trip in progress',
        channelDescription: 'Shown while SmartRide shares your location with riders.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false, playSound: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    _initialised = true;
  }

  @override
  Future<bool> start() async {
    _init();
    if (await FlutterForegroundTask.isRunningService) return true;
    final r = await FlutterForegroundTask.startService(
      serviceId: 4501,
      serviceTypes: [ForegroundServiceTypes.location],
      notificationTitle: 'Trip in progress',
      notificationText: 'Sharing your location with your riders',
      notificationInitialRoute: '/',
      callback: keepAliveCallback,
    );
    return r is ServiceRequestSuccess;
  }

  @override
  Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
  }
}

@pragma('vm:entry-point')
void keepAliveCallback() => FlutterForegroundTask.setTaskHandler(_IdleHandler());

class _IdleHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationPressed() => FlutterForegroundTask.launchApp('/');
}

/// Battery and notification settings the background service depends on.
class DeviceSettings {
  const DeviceSettings();
  static const _channel = MethodChannel('smartride/device');

  Future<bool> get ignoringBatteryOptimizations => FlutterForegroundTask.isIgnoringBatteryOptimizations;

  /// Shows the system dialog that exempts SmartRide from battery optimisation.
  Future<bool> requestBatteryExemption() => FlutterForegroundTask.requestIgnoreBatteryOptimization();

  Future<bool> get notificationsAllowed async =>
      await FlutterForegroundTask.checkNotificationPermission() == NotificationPermission.granted;

  Future<bool> requestNotifications() async =>
      await FlutterForegroundTask.requestNotificationPermission() == NotificationPermission.granted;

  /// The phone maker, lower case (for example "xiaomi", "samsung").
  Future<String> manufacturer() async => (await _channel.invokeMethod<String>('manufacturer') ?? '').toLowerCase();

  /// Opens the maker's autostart or background-activity page, or the app's settings when there is none.
  Future<void> openAutostartSettings() => _channel.invokeMethod('openAutostart');
}
