import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/env.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'app_button.dart';

/// A point the person chose on the map, with a short name they gave it.
class PickedPlace {
  const PickedPlace(this.lat, this.lng, this.label);
  final double lat;
  final double lng;
  final String label;
}

/// Prototype service area, mirrors the backend check (ADR-0006).
bool inLahore(double lat, double lng) => lat >= 31.20 && lat <= 31.75 && lng >= 74.00 && lng <= 74.60;

const _lahore = LatLng(31.5204, 74.3587);

/// Full-screen map with a fixed centre pin: the person moves the map under the pin (ADR-0008, MapLibre + OSM).
/// No geocoding key is used, so the place name is typed by the person.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, required this.title, this.initial, this.defaultLabel = ''});
  final String title;
  final PickedPlace? initial;
  final String defaultLabel;

  /// Opens the picker with the caller's theme (rider light or driver night).
  static Future<PickedPlace?> open(BuildContext context,
      {required String title, PickedPlace? initial, String defaultLabel = ''}) {
    final theme = Theme.of(context);
    return Navigator.of(context).push<PickedPlace>(MaterialPageRoute(
      builder: (_) => Theme(
          data: theme, child: LocationPickerScreen(title: title, initial: initial, defaultLabel: defaultLabel)),
    ));
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  MapLibreMapController? _map;
  late final TextEditingController _label =
      TextEditingController(text: widget.initial?.label ?? widget.defaultLabel);
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _use() {
    final target = _map?.cameraPosition?.target;
    if (target == null) {
      setState(() => _error = 'The map is still loading.');
      return;
    }
    if (!inLahore(target.latitude, target.longitude)) {
      setState(() => _error = 'SmartRide currently serves Lahore only. Move the pin inside Lahore.');
      return;
    }
    final name = _label.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this place a short name, like Home or Office.');
      return;
    }
    Navigator.of(context).pop(PickedPlace(target.latitude, target.longitude, name));
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final start = widget.initial == null ? _lahore : LatLng(widget.initial!.lat, widget.initial!.lng);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MapLibreMap(
                  styleString: Env.mapStyleUrl,
                  initialCameraPosition: CameraPosition(target: start, zoom: widget.initial == null ? 11.5 : 15),
                  trackCameraPosition: true,
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  onMapCreated: (m) => _map = m,
                ),
                IgnorePointer(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -Tokens.sizeTouchMin / 2),
                      child: Icon(Icons.location_on, size: Tokens.sizeTouchMin, color: c.primary,
                          semanticLabel: 'Selected point'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: c.card,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(Tokens.spaceXl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Move the map so the pin sits on the exact spot.', style: t.bodySmall),
                    const SizedBox(height: Tokens.spaceMd),
                    TextField(
                      controller: _label,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Name this place', counterText: ''),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: Tokens.spaceSm),
                      Semantics(liveRegion: true, child: Text(_error!, style: t.bodySmall!.copyWith(color: c.sos))),
                    ],
                    const SizedBox(height: Tokens.spaceLg),
                    AppButton(label: 'Use this point', icon: Icons.check, onPressed: _use),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
