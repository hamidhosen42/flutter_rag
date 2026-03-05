import 'package:test/test.dart';
import 'package:flutter_rag/flutter_rag.dart';

void main() {
  group('TextSplitters', () {
    test('CharacterTextSplitter splits correctly', () {
      final splitter = CharacterTextSplitter(
        chunkSize: 10,
        chunkOverlap: 2,
        separator: ' ',
      );
      final docs = splitter.splitText('Hello this is a test string');
      expect(docs.length, greaterThan(1));
      expect(docs[0].pageContent, 'Hello this');
    });

    test('RecursiveCharacterTextSplitter handles missing separators', () {
      final splitter = RecursiveCharacterTextSplitter(
        chunkSize: 10,
        chunkOverlap: 0,
      );
      final docs = splitter.splitText(
        'helloworldthisisaverylongstringwithnospaces',
      );
      expect(docs.length, greaterThan(1));
      expect(docs[0].pageContent, 'helloworld');
      expect(docs[1].pageContent, 'thisisaver');
      expect(docs[2].pageContent, 'ylongstrin');
    });
  });
}
