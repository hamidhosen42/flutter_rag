import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../models/document.dart';
import '../embeddings/embeddings.dart';
import 'vector_store.dart';

/// In-memory implementation of [VectorStore] that persists to a local JSON file.
/// Provides efficient cosine similarity search.
class InMemoryVectorStore extends VectorStore {
  @override
  final Embeddings embeddings;

  final Map<String, Document> _documents = {};
  final Map<String, List<double>> _vectors = {};

  InMemoryVectorStore({required this.embeddings});

  @override
  Future<void> addDocuments({
    required List<Document> documents,
    required List<List<double>> vectors,
  }) async {
    assert(
      documents.length == vectors.length,
      "Number of documents must match number of vectors",
    );
    for (int i = 0; i < documents.length; i++) {
      final doc = documents[i];
      _documents[doc.id] = doc;
      _vectors[doc.id] = vectors[i];
    }
  }

  @override
  Future<List<VectorStoreResult>> similaritySearch(
    String query, {
    int k = 4,
  }) async {
    final queryEmbedding = await embeddings.embedQuery(query);
    return similaritySearchByVector(queryEmbedding, k: k);
  }

  @override
  Future<List<VectorStoreResult>> similaritySearchByVector(
    List<double> embedding, {
    int k = 4,
  }) async {
    if (_documents.isEmpty) return [];

    final queryVector = Vector(embedding);

    final results = <VectorStoreResult>[];

    for (final entry in _vectors.entries) {
      final docVector = Vector(entry.value);
      final score = _cosineSimilarity(queryVector, docVector);
      final doc = _documents[entry.key];
      if (doc != null) {
        results.add(VectorStoreResult(document: doc, score: score));
      }
    }

    // Sort by descending score (higher score = more similar)
    results.sort((a, b) => b.score.compareTo(a.score));

    return results.take(k).toList();
  }

  double _cosineSimilarity(Vector maxVector, Vector vector) {
    if (maxVector.length != vector.length) {
      throw Exception("Vectors must be of the same length");
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;
    for (int i = 0; i < maxVector.length; i++) {
      dotProduct += maxVector[i] * vector[i];
      normA += maxVector[i] * maxVector[i];
      normB += vector[i] * vector[i];
    }
    if (normA == 0.0 || normB == 0.0) return 0.0;
    return dotProduct / (sqrt(normA) * sqrt(normB));
  }

  /// Saves the current store to a JSON file at [path].
  Future<void> saveToFile(String path) async {
    final file = File(path);
    final data = {
      'documents': _documents.map((k, v) => MapEntry(k, v.toJson())),
      'vectors': _vectors,
    };
    await file.writeAsString(jsonEncode(data));
  }

  /// Loads docs and vectors from a JSON file at [path].
  Future<void> loadFromFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw Exception("File not found at $path");
    }

    final jsonString = await file.readAsString();
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    if (data.containsKey('documents')) {
      final docsMap = data['documents'] as Map<String, dynamic>;
      for (final entry in docsMap.entries) {
        _documents[entry.key] = Document.fromJson(entry.value);
      }
    }

    if (data.containsKey('vectors')) {
      final vectorsMap = data['vectors'] as Map<String, dynamic>;
      for (final entry in vectorsMap.entries) {
        final list = entry.value as List;
        _vectors[entry.key] = list.map((e) => (e as num).toDouble()).toList();
      }
    }
  }
}

class Vector {
  final List<double> values;
  Vector(this.values);

  int get length => values.length;
  double operator [](int index) => values[index];
}
