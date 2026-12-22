import 'package:material_ui/material_ui.dart';

/// A field of a [Form] that can stop it from being sent: [problem] says what
/// is wrong with the answer as it stands, or is null when nothing is.
///
/// [builder] gets the problem to show. That is null until the form has been
/// checked with [checkFields], so nothing is marked while someone is still
/// filling it in; from then on it follows [problem], and goes as soon as the
/// field is put right.
class CheckedField extends StatelessWidget {
  const CheckedField({super.key, required this.problem, required this.builder});

  final String? problem;
  final Widget Function(String? errorText) builder;

  @override
  Widget build(BuildContext context) => FormField<void>(
    validator: (_) => problem,
    builder: (field) => builder(field.hasError ? problem : null),
  );
}

/// Checks every [CheckedField] in [form]. Those with a problem are marked,
/// and the topmost is scrolled into view. Returns its problem, or null when
/// the form can be sent.
String? checkFields(GlobalKey<FormState> form) {
  double top(FormFieldState<Object?> field) =>
      (field.context.findRenderObject()! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;
  final wrong = form.currentState!.validateGranularly().toList()
    ..sort((a, b) => top(a).compareTo(top(b)));
  if (wrong.isEmpty) return null;
  final first = wrong.first;
  // Once the marks are drawn, since they make the form taller.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!first.mounted) return;
    Scrollable.ensureVisible(
      first.context,
      alignment: 0.2,
      duration: const Duration(milliseconds: 250),
    );
  });
  return first.errorText;
}
