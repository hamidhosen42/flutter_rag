import '../retrievers/retriever.dart';
import '../models/document.dart';
import '../llms/llm.dart';
import '../prompts/prompt_template.dart';

class RagResponse {
  final String answer;
  final List<Document> contexts;

  RagResponse({required this.answer, required this.contexts});
}

/// The core engine that runs a Retrieval-Augmented Generation pipeline.
class RagEngine {
  final Retriever retriever;
  final LLM llm;
  final PromptTemplate promptTemplate;

  /// A default QA prompt if one isn't provided.
  static final defaultQaPrompt = PromptTemplate('''
Use the following pieces of context to answer the question at the end. 
If you don't know the answer, just say that you don't know, don't try to make up an answer.

Context:
{context}

Question: {question}

Answer:''');

  RagEngine({
    required this.retriever,
    required this.llm,
    PromptTemplate? promptTemplate,
  }) : promptTemplate = promptTemplate ?? defaultQaPrompt;

  /// Answers a given [question] using the context retrieved from the [retriever].
  Future<RagResponse> invoke(String question) async {
    // 1. Retrieve relevant contexts
    final docs = await retriever.getRelevantDocuments(question);

    // 2. Format context string
    final contextString = docs
        .map((doc) => doc.pageContent)
        .join('\n\n---\n\n');

    // 3. Format the final prompt
    final finalPrompt = promptTemplate.format({
      'context': contextString,
      'question': question,
    });

    // 4. Generate the response
    final answer = await llm.generate(finalPrompt);

    return RagResponse(answer: answer, contexts: docs);
  }
}
