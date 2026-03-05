import '../models/document.dart';

/// Interface for splitting text into smaller chunks.
abstract class TextSplitter {
  /// Splits a document's text into smaller chunks.
  ///
  /// The [metadata] argument can be used to pass metadata to the generated [Document] chunks.
  List<Document> splitText(
    String text, {
    Map<String, dynamic> metadata = const {},
  });

  /// Splits a list of documents into smaller chunks.
  ///
  /// The original documents' metadata is preserved and passed to the generated chunks.
  List<Document> splitDocuments(List<Document> documents) {
    return documents
        .expand((doc) => splitText(doc.pageContent, metadata: doc.metadata))
        .toList();
  }
}
