import '../models/document.dart';
import 'text_splitter.dart';

/// Splits text recursively by a list of separators.
/// Tries the first separator, then falls back to the next if chunks are still too large.
class RecursiveCharacterTextSplitter extends TextSplitter {
  final int chunkSize;
  final int chunkOverlap;
  final List<String> separators;

  RecursiveCharacterTextSplitter({
    this.chunkSize = 1000,
    this.chunkOverlap = 200,
    this.separators = const ['\n\n', '\n', ' ', ''],
  }) : assert(
         chunkOverlap < chunkSize,
         'chunkOverlap must be less than chunkSize',
       );

  @override
  List<Document> splitText(
    String text, {
    Map<String, dynamic> metadata = const {},
  }) {
    final chunks = _splitTextImpl(text, separators);
    return chunks
        .map(
          (chunk) => Document(pageContent: chunk, metadata: Map.from(metadata)),
        )
        .toList();
  }

  List<String> _splitTextImpl(String text, List<String> currentSeparators) {
    // Find the first separator that actually exists in the text
    String separator = currentSeparators.last; // Fallback to character split
    List<String> newSeparators = [];

    for (int i = 0; i < currentSeparators.length; i++) {
      final s = currentSeparators[i];
      if (s == '') {
        separator = s;
        break;
      }
      if (text.contains(s)) {
        separator = s;
        newSeparators = currentSeparators.sublist(i + 1);
        break;
      }
    }

    List<String> splits = separator == ''
        ? text.split('')
        : text.split(separator);

    List<String> finalChunks = [];
    List<String> goodSplits = [];

    for (final split in splits) {
      if (split.length < chunkSize) {
        goodSplits.add(split);
      } else {
        if (goodSplits.isNotEmpty) {
          final merged = _mergeSplits(goodSplits, separator);
          finalChunks.addAll(merged);
          goodSplits.clear();
        }

        if (newSeparators.isNotEmpty) {
          finalChunks.addAll(_splitTextImpl(split, newSeparators));
        } else {
          // Already splitting by character ('') and it's too large... just force split it
          for (int i = 0; i < split.length; i += chunkSize) {
            int end = (i + chunkSize < split.length)
                ? i + chunkSize
                : split.length;
            finalChunks.add(split.substring(i, end));
          }
        }
      }
    }

    if (goodSplits.isNotEmpty) {
      final merged = _mergeSplits(goodSplits, separator);
      finalChunks.addAll(merged);
    }

    return finalChunks;
  }

  List<String> _mergeSplits(List<String> splits, String separator) {
    final docs = <String>[];
    List<String> currentChunk = [];
    int currentLength = 0;

    for (final split in splits) {
      int splitLength = split.length;
      int sepLen = currentChunk.isNotEmpty ? separator.length : 0;

      if (currentLength + splitLength + sepLen > chunkSize &&
          currentChunk.isNotEmpty) {
        docs.add(currentChunk.join(separator));

        while (currentLength > chunkOverlap ||
            (currentLength + splitLength + sepLen > chunkSize &&
                currentChunk.isNotEmpty)) {
          currentLength -= currentChunk.first.length + separator.length;
          currentChunk.removeAt(0);
          sepLen = currentChunk.isNotEmpty ? separator.length : 0;
        }
      }
      currentChunk.add(split);
      currentLength += splitLength + sepLen;
    }

    if (currentChunk.isNotEmpty) {
      docs.add(currentChunk.join(separator));
    }

    return docs;
  }
}
