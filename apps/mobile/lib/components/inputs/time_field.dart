import 'package:material_ui/material_ui.dart';

import 'adaptive_time_picker.dart';
import 'tap_input_field.dart';

class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showAdaptiveTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => TapInputField(
    label: label,
    text: value == null ? '--:--' : value!.format(context),
    icon: Icons.access_time,
    onTap: () => _pick(context),
  );
}
