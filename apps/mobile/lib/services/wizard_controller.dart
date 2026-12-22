import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../models/campaign.dart';
import 'app_log.dart';
import 'campaigns_service.dart';
import 'referral_controller.dart';
import '../state/app_state.dart';
import 'wizard_completion_controller.dart';

enum WizardStep { welcome, campaignsList, campaignConfirm, prayerTime, details }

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

  // The campaign confirmed for the prayer-time step. Nothing is followed
  // until that step's Save, so going back and choosing another leaves nothing
  // behind.
  Campaign? _chosenCampaign;

  // Set in dispose() so async resolution continuations don't touch a disposed
  // notifier (notifyListeners() after dispose throws).
  bool _disposed = false;

  WizardStep get step => _step;
  Campaign? get candidateCampaign => _candidateCampaign;
  Campaign? get chosenCampaign => _chosenCampaign;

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
  /// later prayer-time step is left alone so we don't yank the user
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
        lang: app.language.code.value,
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

  /// How many dots [progressIndex] counts along.
  static const int progressCount = 4;

  /// Maps the steps onto [progressCount] progress dots — both "choose a
  /// campaign" steps (list, confirm) share the second dot.
  int get progressIndex {
    switch (_step) {
      case WizardStep.welcome:
        return 0;
      case WizardStep.campaignsList:
      case WizardStep.campaignConfirm:
        return 1;
      case WizardStep.prayerTime:
        return 2;
      case WizardStep.details:
        return 3;
    }
  }

  bool get canGoBack => _step != WizardStep.welcome;

  void back() {
    switch (_step) {
      case WizardStep.welcome:
        break;
      case WizardStep.campaignsList:
        _set(WizardStep.welcome);
      case WizardStep.campaignConfirm:
        _candidateCampaign = null;
        _set(WizardStep.campaignsList);
      case WizardStep.prayerTime:
        _chosenCampaign = null;
        _set(WizardStep.campaignsList);
      case WizardStep.details:
        _set(WizardStep.prayerTime);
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

  /// The confirm step's Continue: moves on to choosing a prayer time for the
  /// candidate. A campaign already followed has one, so onboarding ends.
  void confirmCandidateCampaign(BuildContext context) {
    final g = _candidateCampaign;
    if (g == null) return;
    _candidateCampaign = null;
    if (app.campaigns.value.contains(g.slug)) {
      complete(context);
      return;
    }
    _chosenCampaign = g;
    _set(WizardStep.prayerTime);
  }

  /// The prayer-time step's Continue: on to who the person is.
  void timesChosen() => _set(WizardStep.details);

  /// Finishes onboarding and routes to home: the list's Skip, the
  /// details step's Sign up or Skip, and a sign-up made from a campaign's details
  /// page all end here. The device registers now and sends what the person
  /// chose during onboarding (decision D4). Home then says they are signed up
  /// to [signedUpTo], the campaign they signed up to, if any.
  Future<void> complete(BuildContext context, {String? signedUpTo}) async {
    signedUpInWizard = signedUpTo;
    await markWizardCompleted();
    unawaited(app.onboardingEnded());
    if (context.mounted) context.go('/home');
  }

  void _set(WizardStep step) {
    if (_step == step) return;
    _step = step;
    notifyListeners();
  }
}
