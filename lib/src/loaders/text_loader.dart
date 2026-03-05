import 'dart:io';
import '../models/document.dart';
import 'document_loader.dart';

class TextLoader extends DocumentLoader {
  final String filePath;

  TextLoader(this.filePath);

  @override
  Future<List<Document>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Text file not found: \$filePath');
    }

    final text = await file.readAsString();
    return [
      Document(pageContent: text, metadata: {'source': filePath}),
    ];
  }
}
