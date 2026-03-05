import 'dart:convert';
import 'package:http/http.dart' as http;
import 'embeddings.dart';

/// Implementation of [Embeddings] using the OpenAI API.
class OpenAIEmbeddings extends Embeddings {
  final String apiKey;
  final String model;
  final String baseUrl;
  final http.Client _client;

  OpenAIEmbeddings({
    required this.apiKey,
    this.model = 'text-embedding-3-small',
    this.baseUrl = 'https://api.openai.com/v1/embeddings',
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<List<List<double>>> embedDocuments(List<String> texts) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({'input': texts, 'model': model}),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final data = jsonResponse['data'] as List;
      return data.map((e) {
        final embeddingList = e['embedding'] as List;
        return embeddingList.map((dynamic e) => (e as num).toDouble()).toList();
      }).toList();
    } else {
      throw Exception(
        'Failed to generate embeddings: ${response.statusCode} - ${response.body}',
      );
    }
  }

  @override
  Future<List<double>> embedQuery(String text) async {
    final embeddings = await embedDocuments([text]);
    if (embeddings.isNotEmpty) {
      return embeddings.first;
    } else {
      throw Exception(
        'Failed to generate embedding for query: No data returned.',
      );
    }
  }

  /// Disposes of the underlying HTTP client.
  void dispose() {
    _client.close();
  }
}
