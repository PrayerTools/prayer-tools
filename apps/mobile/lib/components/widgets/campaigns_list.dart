import 'dart:math' as math;

import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';

import 'package:material_ui/material_ui.dart';

import '../../components/buttons/action_button.dart';
import '../../components/cards/campaign_list_card.dart';
import '../../components/inputs/filter_section.dart';
import '../../components/inputs/multi_select_field.dart';
import '../../components/inputs/search_field.dart';
import '../../components/misc/collapsible.dart';
import '../../components/misc/entrance_fade_slide.dart';
import '../../components/nav/sheet_page.dart';
import '../../components/nav/swipeable_branch_container.dart'
    show tabSwipeLocked;
import '../../components/widgets/campaigns_list_skeleton.dart';
import '../../models/campaign.dart';
import '../../services/campaign_format.dart';
import '../../services/locale_controller.dart';
import '../../services/campaigns_service.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../services/subscribed_campaigns_controller.dart';
import '../../theme/app_palette.dart';
import '../../layouts/page_scaffold.dart';
import '../../theme/app_spacing.dart';
import '../misc/cached_data_builder.dart';
import '../misc/hyphenated_text.dart';
import '../../theme/campaign_theme.dart';

/// The orders the list can be sorted in.
enum CampaignSort { startingSoonest, furthestFromGoal, alphabetical }

class CampaignsList extends StatefulWidget {
  const CampaignsList({
    super.key,
    this.onSelect,
    this.onSelectionConfirmed,
    this.listBottomPadding = 0,
    this.fullBleed = false,
  });

  /// Override the action triggered when the user taps "Select" on a
  /// campaign. When null, falls back to the in-app confirmation modal that
  /// persists the selection. The wizard passes a callback that advances to a
  /// confirm step instead.
  final ValueChanged<Campaign>? onSelect;

  /// Called after the user confirms a selection via the details page modal.
  /// The wizard uses this to skip its in-wizard confirm step (the user already
  /// confirmed externally) and signals "in wizard" mode to the details page.
  final ValueChanged<Campaign>? onSelectionConfirmed;

  /// Padding inside the scrollable list, so content can scroll to the
  /// viewport edge while keeping a gap after the last item.
  final double listBottomPadding;

  /// Whether the list fills the screen edge to edge and pads itself, as on the
  /// Search tab. The search bar then sits on a full-width white band, which
  /// the filter menu drops down from as one continuous surface. Otherwise (the
  /// wizard) the list sits inside the caller's padding as before.
  final bool fullBleed;

  @override
  State<CampaignsList> createState() => _CampaignsListState();
}

class _CampaignsListState extends State<CampaignsList> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  bool _filtersExpanded = false;

  /// How much of the results list stays visible under an open filter menu.
  static const double _listRoomBelowMenu = 160;

  /// Whether the opening cascade has played. Only cards in the list's first
  /// frame animate in; cards built later, as the user scrolls, appear at once
  /// so they're already there when they come into view. Changing a filter or
  /// the sort plays it again (see [_updateResults]).
  bool _cascadePlayed = false;

  /// Bumped whenever a filter or the sort changes. Part of each card's key,
  /// so the cards are rebuilt and settle in again rather than the list
  /// jumping to its new contents.
  int _resultsGeneration = 0;

  /// Live and upcoming campaigns show by default; ended ones are a filter
  /// away, since every relaunch leaves one behind.
  static const Set<CampaignState> _defaultStates = {
    CampaignState.active,
    CampaignState.upcoming,
  };

  Set<CampaignTemplate> _templateFilters = {};
  Set<CampaignState> _stateFilters = _defaultStates;
  Set<String> _languageFilters = {};
  CampaignSort _sort = CampaignSort.startingSoonest;

  /// The languages offered by the filter, worked out from the whole list and
  /// kept between builds — they only change with the list itself.
  List<Campaign>? _optionsFor;
  List<String> _languageLabels = const [];

  void _computeOptions(List<Campaign> campaigns) {
    if (identical(campaigns, _optionsFor)) return;
    _optionsFor = campaigns;
    _languageLabels = {for (final c in campaigns) ...c.languages}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  void _closeFilters() {
    if (_filtersExpanded) _setFiltersExpanded(false);
  }

  /// Leaving the tab — by the nav bar, a reminder, back — closes the menu, so
  /// the tab lock it holds never outlives it being in view. An out-of-view tab
  /// has its tickers turned off, which is what this listens for.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled && _filtersExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _closeFilters();
      });
    }
  }

  /// Opens or closes the filter menu. While it is open the tabs don't swipe,
  /// so a sideways drag on the menu can't carry the user off to another tab.
  void _setFiltersExpanded(bool expanded) {
    setState(() => _filtersExpanded = expanded);
    if (!_isWizardMode) tabSwipeLocked.value = expanded;
  }

  /// The wizard passes [onSelectionConfirmed]; the standalone list doesn't.
  bool get _isWizardMode => widget.onSelect != null;

  bool get _hasActiveFilters =>
      _templateFilters.isNotEmpty ||
      _languageFilters.isNotEmpty ||
      !_sameSet(_stateFilters, _defaultStates) ||
      _sort != CampaignSort.startingSoonest;

  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  void dispose() {
    if (_filtersExpanded && !_isWizardMode) tabSwipeLocked.value = false;
    _searchController.dispose();
    super.dispose();
  }

  /// Applies a filter or sort [change] and replays the cards' entrance, so
  /// the results visibly settle into their new state.
  void _updateResults(VoidCallback change) {
    setState(() {
      change();
      _resultsGeneration++;
      _cascadePlayed = false;
    });
  }

  void _clearFilters() {
    _updateResults(() {
      _templateFilters = {};
      _stateFilters = _defaultStates;
      _languageFilters = {};
      _sort = CampaignSort.startingSoonest;
    });
  }

  /// Splits on anything that isn't a letter or digit, so each name breaks
  /// into its actual words.
  static final RegExp _wordSplitter = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Whether every word of [query] starts a word of the campaign's name, its
  /// site's name, its description, its type or one of its languages — a
  /// word-prefix match rather than a bare substring, so "al" doesn't match
  /// the middle of a word.
  static bool _matchesQuery(Campaign c, String query, AppStrings l) {
    final queryWords = query.split(_wordSplitter).where((w) => w.isNotEmpty);
    if (queryWords.isEmpty) return true;
    final words = <String>{
      for (final text in [
        c.name,
        c.siteName,
        c.subtitle ?? '',
        campaignTemplateLabel(c.template, l),
        ...c.languages,
      ])
        ...text.toLowerCase().split(_wordSplitter),
    };
    return queryWords.every((q) => words.any((w) => w.startsWith(q)));
  }

  /// The last filter's inputs and result, so rebuilds that change nothing
  /// (the menu opening, a campaign added) don't filter and sort again.
  Object? _filteredFor;
  List<Campaign> _filtered = const [];

  List<Campaign> _filter(List<Campaign> campaigns, AppStrings l) {
    // Lists and sets compare by identity here, which is right: each filter
    // change assigns a new set, and the list is the same object until it is
    // refetched.
    final inputs = (
      campaigns,
      _query,
      _templateFilters,
      _stateFilters,
      _languageFilters,
      _sort,
    );
    if (inputs == _filteredFor) return _filtered;
    final q = _query.trim().toLowerCase();
    _filtered = campaigns.where((c) {
      return _matchesQuery(c, q, l) &&
          (_templateFilters.isEmpty || _templateFilters.contains(c.template)) &&
          (_stateFilters.isEmpty || _stateFilters.contains(c.state)) &&
          (_languageFilters.isEmpty ||
              c.languages.any(_languageFilters.contains));
    }).toList()..sort(_compare);
    _filteredFor = inputs;
    return _filtered;
  }

  int _compare(Campaign a, Campaign b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    switch (_sort) {
      case CampaignSort.alphabetical:
        return byName;
      case CampaignSort.furthestFromGoal:
        // Campaigns without a target go last.
        final pa = a.progress?.percent, pb = b.progress?.percent;
        if (pa != pb) {
          if (pa == null) return 1;
          if (pb == null) return -1;
          return pa.compareTo(pb);
        }
        return byName;
      case CampaignSort.startingSoonest:
        // Live campaigns first, then upcoming ones by start date, then ended
        // ones, most recently ended first.
        final rank = _stateRank(a.state) - _stateRank(b.state);
        if (rank != 0) return rank;
        final far = DateTime(9999);
        final cmp = switch (a.state) {
          CampaignState.upcoming => (a.startDate ?? far).compareTo(
            b.startDate ?? far,
          ),
          CampaignState.ended => (b.endDate ?? DateTime(0)).compareTo(
            a.endDate ?? DateTime(0),
          ),
          CampaignState.active => 0,
        };
        return cmp != 0 ? cmp : byName;
    }
  }

  static int _stateRank(CampaignState s) => switch (s) {
    CampaignState.active => 0,
    CampaignState.upcoming => 1,
    CampaignState.ended => 2,
  };

  Future<void> _openDetails(Campaign campaign) async {
    final fromWizard = widget.onSelectionConfirmed != null;
    final confirmed = await pushSheet<bool>(
      context,
      '/campaigns/${campaign.slug}',
      extra: {'fromWizard': fromWizard},
    );
    if (!mounted) return;
    if (confirmed == true) widget.onSelectionConfirmed?.call(campaign);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final searchBar = Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: SearchField(
            hint: l.searchCampaigns,
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            onClear: () {
              _searchController.clear();
              setState(() => _query = '');
            },
          ),
        ),
        IconButton(
          icon: Badge(
            isLabelVisible: _hasActiveFilters,
            child: Icon(
              Icons.tune,
              // Tinted while the panel is open, so the toggled state shows
              // even when no filter is active yet.
              color: _filtersExpanded
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
          ),
          tooltip: l.filters,
          onPressed: () {
            FocusScope.of(context).unfocus();
            _setFiltersExpanded(!_filtersExpanded);
          },
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: widget.fullBleed ? 0 : AppSpacing.lg,
      children: [
        if (widget.fullBleed)
          ColoredBox(
            color: context.palette.surface,
            child: PageContainer(
              verticalPadding: AppSpacing.lg,
              horizontalPadding: _sideGutter,
              child: searchBar,
            ),
          )
        else
          searchBar,
        Expanded(
          // The list is fetched in the app's language, so switching language
          // re-reads it under that language's cache key.
          child: ValueListenableBuilder<Locale>(
            valueListenable: localeController,
            builder: (context, locale, _) {
              final lang = locale.languageCode;
              return CachedDataBuilder<List<Campaign>>(
                cacheKey: campaignListCacheKey(lang),
                fetch: ({bool forceRefresh = false}) =>
                    fetchCampaigns(lang: lang, forceRefresh: forceRefresh),
                loading: (context) => _padded(
                  CampaignsListSkeleton(
                    bottomPadding: widget.listBottomPadding,
                  ),
                  top: AppSpacing.lg,
                ),
                error: (context, retry) => _padded(
                  _ErrorView(
                    message: AppStrings.of(context)
                        .couldNotLoadCampaignsMessage,
                    onRetry: retry,
                  ),
                  top: AppSpacing.lg,
                ),
                builder: (context, groups) => _buildList(context, groups),
              );
            },
          ),
        ),
      ],
    );
  }

  /// In [CampaignsList.fullBleed] mode, gives [child] the page's side
  /// padding (and [top]) that the caller would otherwise have given the list.
  Widget _padded(Widget child, {double top = 0}) {
    if (!widget.fullBleed) return child;
    return PageContainer(
      verticalPadding: top,
      bottomPadding: 0,
      horizontalPadding: _sideGutter,
      child: child,
    );
  }

  /// The space at the screen's sides in [CampaignsList.fullBleed] mode:
  /// narrow, so the cards make use of the screen's width, but enough that
  /// their shadows aren't cut off at the edge.
  static const double _sideGutter = AppSpacing.sm;

  /// The widest the results get, as [PageContainer] caps the page on a
  /// tablet.
  static const double _maxResultsWidth = 960;

  /// Opens the picker sheet for a list filter — the usual mobile pattern —
  /// and applies the choice once the user taps Done.
  Future<void> _pick<T>(
    String title,
    List<MultiSelectOption<T>> options,
    Set<T> selected,
    ValueChanged<Set<T>> apply,
  ) async {
    FocusScope.of(context).unfocus();
    final result = await showMultiSelectSheet<T>(
      context: context,
      title: title,
      options: options,
      initialSelection: selected,
    );
    if (result == null || !mounted) return;
    if (_sameSet(result, selected)) return;
    _updateResults(() => apply(result));
  }

  Widget _buildFilterPanel(AppStrings l) {
    final templateOptions = [
      for (final t in CampaignTemplate.values)
        MultiSelectOption(value: t, label: campaignTemplateLabel(t, l)),
    ];
    final stateOptions = [
      for (final s in [
        CampaignState.active,
        CampaignState.upcoming,
        CampaignState.ended,
      ])
        MultiSelectOption(value: s, label: campaignStateLabel(s, l)),
    ];
    final languageOptions = [
      for (final lang in _languageLabels)
        MultiSelectOption(value: lang, label: lang),
    ];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Collapsible.duration;
    final sections = <Widget>[
      FilterSection(
        title: l.campaignType,
        isActive: _templateFilters.isNotEmpty,
        semanticValue: multiSelectSummary(
          l,
          options: templateOptions,
          selected: _templateFilters,
          emptyLabel: l.allTypes,
        ),
        onTap: () => _pick(
          l.campaignType,
          templateOptions,
          _templateFilters,
          (v) => _templateFilters = v,
        ),
      ),
      FilterSection(
        title: l.status,
        isActive: !_sameSet(_stateFilters, _defaultStates),
        semanticValue: multiSelectSummary(
          l,
          options: stateOptions,
          selected: _stateFilters,
          emptyLabel: l.allStatuses,
        ),
        onTap: () => _pick(
          l.status,
          stateOptions,
          _stateFilters,
          (v) => _stateFilters = v,
        ),
      ),
      if (languageOptions.length > 1)
        FilterSection(
          title: l.language,
          isActive: _languageFilters.isNotEmpty,
          semanticValue: multiSelectSummary(
            l,
            options: languageOptions,
            selected: _languageFilters,
            emptyLabel: l.allLanguages,
          ),
          onTap: () => _pick(
            l.language,
            languageOptions,
            _languageFilters,
            (v) => _languageFilters = v,
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Always laid out, just invisible while no filter is set, so the
        // button fading in doesn't push the sections below it down.
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: IgnorePointer(
            ignoring: !_hasActiveFilters,
            child: ExcludeSemantics(
              excluding: !_hasActiveFilters,
              child: AnimatedScale(
                scale: _hasActiveFilters ? 1 : 0.85,
                duration: duration,
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _hasActiveFilters ? 1 : 0,
                  duration: duration,
                  child: TextButton.icon(
                    icon: const Icon(Icons.restart_alt),
                    label: HyphenatedText(l.clearFilters),
                    onPressed: _clearFilters,
                  ),
                ),
              ),
            ),
          ),
        ),
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const Divider(height: 1),
          section,
        ],
      ],
    );
  }

  Widget _buildList(BuildContext context, List<Campaign> groups) {
    final l = AppStrings.of(context);
    final filtered = _filter(groups, l);
    _computeOptions(groups);
    if (!_cascadePlayed) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _cascadePlayed = true,
      );
    }
    final panel = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: _buildFilterPanel(l),
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          // The results never move or resize for the menu: it floats over
          // them instead of pushing them down, so opening it re-lays out
          // nothing underneath.
          // Not padded: the list runs to the screen's edges and pads its own
          // content, so cards scroll under the sides rather than being cut
          // off at the edge of a strip the list doesn't reach.
          Positioned.fill(child: _buildResults(context, filtered)),

          // Dims the results under an open menu. Tapping it, or starting to
          // drag the list beneath it, closes the menu and hands the list back.
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_filtersExpanded,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeFilters,
                onVerticalDragStart: (_) => _closeFilters(),
                child: AnimatedOpacity(
                  opacity: _filtersExpanded ? 1 : 0,
                  duration: reduceMotion ? Duration.zero : Collapsible.duration,
                  curve: Curves.easeOutCubic,
                  child: ColoredBox(
                    color: context.palette.black.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
          ),

          // Pinned to the top of the results, so the filter button opens it in
          // view however far the list is scrolled. Capped so a strip of the
          // dimmed list stays below it to tap; with several sections open the
          // menu scrolls itself.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Collapsible(
              expanded: _filtersExpanded,
              // Its own layer, so the open/close animation moves already
              // painted pixels rather than repainting every section per frame.
              child: RepaintBoundary(
                child: Material(
                  color: context.palette.surface,
                  elevation: 6,
                  shadowColor: context.palette.black.withValues(alpha: 0.35),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        // As tall as the menu needs, leaving the list a strip
                        // at the bottom; it only scrolls when even that won't
                        // fit (a short screen, large text).
                        constraints: BoxConstraints(
                          maxHeight: math.max(
                            constraints.maxHeight - _listRoomBelowMenu,
                            constraints.maxHeight * 0.5,
                          ),
                        ),
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: _padded(panel),
                        ),
                      ),
                      _MenuEdge(visible: _filtersExpanded),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(CampaignSort sort, AppStrings l) => switch (sort) {
    CampaignSort.startingSoonest => l.sortStartingSoonest,
    CampaignSort.furthestFromGoal => l.sortFurthestFromGoal,
    CampaignSort.alphabetical => l.sortAlphabetical,
  };

  /// The results count, with the sort menu beside it.
  Widget _buildCountAndSort(AppStrings l, int count) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: HyphenatedText(
            l.nCampaigns(count),
            style: AppTypography.caption,
          ),
        ),
        PopupMenuButton<CampaignSort>(
          tooltip: l.sortBy,
          initialValue: _sort,
          onSelected: (v) => _updateResults(() => _sort = v),
          itemBuilder: (context) => [
            for (final s in CampaignSort.values)
              PopupMenuItem(value: s, child: Text(_sortLabel(s, l))),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Icon(
                  Icons.sort,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                Text(
                  _sortLabel(_sort, l),
                  style: AppTypography.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context, List<Campaign> results) {
    final l = AppStrings.of(context);
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: campaignsController,
      builder: (context, subscribed, _) {
        // The results count and sort button scroll with the list (they are
        // the first entry).
        return LayoutBuilder(
          builder: (context, constraints) => ListView.separated(
            // Edge to edge, the list starts below the search band rather than a
            // gap the caller left, so it keeps that gap itself — and its side
            // gutters, inside the scroll view, so the cards are drawn right out
            // to the screen's edges as they scroll.
            padding: EdgeInsets.only(
              top: widget.fullBleed ? AppSpacing.lg : 0,
              bottom: widget.listBottomPadding,
              left: _sidePadding(constraints.maxWidth),
              right: _sidePadding(constraints.maxWidth),
            ),
            // Swiping the results puts the keyboard away, so it doesn't sit
            // over the list once the user has finished typing.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // Builds cards half a screen past each edge, so they (and their
            // photos) are ready before they scroll into view.
            scrollCacheExtent: const ScrollCacheExtent.viewport(0.5),
            itemCount: results.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (context, i) {
              if (i == 0) return _buildCountAndSort(l, results.length);
              final g = results[i - 1];
              // The first cards settle in with a gentle cascade; anything built
              // after that first frame shows straight away.
              final delay = Duration(milliseconds: 40 * math.min(i - 1, 8));
              final inWizard = _isWizardMode;
              return KeyedSubtree(
                key: ValueKey((_resultsGeneration, g.slug)),
                child: EntranceFadeSlide(
                  key: ValueKey(g.slug),
                  animate: !_cascadePlayed,
                  delay: delay,
                  child: CampaignTheme(
                    brand: g.brandColor,
                    child: CampaignListCard(
                      campaign: g,
                      isSelected: subscribed.contains(g.slug),
                      // The wizard keeps its in-list select button; the
                      // standalone list uses the card as the tap target.
                      showSelectButton: inWizard,
                      // Only outside the wizard: mid-onboarding the list is
                      // choosing a first group, not managing a set.
                      onDeselect: inWizard
                          ? null
                          : () => removeCampaignFlow(context, slug: g.slug),
                      onSelect: () => widget.onSelect?.call(g),
                      onDetails: () => _openDetails(g),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Side padding for the results: the gutter in
  /// [CampaignsList.fullBleed] mode, widened on a tablet to centre a list
  /// no wider than [_maxResultsWidth]; none otherwise, where the caller pads.
  double _sidePadding(double width) {
    if (!widget.fullBleed) return 0;
    return math.max(_sideGutter, (width - _maxResultsWidth) / 2);
  }
}

/// The room at the foot of the filter menu, grown and shrunk with it. No rule
/// is drawn: the menu's own shadow already marks where it ends.
class _MenuEdge extends StatelessWidget {
  const _MenuEdge({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: visible ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Collapsible.duration,
      curve: Curves.easeInOutCubic,
      builder: (context, t, _) => SizedBox(height: AppSpacing.lg * t),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.lg,
        children: [
          HyphenatedText(message, textAlign: TextAlign.center),
          ActionButton(label: AppStrings.of(context).retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
