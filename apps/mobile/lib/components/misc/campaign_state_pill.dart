import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import 'status_pill.dart';

/// Why a followed campaign has no Pray button: it no longer runs for this
/// person ("Ended"), or it hasn't started yet ("Starts in 5 days"). The same
/// pill on Home's cards and tiles.
class CampaignStatePill extends StatelessWidget {
  const CampaignStatePill.closed(this.label, {super.key}) : _closed = true;
  const CampaignStatePill.starts(this.label, {super.key}) : _closed = false;

  final String label;
  final bool _closed;

  @override
  Widget build(BuildContext context) => StatusPill(
    label: label,
    color: _closed ? context.palette.textMuted : context.palette.secondary,
    icon: _closed ? Icons.event_busy : Icons.event,
  );
}
