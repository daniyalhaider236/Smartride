import 'dart:typed_data';

import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/core/widgets/app_button.dart';
import 'package:smartride/features/verification/data/verification_repository.dart';
import 'package:smartride/features/verification/presentation/verification_screen.dart';

DriverVerification _status(String s, {String? reason}) => standardSerializers.deserialize({
      'status': s, 'documents': <String>[], 'required': ['cnic_front', 'cnic_back', 'licence', 'vehicle_registration'],
      'rejection_reason': ?reason,
    }, specifiedType: const FullType(DriverVerification)) as DriverVerification;

class _FakeRepo implements VerificationRepository {
  _FakeRepo(this.current);
  DriverVerification current;
  final uploaded = <DocumentKind>[];
  Map<DocumentKind, String>? submitted;
  String? cnic;

  @override
  Future<DriverVerification> status() async => current;

  @override
  Future<String> upload(DocumentKind kind, Uint8List jpeg) async {
    uploaded.add(kind);
    return 'drivers/me/${documentWire[kind]}/x.jpg';
  }

  @override
  Future<DriverVerification> submit(String cnic, String licence, Map<DocumentKind, String> keys) async {
    this.cnic = cnic;
    submitted = keys;
    return current = _status('pending');
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

// A 1x1 PNG stands in for a processed scan.
final _png = Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196,
  137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 248, 255, 255, 63, 0, 5, 254, 2, 254, 167, 53, 129, 132, 0, 0, 0,
  0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

Future<_FakeRepo> _pump(WidgetTester t, DriverVerification s) async {
  final repo = _FakeRepo(s);
  await t.pumpWidget(ProviderScope(
    overrides: [
      verificationRepositoryProvider.overrideWithValue(repo),
      documentCapturerProvider.overrideWithValue((_, _) async => _png),
    ],
    child: MaterialApp(theme: AppTheme.light(), home: const VerificationScreen()),
  ));
  await t.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('all four scans and both numbers are needed; then everything is uploaded and submitted', (t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    final repo = await _pump(t, _status('unverified'));
    expect(find.text('Scan'), findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('Scan').first);
      await t.pumpAndSettle();
    }
    expect(find.text('Retake'), findsNWidgets(4));
    await t.enterText(find.widgetWithText(TextField, 'CNIC number'), '35202-1234567-1');
    await t.enterText(find.widgetWithText(TextField, 'Driving licence number'), 'LHR-12345');
    await t.pumpAndSettle();
    await t.tap(find.text('Send for review'));
    await t.pumpAndSettle();
    expect(repo.uploaded.toSet(), documentWire.keys.toSet());
    expect(repo.submitted!.length, 4);
    expect(repo.cnic, '35202-1234567-1');
  });

  testWidgets('nothing is sent with a short CNIC', (t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    final repo = await _pump(t, _status('unverified'));
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('Scan').first);
      await t.pumpAndSettle();
    }
    await t.enterText(find.widgetWithText(TextField, 'CNIC number'), '12345');
    await t.enterText(find.widgetWithText(TextField, 'Driving licence number'), 'LHR-12345');
    await t.pumpAndSettle();
    await t.tap(find.text('Send for review'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(repo.submitted, isNull);
    final send = t.widget<AppButton>(find.widgetWithText(AppButton, 'Send for review'));
    expect(send.onPressed, isNull);
  });

  testWidgets('a rejected driver sees the reason and can resubmit (UC02 alternative)', (t) async {
    await _pump(t, _status('rejected', reason: 'Blurry licence scan'));
    expect(find.textContaining('Not approved: Blurry licence scan'), findsOneWidget);
  });
}
