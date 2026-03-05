/// Interface for generative Language Models.
abstract class LLM {
  /// Generates a response based on the provided [prompt].
  Future<String> generate(String prompt);
}
