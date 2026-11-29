class ScanClassification {
  const ScanClassification({
    required this.type,
    required this.typeLabel,
    required this.title,
    required this.summary,
    required this.displayValue,
    this.safeUri,
  });

  final ScanContentType type;
  final String typeLabel;
  final String title;
  final String summary;
  final String displayValue;
  final Uri? safeUri;

  bool get isProductBarcode => type == ScanContentType.productBarcode;
  bool get isWebLink => type == ScanContentType.webLink;
}

enum ScanContentType {
  webLink,
  productBarcode,
  barcode,
  wifi,
  contact,
  email,
  phone,
  plainText,
}

class PayloadClassifier {
  static const Set<String> _productFormats = {
    'ean13',
    'ean8',
    'upca',
    'upce',
  };

  static ScanClassification classify({
    required String rawValue,
    required String format,
  }) {
    final raw = rawValue.trim();
    final normalizedFormat = format.toLowerCase().replaceAll('_', '');

    if (normalizedFormat == 'qrcode') {
      return _classifyQr(raw);
    }

    if (_productFormats.contains(normalizedFormat) &&
        RegExp(r'^\d{8,14}$').hasMatch(raw)) {
      return ScanClassification(
        type: ScanContentType.productBarcode,
        typeLabel: 'PRODUCT BARCODE',
        title: 'Product identifier',
        summary:
            'This barcode contains a product identifier. Product details are looked up separately and may not be available in public catalogues.',
        displayValue: raw,
      );
    }

    return ScanClassification(
      type: ScanContentType.barcode,
      typeLabel: 'BARCODE',
      title: 'Decoded barcode',
      summary: 'The scanner decoded this barcode value.',
      displayValue: raw,
    );
  }

  static ScanClassification _classifyQr(String raw) {
    final lower = raw.toLowerCase();
    final parsed = Uri.tryParse(raw);

    if (parsed != null &&
        (parsed.scheme == 'https' || parsed.scheme == 'http') &&
        parsed.host.isNotEmpty) {
      return ScanClassification(
        type: ScanContentType.webLink,
        typeLabel: 'WEBSITE LINK',
        title: parsed.host,
        summary:
            'A website address was found. Review the destination before opening it.',
        displayValue: raw,
        safeUri: parsed,
      );
    }

    if (lower.startsWith('www.')) {
      final uri = Uri.tryParse('https://$raw');
      if (uri != null && uri.host.isNotEmpty) {
        return ScanClassification(
          type: ScanContentType.webLink,
          typeLabel: 'WEBSITE LINK',
          title: uri.host,
          summary:
              'A website address was found. Review the destination before opening it.',
          displayValue: raw,
          safeUri: uri,
        );
      }
    }

    if (raw.toUpperCase().startsWith('WIFI:')) {
      // Hide the entire Wi-Fi payload because escaped delimiters can make
      // partial password redaction unreliable. Copy remains user-initiated.
      return const ScanClassification(
        type: ScanContentType.wifi,
        typeLabel: 'WI-FI CONFIGURATION',
        title: 'Network details',
        summary:
            'This QR code contains Wi-Fi configuration. The password is hidden in the preview. ScanWise will never connect automatically.',
        displayValue: 'Wi-Fi configuration detected. Credentials hidden.',
      );
    }

    if (lower.startsWith('begin:vcard') || lower.startsWith('mecard:')) {
      return ScanClassification(
        type: ScanContentType.contact,
        typeLabel: 'CONTACT CARD',
        title: 'Contact information',
        summary:
            'This QR code contains contact details. Review them before saving or sharing.',
        displayValue: raw,
      );
    }

    if (lower.startsWith('mailto:')) {
      return ScanClassification(
        type: ScanContentType.email,
        typeLabel: 'EMAIL ADDRESS',
        title: 'Email action',
        summary: 'An email address or email action was found.',
        displayValue: raw,
      );
    }

    if (lower.startsWith('tel:')) {
      return ScanClassification(
        type: ScanContentType.phone,
        typeLabel: 'PHONE NUMBER',
        title: 'Phone action',
        summary:
            'A phone number was found. ScanWise will not place a call automatically.',
        displayValue: raw,
      );
    }

    return ScanClassification(
      type: ScanContentType.plainText,
      typeLabel: 'TEXT',
      title: 'Decoded text',
      summary: 'This QR code contains text or structured information.',
      displayValue: raw,
    );
  }
}
