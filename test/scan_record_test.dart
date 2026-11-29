import 'package:flutter_test/flutter_test.dart';
import 'package:scanwise/models/scan_record.dart';

void main() {
  test('scan record survives JSON round trip', () {
    final original = ScanRecord.create(
      rawValue: 'https://example.com',
      format: 'qrCode',
    );

    final restored = ScanRecord.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.rawValue, original.rawValue);
    expect(restored.format, original.format);
    expect(restored.scannedAt, original.scannedAt);
  });
}
