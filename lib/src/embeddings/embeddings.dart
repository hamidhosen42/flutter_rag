/// Interface for embedding models that convert text into dense vectors.
abstract class Embeddings {
  /// Embeds a list of documents/texts into a list of vector representations.
  Future<List<List<double>>> embedDocuments(List<String> texts);

  /// Embeds a single query string into a vector representation.
  Future<List<double>> embedQuery(String text);
}
