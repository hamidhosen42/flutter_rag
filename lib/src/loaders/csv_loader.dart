import 'dart:io';
import 'package:csv/csv.dart';
import '../models/document.dart';
import 'document_loader.dart';

class CsvLoader extends DocumentLoader {
  final String filePath;

  CsvLoader(this.filePath);

  @override
  Future<List<Document>> load() async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception('CSV file not found: $filePath');
    }

    final input = file.openRead();

    final fields = await input
        .transform(systemEncoding.decoder)
        .transform(const CsvDecoder())
        .expand((chunk) => chunk)
        .toList();

    if (fields.isEmpty) return [];

    final headers = fields.first.map((e) => e.toString()).toList();
    final documents = <Document>[];

    for (int i = 1; i < fields.length; i++) {
      final row = fields[i];
      final rowMap = <String, dynamic>{};
      final docChunks = <String>[];

      for (int j = 0; j < row.length; j++) {
        final header = j < headers.length ? headers[j] : 'Column_$j';
        final value = row[j].toString();

        rowMap[header] = value;
        docChunks.add('$header: $value');
      }

      documents.add(
        Document(
          pageContent: docChunks.join('\n'),
          metadata: {'source': filePath, 'row': i, ...rowMap},
        ),
      );
    }

    return documents;
  }
}
