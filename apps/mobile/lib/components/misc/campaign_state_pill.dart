import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import 'status_pill.dart';

enum _PillKind { closed, starts, ranOut }

/// Why a followed campaign has no Pray button: it no longer runs for this
/// person ("Ended"), it hasn't started yet ("Starts in 5 days"), or the
/// person's prayer times in it have all passed. The same pill on Home's
/// cards and tiles.
class CampaignStatePill extends StatelessWidget {
  const CampaignStatePill.closed(this.label, {super.key})
    : _kind = _PillKind.closed;
  const CampaignStatePill.starts(this.label, {super.key})
    : _kind = _PillKind.starts;
  const CampaignStatePill.ranOut(this.label, {super.key})
    : _kind = _PillKind.ranOut;

  final String label;
  final _PillKind _kind;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return StatusPill(
      label: label,
      color: switch (_kind) {
        _PillKind.closed => p.textMuted,
        _PillKind.starts => p.secondary,
        _PillKind.ranOut => p.warning,
      },
      icon: switch (_kind) {
        _PillKind.closed => Icons.event_busy,
        _PillKind.starts => Icons.event,
        _PillKind.ranOut => Icons.event_repeat,
      },
    );
  }
}
