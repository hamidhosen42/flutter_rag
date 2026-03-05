import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../models/document.dart';
import 'document_loader.dart';

class PdfLoader extends DocumentLoader {
  final String filePath;

  PdfLoader(this.filePath);

  @override
  Future<List<Document>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('PDF file not found: \$filePath');
    }

    final bytes = await file.readAsBytes();
    final document = PdfDocument(inputBytes: bytes);
    final textExtractor = PdfTextExtractor(document);

    final documents = <Document>[];

    for (int i = 0; i < document.pages.count; i++) {
      final text = textExtractor.extractText(
        startPageIndex: i,
        endPageIndex: i,
      );
      if (text.isNotEmpty) {
        documents.add(
          Document(
            pageContent: text,
            metadata: {'source': filePath, 'page': i + 1},
          ),
        );
      }
    }

    document.dispose();
    return documents;
  }
}
