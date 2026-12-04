import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../components/widgets/news_signup.dart';
import '../models/campaign.dart';
import 'app_log.dart';
import 'locale_controller.dart';
import 'news_signup_service.dart';
import 'campaign_subscription_flow.dart';
import 'campaigns_service.dart';
import 'prayer_need_ranking.dart';
import 'referral_controller.dart';
import 'subscribed_campaigns_controller.dart';
import 'wizard_completion_controller.dart';

enum WizardStep {
  welcome,
  groupIntro,
  campaignsList,
  campaignConfirm,
  groupPicked,
  reminder,
  newsSignup,
}

class WizardController extends ChangeNotifier {
  WizardController() {
    // React to a referred campaign arriving *during* onboarding — e.g. a
    // "Pray on the app" deep link (or, later, an in-app QR scan) that fires
    // setReferredCampaign while the user is already mid-wizard. The welcome
    // step is handled separately by its CTA (see startFromWelcome).
    referredCampaignController.addListener(_onReferredSlugChanged);
  }

  WizardStep _step = WizardStep.welcome;
  Campaign? _candidateCampaign;
  bool _resolvingReferral = false;

  // "Pick a group for me" (see [skipCampaign]). The picked group keeps its
  // full list-model fields for the group-picked step's stats.
  Campaign? _pickedGroup;
  bool _autoSelectingGroup = false;
  // Which step the auto-pick was asked from (the intro or the list's Skip),
  // so back() from the group-picked step returns there.
  WizardStep _pickedFrom = WizardStep.groupIntro;
  // Groups already offered this session, so "Pick another group" walks down
  // the ranking instead of offering the same one again.
  final Set<String> _offeredSlugs = {};
  // The group this wizard subscribed the user to (an auto-pick they continued
  // with, or a group they confirmed from the list), so it can be swapped out if
  // they come back and choose another rather than ending up following both.
  // Null when the group they chose was already followed before the wizard.
  String? _subscribedPickSlug;
  // Whether the reminder step was reached through the auto-pick, for back().
  bool _reminderFromAutoPick = false;

  // Set in dispose() so async resolution continuations don't touch a disposed
  // notifier (notifyListeners() after dispose throws).
  bool _disposed = false;

  WizardStep get step => _step;
  Campaign? get candidateCampaign => _candidateCampaign;

  /// The group "Pick a group for me" chose, for the group-picked step.
  Campaign? get pickedGroup => _pickedGroup;

  /// True while a group is being picked — the buttons show a spinner.
  bool get autoSelectingGroup => _autoSelectingGroup;

  @override
  void dispose() {
    _disposed = true;
    referredCampaignController.removeListener(_onReferredSlugChanged);
    super.dispose();
  }

  /// True while we're resolving a referred campaign (from a "Pray on the app"
  /// link) after the welcome step — the welcome CTA shows a spinner meanwhile.
  bool get resolvingReferral => _resolvingReferral;

  /// Advances past the welcome step. If the user arrived via a "Pray on the app"
  /// link, the referred slug is resolved and we jump straight to the confirm step
  /// with that group pre-filled; otherwise we show the normal campaigns list.
  /// Back from confirm returns to the list so they can still choose differently.
  Future<void> startFromWelcome() async {
    if (_resolvingReferral) return;
    _resolvingReferral = true;
    notifyListeners();

    if (_disposed) return;
    final slug = referredCampaignController.value;
    if (slug == null || slug.isEmpty) {
      debugPrint('[deferred] welcome: no referred slug — showing group intro');
      _resolvingReferral = false;
      _set(WizardStep.groupIntro);
      return;
    }
    debugPrint('[deferred] welcome: resolving referred campaign slug="$slug"');
    await _resolveReferredSlug(slug);
  }

  /// Reacts to the referred slug changing while the wizard is already open — a
  /// deep link / in-app scan that fires setReferredCampaign mid-onboarding.
  /// Only auto-selects while the user is still choosing a group; the welcome
  /// step is owned by its CTA (which awaits the install-referrer race), and the
  /// later reminder/news-signup steps are left alone so we don't yank the user
  /// backwards. A cleared slug (null) is a no-op, which also breaks any loop
  /// with [clearReferredCampaign].
  void _onReferredSlugChanged() {
    if (_disposed) return;
    final slug = referredCampaignController.value;
    if (slug == null || slug.isEmpty) return;
    if (_resolvingReferral) return;
    if (_step != WizardStep.groupIntro &&
        _step != WizardStep.campaignsList &&
        _step != WizardStep.campaignConfirm &&
        _step != WizardStep.groupPicked) {
      return;
    }
    debugPrint(
      '[deferred] mid-wizard referral arrived slug="$slug" — auto-selecting',
    );
    _resolveReferredSlug(slug);
  }

  /// Resolves [slug] to a campaign and jumps to the confirm step with it
  /// pre-filled (falls back to the campaigns list on failure). Owns the
  /// [resolvingReferral] flag for its duration. Shared by the welcome CTA path
  /// ([startFromWelcome]) and the reactive listener ([_onReferredSlugChanged]).
  Future<void> _resolveReferredSlug(String slug) async {
    _resolvingReferral = true;
    notifyListeners();
    try {
      final detail = await fetchCampaignDetail(
        slug,
        lang: localeController.value.languageCode,
      );
      if (_disposed) return;
      _candidateCampaign = Campaign(
        name: detail.name,
        slug: detail.slug,
        imageUrl: detail.imageUrl,
        countryLabel: null,
        religionLabel: null,
        peopleCommitted: detail.peopleCommitted,
      );
      // Consume the referral so a later wizard re-entry won't re-trigger it.
      await clearReferredCampaign();
      if (_disposed) return;
      _resolvingReferral = false;
      _set(WizardStep.campaignConfirm);
    } catch (e, s) {
      developer.log(
        'referred campaign lookup failed',
        name: 'wizard_controller',
        error: e,
        stackTrace: s,
      );
      reportError(e, s, reason: 'referred campaign lookup failed');
      await clearReferredCampaign();
      if (_disposed) return;
      _resolvingReferral = false;
      _set(WizardStep.campaignsList);
    }
  }

  /// Maps the 7-state machine onto 4 progress dots — every "choose a group"
  /// step (intro, list, confirm, picked) shares the second dot.
  int get progressIndex {
    switch (_step) {
      case WizardStep.welcome:
        return 0;
      case WizardStep.groupIntro:
      case WizardStep.campaignsList:
      case WizardStep.campaignConfirm:
      case WizardStep.groupPicked:
        return 1;
      case WizardStep.reminder:
        return 2;
      case WizardStep.newsSignup:
        return 3;
    }
  }

  bool get canGoBack => _step != WizardStep.welcome;

  void next() {
    switch (_step) {
      case WizardStep.welcome:
        _set(WizardStep.groupIntro);
      case WizardStep.groupIntro:
        _set(WizardStep.campaignsList);
      case WizardStep.campaignsList:
        _reminderFromAutoPick = false;
        _set(WizardStep.reminder);
      case WizardStep.campaignConfirm:
        _candidateCampaign = null;
        _reminderFromAutoPick = false;
        _set(WizardStep.reminder);
      case WizardStep.groupPicked:
        continueWithPickedGroup();
      case WizardStep.reminder:
        _set(WizardStep.newsSignup);
      case WizardStep.newsSignup:
        break;
    }
  }

  void back() {
    switch (_step) {
      case WizardStep.welcome:
        break;
      case WizardStep.groupIntro:
        _set(WizardStep.welcome);
      case WizardStep.campaignsList:
        _set(WizardStep.groupIntro);
      case WizardStep.campaignConfirm:
        _candidateCampaign = null;
        _set(WizardStep.campaignsList);
      case WizardStep.groupPicked:
        _set(_pickedFrom);
      case WizardStep.reminder:
        _set(
          _reminderFromAutoPick
              ? WizardStep.groupPicked
              : WizardStep.campaignsList,
        );
      case WizardStep.newsSignup:
        _set(WizardStep.reminder);
    }
  }

  void proposeCampaign(Campaign g) {
    _candidateCampaign = g;
    _set(WizardStep.campaignConfirm);
  }

  void cancelCampaignSelection() {
    _candidateCampaign = null;
    _set(WizardStep.campaignsList);
  }

  /// The intro's "Find a campaign" choice.
  void searchForGroup() => _set(WizardStep.campaignsList);

  /// "Pick a group for me" (the intro) and Skip (the list): picks the group
  /// that most needs prayer — see [compareByPrayerNeed] — from the people
  /// groups list cached on the device, ranking every group each time since
  /// counts change as people start and stop praying. Lands on the
  /// group-picked step so the user sees which group they got. If no list can
  /// be had (offline on a first launch), carries on without a group, as
  /// skipping always did.
  Future<void> skipCampaign() async {
    if (_autoSelectingGroup) return;
    _candidateCampaign = null;
    _pickedFrom = _step;
    // Already continued with a pick and come back: show that group again
    // rather than re-ranking into a different one.
    final kept = _pickedGroup;
    if (kept != null && kept.slug == _subscribedPickSlug) {
      _set(WizardStep.groupPicked);
      return;
    }
    _offeredSlugs.clear();
    final picked = await _pickNext();
    if (_disposed) return;
    if (picked) {
      _set(WizardStep.groupPicked);
    } else {
      _reminderFromAutoPick = false;
      _set(WizardStep.reminder);
    }
  }

  /// The group-picked step's "Pick another group": the next group down the
  /// same ranking that hasn't been offered yet, re-ranked from the current
  /// cached list.
  Future<void> rerollPickedGroup() async {
    if (_autoSelectingGroup) return;
    await _pickNext();
  }

  /// "Continue with this group": follows the picked group and moves on to
  /// reminders.
  Future<void> continueWithPickedGroup() async {
    final g = _pickedGroup;
    if (g == null) return;
    await _subscribe(g);
    if (_disposed) return;
    _reminderFromAutoPick = true;
    _set(WizardStep.reminder);
  }

  /// The confirm step's Continue: follows the candidate group and moves on to
  /// reminders.
  Future<void> confirmCandidateCampaign() async {
    final g = _candidateCampaign;
    if (g == null) return;
    await _subscribe(g);
    if (_disposed) return;
    next();
  }

  /// Follows [g], first dropping a different group this wizard subscribed to
  /// earlier — along with any reminders the user set for it on the reminder
  /// step — so going back and choosing again replaces the first choice.
  Future<void> _subscribe(Campaign g) async {
    final previous = _subscribedPickSlug;
    if (previous != null && previous != g.slug) {
      await removeCampaignAndReminders(previous);
      _subscribedPickSlug = null;
    }
    final added = await addCampaign(
      SubscribedCampaign(slug: g.slug, name: g.name, imageUrl: g.imageUrl),
    );
    // Only a group this wizard added is the wizard's to swap out later; one
    // the user already followed stays followed.
    if (added) _subscribedPickSlug = g.slug;
  }

  /// Picks the neediest group not yet offered (nor already followed) into
  /// [pickedGroup]. Once every group has been offered, starts again from the
  /// top. Returns false when there's no list to pick from.
  Future<bool> _pickNext() async {
    _autoSelectingGroup = true;
    notifyListeners();
    var picked = false;
    try {
      final lang = localeController.value.languageCode;
      final groups = await fetchCampaigns(lang: lang);
      final followed = campaignsController.value;
      final candidates = rankByPrayerNeed(
        groups.where(
          (g) => !followed.contains(g.slug) || g.slug == _subscribedPickSlug,
        ),
      );
      var next = candidates
          .where((g) => !_offeredSlugs.contains(g.slug))
          .firstOrNull;
      if (next == null && candidates.isNotEmpty) {
        _offeredSlugs.clear();
        next = candidates.firstWhere(
          (g) => g.slug != _pickedGroup?.slug,
          orElse: () => candidates.first,
        );
      }
      if (next != null) {
        _pickedGroup = next;
        _offeredSlugs.add(next.slug);
        picked = true;
      }
    } catch (e, s) {
      developer.log(
        'auto-pick campaign failed',
        name: 'wizard_controller',
        error: e,
        stackTrace: s,
      );
      reportError(e, s, reason: 'auto-pick campaign failed');
    }
    if (!_disposed) {
      _autoSelectingGroup = false;
      notifyListeners();
    }
    return picked;
  }

  /// Performs the signup for the news-signup step: the campaign prayer
  /// subscription (best-effort) plus the news/email signup. Does NOT complete the
  /// wizard — the step shows the "check your email" confirmation first, then the
  /// user taps Finish ([complete]). Rethrows a news-signup failure so the step can
  /// surface it inline and keep the Sign up button available for a retry.
  Future<void> signUp({required NewsSignupData newsSignup}) async {
    await _submitCampaignSignup(newsSignup);
    await submitNewsSignup(newsSignup);
  }

  /// Skips the news-signup step: still registers the selected campaign
  /// (best-effort) but sends no email, then completes the wizard.
  Future<void> skip(BuildContext context) async {
    await _submitCampaignSignup(null);
    if (context.mounted) await complete(context);
  }

  /// Finishes onboarding and routes to home. Called by the Finish button once the
  /// user has signed up, and by [skip].
  Future<void> complete(BuildContext context) async {
    await markWizardCompleted();
    if (context.mounted) context.go('/home');
  }

  /// Registers the selected campaign's prayer subscription. There is no
  /// server yet, so the subscription only lives on the device (see
  /// `subscribed_campaigns_controller.dart`); this is where the call goes when
  /// the data layer is designed.
  Future<void> _submitCampaignSignup(NewsSignupData? newsSignup) async {
    final slug = activeCampaign?.slug;
    if (slug == null || slug.isEmpty) return;
    developer.log(
      'campaign signup for $slug kept on the device (no server yet)',
      name: 'wizard_controller',
    );
  }

  void _set(WizardStep step) {
    if (_step == step) return;
    _step = step;
    notifyListeners();
  }
}
