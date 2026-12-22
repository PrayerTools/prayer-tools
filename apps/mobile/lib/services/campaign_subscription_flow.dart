import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../components/misc/remove_campaign_modal.dart';
import '../components/reminders/exact_alarm_permission_prompt.dart';
import '../components/reminders/prayer_time_sheet.dart';
import '../components/signup/signed_up_sheet.dart';
import '../models/campaign.dart';
import '../models/prayer_time.dart';
import '../strings/app_strings.dart';
import '../state/app_state.dart';
import 'reminders_notifications.dart';
import '../components/misc/notice.dart';
import '../components/reminders/add_to_calendar_button.dart';

/// Signs the user up to a campaign: the prayer-time sheet, whose Save follows
/// the campaign with the times chosen. Every route into a new campaign (the
/// browse list, a campaign's details page, an `/app/<slug>` share link) comes
/// here, so each follow has a prayer time on the server, as a web sign-up
/// does. A campaign that has ended takes no sign-ups.
///
/// Ends by saying they are signed up, unless [confirm] is false because the
/// caller does that itself.
///
/// Returns true when the user follows [campaign] by the time it finishes.
Future<bool> addCampaignFlow(
  BuildContext context,
  Campaign campaign, {
  bool confirm = true,
}) async {
  if (app.campaigns.value.contains(campaign.slug)) return false;
  if (campaign.state == CampaignState.ended) return false;
  final added = await showPrayerTimeSheet(
    context,
    campaignKey: campaign.slug,
    follow: campaign,
  );
  if (added && confirm && context.mounted) {
    await showSignedUpSheet(context, campaign.slug);
  }
  return added;
}

/// Saves the prayer times from the form: follows [follow] first when given,
/// then adds [times], or saves the one time being edited, then sends the
/// sign-up's [details] for a person who gave them. Asks for
/// notification permission when a time reminds, and says so when it is
/// refused; after a sign-up, [showSignedUpSheet] says it.
///
/// Returns whether to nudge for exact alarms (the person's first reminder).
Future<bool> savePrayerTimes(
  BuildContext context,
  List<PrayerTime> times, {
  Campaign? follow,
  Map<String, dynamic>? details,
  bool editing = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = AppStrings.of(context);
  // Not with the app's notifications switched off: nothing would appear.
  final reminds = app.notifications.on.value && times.any((t) => t.reminds);
  // Before saving: is this the person's very first reminder?
  final wasFirstReminder = !app.prayerTimes.value.any((t) => t.reminds);
  final granted = !reminds || await ensureNotificationPermission();
  if (reminds) notificationsBlocked.value = !granted;
  if (follow != null && await app.campaigns.follow(follow)) {
    unawaited(app.content.storeAhead());
  }
  if (editing) {
    final saved = times.single;
    await app.prayerTimes.update(saved);
    // "Add to calendar" waits while the form has changes; now it is saved,
    // the notice offers it with the new time.
    showNotice(
      messenger,
      l.prayerTimeSaved,
      kind: NoticeKind.success,
      actionLabel: l.addToCalendar,
      onAction: () => unawaited(
        addPrayerTimeToCalendar(
          messenger,
          l,
          saved,
          campaignName:
              app.campaigns.value.bySlug(saved.campaignKey)?.name ?? '',
        ),
      ),
    );
  } else {
    for (final t in times) {
      await app.prayerTimes.add(t);
    }
  }
  if (follow != null && details != null) {
    await app.sendSignupDetails(follow.slug, details);
  }
  if (!granted && follow == null) {
    showNotice(
      messenger,
      l.notificationsDisabledStatus,
      kind: NoticeKind.warning,
    );
  }
  return reminds &&
      await shouldPromptExactAlarms(
        wasFirstReminder: wasFirstReminder,
        notificationsGranted: granted,
      );
}

/// Deletes a prayer time. A followed campaign always has one, so deleting
/// its last asks whether to stop praying for the campaign instead; saying no
/// keeps the time. Returns true when something was deleted.
Future<bool> deletePrayerTimeFlow(BuildContext context, PrayerTime t) async {
  if (app.prayerTimes.forCampaign(t.campaignKey).length > 1) {
    await app.prayerTimes.remove(t.id);
    return true;
  }
  return removeCampaignFlow(context, slug: t.campaignKey, lastTime: true);
}

/// Stops praying for a campaign, after confirming and naming the prayer
/// times that go with it. [lastTime] says it was asked for by deleting the
/// campaign's last prayer time. Returns true when the user went through with
/// it.
Future<bool> removeCampaignFlow(
  BuildContext context, {
  required String slug,
  bool lastTime = false,
}) async {
  final group = app.campaigns.value.bySlug(slug);
  if (group == null) return false;

  final confirmed = await showRemoveCampaignModal(
    context,
    name: group.name,
    prayerTimeCount: app.prayerTimes.forCampaign(slug).length,
    lastTime: lastTime,
  );
  if (!confirmed) return false;

  await removeCampaignAndPrayerTimes(slug);
  return true;
}

/// Leaves a campaign and keeps its history: clears an ended campaign from
/// Home, and leaves an ongoing one whose prayer times have run out. Unlike
/// [removeCampaignAndPrayerTimes] it leaves the campaign on the server
/// rather than deleting its prayer times there, so the campaign and what was
/// prayed in it stay among the past campaigns. A campaign whose server id
/// the phone hasn't learned yet can only be removed.
Future<void> leaveCampaignKeepingHistory(String slug) async {
  final group = app.campaigns.value.bySlug(slug);
  if (group == null) return;
  if (group.campaignId == null) {
    await removeCampaignAndPrayerTimes(slug);
    return;
  }
  // Prayer times first, as when removing: no reminder outlives its campaign.
  await app.prayerTimes.forgetForCampaign(slug);
  await app.campaigns.unfollow(slug, keepHistory: true);
  // Sends the leave and pulls the past campaigns it adds to.
  unawaited(app.resumed());
}

/// The cascade behind leaving a campaign: drop its prayer times (which
/// reschedules notifications), then stop following it. Prayer times go first
/// so a failure leaves the user with a campaign they can still see rather
/// than alarms for one they cannot.
Future<void> removeCampaignAndPrayerTimes(String slug) async {
  if (!app.campaigns.value.contains(slug)) return;
  await app.prayerTimes.removeForCampaign(slug);
  await app.campaigns.unfollow(slug);
}

/// An ongoing campaign's prayer times have run out: opens the prayer-time
/// sheet to sign up for more. Returns true when one was saved.
Future<bool> signUpForMoreFlow(BuildContext context, String slug) =>
    showPrayerTimeSheet(context, campaignKey: slug);

/// An ongoing campaign's prayer times have run out and the person chose to
/// leave it: leaves it, keeping its history, and says so.
Future<void> leaveRanOutCampaignFlow(BuildContext context, String slug) async {
  final messenger = ScaffoldMessenger.of(context);
  final name = app.campaigns.value.bySlug(slug)?.name;
  final l = AppStrings.of(context);
  await leaveCampaignKeepingHistory(slug);
  if (name != null) showNotice(messenger, l.leftCampaign(name));
}
