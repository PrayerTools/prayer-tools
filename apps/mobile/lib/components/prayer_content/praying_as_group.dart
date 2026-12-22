import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../forms/checked_field.dart';
import '../inputs/field_error_text.dart';

/// "Praying as a group?" and a "Tell us how many" button, under the Amen:
/// the button opens a count of how many prayed together, the person included
/// (2 to 10,000), and thanks them once it is sent. A new prayer session
/// starts it afresh (give it a key per session).
class PrayingAsGroup extends StatefulWidget {
  const PrayingAsGroup({super.key, required this.onSend});

  /// Records the count; the form says thank you when it returns.
  final Future<void> Function(int count) onSend;

  static const int min = 2;
  static const int max = 10000;

  @override
  State<PrayingAsGroup> createState() => _PrayingAsGroupState();
}

class _PrayingAsGroupState extends State<PrayingAsGroup> {
  final TextEditingController _count = TextEditingController(
    text: '${PrayingAsGroup.min}',
  );
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _open = false;
  bool _sent = false;
  bool _sending = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  int? get _value {
    final n = int.tryParse(_count.text.trim());
    return n != null && n >= PrayingAsGroup.min && n <= PrayingAsGroup.max
        ? n
        : null;
  }

  void _step(int by) {
    final n = (int.tryParse(_count.text.trim()) ?? PrayingAsGroup.min) + by;
    setState(
      () => _count.text = '${n.clamp(PrayingAsGroup.min, PrayingAsGroup.max)}',
    );
  }

  Future<void> _send() async {
    if (_sending || checkFields(_form) != null) return;
    final n = _value!;
    setState(() => _sending = true);
    try {
      await widget.onSend(n);
      if (mounted) setState(() => _sent = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final muted = context.palette.textMuted;
    if (_sent) {
      return Semantics(
        liveRegion: true,
        child: Text(
          l.groupThanks,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(color: muted),
        ),
      );
    }
    return Column(
      spacing: AppSpacing.sm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(Icons.groups_outlined, color: muted, size: 20),
            Flexible(
              child: Text(
                l.groupQuestion,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(color: muted),
              ),
            ),
          ],
        ),
        ActionButton(
          onPressed: () => setState(() => _open = !_open),
          label: l.groupTellUs,
          color: ActionButtonColor.white,
          isOutlined: true,
        ),
        if (_open) ...[
          Text(
            l.groupCount,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
          Form(
            key: _form,
            child: CheckedField(
              problem: _value == null
                  ? l.groupCountRange(PrayingAsGroup.min, PrayingAsGroup.max)
                  : null,
              builder: (error) => Column(
                spacing: AppSpacing.xs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      IconButton(
                        onPressed: () => _step(-1),
                        icon: const Icon(Icons.remove),
                        tooltip: '−1',
                      ),
                      SizedBox(
                        width: 80,
                        child: Semantics(
                          label: l.groupCount,
                          child: TextField(
                            controller: _count,
                            // Red edge only: the message goes under the row,
                            // which has room for it.
                            decoration: InputDecoration(
                              error: error == null
                                  ? null
                                  : const SizedBox.shrink(),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _step(1),
                        icon: const Icon(Icons.add),
                        tooltip: '+1',
                      ),
                      ActionButton(
                        label: l.groupSubmit,
                        isOutlined: true,
                        color: ActionButtonColor.secondary,
                        onPressed: _sending ? null : _send,
                      ),
                    ],
                  ),
                  if (error != null)
                    Semantics(liveRegion: true, child: FieldErrorText(error)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
