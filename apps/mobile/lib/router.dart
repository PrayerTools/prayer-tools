import 'build_env.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_shell.dart';
import 'components/nav/root_pop_scope.dart';
import 'components/nav/sheet_page.dart';
import 'components/prayer_content/prayer_calendar_sheet.dart';
import 'components/prayer_content/prayer_day_list_sheet.dart';
import 'components/nav/swipeable_branch_container.dart';
import 'data/sample/sample_state.dart';
import 'screens/debug_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notification_permission_settings_screen.dart';
import 'screens/past_campaigns_screen.dart';
import 'screens/account_screen.dart';
import 'screens/campaign_details_screen.dart';
import 'screens/campaign_prayer_screen.dart';
import 'screens/campaigns_screen.dart';
import 'screens/pray_deep_link_screen.dart';
import 'screens/pray_screen.dart';
import 'screens/prayer_times_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wizard_screen.dart';
import 'services/haptic_route_observer.dart';
import 'services/open_external.dart';
import 'services/pray_override_controller.dart';
import 'services/referral_controller.dart';
import 'services/site_links.dart';
import 'services/wizard_completion_controller.dart';
import 'state/app_state.dart';

/// The bottom-nav tabs, in branch order.
enum AppRoute { home, pray, campaigns }

/// Matches `/<slug>/prayer` and `/<slug>/prayer/<date>`, where links to a
/// site's prayer pages open.
final RegExp _prayDeepLinkPath = RegExp(r'^/[^/]+/prayer(/[^/]+)?$');

/// Shared redirect for the prayer deep-link routes. An onboarded user is sent
/// to the Pray tab with the group stashed as a one-visit override; a
/// pre-onboarding user falls through to the standalone [PrayDeepLinkScreen].
String? _prayDeepLinkRedirect(BuildContext context, GoRouterState state) {
  final slug = state.pathParameters['slug'] ?? '';
  if (slug.isEmpty) return '/home';
  if (!wizardCompletedController.value) return null;
  final date = DateTime.tryParse(state.pathParameters['date'] ?? '');
  setPrayOverride(slug, date);
  return '/pray';
}

/// Where an https link to one of our sites goes: the campaign or prayer page
/// it points at, else the browser, with the app left on Home.
Future<String> _serverLinkRedirect(Uri uri) async {
  final link = parseSiteLink(uri, app.config);
  final location = link == null ? null : await locationOf(link);
  if (location != null) return location;
  await openExternal(uri.replace(scheme: app.config.scheme).toString());
  return '/home';
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Whether [uri] is the Pray tab — on it, or choosing a day for it from the
/// calendar or the day list over it. The tab's prayer session and a deep
/// link's override both last while either is open: picking a day is still
/// praying here.
bool isPrayTabLocation(Uri uri) =>
    uri.path == '/pray' ||
    ((uri.path == '/calendar' || uri.path == '/days') &&
        uri.queryParameters['from'] == 'pray');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  // Gives each page change a light haptic tick.
  observers: [HapticRouteObserver()],
  refreshListenable: wizardCompletedController,
  redirect: (context, state) {
    if (isServerLink(state.uri, app.config)) {
      return _serverLinkRedirect(state.uri);
    }
    // "Pray on the app" deep links (/app/<slug>) are resolved by their own route
    // redirect below — let them through so the "force wizard" guard doesn't eat them.
    if (state.uri.path.startsWith('/app/')) return null;
    final atWizard = state.matchedLocation == '/wizard';
    final atCampaignDetails = state.matchedLocation.startsWith('/campaigns/');
    // Let `/<slug>/prayer` deep links reach their own route so a pre-onboarding
    // visitor can see the prayer content before being routed into the wizard.
    final atPrayDeepLink = _prayDeepLinkPath.hasMatch(state.uri.path);
    // The dev screens open whether or not onboarding is done, so styles can
    // be checked from a fresh install.
    // How the phone reminds, opened from a prayer time form, which the
    // wizard shows too; back returns to the same wizard step.
    final atNotificationSettings = state.uri.path == '/notifications';
    final atDevScreen =
        showDevTools &&
        (state.uri.path.startsWith('/gallery') ||
            state.uri.path.startsWith('/debug'));
    if (!wizardCompletedController.value &&
        !atWizard &&
        !atCampaignDetails &&
        !atPrayDeepLink &&
        !atNotificationSettings &&
        !atDevScreen) {
      return '/wizard';
    }
    if (wizardCompletedController.value && atWizard) return '/home';
    return null;
  },
  routes: [
    StatefulShellRoute(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      // Tabs sit side by side so they can be swiped between, rather than in
      // go_router's default IndexedStack.
      navigatorContainerBuilder: (context, navigationShell, children) =>
          SwipeableBranchContainer(
            navigationShell: navigationShell,
            children: children,
          ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: AppRoute.home.name,
              path: '/home',
              builder: (_, _) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          // Built at launch rather than on first visit, so the tab has
          // loaded by the time it is opened — see SwipeableBranchContainer.
          preload: true,
          routes: [
            GoRoute(
              name: AppRoute.pray.name,
              path: '/pray',
              builder: (_, _) => const PrayScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          // Built at launch rather than on first visit, so the tab has
          // loaded by the time it is opened — see SwipeableBranchContainer.
          preload: true,
          routes: [
            GoRoute(
              name: AppRoute.campaigns.name,
              path: '/campaigns',
              builder: (_, _) => const CampaignsScreen(),
            ),
          ],
        ),
      ],
    ),
    // A campaign's page, from a link to its site (see [_serverLinkRedirect])
    // or the custom scheme.
    // Branches to onboarding (stashing the slug for auto-select) or straight to the
    // campaign's details, depending on whether the wizard has been completed.
    GoRoute(
      name: 'app-deep-link',
      path: '/app/:slug',
      redirect: (context, state) {
        final slug = state.pathParameters['slug'] ?? '';
        if (slug.isEmpty) return '/home';
        if (wizardCompletedController.value) {
          return '/campaigns/$slug';
        }
        // Stash for the wizard to auto-select, then drop into onboarding.
        setReferredCampaign(slug);
        return '/wizard';
      },
    ),
    // A campaign's prayer, from a link to its site or the custom scheme. Onboarded users are redirected onto the Pray tab with a one-visit
    // override; pre-onboarding users get the standalone screen + wizard CTA.
    GoRoute(
      name: 'pray-deep-link',
      path: '/:slug/prayer',
      parentNavigatorKey: _rootNavigatorKey,
      redirect: _prayDeepLinkRedirect,
      builder: (_, state) => RootPopScope(
        child: PrayDeepLinkScreen(slug: state.pathParameters['slug']!),
      ),
      routes: [
        GoRoute(
          name: 'pray-deep-link-dated',
          path: ':date',
          parentNavigatorKey: _rootNavigatorKey,
          redirect: _prayDeepLinkRedirect,
          builder: (_, state) => RootPopScope(
            child: PrayDeepLinkScreen(
              slug: state.pathParameters['slug']!,
              date: DateTime.tryParse(state.pathParameters['date'] ?? ''),
            ),
          ),
        ),
      ],
    ),
    // The calendar for picking a day's prayer, from the Pray tab or a
    // standalone prayer screen. A sheet, like a campaign's details; pops with the picked day.
    GoRoute(
      name: 'prayer-calendar',
      path: '/calendar',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, state) {
        final extra = state.extra;
        final today = DateTime.now();
        return SheetPage<DateTime>(
          key: state.pageKey,
          name: state.name,
          child: RootPopScope(
            child: PrayerCalendarScreen(
              // Opened cold, with nothing to say which days, it offers the
              // last year up to today.
              args: extra is PrayerCalendarArgs
                  ? extra
                  : PrayerCalendarArgs(
                      selected: today,
                      firstDay: today.subtract(const Duration(days: 365)),
                      lastDay: today,
                    ),
            ),
          ),
        );
      },
    ),
    // The days of a personal-start campaign, to pick one to pray; the
    // calendar's counterpart. Pops with the picked day.
    GoRoute(
      name: 'prayer-days',
      path: '/days',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, state) {
        final extra = state.extra;
        return SheetPage<int>(
          key: state.pageKey,
          name: state.name,
          child: RootPopScope(
            child: PrayerDayListScreen(
              // Opened cold, with nothing to say which days: day 1.
              args: extra is PrayerDayListArgs
                  ? extra
                  : const PrayerDayListArgs(selected: 1, latest: 1, prayed: 0),
            ),
          ),
        );
      },
    ),
    GoRoute(
      name: 'campaign-details',
      path: '/campaigns/:slug',
      parentNavigatorKey: _rootNavigatorKey,
      // A sheet over wherever it was opened from, dismissed by dragging it
      // down or by its close button.
      pageBuilder: (_, state) {
        final extra = state.extra;
        final fromWizard = extra is Map && extra['fromWizard'] == true;
        final story = extra is Map && extra['story'] == true;
        return SheetPage<Object?>(
          key: state.pageKey,
          name: state.name,
          child: RootPopScope(
            child: CampaignDetailsScreen(
              // A deep-linked sheet swapped for another campaign's keeps its
              // route; the key gives that campaign a fresh screen.
              key: ValueKey(state.pathParameters['slug']),
              slug: state.pathParameters['slug'],
              fromWizard: fromWizard,
              toStory: story,
            ),
          ),
        );
      },
    ),
    // A campaign's prayer pushed on top of whatever opened it, such as the
    // campaign's details page.
    GoRoute(
      name: 'campaign-prayer',
      path: '/campaigns/:slug/pray',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (_, state) {
        final extra = state.extra;
        final name = extra is Map ? extra['name'] as String? : null;
        final date = extra is Map ? extra['date'] as DateTime? : null;
        return CampaignPrayerScreen(
          slug: state.pathParameters['slug']!,
          name: name ?? '',
          initialDate: date,
        );
      },
    ),
    // The notification settings on their own, without Settings beneath:
    // the prayer time forms open them, in the wizard as well as after it.
    GoRoute(
      name: 'notifications',
      path: '/notifications',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (_, _) =>
          const RootPopScope(child: NotificationPermissionSettingsScreen()),
    ),
    GoRoute(
      name: 'settings',
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (_, _) => const RootPopScope(child: SettingsScreen()),
      routes: [
        GoRoute(
          name: 'settings-account',
          path: 'account',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const RootPopScope(child: AccountScreen()),
        ),
        GoRoute(
          name: 'settings-past-campaigns',
          path: 'past-campaigns',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const RootPopScope(child: PastCampaignsScreen()),
        ),
        GoRoute(
          name: 'settings-notifications',
          path: 'notifications',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) =>
              const RootPopScope(child: NotificationPermissionSettingsScreen()),
        ),
      ],
    ),
    // The person's prayer times, by campaign. Opens from Settings, the home
    // screen and a campaign's details page. Pushed above the tabs like
    // Settings, so back returns to wherever it was opened from.
    GoRoute(
      name: 'prayerTimes',
      path: '/prayer-times',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (_, _) => const RootPopScope(child: PrayerTimesScreen()),
    ),
    // Dev-only screens. The Debug button that opens /debug is already hidden in
    // release (see TopNavBar), but the routes themselves were still reachable by
    // any `prayertools:///debug` or `prayertools:///gallery` link. showDevTools
    // is a compile-time constant, so production builds drop these screens.
    if (showDevTools) ...[
      GoRoute(
        name: 'gallery',
        path: '/gallery',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const RootPopScope(child: GalleryScreen()),
      ),
      GoRoute(
        name: 'debug',
        path: '/debug',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const RootPopScope(child: DebugScreen()),
        routes: [
          // `prayertools:///debug/skip-onboarding`: finishes onboarding with
          // two sample campaigns, then shows Home.
          GoRoute(
            name: 'debug-skip-onboarding',
            path: 'skip-onboarding',
            redirect: (_, _) async {
              await skipOnboardingWithSampleCampaigns();
              return '/home';
            },
          ),
        ],
      ),
    ],
    GoRoute(
      name: 'wizard',
      path: '/wizard',
      parentNavigatorKey: _rootNavigatorKey,
      // Stable page key so re-resolving '/wizard' (e.g. an /app/<slug> deep link
      // arriving while the user is already mid-wizard) is a Navigator no-op
      // instead of a remount — the WizardController survives and its referral
      // listener fires, preserving onboarding progress.
      pageBuilder: (_, _) =>
          const MaterialPage(key: ValueKey('wizard'), child: WizardScreen()),
    ),
  ],
);
