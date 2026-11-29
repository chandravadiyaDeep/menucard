import 'package:flutter/foundation.dart';

@immutable
class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.rawValue,
    required this.format,
    required this.scannedAt,
  });

  factory ScanRecord.create({
    required String rawValue,
    required String format,
  }) {
    final scannedAt = DateTime.now();
    return ScanRecord(
      id: '${scannedAt.microsecondsSinceEpoch}-${rawValue.hashCode}',
      rawValue: rawValue,
      format: format,
      scannedAt: scannedAt,
    );
  }

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String,
      rawValue: json['rawValue'] as String,
      format: json['format'] as String,
      scannedAt: DateTime.parse(json['scannedAt'] as String),
    );
  }

  final String id;
  final String rawValue;
  final String format;
  final DateTime scannedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'rawValue': rawValue,
        'format': format,
        'scannedAt': scannedAt.toIso8601String(),
      };
}
