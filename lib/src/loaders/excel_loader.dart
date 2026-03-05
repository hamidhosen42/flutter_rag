import 'dart:io';
import 'package:excel/excel.dart';
import '../models/document.dart';
import 'document_loader.dart';

class ExcelLoader extends DocumentLoader {
  final String filePath;

  ExcelLoader(this.filePath);

  @override
  Future<List<Document>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Excel file not found: \$filePath');
    }

    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final documents = <Document>[];

    for (var table in excel.tables.keys) {
      final sheet = excel.tables[table]!;
      List<String> headers = [];

      for (int i = 0; i < sheet.maxRows; i++) {
        final row = sheet.row(i);
        if (row.isEmpty) continue;

        // Assume first row is header
        if (i == 0) {
          headers = row
              .map((e) => e?.value?.toString() ?? 'Column_\${row.indexOf(e)}')
              .toList();
          continue;
        }

        final docChunks = <String>[];
        final rowMap = <String, dynamic>{};

        for (int j = 0; j < row.length; j++) {
          final cell = row[j];
          final header = j < headers.length ? headers[j] : 'Column_\$j';
          final value = cell?.value?.toString() ?? '';

          if (value.isNotEmpty) {
            rowMap[header] = value;
            docChunks.add('\$header: \$value');
          }
        }

        if (docChunks.isNotEmpty) {
          documents.add(
            Document(
              pageContent: docChunks.join('\\n'),
              metadata: {
                'source': filePath,
                'sheet': table,
                'row': i,
                ...rowMap,
              },
            ),
          );
        }
      }
    }

    return documents;
  }
}
