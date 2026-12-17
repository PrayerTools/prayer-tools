import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';

/// The inside of a form's sheet (`showFormSheet`): a [title] over its
/// [children], scrolling clear of the keyboard.
class FormSheetBody extends StatelessWidget {
  const FormSheetBody({
    super.key,
    required this.title,
    required this.children,
    this.formKey,
  });

  final String title;

  /// The key of the form, when its fields are checked before it is sent.
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              Center(child: H2(title, textAlign: TextAlign.center)),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Why a form couldn't be sent, read out when it appears.
class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: HyphenatedText(
        message,
        style: AppTypography.bodySmall.copyWith(color: context.palette.danger),
      ),
    );
  }
}
