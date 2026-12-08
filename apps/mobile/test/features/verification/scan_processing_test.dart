import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:smartride/features/verification/domain/scan_processing.dart';

/// A sharp "document": light card with dark text-like strokes, plus mild noise, as a large camera JPEG.
Uint8List sharpPhoto({int w = 3000, int h = 4000}) {
  final rnd = Random(7);
  final im = img.Image(width: w, height: h);
  img.fill(im, color: img.ColorRgb8(30, 30, 30));
  final (x, y, fw, fh) = frameRect(w, h, cardAspect);
  img.fillRect(im, x1: x, y1: y, x2: x + fw, y2: y + fh, color: img.ColorRgb8(235, 235, 225));
  for (var row = y + 40; row < y + fh - 40; row += 36) {
    for (var col = x + 40; col < x + fw - 40; col += 22) {
      if (rnd.nextBool()) img.fillRect(im, x1: col, y1: row, x2: col + 12, y2: row + 18, color: img.ColorRgb8(20, 20, 40));
    }
  }
  for (var i = 0; i < 200000; i++) {
    final px = rnd.nextInt(w), py = rnd.nextInt(h);
    final v = 120 + rnd.nextInt(100);
    im.setPixelRgb(px, py, v, v, v);
  }
  return img.encodeJpg(im, quality: 95);
}

void main() {
  test('a sharp card is cropped to the frame and compressed under 500 KB (FR02-01)', () {
    final raw = sharpPhoto();
    expect(raw.length, greaterThan(maxBytes)); // the camera file itself is too big to upload
    final r = processScan(ScanRequest(raw));
    expect(r.ok, isTrue, reason: r.problem);
    expect(r.jpeg!.length, lessThanOrEqualTo(maxBytes));
    final out = img.decodeJpg(r.jpeg!)!;
    expect(out.width / out.height, closeTo(cardAspect, 0.02));
    expect(out.width, lessThanOrEqualTo(1600));
  });

  test('a blurry capture is rejected before upload (UC02 exception)', () {
    final blurred = img.gaussianBlur(img.decodeJpg(sharpPhoto(w: 900, h: 1200))!, radius: 12);
    final r = processScan(ScanRequest(img.encodeJpg(blurred)));
    expect(r.ok, isFalse);
    expect(r.problem, contains('blurry'));
  });

  test('a dark capture is rejected', () {
    final dark = img.Image(width: 800, height: 1000);
    img.fill(dark, color: img.ColorRgb8(10, 10, 10));
    final r = processScan(ScanRequest(img.encodeJpg(dark)));
    expect(r.problem, contains('dark'));
  });

  test('unreadable bytes are rejected', () {
    expect(processScan(ScanRequest(Uint8List.fromList([1, 2, 3]))).ok, isFalse);
  });
}
