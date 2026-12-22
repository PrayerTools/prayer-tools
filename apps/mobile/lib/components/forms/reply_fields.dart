import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_spacing.dart';
import '../inputs/text_field.dart';
import 'checked_field.dart';
import 'sends_form.dart';

/// Who a message is from: a name and an email address, filled in from the
/// account the person is signed in to.
class ReplyAddress {
  ReplyAddress()
    : name = TextEditingController(text: app.identity.account.value?.name),
      email = TextEditingController(text: app.identity.account.value?.email);

  final TextEditingController name;
  final TextEditingController email;

  void dispose() {
    name.dispose();
    email.dispose();
  }

  Map<String, dynamic> toJson() => {
    'email': email.text.trim(),
    if (name.text.trim().isNotEmpty) 'name': name.text.trim(),
  };
}

/// [address]'s fields, in a [Form] that needs the email.
class ReplyFields extends StatelessWidget {
  const ReplyFields({
    super.key,
    required this.address,
    required this.onChanged,
  });

  final ReplyAddress address;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppTextField(
          label: l.firstNameOptional,
          controller: address.name,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) => onChanged(),
        ),
        CheckedField(
          problem: emailProblem(l, address.email.text),
          builder: (errorText) => AppTextField(
            label: requiredLabel(l.emailAddress),
            errorText: errorText,
            controller: address.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}
