import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../domain/scan_processing.dart';

/// Guided capture of one document (Task-2.2, FR02-01, TC-02 step 1): camera preview with the card-shaped guide
/// frame, then crop, legibility check and compression under 500 KB. Pops with the JPEG bytes, or null.
class DocumentCaptureScreen extends StatefulWidget {
  const DocumentCaptureScreen({super.key, required this.label});
  final String label;

  static Future<Uint8List?> open(BuildContext context, String label) => Navigator.of(context)
      .push<Uint8List>(MaterialPageRoute(builder: (_) => DocumentCaptureScreen(label: label)));

  @override
  State<DocumentCaptureScreen> createState() => _DocumentCaptureScreenState();
}

class _DocumentCaptureScreenState extends State<DocumentCaptureScreen> {
  CameraController? _camera;
  String? _error;
  bool _busy = false;
  ScanResult? _result;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      final c = CameraController(back, ResolutionPreset.veryHigh, enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg);
      await c.initialize();
      if (!mounted) return c.dispose();
      setState(() => _camera = c);
    } on CameraException catch (e) {
      setState(() => _error = e.code == 'CameraAccessDenied'
          ? 'SmartRide needs the camera to scan your documents. Allow it in Settings.'
          : 'The camera could not start (${e.code}).');
    } catch (_) {
      setState(() => _error = 'No camera found on this phone.');
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final c = _camera;
    if (c == null || _busy) return;
    setState(() => _busy = true);
    try {
      final shot = await c.takePicture();
      final result = await compute(processScan, ScanRequest(await shot.readAsBytes()));
      if (mounted) setState(() => _result = result);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = 'Capture failed (${e.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = _result;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.label), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(Tokens.spaceXl),
                      child: Text(_error!, style: t.bodyLarge!.copyWith(color: Colors.white), textAlign: TextAlign.center))
                  : r?.jpeg != null
                      ? Image.memory(r!.jpeg!, fit: BoxFit.contain)
                      : _camera == null
                          ? const CircularProgressIndicator()
                          : AspectRatio(
                              aspectRatio: 1 / _camera!.value.aspectRatio, // portrait preview
                              child: Stack(fit: StackFit.expand, children: [
                                CameraPreview(_camera!),
                                const IgnorePointer(child: CustomPaint(painter: GuideFramePainter(cardAspect))),
                              ]),
                            ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Tokens.spaceLg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(
                r == null
                    ? 'Fit the whole document inside the frame, on a dark surface, in good light.'
                    : r.ok
                        ? 'Readable and ${(r.jpeg!.length / 1024).round()} KB. Use this photo?'
                        : r.problem!,
                style: t.bodyMedium!.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Tokens.spaceMd),
              if (r?.ok == true) ...[
                AppButton(label: 'Use photo', icon: Icons.check_rounded, onPressed: () => Navigator.of(context).pop(r!.jpeg)),
                const SizedBox(height: Tokens.spaceSm),
                AppButton(label: 'Retake', variant: AppButtonVariant.secondary, onPressed: () => setState(() => _result = null)),
              ] else if (r != null)
                AppButton(label: 'Try again', icon: Icons.refresh_rounded, onPressed: () => setState(() => _result = null))
              else
                AppButton(label: 'Capture', icon: Icons.camera_alt_rounded, loading: _busy,
                    onPressed: _camera == null || _busy ? null : _capture),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Darkens everything outside the card-shaped guide frame (the same box [processScan] crops to).
class GuideFramePainter extends CustomPainter {
  const GuideFramePainter(this.aspect);
  final double aspect;

  @override
  void paint(Canvas canvas, Size size) {
    final (x, y, w, h) = frameRect(size.width.round(), size.height.round(), aspect);
    final frame = RRect.fromRectAndRadius(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()), const Radius.circular(12));
    canvas.drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRRect(frame)),
        Paint()..color = Colors.black54);
    canvas.drawRRect(frame, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(GuideFramePainter old) => old.aspect != aspect;
}
