/// What a champion added to a form: the sign-up form or the contact form.
/// [kind] is `text`, `select` or `checkbox`.
class FormQuestion {
  const FormQuestion({
    required this.key,
    required this.kind,
    required this.label,
    required this.required,
    this.options = const [],
  });

  final String key;
  final String kind;
  final String label;
  final bool required;
  final List<({String key, String label})> options;

  static List<FormQuestion> listFromJson(Object? json) => [
    for (final f in json as List<dynamic>? ?? const [])
      if (f is Map<String, dynamic>)
        FormQuestion(
          key: f['key'] as String,
          kind: f['kind'] as String? ?? 'text',
          label: f['label'] as String? ?? '',
          required: f['required'] == true,
          options: [
            for (final o in f['options'] as List<dynamic>? ?? const [])
              if (o is Map<String, dynamic>)
                (key: o['key'] as String, label: o['label'] as String? ?? ''),
          ],
        ),
  ];

  /// Whether [answer] (text, an option's key, or a tick) answers it.
  bool answeredBy(Object? answer) => switch (kind) {
    'checkbox' => answer == true,
    _ => answer is String && answer.trim().isNotEmpty,
  };
}

/// Answers by question key, in the shape the server takes.
typedef FormAnswers = Map<String, Object>;

/// Whether [answers] has one for every required question.
bool requiredAnswered(List<FormQuestion> questions, FormAnswers answers) =>
    questions.every((q) => !q.required || q.answeredBy(answers[q.key]));

/// What the website's sign-up form asks besides the prayer times: the
/// champion's questions, and the consents of their own.
class SignupForm {
  const SignupForm({this.questions = const [], this.consents = const []});

  final List<FormQuestion> questions;
  final List<({String key, String label})> consents;

  static SignupForm fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const SignupForm();
    return SignupForm(
      questions: FormQuestion.listFromJson(json['fields']),
      consents: [
        for (final o in json['consentOptions'] as List<dynamic>? ?? const [])
          if (o is Map<String, dynamic>)
            (key: o['key'] as String, label: o['label'] as String? ?? ''),
      ],
    );
  }
}
