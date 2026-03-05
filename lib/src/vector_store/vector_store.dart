import '../models/document.dart';
import '../embeddings/embeddings.dart';

/// Represents a result from a similarity search.
class VectorStoreResult {
  final Document document;
  final double score;

  VectorStoreResult({required this.document, required this.score});
}

/// Interface for storing and searching vectors.
abstract class VectorStore {
  /// The [Embeddings] model used to embed documents and queries.
  Embeddings get embeddings;

  /// Adds a list of generated [documents] (which already have vectors) to the store.
  Future<void> addDocuments({
    required List<Document> documents,
    required List<List<double>> vectors,
  });

  /// Helper method to embed raw texts and add them to the store.
  /// Generates a UUID string for missing IDs.
  Future<List<String>> addTexts({
    required List<String> texts,
    List<Map<String, dynamic>>? metadatas,
  }) async {
    assert(metadatas == null || texts.length == metadatas.length);

    final documents = <Document>[];
    for (int i = 0; i < texts.length; i++) {
      documents.add(
        Document(
          pageContent: texts[i],
          metadata: metadatas != null ? metadatas[i] : const {},
        ),
      );
    }

    final vectors = await embeddings.embedDocuments(texts);
    await addDocuments(documents: documents, vectors: vectors);

    return documents.map((e) => e.id).toList();
  }

  /// Searches the store for documents similar to the [query] string.
  Future<List<VectorStoreResult>> similaritySearch(String query, {int k = 4});

  /// Searches the store for documents similar to the [embedding] vector.
  Future<List<VectorStoreResult>> similaritySearchByVector(
    List<double> embedding, {
    int k = 4,
  });
}
