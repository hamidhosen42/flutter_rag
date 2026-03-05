import 'text_chunker.dart';
import 'vector_store.dart';

class FlutterRag {
  final VectorStore _store = VectorStore();

  void addDocument(String text) {
    final chunks = TextChunker.chunk(text);

    for (var chunk in chunks) {
      final embedding = _fakeEmbedding(chunk);
      _store.add(embedding, chunk);
    }
  }

  List<String> search(String query) {
    final queryVector = _fakeEmbedding(query);
    return _store.search(queryVector);
  }

  List<double> _fakeEmbedding(String text) {
    return text.codeUnits.map((e) => e.toDouble()).take(10).toList();
  }
}
