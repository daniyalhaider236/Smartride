import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Document scan processing for driver onboarding (Task-2.2, FR02-01, TC-02 step 1). Pure Dart, run in an isolate.
///
/// 1. Crop to the on-screen guide frame (a centred box of [frameAspect], [frameWidth] of the image width).
/// 2. Legibility: too dark, or too blurry (variance of the Laplacian below [minSharpness], a heuristic) -> rejected
///    before upload (UC02 exception).
/// 3. Re-encode as JPEG, lowering quality and then size until the file is under [maxBytes] (500 KB).

const maxBytes = 500 * 1024;
const minSharpness = 60.0;
const minBrightness = 40.0;
const frameWidth = 0.9;
const cardAspect = 85.6 / 54.0; // ISO/IEC 7810 ID-1: CNIC, driving licence, smart-card registration

class ScanRequest {
  const ScanRequest(this.bytes, {this.frameAspect = cardAspect});
  final Uint8List bytes;
  final double frameAspect;
}

class ScanResult {
  const ScanResult({this.jpeg, required this.sharpness, required this.brightness, this.problem});
  final Uint8List? jpeg;
  final double sharpness;
  final double brightness;
  final String? problem;
  bool get ok => problem == null && jpeg != null;
}

/// The guide frame inside an image of [w] x [h], as (x, y, width, height).
(int, int, int, int) frameRect(int w, int h, double aspect) {
  var fw = (w * frameWidth).round();
  var fh = (fw / aspect).round();
  if (fh > h * frameWidth) {
    fh = (h * frameWidth).round();
    fw = (fh * aspect).round();
  }
  return ((w - fw) ~/ 2, (h - fh) ~/ 2, fw, fh);
}

/// (sharpness, brightness) on a grey copy no wider than 640 px.
(double, double) legibility(img.Image image) {
  final small = image.width > 640 ? img.copyResize(image, width: 640) : img.Image.from(image);
  final g = img.grayscale(small);
  final w = g.width, h = g.height;
  final lum = List<double>.filled(w * h, 0);
  var sum = 0.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final v = g.getPixel(x, y).r.toDouble();
      lum[y * w + x] = v;
      sum += v;
    }
  }
  var n = 0, mean = 0.0, m2 = 0.0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final lap = 4 * lum[i] - lum[i - 1] - lum[i + 1] - lum[i - w] - lum[i + w];
      n++;
      final d = lap - mean;
      mean += d / n;
      m2 += d * (lap - mean);
    }
  }
  return (n > 1 ? m2 / (n - 1) : 0.0, sum / math.max(1, w * h));
}

ScanResult processScan(ScanRequest req) {
  final decoded = img.decodeImage(req.bytes);
  if (decoded == null) {
    return const ScanResult(sharpness: 0, brightness: 0, problem: 'That photo could not be read. Try again.');
  }
  var image = img.bakeOrientation(decoded);
  final (x, y, w, h) = frameRect(image.width, image.height, req.frameAspect);
  image = img.copyCrop(image, x: x, y: y, width: w, height: h);
  if (image.width > 1600) image = img.copyResize(image, width: 1600);

  final (sharpness, brightness) = legibility(image);
  if (brightness < minBrightness) {
    return ScanResult(sharpness: sharpness, brightness: brightness,
        problem: 'Too dark to read. Find more light and try again.');
  }
  if (sharpness < minSharpness) {
    return ScanResult(sharpness: sharpness, brightness: brightness,
        problem: 'The photo is blurry. Hold the phone still and keep the document inside the frame.');
  }

  for (var attempt = 0; attempt < 6; attempt++) {
    for (final q in const [85, 75, 65, 55]) {
      final jpeg = img.encodeJpg(image, quality: q);
      if (jpeg.length <= maxBytes) {
        return ScanResult(jpeg: jpeg, sharpness: sharpness, brightness: brightness);
      }
    }
    image = img.copyResize(image, width: (image.width * 0.8).round());
  }
  return ScanResult(sharpness: sharpness, brightness: brightness,
      problem: 'The photo is too large even after compression. Try again.');
}
