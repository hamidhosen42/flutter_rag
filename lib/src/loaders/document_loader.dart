import '../models/document.dart';

abstract class DocumentLoader {
  Future<List<Document>> load();
}
