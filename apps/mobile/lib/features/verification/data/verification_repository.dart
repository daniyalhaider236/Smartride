import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Wire names, labels and order of the four required documents.
const documentWire = {
  DocumentKind.cnicFront: 'cnic_front',
  DocumentKind.cnicBack: 'cnic_back',
  DocumentKind.licence: 'licence',
  DocumentKind.vehicleRegistration: 'vehicle_registration',
};
const documentLabel = {
  DocumentKind.cnicFront: 'CNIC (front)',
  DocumentKind.cnicBack: 'CNIC (back)',
  DocumentKind.licence: 'Driving licence',
  DocumentKind.vehicleRegistration: 'Vehicle registration',
};

/// Driver documents (Task-2.2, FR02-01): pre-signed upload per document, then one submit for review.
class VerificationRepository {
  VerificationRepository(this._api);
  final SmartrideApi _api;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<DriverVerification> status() =>
      _guard(() async => (await _api.getProfileApi().getDriverDocuments()).data!.data!);

  /// Uploads one compressed JPEG; returns its storage key for [submit].
  Future<String> upload(DocumentKind kind, Uint8List jpeg) => _guard(() async {
        final u = (await _api.getProfileApi().createDocumentUploadUrl(
                documentUploadRequest: DocumentUploadRequest((b) => b
                  ..kind = kind
                  ..contentType = DocumentUploadRequestContentTypeEnum.imageSlashJpeg)))
            .data!
            .data!;
        // Relative in development (resolved against the API base); absolute for S3/R2 later.
        await _api.dio.put<void>(u.uploadUrl,
            data: Stream.fromIterable([jpeg]),
            options: Options(contentType: 'image/jpeg', headers: {Headers.contentLengthHeader: jpeg.length}));
        return u.key;
      });

  Future<DriverVerification> submit(String cnic, String licence, Map<DocumentKind, String> keys) =>
      _guard(() async => (await _api.getProfileApi().submitDriverDocuments(
              documentsSubmit: DocumentsSubmit((b) => b
                ..cnicNumber = cnic
                ..licenceNumber = licence
                ..documents.addAll({for (final e in keys.entries) documentWire[e.key]!: e.value}))))
          .data!
          .data!);
}

final verificationRepositoryProvider =
    Provider<VerificationRepository>((ref) => VerificationRepository(ref.watch(apiProvider)));

final driverVerificationProvider =
    FutureProvider.autoDispose<DriverVerification>((ref) => ref.watch(verificationRepositoryProvider).status());
