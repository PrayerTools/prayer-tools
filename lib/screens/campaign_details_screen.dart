import 'package:mobile_prayer_tools/components/buttons/subscribe_campaign_button.dart';
import 'package:mobile_prayer_tools/components/cards/elevated_card.dart';
import 'package:mobile_prayer_tools/components/cards/engagement_item.dart';
import 'package:mobile_prayer_tools/components/cards/profile_cards.dart';
import 'package:mobile_prayer_tools/components/misc/icon_circle.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:mobile_prayer_tools/components/misc/app_image.dart';
import 'package:mobile_prayer_tools/components/misc/background_image_container.dart';
import 'package:mobile_prayer_tools/components/misc/check_icon.dart';
import 'package:mobile_prayer_tools/components/misc/cached_data_builder.dart';
import 'package:mobile_prayer_tools/components/misc/close_icon.dart';
import 'package:mobile_prayer_tools/components/misc/credit_popover_button.dart';
import 'package:mobile_prayer_tools/components/misc/titles.dart';
import 'package:mobile_prayer_tools/components/nav/sheet_header.dart';
import 'package:mobile_prayer_tools/components/nav/root_pop_scope.dart';
import 'package:mobile_prayer_tools/components/widgets/campaign_details_skeleton.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/models/campaign_detail.dart';
import 'package:mobile_prayer_tools/models/prayer_commitment.dart';
import 'package:mobile_prayer_tools/services/locale_controller.dart';
import 'package:mobile_prayer_tools/services/campaigns_service.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import '../components/misc/hyphenated_text.dart';
import '../theme/campaign_theme.dart';
import '../services/campaign_names.dart';

class CampaignDetailsScreen extends StatefulWidget {
  const CampaignDetailsScreen({
    super.key,
    this.slug,
    this.fromWizard = false,
    this.fromMap = false,
  });

  final String? slug;

  /// When true, the screen was opened from the wizard's campaigns list.
  /// A successful selection via the "Select" button will pop with `true` so
  /// the wizard can advance past the confirm step.
  final bool fromWizard;

  /// When true, the screen was opened from a pin on the map, so it leaves out
  /// its View on Map button: the map is already just behind it, and the button
  /// would only stack another one on top.
  final bool fromMap;

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  Future<CampaignDetail> _load({bool forceRefresh = false}) {
    final slug = widget.slug;
    if (slug == null || slug.isEmpty) {
      return Future.error('Missing campaign slug');
    }
    return fetchCampaignDetail(
      slug,
      lang: localeController.value.languageCode,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return CampaignTheme(
      brand: campaignBrandFor(widget.slug),
      child: BackgroundImageContainer(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: SheetHeader(onClose: () => safeBack(context)),
          // The page runs from the header to the bottom edge and carries its
          // own padding (see [ProfileStack]), so the loading skeleton takes
          // exactly the same place.
          body: SafeArea(
            bottom: false,
            child: PageContainer(
              verticalPadding: 0,
              horizontalPadding: 0,
              child: CachedDataBuilder<CampaignDetail>(
                cacheKey: campaignDetailCacheKey(
                  widget.slug ?? '',
                  localeController.value.languageCode,
                ),
                fetch: _load,
                loading: (context) => const CampaignDetailsSkeleton(),
                error: (context, retry) => _ErrorView(
                  message: l.couldNotLoadCampaignDetailsMessage,
                  onRetry: retry,
                ),
                builder: (context, detail) => _DetailBody(
                  detail: detail,
                  fromWizard: widget.fromWizard,
                  fromMap: widget.fromMap,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.fromWizard,
    required this.fromMap,
  });

  final CampaignDetail detail;
  final bool fromWizard;
  final bool fromMap;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    // A [ProfileStack] rather than a plain scroll view: shown in a sheet,
    // dragging down from the top of the page pulls the sheet down after it.
    return ProfileStack(
      cards: [
        SubscribeCampaignButton(
          slug: detail.slug,
          name: detail.name,
          imageUrl: detail.imageUrl,
          onAdded: fromWizard
              ? () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop(true);
                  }
                }
              : null,
        ),
        _Hero(detail: detail, showMapButton: !fromMap),
        _CommittedProgress(committed: detail.peopleCommitted),
        ElevatedAppCard(
          padding: AppSpacing.xl,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              H2(l.engagementStatus),
              Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.xl,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  EngagementItem(
                    label: l.prayerStatus,
                    status: switch (prayerCommitmentLevelFor(
                      detail.peopleCommitted,
                    )) {
                      PrayerCommitmentLevel.met => EngagementStatus.yes,
                      PrayerCommitmentLevel.some => EngagementStatus.partial,
                      PrayerCommitmentLevel.none => EngagementStatus.no,
                    },
                  ),
                  EngagementItem(
                    label: l.adoptionStatus,
                    status:
                        detail.raw['adopted_by_churches'] is num &&
                            (detail.raw['adopted_by_churches'] as num) > 0
                        ? EngagementStatus.yes
                        : EngagementStatus.no,
                  ),
                  // When the group is marked as engaged, the last three
                  // markers are collapsed into a single "Engaged" marker.
                  if (_isEngaged(detail))
                    EngagementItem(
                      label: l.engaged,
                      status: EngagementStatus.yes,
                    )
                  else ...[
                    EngagementItem(
                      label: l.crossCulturalWorkersPresent,
                      status: detail.raw['workers_long_term'] == true
                          ? EngagementStatus.yes
                          : EngagementStatus.no,
                    ),
                    EngagementItem(
                      label: l.workInLocalLanguageAndCulture,
                      status: detail.raw['work_in_local_language'] == true
                          ? EngagementStatus.yes
                          : EngagementStatus.no,
                    ),
                    EngagementItem(
                      label: l.discipleAndChurchMultiplication,
                      status:
                          detail.raw['disciple_and_church_multiplication'] ==
                              true
                          ? EngagementStatus.yes
                          : EngagementStatus.no,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        _Section(
          title: l.overview,
          children: [
            _DetailRow(
              label: l.status,
              value: _label(detail.raw['engagement_status']),
            ),
            _DetailRow(
              label: l.country,
              value: detail.raw['country_code']?['label'],
            ),
            _DetailRow(
              label: l.alternateName,
              value: detail.raw['imb_alternate_name']?.toString(),
            ),
            _DetailRow(
              label: l.population,
              value: _formatInt(detail.raw['population']),
            ),
            _DetailRow(
              label: l.primaryLanguage,
              value: _label(detail.raw['primary_language']),
            ),
            _DetailRow(
              label: l.primaryReligion,
              value: _label(detail.raw['religion']),
            ),
            if (detail.raw['religion'] is Map<String, dynamic> &&
                (detail.raw['religion'] as Map<String, dynamic>)['description']
                    is String)
              _DetailRow(
                label: l.religiousPractices,
                value:
                    (detail.raw['religion']
                            as Map<String, dynamic>)['description']
                        as String,
              ),
          ],
        ),
        _Section(
          title: l.resources,
          children: [
            _DetailRow(
              label: l.bibleTranslation,
              value: _formatBool(detail.raw['imb_bible_available'], l),
              isChecked: detail.raw['imb_bible_available'] ?? false,
            ),
            _DetailRow(
              label: l.bibleStories,
              value: _formatBool(detail.raw['imb_bible_stories_available'], l),
              isChecked: detail.raw['imb_bible_stories_available'] ?? false,
            ),
            _DetailRow(
              label: l.jesusFilm,
              value: _formatBool(detail.raw['imb_jesus_film_available'], l),
              isChecked: detail.raw['imb_jesus_film_available'] ?? false,
            ),
            _DetailRow(
              label: l.radioBroadcast,
              value: _formatBool(
                detail.raw['imb_radio_broadcast_available'],
                l,
              ),
              isChecked: detail.raw['imb_radio_broadcast_available'] ?? false,
            ),
            _DetailRow(
              label: l.gospelRecordings,
              value: _formatBool(
                detail.raw['imb_gospel_recordings_available'],
                l,
              ),
              isChecked: detail.raw['imb_gospel_recordings_available'] ?? false,
            ),
            _DetailRow(
              label: l.audioScripture,
              value: _formatBool(
                detail.raw['imb_audio_scripture_available'],
                l,
              ),
              isChecked: detail.raw['imb_audio_scripture_available'] ?? false,
            ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.detail, required this.showMapButton});

  final CampaignDetail detail;
  final bool showMapButton;

  @override
  Widget build(BuildContext context) {
    final credit = detail.pictureCredit;
    return ElevatedAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          HyphenatedText(
            detail.name,
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge,
          ),
          Center(
            child: Stack(
              children: [
                AppImage(
                  url: detail.imageUrl,
                  size: 240,
                  semanticLabel: detail.name,
                ),
                if (credit.isNotEmpty)
                  Positioned(
                    right: AppSpacing.lg,
                    bottom: AppSpacing.lg,
                    child: CreditPopoverButton(credit: credit),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              HyphenatedText(
                detail.raw['country_code']?['label'] ?? '',
                textAlign: TextAlign.center,
                style: AppTypography.titleMedium,
              ),
              // The people cluster, when the campaign has one.
              if (detail.raw['rop1']?['label'] case final String cluster)
                HyphenatedText(
                  '($cluster)',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
            ],
          ),
          if (detail.raw['imb_people_description'] is String)
            HyphenatedText(
              detail.raw['imb_people_description'] as String,
              style: AppTypography.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _CommittedProgress extends StatelessWidget {
  const _CommittedProgress({required this.committed});

  final int committed;

  @override
  Widget build(BuildContext context) {
    final AppStrings l = AppStrings.of(context);
    final clamped = committed.clamp(0, kPeopleCommittedGoal);
    final ratio = kPeopleCommittedGoal == 0
        ? 0.0
        : clamped / kPeopleCommittedGoal;
    return ElevatedAppCard(
      padding: AppSpacing.xxxl,
      color: context.palette.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.md,
        children: [
          H1(l.prayerStatus, color: context.palette.white),
          HyphenatedText(
            '$committed',
            style: AppTypography.bodyLarge.copyWith(
              color: context.palette.white,
              fontWeight: FontWeight.w600,
              fontSize: AppTypography.xxl,
            ),
          ),
          HyphenatedText(
            l.peopleCommittedToPraying,
            style: AppTypography.bodyMedium.copyWith(
              color: context.palette.white,
            ),
            textAlign: TextAlign.center,
          ),
          // The indicator's own semantics node takes the progress-bar role,
          // which only accepts a bare number for its value (read out as a
          // percentage of 0-100). Hiding that node and supplying our own lets
          // the bar announce the count it draws against the goal. The label is
          // what makes it a stop while swiping: a node carrying only a value
          // has no text for the screen reader to focus on, so it gets skipped.
          Semantics(
            container: true,
            label: l.dailyPrayerCoverage,
            value: '$clamped/$kPeopleCommittedGoal',
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: AppTypography.md,
                  backgroundColor: context.palette.surfaceMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.palette.secondary,
                  ),
                ),
              ),
            ),
          ),
          // The bar above already announces this caption as its label, so the
          // visible copy is hidden to keep it from being read out twice.
          ExcludeSemantics(
            child: HyphenatedText(
              l.dailyPrayerCoverage,
              style: AppTypography.bodyMedium.copyWith(
                color: context.palette.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ElevatedAppCard(
      padding: AppSpacing.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          HyphenatedText(
            title,
            style: AppTypography.h2.copyWith(color: context.palette.secondary),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final w in children)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: w,
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.isChecked});

  final String label;
  final String? value;
  final bool? isChecked;

  bool get isVisible => value != null && value!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxxs),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              if (isChecked != null)
                (isChecked == true)
                    ? IconCircle(
                        icon: CheckIcon(
                          size: AppTypography.xs,
                          color: context.palette.white,
                        ),
                        color: context.palette.secondary,
                      )
                    : IconCircle(
                        icon: CloseIcon(
                          size: AppTypography.xs,
                          color: context.palette.white,
                        ),
                        color: context.palette.danger,
                      ),
              SizedBox(
                width: 140,
                child: HyphenatedText(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.palette.text.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: HyphenatedText(value!, style: AppTypography.bodyMedium),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HyphenatedText(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onRetry,
              child: HyphenatedText(AppStrings.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the campaign is marked as engaged, mirroring the prayer.tools
/// campaign details page (engagement_status value == "engaged").
bool _isEngaged(CampaignDetail detail) {
  final status = detail.raw['engagement_status'];
  final value = status is Map<String, dynamic> ? status['value'] : status;
  return value?.toString().toLowerCase() == 'engaged';
}

String? _label(dynamic field) {
  if (field is Map<String, dynamic>) {
    final label = field['label'];
    if (label is String && label.isNotEmpty) return label;
    final value = field['value'];
    if (value is String && value.isNotEmpty) return value;
    return null;
  }
  if (field is String) return field;
  return null;
}

String? _formatBool(dynamic value, AppStrings l) {
  if (value == null) return null;
  if (value is bool) return value ? l.yes : l.no;
  return value.toString();
}

String? _formatInt(dynamic value) {
  if (value == null) return null;
  if (value is num) {
    final n = value.toInt();
    return n.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
  return value.toString();
}
