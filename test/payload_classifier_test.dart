import 'package:flutter_test/flutter_test.dart';
import 'package:scanwise/services/payload_classifier.dart';

void main() {
  group('PayloadClassifier', () {
    test('recognizes a safe HTTPS destination without opening it', () {
      final result = PayloadClassifier.classify(
        rawValue: 'https://example.com/path',
        format: 'qrCode',
      );

      expect(result.type, ScanContentType.webLink);
      expect(result.safeUri?.host, 'example.com');
      expect(result.displayValue, 'https://example.com/path');
    });

    test(
      'recognizes a Wi-Fi payload and masks its password in the preview',
      () {
        final result = PayloadClassifier.classify(
          rawValue: 'WIFI:T:WPA;S:Home;P:secret123;;',
          format: 'qrCode',
        );

        expect(result.type, ScanContentType.wifi);
        expect(
          result.displayValue,
          'Wi-Fi configuration detected. Credentials hidden.',
        );
        expect(result.displayValue, isNot(contains('secret123')));
      },
    );

    test('recognizes an EAN-13 product identifier', () {
      final result = PayloadClassifier.classify(
        rawValue: '8901234567890',
        format: 'ean13',
      );

      expect(result.type, ScanContentType.productBarcode);
      expect(result.isProductBarcode, isTrue);
    });

    test('does not treat arbitrary QR text as a web link', () {
      final result = PayloadClassifier.classify(
        rawValue: 'Hello from ScanWise',
        format: 'qrCode',
      );

      expect(result.type, ScanContentType.plainText);
      expect(result.safeUri, isNull);
    });

    test('does not allow non-HTTP schemes as website actions', () {
      final result = PayloadClassifier.classify(
        rawValue: 'javascript:alert(1)',
        format: 'qrCode',
      );

      expect(result.safeUri, isNull);
    });
  });
}
