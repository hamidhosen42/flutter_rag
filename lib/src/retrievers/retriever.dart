import '../models/document.dart';
import '../vector_store/vector_store.dart';

/// Interface for retrieving documents based on a query.
abstract class Retriever {
  /// Retrieves relevant documents for a given text query.
  Future<List<Document>> getRelevantDocuments(String query);
}

/// A [Retriever] that uses a [VectorStore] to find similar documents.
class VectorStoreRetriever extends Retriever {
  final VectorStore vectorStore;
  final int searchK;

  VectorStoreRetriever({required this.vectorStore, this.searchK = 4});

  @override
  Future<List<Document>> getRelevantDocuments(String query) async {
    final results = await vectorStore.similaritySearch(query, k: searchK);
    return results.map((result) => result.document).toList();
  }
}
