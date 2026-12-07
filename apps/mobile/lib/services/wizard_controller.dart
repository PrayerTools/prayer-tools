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
import 'referral_controller.dart';
import 'subscribed_campaigns_controller.dart';
import 'wizard_completion_controller.dart';

enum WizardStep {
  welcome,
  campaignsList,
  campaignConfirm,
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

  // The campaign this wizard subscribed the user to (one they confirmed from
  // the list), so it can be swapped out if they come back and choose another
  // rather than ending up following both. Null when the campaign they chose
  // was already followed before the wizard.
  String? _subscribedPickSlug;

  // Set in dispose() so async resolution continuations don't touch a disposed
  // notifier (notifyListeners() after dispose throws).
  bool _disposed = false;

  WizardStep get step => _step;
  Campaign? get candidateCampaign => _candidateCampaign;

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
      debugPrint('[deferred] welcome: no referred slug — showing campaigns');
      _resolvingReferral = false;
      _set(WizardStep.campaignsList);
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
    if (_step != WizardStep.campaignsList &&
        _step != WizardStep.campaignConfirm) {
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
      _candidateCampaign = detail.campaign;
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

  /// Maps the 5-state machine onto 4 progress dots — both "choose a
  /// campaign" steps (list, confirm) share the second dot.
  int get progressIndex {
    switch (_step) {
      case WizardStep.welcome:
        return 0;
      case WizardStep.campaignsList:
      case WizardStep.campaignConfirm:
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
        _set(WizardStep.campaignsList);
      case WizardStep.campaignsList:
        _set(WizardStep.reminder);
      case WizardStep.campaignConfirm:
        _candidateCampaign = null;
        _set(WizardStep.reminder);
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
      case WizardStep.campaignsList:
        _set(WizardStep.welcome);
      case WizardStep.campaignConfirm:
        _candidateCampaign = null;
        _set(WizardStep.campaignsList);
      case WizardStep.reminder:
        _set(WizardStep.campaignsList);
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

  /// The list's Skip: carries on to reminders without choosing a campaign.
  void skipCampaign() {
    _candidateCampaign = null;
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
