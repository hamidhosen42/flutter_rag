import 'dart:math';

class VectorStore {
  final List<List<double>> _vectors = [];
  final List<String> _documents = [];

  void add(List<double> vector, String document) {
    _vectors.add(vector);
    _documents.add(document);
  }

  List<String> search(List<double> queryVector, {int topK = 3}) {
    List<Map<String, dynamic>> scores = [];

    for (int i = 0; i < _vectors.length; i++) {
      double score = _cosineSimilarity(queryVector, _vectors[i]);

      scores.add({"score": score, "doc": _documents[i]});
    }

    scores.sort((a, b) => b["score"].compareTo(a["score"]));

    return scores.take(topK).map((e) => e["doc"] as String).toList();
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0;
    double normA = 0;
    double normB = 0;

    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += pow(a[i], 2);
      normB += pow(b[i], 2);
    }

    return dot / (sqrt(normA) * sqrt(normB));
  }
}
