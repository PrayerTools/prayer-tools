import 'package:material_ui/material_ui.dart';

import '../../models/campaign_form.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_spacing.dart';
import '../inputs/checkbox_field.dart';
import '../inputs/select_field.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import 'checked_field.dart';

/// The questions a champion added to a form, as fields. [answers] is the
/// caller's own map, changed in place before [onChanged]. The [Form] around
/// them marks the required ones left out when it is checked.
class QuestionFields extends StatelessWidget {
  const QuestionFields({
    super.key,
    required this.questions,
    required this.answers,
    required this.onChanged,
  });

  final List<FormQuestion> questions;
  final FormAnswers answers;
  final VoidCallback onChanged;

  void _set(String key, Object? value) {
    if (value == null) {
      answers.remove(key);
    } else {
      answers[key] = value;
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        for (final q in questions)
          CheckedField(
            key: ValueKey(q.key),
            problem: q.missingFrom(answers)
                ? AppStrings.of(context).questionRequired
                : null,
            builder: (errorText) => _field(context, q, errorText),
          ),
      ],
    );
  }

  Widget _field(BuildContext context, FormQuestion q, String? errorText) {
    final label = q.required ? requiredLabel(q.label) : q.label;
    return switch (q.kind) {
      'checkbox' => CheckboxField(
        label: label,
        value: answers[q.key] == true,
        errorText: errorText,
        onChanged: (v) => _set(q.key, v),
      ),
      'select' => SelectField<String>(
        label: label,
        hint: AppStrings.of(context).chooseOption,
        errorText: errorText,
        value: answers[q.key] as String?,
        items: [
          for (final o in q.options)
            DropdownMenuItem(value: o.key, child: HyphenatedText(o.label)),
        ],
        onChanged: (v) => _set(q.key, v),
      ),
      _ => AppTextField(
        label: label,
        errorText: errorText,
        onChanged: (v) => _set(q.key, v),
      ),
    };
  }
}
