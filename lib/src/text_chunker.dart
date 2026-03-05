class TextChunker {
  static List<String> chunk(
    String text, {
    int chunkSize = 500,
    int overlap = 50,
  }) {
    List<String> chunks = [];

    for (int i = 0; i < text.length; i += (chunkSize - overlap)) {
      int end = i + chunkSize;
      if (end > text.length) {
        end = text.length;
      }

      chunks.add(text.substring(i, end));
    }

    return chunks;
  }
}
