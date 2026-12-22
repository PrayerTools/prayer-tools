import 'package:mobile_prayer_tools/components/misc/plus_icon.dart';
import 'package:mobile_prayer_tools/components/misc/triangle_icon.dart';
import 'package:mobile_prayer_tools/components/nav/details_nav_bar.dart';
import 'package:mobile_prayer_tools/components/nav/root_pop_scope.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/buttons/arrow_button.dart';
import '../components/buttons/button_link.dart';
import '../components/buttons/cta_button.dart';
import '../components/buttons/icon_label_button.dart';
import '../components/cards/elevated_card.dart';
import '../components/cards/flat_card.dart';
import '../components/cards/campaign_card.dart';
import '../components/cards/campaign_card_state.dart';
import '../components/cards/campaign_list_card_skeleton.dart';
import '../components/cards/reminder_card.dart';
import '../components/inputs/checkbox_field.dart';
import '../components/inputs/search_field.dart';
import '../components/inputs/select_field.dart';
import '../components/inputs/text_field.dart';
import '../components/inputs/time_field.dart';
import '../components/inputs/toggle_field.dart';
import '../components/misc/app_icon.dart';
import '../components/misc/app_image.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/icon_set.dart';
import '../components/misc/progress_dots.dart';
import '../components/misc/skeleton_box.dart';
import '../components/misc/skeleton_paragraph.dart';
import '../components/misc/titles.dart';
import '../components/nav/bottom_nav_bar.dart';
import '../components/nav/top_nav_bar.dart';
import '../layouts/page_scaffold.dart';
import '../layouts/section.dart';
import '../theme/app_palette.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';
import '../components/inputs/theme_mode_selector.dart';
import '../models/campaign.dart';
import '../services/campaigns_service.dart';
import '../state/app_state.dart';

/// Every component and layout primitive, for checking styles.
///
/// The bar under the title switches the app's theme (System / Light / Dark,
/// the same setting as in Settings) and the brand colour the components below
/// it are drawn with: the app's orange, or one of the sample campaigns'.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  Campaign? _brandCampaign;
  late final Future<List<Campaign>> _campaigns = fetchCampaigns(
    lang: app.language.code.value,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: 'Gallery',
        onBack: () => safeBack(context),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: context.palette.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    const ThemeModeSelector(),
                    FutureBuilder<List<Campaign>>(
                      future: _campaigns,
                      builder: (context, snapshot) => SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: AppSpacing.sm,
                          children: [
                            _brandChip(null, 'Prayer.Tools orange', null),
                            for (final c in snapshot.data ?? const <Campaign>[])
                              _brandChip(c, c.name, c.brandColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: context.palette.border),
            Expanded(
              child: CampaignTheme(
                brand: _brandCampaign?.brandColor,
                child: Builder(
                  // A context below CampaignTheme, so the background is the
                  // chosen brand's.
                  builder: (context) => ColoredBox(
                    color: context.palette.background,
                    child: const _GalleryBody(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brandChip(Campaign? campaign, String label, Color? brand) {
    final selected = _brandCampaign?.slug == campaign?.slug;
    final p = context.palette;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _brandCampaign = campaign),
      avatar: CircleAvatar(
        backgroundColor: brand == null
            ? p.primary
            : AppPalette.of(p.brightness).withBrand(brand).primary,
      ),
      label: Text(
        campaign == null && brand == null
            ? label
            : brand == null
            ? '$label (no brand)'
            : label,
      ),
      labelStyle: AppTypography.bodySmall.copyWith(
        color: selected ? p.onPrimary : p.text,
      ),
      selectedColor: p.primary,
      backgroundColor: p.surface,
      side: BorderSide(color: p.border),
      showCheckmark: false,
      shape: const StadiumBorder(),
    );
  }
}

class _GalleryBody extends StatefulWidget {
  const _GalleryBody();

  @override
  State<_GalleryBody> createState() => _GalleryBodyState();
}

class _GalleryBodyState extends State<_GalleryBody> {
  bool _checkbox1 = true;
  bool _checkbox2 = false;
  bool _toggle1 = true;
  bool _toggle2 = false;
  bool _reminderOn = true;
  String? _selectValue = 'en';
  TimeOfDay? _time = const TimeOfDay(hour: 7, minute: 30);
  int _bottomNavIndex = 0;
  int _progressIndex = 1;
  late final TextEditingController _searchController;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xl,
            children: [
              const H1('Component Gallery'),
              HyphenatedText(
                'Every component and layout primitive, in the theme and '
                'brand chosen above.',
                style: AppTypography.bodyMedium,
              ),
              _colorSection(),
              _typographySection(),
              _titlesSection(),
              _topNavSection(),
              _bottomNavSection(),
              _actionButtonSection(),
              _ctaSection(),
              _iconLabelSection(),
              _arrowSection(),
              _linkSection(),
              _cardsSection(),
              _inputsSection(),
              _progressDotsSection(),
              _iconsSection(),
              _imageSection(),
              _skeletonSection(),
              _layoutsSection(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _swatch(String name, Color color, {Color? onColor}) {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.palette.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HyphenatedText(
            name,
            style: AppTypography.caption.copyWith(
              color: onColor ?? context.palette.text,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          HyphenatedText(
            '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
            style: AppTypography.caption.copyWith(
              color: onColor ?? context.palette.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _colorSection() => Section(
    title: 'Colours',
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _swatch(
          'primary',
          context.palette.primary,
          onColor: context.palette.onPrimary,
        ),
        _swatch('primaryTint', context.palette.primaryTint),
        _swatch(
          'secondary',
          context.palette.secondary,
          onColor: context.palette.onSecondary,
        ),
        _swatch(
          'chrome',
          context.palette.chrome,
          onColor: context.palette.onChrome,
        ),
        _swatch('background', context.palette.background),
        _swatch('surface', context.palette.surface),
        _swatch('surfaceMuted', context.palette.surfaceMuted),
        _swatch('surfaceElevated', context.palette.surfaceElevated),
        _swatch(
          'text',
          context.palette.text,
          onColor: context.palette.background,
        ),
        _swatch(
          'textMuted',
          context.palette.textMuted,
          onColor: context.palette.background,
        ),
        _swatch(
          'textDimmed',
          context.palette.textDimmed,
          onColor: context.palette.background,
        ),
        _swatch('border', context.palette.border),
        _swatch(
          'success',
          context.palette.success,
          onColor: context.palette.white,
        ),
        _swatch(
          'warning',
          context.palette.warning,
          onColor: context.palette.black,
        ),
        _swatch(
          'partial',
          context.palette.partial,
          onColor: context.palette.black,
        ),
        _swatch(
          'danger',
          context.palette.danger,
          onColor: context.palette.white,
        ),
      ],
    ),
  );

  Widget _typographySection() => Section(
    title: 'Typography',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        HyphenatedText(
          'displayLarge / h1 — BebasKai +2',
          style: AppTypography.h1,
        ),
        HyphenatedText(
          'displayMedium / h2 — BebasKai +1',
          style: AppTypography.h2,
        ),
        HyphenatedText(
          'titleMedium — Poppins 500 / base',
          style: AppTypography.titleMedium,
        ),
        HyphenatedText(
          'bodyLarge — Poppins 400 / base',
          style: AppTypography.bodyLarge,
        ),
        HyphenatedText(
          'bodyMedium — Poppins 400 / -1',
          style: AppTypography.bodyMedium,
        ),
        HyphenatedText(
          'LABELLARGE — BRANDON GROTESQUE 600 / base',
          style: AppTypography.button,
        ),
        HyphenatedText(
          'caption — Poppins 400 / -2',
          style: AppTypography.caption,
        ),
      ],
    ),
  );

  Widget _titlesSection() => const Section(
    title: 'Titles',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [H1('Pray for the Avar'), H2('Today’s prayer')],
    ),
  );

  Widget _topNavSection() => Section(
    title: 'Top nav bar',
    description:
        'Centred title + right-aligned feedback button and settings cog. '
        'Back variant.',
    child: Column(
      children: [
        _framed(
          SizedBox(
            height: kToolbarHeight,
            child: TopNavBar(
              context: context,
              onSettings: () {},
              onFeedback: () {},
            ),
          ),
        ),
        _framed(
          SizedBox(
            height: kToolbarHeight,
            child: TopNavBar(
              context: context,
              title: 'Campaign',
              onBack: () {},
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bottomNavSection() => Section(
    title: 'Bottom nav bar',
    child: _framed(
      BottomNavBar(
        items: const [
          BottomNavItemData(
            icon: AppIconName.home,
            selectedIcon: AppIconName.homeSolid,
            label: 'Home',
          ),
          BottomNavItemData(
            icon: AppIconName.pray,
            selectedIcon: AppIconName.praySolid,
            label: 'Pray',
          ),
          BottomNavItemData(icon: AppIconName.person, label: 'Campaigns'),
          BottomNavItemData(
            icon: AppIconName.bell,
            selectedIcon: AppIconName.bellSolid,
            label: 'Reminders',
          ),
        ],
        currentIndex: _bottomNavIndex,
        onTap: (i) => setState(() => _bottomNavIndex = i),
      ),
    ),
  );

  Widget _actionButtonSection() => Section(
    title: 'Action buttons',
    description: 'Label, icon + label, icon-only, full-width variants.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ActionButton(
              label: 'Pray',
              onPressed: () {},
              color: ActionButtonColor.secondary,
            ),
            ActionButton(label: 'Remove', onPressed: () {}),
            ActionButton(
              label: 'Back',
              onPressed: () {},
              color: ActionButtonColor.white,
              isOutlined: true,
            ),
            ActionButton.iconLabel(
              label: 'Share',
              icon: const AppIcon(AppIconName.share),
              onPressed: () {},
            ),
            ActionButton.icon(
              icon: PlusIcon(color: context.palette.white),
              onPressed: () {},
              semanticLabel: 'Add',
            ),
            const ActionButton(label: 'Disabled', onPressed: null),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.palette.secondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.palette.border),
          ),
          width: double.infinity,
          child: Row(
            spacing: AppSpacing.xxl,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ActionButton(
                label: 'Yes',
                onPressed: () {},
                color: ActionButtonColor.secondary,
                isOutlined: true,
              ),
              ActionButton(
                label: 'No',
                onPressed: () {},
                color: ActionButtonColor.white,
              ),
            ],
          ),
        ),
        ActionButton.fullWidth(
          label: 'Continue',
          icon: const TriangleIcon(direction: TriangleDirection.right),
          onPressed: () {},
        ),
      ],
    ),
  );

  Widget _ctaSection() => Section(
    title: 'CTA button',
    child: CtaButton(
      label: 'Set reminder',
      leadingIcon: const AppIcon(AppIconName.bell),
      onPressed: () {},
    ),
  );

  Widget _iconLabelSection() => Section(
    title: 'Icon + label buttons (off-navbar)',
    child: Wrap(
      spacing: 24,
      runSpacing: 16,
      children: [
        IconLabelButton(
          icon: const AppIcon(AppIconName.person),
          label: 'Details',
          onPressed: () {},
        ),
        IconLabelButton(
          icon: const AppIcon(AppIconName.share),
          label: 'Share',
          onPressed: () {},
        ),
        IconLabelButton(
          icon: const AppIcon(AppIconName.trash),
          label: 'Remove',
          onPressed: () {},
        ),
      ],
    ),
  );

  Widget _arrowSection() => Section(
    title: 'Arrow buttons',
    child: Row(
      children: [
        ArrowButton(direction: ArrowDirection.back, onPressed: () {}),
        ArrowButton(direction: ArrowDirection.forward, onPressed: () {}),
      ],
    ),
  );

  Widget _linkSection() => Section(
    title: 'Button link',
    child: Row(
      children: [ButtonLink(label: 'Sign up for updates', onPressed: () {})],
    ),
  );

  Widget _cardsSection() => Section(
    title: 'Cards',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ElevatedAppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              const H2('Elevated card'),
              HyphenatedText(
                'Used for primary content surfaces (e.g. home campaign card).',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
        ),
        FlatCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              const H2('Flat card'),
              HyphenatedText(
                'Used for secondary groupings (e.g. reminder cards).',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
        ),
        ReminderCard(
          time: '07:30 AM',
          daysSummary: 'Mon, Wed, Fri',
          paused: !_reminderOn,
          onPausedChanged: (p) => setState(() => _reminderOn = !p),
        ),
        CampaignCard(
          look: const CampaignLook(name: 'The Avar'),
          state: CampaignCardState(onPray: () {}, onDetails: () {}),
        ),
        CampaignCard(
          look: const CampaignLook(name: 'Ramadan 2027'),
          state: CampaignCardState(
            startsLabel: 'Starts in 5 days',
            onPray: () {},
            onDetails: () {},
          ),
        ),
      ],
    ),
  );

  Widget _inputsSection() => Section(
    title: 'Inputs',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppTextField(
          label: 'Name',
          hint: 'Your name',
          controller: _textController,
        ),
        const AppTextField(
          label: 'Email',
          hint: 'you@example.com',
          errorText: 'Please enter a valid email',
        ),
        SearchField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
        ),
        TimeField(
          label: 'Reminder time',
          value: _time,
          onChanged: (v) => setState(() => _time = v),
        ),
        SelectField<String>(
          label: 'Language',
          value: _selectValue,
          items: const [
            DropdownMenuItem(value: 'en', child: HyphenatedText('English')),
            DropdownMenuItem(value: 'es', child: HyphenatedText('Español')),
            DropdownMenuItem(value: 'fr', child: HyphenatedText('Français')),
          ],
          onChanged: (v) => setState(() => _selectValue = v),
        ),
        CheckboxField(
          label: 'Receive updates about this campaign',
          value: _checkbox1,
          onChanged: (v) => setState(() => _checkbox1 = v),
        ),
        CheckboxField(
          label: 'Receive updates from Prayer.Tools',
          value: _checkbox2,
          onChanged: (v) => setState(() => _checkbox2 = v),
        ),
        ToggleField(
          label: 'Reminder enabled',
          subtitle: 'Sends a local notification at the set time',
          value: _toggle1,
          onChanged: (v) => setState(() => _toggle1 = v),
        ),
        ToggleField(
          label: 'Dark mode (future)',
          value: _toggle2,
          onChanged: (v) => setState(() => _toggle2 = v),
        ),
      ],
    ),
  );

  Widget _progressDotsSection() => Section(
    title: 'Progress dots (wizard)',
    child: Row(
      children: [
        ProgressDots(count: 4, currentIndex: _progressIndex),
        TextButton(
          onPressed: () =>
              setState(() => _progressIndex = (_progressIndex + 1) % 4),
          child: const HyphenatedText('NEXT'),
        ),
      ],
    ),
  );

  Widget _iconsSection() => const Section(title: 'Icons', child: IconSet());

  Widget _imageSection() =>
      const Section(title: 'Image', child: AppImage(url: null));

  Widget _skeletonSection() => const Section(
    title: 'Loading skeletons',
    description:
        'Pulsing placeholders shown while server content loads, sized to the '
        'content they stand in for.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Row(
          spacing: AppSpacing.lg,
          children: [
            SkeletonBox(width: 96, height: 96, radius: 16),
            Expanded(child: SkeletonParagraph()),
          ],
        ),
        CampaignListCardSkeleton(),
      ],
    ),
  );

  Widget _layoutsSection() => Section(
    title: 'Layouts',
    description:
        'Spacing, pushed-apart, centred, grouped buttons, container width.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _layoutLabel('Vertical spacing'),
        _framed(
          Column(
            spacing: AppSpacing.lg,
            children: [_dashedBox('A'), _dashedBox('B'), _dashedBox('C')],
          ),
        ),
        _layoutLabel('Horizontal spacing'),
        _framed(
          Row(
            spacing: AppSpacing.lg,
            children: [_dashedBox('A'), _dashedBox('B'), _dashedBox('C')],
          ),
        ),
        _layoutLabel('Pushed apart (spaceBetween)'),
        _framed(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_dashedBox('A'), _dashedBox('B')],
          ),
        ),
        _layoutLabel('Centre aligned'),
        _framed(Center(child: _dashedBox('centred'))),
        _layoutLabel('Vertically grouped buttons'),
        _framed(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              ActionButton.fullWidth(label: 'Save', onPressed: () {}),
              ActionButton.fullWidth(
                label: 'Skip',
                color: ActionButtonColor.white,
                onPressed: () {},
                isOutlined: true,
              ),
            ],
          ),
        ),
        _layoutLabel('Consistent container width (max 480)'),
        _framed(
          Container(
            color: context.palette.surfaceMuted,
            padding: const EdgeInsets.all(12),
            child: const HyphenatedText(
              'Content is capped at a max width so tablet layouts stay readable.',
              style: AppTypography.bodyMedium,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _layoutLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: HyphenatedText(
      text,
      style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500),
    ),
  );

  Widget _framed(Widget child) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.palette.border),
    ),
    child: child,
  );

  Widget _dashedBox(String label) => Container(
    width: 64,
    height: 48,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.palette.surfaceMuted,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: context.palette.primary.withValues(alpha: 0.4),
        style: BorderStyle.solid,
      ),
    ),
    child: HyphenatedText(label, style: AppTypography.caption),
  );
}
