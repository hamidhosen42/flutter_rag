import 'dart:math';

/// Represents a piece of text and its associated metadata.
class Document {
  /// Unique identifier for the document.
  final String id;

  /// The text content of the document.
  final String pageContent;

  /// Optional metadata associated with the document (e.g. source, author, page number).
  final Map<String, dynamic> metadata;

  /// Creates a new [Document]. If [id] is not provided, a random ID is generated.
  Document({String? id, required this.pageContent, this.metadata = const {}})
    : id = id ?? _generateId();

  static String _generateId() {
    final now = DateTime.now().microsecondsSinceEpoch.toString();
    final random = Random().nextInt(100000).toString();
    return 'doc_${now}_$random';
  }

  /// Creates a [Document] from a JSON map.
  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String?,
      pageContent: json['pageContent'] as String,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const {},
    );
  }

  /// Converts the [Document] to a JSON map.
  Map<String, dynamic> toJson() {
    return {'id': id, 'pageContent': pageContent, 'metadata': metadata};
  }

  @override
  String toString() {
    return 'Document(id: $id, pageContent: ${pageContent.length > 50 ? '${pageContent.substring(0, 50)}...' : pageContent}, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Document &&
        other.id == id &&
        other.pageContent == pageContent;
  }

  @override
  int get hashCode => id.hashCode ^ pageContent.hashCode;
}
