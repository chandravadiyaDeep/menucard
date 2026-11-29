import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AiAssistantException implements Exception {
  const AiAssistantException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AiAssistantService {
  static const String _baseUrl = String.fromEnvironment(
    'SCANWISE_AI_BASE_URL',
    defaultValue: '',
  );

  static bool get isConfigured => _baseUrl.trim().isNotEmpty;

  Future<String> ask({
    required String scanType,
    required String scanContent,
    required String question,
  }) async {
    if (!isConfigured) {
      throw const AiAssistantException(
        'AI is not configured in this build. Start the local AI backend and rebuild with SCANWISE_AI_BASE_URL.',
      );
    }

    final base = _baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final endpoint = Uri.tryParse('$base/api/v1/ask');
    if (endpoint == null ||
        (endpoint.scheme != 'https' && endpoint.scheme != 'http') ||
        endpoint.host.isEmpty) {
      throw const AiAssistantException(
        'The configured AI server address is invalid.',
      );
    }

    try {
      final response = await http
          .post(
            endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'scan_type': scanType,
              'scan_content': scanContent,
              'question': question.trim(),
            }),
          )
          .timeout(const Duration(seconds: 125));

      final payload = jsonDecode(response.body);
      if (response.statusCode != 200) {
        final detail = payload is Map ? payload['detail'] : null;
        throw AiAssistantException(
          detail is String ? detail : 'The AI service returned an error.',
        );
      }

      if (payload is! Map || payload['answer'] is! String) {
        throw const AiAssistantException(
          'The AI service returned an unexpected response.',
        );
      }

      return (payload['answer'] as String).trim();
    } on TimeoutException {
      throw const AiAssistantException(
        'The AI request took too long. Try a shorter question or a smaller model.',
      );
    } on FormatException {
      throw const AiAssistantException(
        'The AI service returned an unreadable response.',
      );
    } on http.ClientException {
      throw const AiAssistantException(
        'Could not connect to the AI server. Check that it is running and reachable from this device.',
      );
    }
  }
}
