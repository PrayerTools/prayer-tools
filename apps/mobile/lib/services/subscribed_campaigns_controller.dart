import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The most campaigns one person may pray for at once. The cap is only
/// user-visible at the point of adding a sixth — see the swap flow in
/// `campaign_subscription_flow.dart`.
const int kMaxCampaigns = 5;

@immutable
class SubscribedCampaign {
  const SubscribedCampaign({
    required this.slug,
    required this.name,
    this.imageUrl,
    this.subscriptionId,
  });

  final String slug;
  final String name;
  final String? imageUrl;

  /// The server's `campaign_subscriptions.id` for this group, returned by
  /// anon-signup. Null until that call lands; without it we cannot unsubscribe
  /// precisely and would have to fall back to leaving the row alone.
  final int? subscriptionId;

  SubscribedCampaign copyWith({
    String? name,
    String? imageUrl,
    int? subscriptionId,
  }) => SubscribedCampaign(
    slug: slug,
    name: name ?? this.name,
    imageUrl: imageUrl ?? this.imageUrl,
    subscriptionId: subscriptionId ?? this.subscriptionId,
  );

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (subscriptionId != null) 'subscriptionId': subscriptionId,
  };

  factory SubscribedCampaign.fromJson(Map<String, dynamic> json) =>
      SubscribedCampaign(
        slug: json['slug'] as String,
        name: json['name'] as String,
        imageUrl: json['imageUrl'] as String?,
        subscriptionId: (json['subscriptionId'] as num?)?.toInt(),
      );
}

@immutable
class SubscribedCampaigns {
  const SubscribedCampaigns({required this.list, this.activeSlug});

  /// In the order they were added, oldest first — the order the home carousel
  /// renders, so a card never moves once it is on screen.
  final List<SubscribedCampaign> list;

  /// The group the Pray tab opens on: the last one the user chose to pray for,
  /// by any route. Null falls back to the first subscription.
  final String? activeSlug;

  static const empty = SubscribedCampaigns(list: <SubscribedCampaign>[]);

  bool get isEmpty => list.isEmpty;
  bool get isFull => list.length >= kMaxCampaigns;
  bool contains(String slug) => list.any((g) => g.slug == slug);

  SubscribedCampaign? bySlug(String slug) {
    for (final g in list) {
      if (g.slug == slug) return g;
    }
    return null;
  }

  /// The active group, resolved: the entry matching [activeSlug] if it is still
  /// subscribed, otherwise the first, otherwise null. Resolving here (rather
  /// than keeping activeSlug always valid) means removing the active group
  /// needs no separate fix-up.
  SubscribedCampaign? get active {
    if (list.isEmpty) return null;
    final slug = activeSlug;
    if (slug != null) {
      final match = bySlug(slug);
      if (match != null) return match;
    }
    return list.first;
  }
}

const _subscriptionsKey = 'campaign_subscriptions';
const _activeSlugKey = 'active_campaign_slug';

// The pre-multi-group keys, read once by the migration and then deleted.
const _legacySlugKey = 'selected_campaign_slug';
const _legacyNameKey = 'selected_campaign_name';
const _legacyImageUrlKey = 'selected_campaign_image_url';
const _legacySubscriptionIdKey = 'identity_subscription_id';

final ValueNotifier<SubscribedCampaigns> campaignsController =
    ValueNotifier<SubscribedCampaigns>(SubscribedCampaigns.empty);

/// Shorthand for the resolved active group — the single most-read thing here.
SubscribedCampaign? get activeCampaign => campaignsController.value.active;

Future<void> loadCampaigns() async {
  final prefs = SharedPreferencesAsync();
  final raw = await prefs.getString(_subscriptionsKey);
  if (raw == null) {
    await _migrateFromSingleSelection(prefs);
    return;
  }
  try {
    final json = jsonDecode(raw) as List<dynamic>;
    campaignsController.value = SubscribedCampaigns(
      list: [
        for (final e in json)
          SubscribedCampaign.fromJson(e as Map<String, dynamic>),
      ],
      activeSlug: await prefs.getString(_activeSlugKey),
    );
  } catch (e) {
    // A corrupt blob must not wedge startup — better to look unsubscribed than
    // to crash on every launch, and the user can re-add.
    developer.log(
      'failed to decode campaign subscriptions',
      name: 'subscribed_campaigns_controller',
      error: e,
    );
    campaignsController.value = SubscribedCampaigns.empty;
  }
}

/// One-time upgrade from the single-selection keys. The one group the user had
/// becomes their first subscription, carrying the subscription id that used to
/// live on the identity record. The legacy keys are removed so this never runs
/// twice; `identity_subscription_id` is left alone because the news-signup path
/// still writes it.
Future<void> _migrateFromSingleSelection(SharedPreferencesAsync prefs) async {
  final slug = await prefs.getString(_legacySlugKey);
  final name = await prefs.getString(_legacyNameKey);
  if (slug == null || slug.isEmpty || name == null) {
    campaignsController.value = SubscribedCampaigns.empty;
    return;
  }
  final group = SubscribedCampaign(
    slug: slug,
    name: name,
    imageUrl: await prefs.getString(_legacyImageUrlKey),
    subscriptionId: await prefs.getInt(_legacySubscriptionIdKey),
  );
  developer.log(
    'migrated single selection "$slug" to the subscription list',
    name: 'subscribed_campaigns_controller',
  );
  await _persist(SubscribedCampaigns(list: [group], activeSlug: slug));
  await prefs.remove(_legacySlugKey);
  await prefs.remove(_legacyNameKey);
  await prefs.remove(_legacyImageUrlKey);
}

Future<void> _persist(SubscribedCampaigns next) async {
  campaignsController.value = next;
  final prefs = SharedPreferencesAsync();
  await prefs.setString(
    _subscriptionsKey,
    jsonEncode(next.list.map((g) => g.toJson()).toList()),
  );
  final slug = next.activeSlug;
  if (slug == null) {
    await prefs.remove(_activeSlugKey);
  } else {
    await prefs.setString(_activeSlugKey, slug);
  }
}

/// Adds [group] and makes it active. Returns false when it is already
/// subscribed or the cap is reached — callers at the cap should offer the swap
/// flow rather than treating this as an error.
Future<bool> addCampaign(SubscribedCampaign group) async {
  final current = campaignsController.value;
  if (current.contains(group.slug) || current.isFull) return false;
  await _persist(
    SubscribedCampaigns(list: [...current.list, group], activeSlug: group.slug),
  );
  return true;
}

/// Removes the subscription. Reminders belonging to it are deleted by the
/// remove flow, not here — this file owns storage, not the cascade.
Future<void> removeCampaign(String slug) async {
  final current = campaignsController.value;
  if (!current.contains(slug)) return;
  await _persist(
    SubscribedCampaigns(
      list: [
        for (final g in current.list)
          if (g.slug != slug) g,
      ],
      // Clearing the slug when the active group goes lets `active` fall back to
      // the first remaining subscription.
      activeSlug: current.activeSlug == slug ? null : current.activeSlug,
    ),
  );
}

Future<void> setActiveCampaign(String slug) async {
  final current = campaignsController.value;
  if (current.activeSlug == slug || !current.contains(slug)) return;
  await _persist(SubscribedCampaigns(list: current.list, activeSlug: slug));
}

/// Records the server's subscription id for [slug] once anon-signup returns it.
Future<void> setCampaignSubscriptionId(String slug, int subscriptionId) async {
  final current = campaignsController.value;
  final existing = current.bySlug(slug);
  if (existing == null || existing.subscriptionId == subscriptionId) return;
  await _persist(
    SubscribedCampaigns(
      list: [
        for (final g in current.list)
          if (g.slug == slug) g.copyWith(subscriptionId: subscriptionId) else g,
      ],
      activeSlug: current.activeSlug,
    ),
  );
}

/// Brings the photos saved with the user's own groups up to date with
/// [photos] (slug, url) — what the latest fetch says each group's photo is.
///
/// A subscription keeps the photo URL it was added with, so without this a
/// group added before the server served compressed photos would load its
/// full-size original on the home card for good. Writes only when a URL
/// actually changed, so the decodes that call it on every launch cost nothing.
Future<void> refreshSubscribedPhotos(
  Iterable<(String slug, String? url)> photos,
) async {
  final current = campaignsController.value;
  if (current.isEmpty) return;
  final bySlug = {
    for (final (slug, url) in photos)
      if (url != null && url.isNotEmpty && current.contains(slug)) slug: url,
  };
  if (!current.list.any(
    (g) => bySlug[g.slug] != null && bySlug[g.slug] != g.imageUrl,
  )) {
    return;
  }
  await _persist(
    SubscribedCampaigns(
      list: [
        for (final g in current.list)
          if (bySlug[g.slug] case final url? when url != g.imageUrl)
            g.copyWith(imageUrl: url)
          else
            g,
      ],
      activeSlug: current.activeSlug,
    ),
  );
}

/// Wipes every subscription. Only the debug screen's reset uses this — the
/// user-facing path is [removeCampaign] one group at a time.
Future<void> clearCampaigns() async {
  campaignsController.value = SubscribedCampaigns.empty;
  final prefs = SharedPreferencesAsync();
  await prefs.remove(_subscriptionsKey);
  await prefs.remove(_activeSlugKey);
}
