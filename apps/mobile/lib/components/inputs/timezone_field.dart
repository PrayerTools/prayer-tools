import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../misc/check_icon.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import 'search_field.dart';
import 'tap_input_field.dart';

/// The time zone prayer times are kept in, as the web sign-up asks for it:
/// the device's by default, any IANA zone when changed.
class TimezoneField extends StatelessWidget {
  const TimezoneField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// An IANA name (`Europe/Paris`), or null while the device's is looked up.
  final String? value;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TimezoneSheet(selected: value),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => TapInputField(
    label: AppStrings.of(context).timezone,
    text: value == null ? '' : timezoneLabel(value!),
    icon: Icons.public,
    onTap: () => _pick(context),
  );
}

/// `America/Argentina/Buenos_Aires` as people read it.
String timezoneLabel(String zone) => zone.replaceAll('_', ' ');

/// Every IANA zone, sorted.
List<String> _allZones() {
  if (tz.timeZoneDatabase.locations.isEmpty) tz_data.initializeTimeZones();
  return tz.timeZoneDatabase.locations.keys.toList()..sort();
}

class _TimezoneSheet extends StatefulWidget {
  const _TimezoneSheet({required this.selected});

  final String? selected;

  @override
  State<_TimezoneSheet> createState() => _TimezoneSheetState();
}

class _TimezoneSheetState extends State<_TimezoneSheet> {
  final TextEditingController _search = TextEditingController();
  late final List<String> _zones = _allZones();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<String> get _matches {
    final q = _query.trim().toLowerCase().replaceAll(' ', '_');
    if (q.isEmpty) return _zones;
    return [
      for (final z in _zones)
        if (z.toLowerCase().contains(q)) z,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final matches = _matches;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              H2(l.timezone),
              const SizedBox(height: AppSpacing.sm),
              SearchField(
                hint: l.search,
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: matches.length,
                  itemBuilder: (context, i) {
                    final zone = matches[i];
                    return ListTile(
                      title: HyphenatedText(timezoneLabel(zone)),
                      trailing: zone == widget.selected
                          ? const CheckIcon()
                          : null,
                      onTap: () => Navigator.of(context).pop(zone),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
