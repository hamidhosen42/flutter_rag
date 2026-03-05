/// A utility for generating prompts with variable substitution.
class PromptTemplate {
  /// The template string, containing variables like `{variable_name}`.
  final String template;

  /// Creates a new [PromptTemplate].
  PromptTemplate(this.template);

  /// Generates the final prompt string by formatting the [template]
  /// with the provided [variables].
  String format(Map<String, String> variables) {
    String formatted = template;
    for (final entry in variables.entries) {
      formatted = formatted.replaceAll('{${entry.key}}', entry.value);
    }
    return formatted;
  }
}
