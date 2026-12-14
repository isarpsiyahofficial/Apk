import 'dart:async';

import 'package:flutter/material.dart';
import 'package:islami_hayat/core/monetization/free_home_banner_surface.dart';
import 'package:islami_hayat/core/responsive/app_breakpoints.dart';
import 'package:islami_hayat/core/storage/secure_private_user_store.dart';
import 'package:islami_hayat/features/dhikr/presentation/dhikr_hub_page.dart';
import 'package:islami_hayat/features/dua/data/bundled_dua_library.dart';
import 'package:islami_hayat/features/dua/data/dua_user_state_repository.dart';
import 'package:islami_hayat/features/dua/presentation/dua_library_page.dart';
import 'package:islami_hayat/features/notifications/domain/daily_verse_notification_t0291.dart';
import 'package:islami_hayat/features/notifications/domain/dhikr_reminder_t0293.dart';
import 'package:islami_hayat/features/premium/domain/entitlement_state_machine.dart';
import 'package:islami_hayat/features/premium/presentation/startup_access_gate.dart';
import 'package:islami_hayat/features/profile/presentation/profile_page.dart';
import 'package:islami_hayat/features/prophets/data/prophet_content.dart';
import 'package:islami_hayat/features/prophets/data/prophet_deep_links.dart';
import 'package:islami_hayat/features/prophets/presentation/prophet_story_page.dart';
import 'package:islami_hayat/features/quran/data/quran_reading_progress_repository.dart';
import 'package:islami_hayat/features/quran/data/quran_search_repository.dart';
import 'package:islami_hayat/features/quran/presentation/quran_hub_page.dart';
import 'package:islami_hayat/features/shared/presentation/discover_page.dart';
import 'package:islami_hayat/features/today/data/daily_verse_repository.dart';
import 'package:islami_hayat/features/today/presentation/today_page.dart';
import 'package:islami_hayat/features/topic_search/presentation/local_topic_search_page.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.quranProgressRepository,
    this.dailyVerseRepository,
    this.todayNow,
    this.canEnterNewContent,
    this.entitlement = const EntitlementState.free(),
    this.freeHomeBanner,
    this.notificationTapController,
  });

  final QuranReadingProgressRepository? quranProgressRepository;
  final DailyVerseDataSource? dailyVerseRepository;
  final DateTime Function()? todayNow;

  /// Re-checks FREE reachability before moving to a different content surface.
  /// Null is used by isolated shell tests and means no monetization gate.
  final Future<bool> Function()? canEnterNewContent;

  /// Current entitlement used only to decide whether the injected home banner
  /// is eligible to be mounted. Concrete SDK lifecycle remains outside widgets.
  final EntitlementState entitlement;

  /// Filled banner widget from the concrete ad integration. Null means no-fill
  /// or not loaded and must collapse without affecting religious content.
  final Widget? freeHomeBanner;

  /// App-lifecycle notification taps are consumed here so every app-local
  /// notification route reuses the same guarded navigation as in-app actions.
  final NotificationTapControllerT0291? notificationTapController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  late final QuranReadingProgressRepository _quranProgressRepository;

  @override
  void initState() {
    super.initState();
    _quranProgressRepository = widget.quranProgressRepository ??
        QuranReadingProgressRepository(SecurePrivateUserStore());
    widget.notificationTapController?.addListener(_onNotificationTap);
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainNotificationTap());
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notificationTapController != widget.notificationTapController) {
      oldWidget.notificationTapController?.removeListener(_onNotificationTap);
      widget.notificationTapController?.addListener(_onNotificationTap);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _drainNotificationTap());
    }
  }

  @override
  void dispose() {
    widget.notificationTapController?.removeListener(_onNotificationTap);
    super.dispose();
  }

  void _onNotificationTap() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainNotificationTap());
  }

  void _drainNotificationTap() {
    if (!mounted) return;
    final payload = widget.notificationTapController?.takePendingPayload();
    if (payload == null) return;

    final quranAddress = parseNotificationQuranDeepLinkT0291(payload);
    if (quranAddress != null) {
      unawaited(_openQuranAt(quranAddress));
      return;
    }

    if (isCanonicalDhikrReminderDeepLinkT0293(payload)) {
      unawaited(_select(3));
    }
  }

  Future<bool> _guardNewContent() async {
    final guard = widget.canEnterNewContent;
    if (guard == null) return true;

    var allowed = false;
    try {
      allowed = await guard();
    } on Object {
      allowed = false;
    }
    if (!mounted) return false;
    if (allowed) return true;

    final copy = StartupAccessCopy.resolve(Localizations.localeOf(context));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copy.offlineBody)));
    return false;
  }

  Future<void> _select(int value) async {
    if (_selectedIndex == value) return;
    if (!await _guardNewContent()) return;
    if (!mounted) return;
    setState(() => _selectedIndex = value);
  }

  Future<void> _openDuas() async {
    if (!await _guardNewContent() || !mounted) return;
    final library = loadBundledDuaLibrary();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DuaLibraryPage(
          library: library,
          userStateRepository: DuaUserStateRepository(SecurePrivateUserStore()),
        ),
      ),
    );
  }

  Future<void> _openTopicSearch() async {
    if (!await _guardNewContent() || !mounted) return;
    final selected = await Navigator.of(context).push<QuranAddress>(
      MaterialPageRoute<QuranAddress>(builder: (_) => const LocalTopicSearchPage()),
    );
    if (selected != null && mounted) await _openQuranAt(selected);
  }

  Future<void> _openQuranAt(QuranAddress address) async {
    if (!await _guardNewContent()) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      final current = await _quranProgressRepository.load();
      await _quranProgressRepository.save(
        current.copyWith(surah: address.surah, ayah: address.ayah),
      );
      if (!mounted) return;
      setState(() => _selectedIndex = 1);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.quranSearchOpenFailed)),
      );
    }
  }

  Future<void> _openProphetQuranVerse(ProphetVerseReference verse) async {
    await _openQuranAt(QuranAddress(surah: verse.surah, ayah: verse.ayah));
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<bool> _openJourneyProphetQuranTarget(
    BuildContext _,
    ProphetDeepLink link,
  ) async {
    if (!link.isValid ||
        link.kind != ProphetDeepLinkKind.quranVerse ||
        link.surah == null ||
        link.ayah == null) {
      return false;
    }
    final before = await _quranProgressRepository.loadSaved();
    await _openQuranAt(QuranAddress(surah: link.surah!, ayah: link.ayah!));
    if (!mounted) return false;
    final after = await _quranProgressRepository.loadSaved();
    return after != null &&
        after.surah == link.surah &&
        after.ayah == link.ayah &&
        (before == null || before.surah != after.surah || before.ayah != after.ayah);
  }

  Future<void> _openProphetStory(String prophetId) async {
    if (!await _guardNewContent() || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProphetStoryPage(
          prophetId: prophetId,
          onOpenQuranVerse: _openProphetQuranVerse,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = <_DestinationData>[
      _DestinationData(
        id: 'today',
        icon: Icons.today_outlined,
        selectedIcon: Icons.today,
        label: l10n.navToday,
      ),
      _DestinationData(
        id: 'quran',
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book,
        label: l10n.navQuran,
      ),
      _DestinationData(
        id: 'discover',
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
        label: l10n.navDiscover,
      ),
      _DestinationData(
        id: 'dhikr',
        icon: Icons.touch_app_outlined,
        selectedIcon: Icons.touch_app,
        label: l10n.navDhikr,
      ),
      _DestinationData(
        id: 'profile',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: l10n.navProfile,
      ),
    ];

    final pages = <Widget>[
      _TodayHomeWithBanner(
        entitlement: widget.entitlement,
        banner: widget.freeHomeBanner,
        child: TodayPage(
          quranProgressRepository: _quranProgressRepository,
          dailyVerseRepository: widget.dailyVerseRepository,
          now: widget.todayNow,
          onContinueQuran: () => unawaited(_select(1)),
          onOpenDailyVerse: _openQuranAt,
          onOpenDuas: () => unawaited(_openDuas()),
          onOpenTopicSearch: () => unawaited(_openTopicSearch()),
          onOpenDhikr: () => unawaited(_select(3)),
          onOpenExplore: () => unawaited(_select(2)),
          onOpenProphetStory: (prophetId) =>
              unawaited(_openProphetStory(prophetId)),
        ),
      ),
      QuranHubPage(progressRepository: _quranProgressRepository),
      DiscoverPage(
        prophetQuranTargetOpener: _openJourneyProphetQuranTarget,
      ),
      const DhikrHubPage(),
      const ProfilePage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final useRail = AppBreakpoints.useNavigationRail(width);
        final currentPage = KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: pages[_selectedIndex],
        );

        if (!useRail) {
          return Scaffold(
            body: SafeArea(child: currentPage),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (value) => unawaited(_select(value)),
              destinations: [
                for (final item in destinations)
                  NavigationDestination(
                    key: ValueKey('nav-${item.id}'),
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: item.label,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (value) => unawaited(_select(value)),
                  labelType: width >= 1100
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.selected,
                  extended: width >= 1100,
                  groupAlignment: -0.65,
                  destinations: [
                    for (final item in destinations)
                      NavigationRailDestination(
                        icon: KeyedSubtree(
                          key: ValueKey('nav-${item.id}'),
                          child: Icon(item.icon),
                        ),
                        selectedIcon: KeyedSubtree(
                          key: ValueKey('nav-${item.id}-selected'),
                          child: Icon(item.selectedIcon),
                        ),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoints.contentMaxWidth,
                      ),
                      child: currentPage,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayHomeWithBanner extends StatelessWidget {
  const _TodayHomeWithBanner({
    required this.child,
    required this.entitlement,
    required this.banner,
  });

  final Widget child;
  final EntitlementState entitlement;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        FreeHomeBannerSurface(
          entitlement: entitlement,
          adContent: banner,
        ),
      ],
    );
  }
}

class _DestinationData {
  const _DestinationData({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
