import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_record.dart';

class HistoryStore {
  static const String _storageKey = 'scanwise.scan_history.v1';
  static const int _maximumRecords = 50;

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<List<ScanRecord>> load() async {
    final values = await _preferences.getStringList(_storageKey) ?? <String>[];
    final records = <ScanRecord>[];

    for (final value in values) {
      try {
        final json = jsonDecode(value) as Map<String, dynamic>;
        records.add(ScanRecord.fromJson(json));
      } on FormatException {
        // Ignore malformed legacy entries instead of blocking history.
      } on TypeError {
        // Ignore entries with an unexpected schema.
      }
    }

    records.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return records;
  }

  Future<void> save(ScanRecord record) async {
    final records = await load();
    records.removeWhere(
      (item) =>
          item.rawValue == record.rawValue && item.format == record.format,
    );
    records.insert(0, record);

    final limited = records.take(_maximumRecords);
    await _preferences.setStringList(
      _storageKey,
      limited.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> delete(String id) async {
    final records = await load();
    records.removeWhere((item) => item.id == id);
    await _preferences.setStringList(
      _storageKey,
      records.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> clear() => _preferences.remove(_storageKey);
}
