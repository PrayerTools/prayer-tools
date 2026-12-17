import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/device_calendar.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../misc/notice.dart';

/// "Add to calendar" for a saved prayer time: opens the phone's own new-event
/// screen with it filled in. [at] is one of a prayer time's chosen dates.
class AddToCalendarButton extends StatelessWidget {
  const AddToCalendarButton({
    super.key,
    required this.time,
    required this.campaignName,
    this.at,
    this.iconOnly = false,
  });

  final PrayerTime time;
  final String campaignName;
  final DateTime? at;
  final bool iconOnly;

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    final (site, campaign) = parseCampaignKey(time.campaignKey)!;
    final opened = await addToCalendar(
      time,
      title: l.prayForNextGroup(campaignName),
      url: app.config.site(site, '/$campaign').toString(),
      at: at,
    );
    if (!opened) {
      showNotice(messenger, l.calendarUnavailable, kind: NoticeKind.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = AppStrings.of(context).addToCalendar;
    const icon = Icon(Icons.event_outlined);
    return iconOnly
        ? IconButton(tooltip: label, icon: icon, onPressed: () => _add(context))
        : TextButton.icon(
            icon: icon,
            label: Text(label),
            onPressed: () => _add(context),
          );
  }
}
