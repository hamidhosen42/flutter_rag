import '../models/document.dart';
import 'text_splitter.dart';

/// Splits text by a specific character ensuring the chunk is under the [chunkSize].
class CharacterTextSplitter extends TextSplitter {
  final int chunkSize;
  final int chunkOverlap;
  final String separator;

  CharacterTextSplitter({
    this.chunkSize = 1000,
    this.chunkOverlap = 200,
    this.separator = '\n\n',
  }) : assert(
         chunkOverlap < chunkSize,
         'chunkOverlap must be less than chunkSize',
       );

  @override
  List<Document> splitText(
    String text, {
    Map<String, dynamic> metadata = const {},
  }) {
    final splits = text.split(separator);
    final chunks = <String>[];

    List<String> currentChunk = [];
    int currentLength = 0;

    for (final split in splits) {
      if (currentLength +
              split.length +
              (currentChunk.isNotEmpty ? separator.length : 0) >
          chunkSize) {
        if (currentChunk.isNotEmpty) {
          chunks.add(currentChunk.join(separator));
          // Manage overlap
          while (currentLength > chunkOverlap ||
              (currentLength + split.length > chunkSize &&
                  currentChunk.isNotEmpty)) {
            currentLength -= currentChunk.first.length + separator.length;
            currentChunk.removeAt(0);
          }
        }
      }
      currentChunk.add(split);
      currentLength +=
          split.length + (currentChunk.length > 1 ? separator.length : 0);
    }

    if (currentChunk.isNotEmpty) {
      chunks.add(currentChunk.join(separator));
    }

    return chunks
        .map(
          (chunk) => Document(pageContent: chunk, metadata: Map.from(metadata)),
        )
        .toList();
  }
}
