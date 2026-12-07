import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../strings/app_strings.dart';
import '../misc/hyphenated_text.dart';
import 'select_field.dart';

/// Picks the language prayers are shown in (decision D13). With
/// [sameAsApp], its first choice is "Same as app" (a null value): the
/// campaign then follows the app's prayer language.
class PrayerLanguageField extends StatelessWidget {
  const PrayerLanguageField({
    super.key,
    required this.languages,
    required this.value,
    required this.onChanged,
    this.sameAsApp = false,
  });

  final List<CampaignLanguage> languages;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool sameAsApp;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return SelectField<String?>(
      label: l.prayerLanguage,
      value: value,
      items: [
        if (sameAsApp)
          DropdownMenuItem(value: null, child: HyphenatedText(l.sameAsApp)),
        for (final language in languages)
          DropdownMenuItem(
            value: language.code,
            child: HyphenatedText(language.name),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
