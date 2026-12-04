/// Build-time settings, passed with --dart-define.
abstract final class Env {
  /// Backend base URL. Default reaches the laptop through `adb reverse tcp:8000 tcp:8000`.
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');

  /// MapLibre style (ADR-0008).
  static const mapStyleUrl =
      String.fromEnvironment('MAP_STYLE_URL', defaultValue: 'https://tiles.openfreemap.org/styles/liberty');
}
