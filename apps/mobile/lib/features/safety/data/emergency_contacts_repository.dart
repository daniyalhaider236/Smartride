import 'dart:convert';

import 'package:built_collection/built_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

typedef Contact = ({String name, String phone});

/// Emergency contacts (Task-3.5, FR12): kept on the server for the SOS fanout and cached on the phone, so the
/// SMS fallback (Vector 2) still knows whom to text with no mobile data.
class EmergencyContactsRepository {
  EmergencyContactsRepository(this._api, [FlutterSecureStorage? store]) : _store = store ?? const FlutterSecureStorage();
  final SmartrideApi _api;
  final FlutterSecureStorage _store;
  static const _key = 'sr_emergency_contacts';
  static const max = 3;

  Future<List<Contact>> load() async {
    try {
      final r = await _api.getProfileApi().getEmergencyContacts();
      final list = [for (final c in r.data!.data!) (name: c.name, phone: c.phoneE164)];
      await _cache(list);
      return list;
    } catch (_) {
      return cached(); // offline: the last list this phone saw
    }
  }

  Future<List<Contact>> cached() async {
    try {
      final raw = await _store.read(key: _key);
      if (raw == null) return const [];
      return [for (final m in jsonDecode(raw) as List) (name: m['name'] as String, phone: m['phone'] as String)];
    } catch (_) {
      return const [];
    }
  }

  Future<List<Contact>> save(List<Contact> contacts) async {
    try {
      final r = await _api.getProfileApi().putEmergencyContacts(
          emergencyContactsInput: EmergencyContactsInput((b) => b
            ..contacts = ListBuilder([
              for (final c in contacts) EmergencyContact((e) => e
                ..name = c.name
                ..phoneE164 = c.phone),
            ])));
      final list = [for (final c in r.data!.data!) (name: c.name, phone: c.phoneE164)];
      await _cache(list);
      return list;
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<void> _cache(List<Contact> list) async {
    try {
      await _store.write(key: _key, value: jsonEncode([for (final c in list) {'name': c.name, 'phone': c.phone}]));
    } catch (_) {}
  }
}

/// Turns what people type (0300 1234567, 3001234567, +92 300...) into +923001234567; null when it is not a number.
String? normalisePhone(String input) {
  var d = input.replaceAll(RegExp(r'[\s\-()]'), '');
  if (d.startsWith('00')) d = '+${d.substring(2)}';
  if (d.startsWith('0')) d = '+92${d.substring(1)}';
  if (RegExp(r'^3\d{9}$').hasMatch(d)) d = '+92$d';
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(d) ? d : null;
}

final emergencyContactsRepositoryProvider =
    Provider<EmergencyContactsRepository>((ref) => EmergencyContactsRepository(ref.watch(apiProvider)));

final emergencyContactsProvider =
    FutureProvider<List<Contact>>((ref) => ref.watch(emergencyContactsRepositoryProvider).load());
