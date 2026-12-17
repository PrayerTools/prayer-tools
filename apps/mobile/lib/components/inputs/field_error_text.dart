import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';

/// What is wrong with a field, in red beside it, for fields that aren't text
/// boxes and so have no `errorText` of their own.
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => HyphenatedText(
    message,
    style: AppTypography.caption.copyWith(color: context.palette.danger),
  );
}
