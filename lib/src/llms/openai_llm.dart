import 'dart:convert';
import 'package:http/http.dart' as http;
import 'llm.dart';

/// Implementation of [LLM] using OpenAI's Chat Completion API.
class OpenAILLM extends LLM {
  final String apiKey;
  final String model;
  final String baseUrl;
  final http.Client _client;
  final double temperature;

  OpenAILLM({
    required this.apiKey,
    this.model = 'gpt-4o',
    this.baseUrl = 'https://api.openai.com/v1/chat/completions',
    this.temperature = 0.7,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<String> generate(String prompt) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'temperature': temperature,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));
      return jsonResponse['choices'][0]['message']['content'] as String;
    } else {
      throw Exception(
        'Failed to generate response: ${response.statusCode} - ${response.body}',
      );
    }
  }

  /// Disposes of the underlying HTTP client.
  void dispose() {
    _client.close();
  }
}
