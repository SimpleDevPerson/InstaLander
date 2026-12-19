import 'dart:async';
import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/import_snapshot.dart';
import '../models/user.dart';
import '../models/username_change.dart';
import '../providers/app_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/onboarding_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/timeline_screen.dart';
import '../screens/whitelist_screen.dart';
import '../services/ads_service.dart';
import '../services/data_service.dart';
import '../services/drive_auto_import_service.dart';
import '../services/history_service.dart';
import '../services/storage_cleanup_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_placement.dart';
import '../widgets/archive_import_mode_dialog.dart';
import '../widgets/export_artifact.dart';
import '../widgets/follower_whitelist_dialog.dart';
import '../widgets/frosted_glass_grain.dart';
import '../widgets/instagram_export_notice.dart';
import '../widgets/native_ad_card.dart';
import '../widgets/setup_panel.dart';
import '../widgets/stats_counter.dart';
import '../widgets/storage_cleanup.dart';
import '../widgets/user_card.dart';
import '../widgets/username_changes_dialog.dart';
import 'google_drive_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  bool _driveChecking = false;
  static const _driveChannel = MethodChannel(
    'com.simpledevperson.instalander/drive_sync',
  );
  int _currentIndex = 0;
  late final PageController _pageController;
  late final AnimationController _pagePopController;
  late final Animation<double> _pagePopScale;
  late final Animation<double> _pagePopOpacity;
  final Random _adRandom = Random();
  List<int> _scheduledFeedItems = const [];
  int _scheduledAdColumnCount = 0;
  int _scheduledAdUserCount = 0;

  static const _profileSpacing = 12.0;
  static const _profileAspectRatio = 1.05;
  static const _profileHorizontalPadding = 16.0;

  // Navbar constants
  static const double _navbarScale = 1.1;
  static const double navbarHeight = 64 * _navbarScale;
  static const double navbarBottomMargin = 12 * _navbarScale;
  static const double _navbarHorizontalPadding = 8 * _navbarScale;
  static const double _navbarIndicatorInset = 2 * _navbarScale;
  static final _navbarBlur = ImageFilter.blur(
    sigmaX: 12 * _navbarScale,
    sigmaY: 12 * _navbarScale,
  );

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _pagePopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 1,
    );
    _pagePopScale = _pagePopController
        .drive(CurveTween(curve: Curves.easeOutCubic))
        .drive(Tween<double>(begin: 0.95, end: 1));
    _pagePopOpacity = _pagePopController.drive(
      CurveTween(curve: const Interval(0, 0.7, curve: Curves.easeOut)),
    );
    WidgetsBinding.instance.addObserver(this);
    _driveChannel.setMethodCallHandler((call) async {
      if (call.method == 'changed' && mounted) {
        await context.read<AppProvider>().refreshImportedData();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_initialize());
      unawaited(AdsService.instance.initialize());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _driveChannel.setMethodCallHandler(null);
    _pagePopController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final app = context.read<AppProvider>();
    await app.initialize();
    if (mounted && app.recoveredStateOnStartup) {
      await context.read<ThemeProvider>().reloadPreferences();
    }
    if (mounted) {
      if ((await DriveAutoImportService.instance.settings()).enabled &&
          mounted) {
        await DriveAutoImportService.instance.requestUpdatePermission();
      }
      if (mounted) await _syncDrive();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_syncDrive());
  }

  Future<void> _syncDrive() async {
    if (!DriveAutoImportService.supported || _driveChecking || !mounted) return;
    final app = context.read<AppProvider>();
    if (app.isLoading) return;
    _driveChecking = true;
    try {
      await app.refreshImportedData();
      final result = await DriveAutoImportService.instance.run();
      if (result.imported > 0) await app.refreshImportedData();
    } catch (_) {
      // Automatic failures remain visible in Drive settings; app use continues.
    } finally {
      _driveChecking = false;
      await _checkStorage();
    }
  }

  bool _storageChecking = false;
  bool get _storagePromptVisible {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return mounted &&
        ModalRoute.of(context)?.isCurrent == true &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
  }

  Future<void> _checkStorage() async {
    if (!_storagePromptVisible || _storageChecking) {
      return;
    }
    final app = context.read<AppProvider>();
    if (app.isLoading || !app.hasData || app.shouldShowOnboarding) return;
    _storageChecking = true;
    try {
      final service = StorageCleanupService.instance;
      if (await service.automaticEnabled()) {
        if (await service.runAutomatic()) await app.refreshImportedData();
        return;
      }
      final assessment = await service.promptAssessment();
      if (assessment == null || !_storagePromptVisible || app.isLoading) {
        return;
      }
      await service.markPromptShown();
      if (mounted) await showStorageCleanupDialog(context, assessment);
    } on Exception catch (error) {
      debugPrint('Storage check deferred: $error');
    } finally {
      _storageChecking = false;
    }
  }

  Future<void> _navigateToPage(int index) async {
    if (index == _currentIndex) return;
    final pageDistance = (index - _currentIndex).abs();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // A new selection interrupts any previous pop without leaving the page faded.
    _pagePopController.value = 1;
    setState(() => _currentIndex = index);

    if (pageDistance > 1 || reduceMotion) {
      _pageController.jumpToPage(index);
      if (!reduceMotion) _pagePopController.forward(from: 0);
      return;
    }

    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _openInstagramProfile(String username) async {
    final opened = await context.read<AppProvider>().openProfile(username);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.cannotOpenProfile)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (!provider.isLoading && provider.hasData) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_checkStorage());
          });
        }
        if (provider.shouldShowOnboarding) {
          return OnboardingScreen(
            onComplete: () async {
              await provider.completeOnboarding();
              // Completing onboarding rebuilds the screen. Wait for the main
              // PageView to attach before navigating away from the old tab.
              await WidgetsBinding.instance.endOfFrame;
              if (!mounted) return;
              if (!provider.hasData && _currentIndex != 0) {
                await _navigateToPage(0);
              }
            },
          );
        }

        final isSamsung = context.watch<ThemeProvider>().isSamsungTheme;
        final bottomSafePadding = MediaQuery.paddingOf(context).bottom;

        return PopScope<Object?>(
          canPop: _currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _currentIndex != 0) {
              _navigateToPage(0);
            }
          },
          child: Scaffold(
            backgroundColor: AppTheme.getBgColor(context),
            body: Stack(
              children: [
                FadeTransition(
                  opacity: _pagePopOpacity,
                  child: ScaleTransition(
                    key: const ValueKey('page-pop-in'),
                    scale: _pagePopScale,
                    child: _buildPageView(context, provider),
                  ),
                ),
                if (isSamsung)
                  _buildSamsungBottomNavBar(context, bottomSafePadding),
              ],
            ),
            bottomNavigationBar: isSamsung
                ? null
                : _buildMaterialNavigationBar(),
          ),
        );
      },
    );
  }

  Widget _buildPageView(BuildContext context, AppProvider provider) {
    return PageView(
      controller: _pageController,
      onPageChanged: (index) {
        if (_currentIndex != index) {
          setState(() => _currentIndex = index);
        }
      },
      children: [
        _buildReportScreen(context, provider),
        const TimelineScreen(),
        const WhitelistScreen(),
        const SettingsScreen(),
      ],
    );
  }

  Widget _buildMaterialNavigationBar() {
    return NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: _navigateToPage,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.analytics_outlined),
          selectedIcon: const Icon(Icons.analytics),
          label: context.l10n.report,
        ),
        NavigationDestination(
          icon: const Icon(Icons.timeline_outlined),
          selectedIcon: const Icon(Icons.timeline),
          label: context.l10n.timeline,
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_outline),
          selectedIcon: const Icon(Icons.favorite),
          label: context.l10n.whitelist,
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings),
          label: context.l10n.settings,
        ),
      ],
    );
  }

  Widget _buildSamsungBottomNavBar(
    BuildContext context,
    double bottomSafePadding,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    final totalHeight = navbarHeight + navbarBottomMargin + bottomSafePadding;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: totalHeight,
      child: Center(
        child: SizedBox(
          width: _getSamsungNavbarWidth(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(navbarHeight / 2),
                child: BackdropFilter(
                  filter: _navbarBlur,
                  child: Container(
                    height: navbarHeight,
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(navbarHeight / 2),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.2),
                          blurRadius: 30 * _navbarScale,
                          offset: const Offset(0, 8 * _navbarScale),
                          spreadRadius: -4 * _navbarScale,
                        ),
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.1),
                          blurRadius: 10 * _navbarScale,
                          offset: const Offset(0, 2 * _navbarScale),
                        ),
                      ],
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.4,
                        ),
                        width: 0.5 * _navbarScale,
                      ),
                    ),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOutCubic,
                          left: _getSamsungIndicatorLeft(context),
                          top: _navbarIndicatorInset,
                          bottom: _navbarIndicatorInset,
                          width: _getIndicatorWidth(context),
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(
                                (navbarHeight - 2 * _navbarIndicatorInset) / 2,
                              ),
                            ),
                          ),
                        ),
                        const Positioned.fill(child: FrostedGlassGrain()),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _navbarHorizontalPadding,
                          ),
                          child: Row(
                            children: [
                              _buildNavIcon(
                                context,
                                0,
                                Icons.analytics_outlined,
                                Icons.analytics,
                              ),
                              _buildNavIcon(
                                context,
                                1,
                                Icons.timeline_outlined,
                                Icons.timeline,
                              ),
                              _buildNavIcon(
                                context,
                                2,
                                Icons.favorite_outline,
                                Icons.favorite,
                              ),
                              _buildNavIcon(
                                context,
                                3,
                                Icons.settings_outlined,
                                Icons.settings,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: navbarBottomMargin),
              if (bottomSafePadding > 0) SizedBox(height: bottomSafePadding),
            ],
          ),
        ),
      ),
    );
  }

  double _getSamsungNavbarWidth(BuildContext context) {
    final availableWidth = MediaQuery.of(context).size.width - 4 * _navbarScale;
    return availableWidth.clamp(0.0, 264 * _navbarScale).toDouble();
  }

  // Center the indicator in one of the four destinations.
  double _getSamsungIndicatorLeft(BuildContext context) {
    final navbarWidth = _getSamsungNavbarWidth(context);
    final indicatorWidth = _getIndicatorWidth(context);
    final slotWidth = max(0.0, navbarWidth - 2 * _navbarHorizontalPadding) / 4;
    final centerX =
        _navbarHorizontalPadding + (_currentIndex + 0.5) * slotWidth;
    return centerX - (indicatorWidth / 2);
  }

  double _getIndicatorWidth(BuildContext context) => max(
    0.0,
    _getSamsungNavbarWidth(context) / 4 +
        1.5 * _navbarHorizontalPadding -
        2 * _navbarIndicatorInset,
  );

  // Four equal tap targets inside the bar's horizontal padding.
  Widget _buildNavIcon(
    BuildContext context,
    int index,
    IconData icon,
    IconData selectedIcon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = _currentIndex == index;

    final tapWidth =
        max(
          0.0,
          _getSamsungNavbarWidth(context) - 2 * _navbarHorizontalPadding,
        ) /
        4;
    const double indicatorHeight = navbarHeight - 2 * _navbarIndicatorInset;
    const double indicatorRadius = indicatorHeight / 2;

    return Expanded(
      child: Center(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(indicatorRadius),
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            onTap: () => _navigateToPage(index),
            borderRadius: BorderRadius.circular(indicatorRadius),
            // Keep adjacent tap targets separate when the indicator is wider.
            child: SizedBox(
              width: tapWidth,
              height: indicatorHeight,
              child: Center(
                child: Icon(
                  isSelected ? selectedIcon : icon,
                  color: isSelected
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                  size: 28 * _navbarScale,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ... rest of the existing methods (unchanged)
  Widget _buildReportScreen(BuildContext context, AppProvider provider) {
    return SafeArea(
      child: Column(
        children: [
          _buildAppBar(context, provider),
          Expanded(child: _buildContent(context, provider)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AppProvider provider) {
    return Container(
      key: const Key('main-title-header'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: provider.hasData
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          _buildAppIcon(context),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: provider.hasData
                  ? Alignment.centerLeft
                  : Alignment.center,
              child: Text.rich(
                TextSpan(
                  children: provider.hasData
                      ? [
                          TextSpan(text: context.l10n.reportTitlePrefix),
                          TextSpan(
                            text: context.l10n.reportTitleEmphasis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: context.l10n.reportTitleSuffix),
                        ]
                      : const [TextSpan(text: 'InstaLander')],
                ),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 34,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppIcon(BuildContext context) {
    const size = 64.0;
    return Image.asset(
      'assets/images/app_logo_transparent.png',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      fit: BoxFit.contain,
    );
  }

  Widget _buildContent(BuildContext context, AppProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null) {
      return _buildErrorState(context, provider);
    }
    if (provider.hasPartialData) {
      return _buildMissingFileState(context, provider);
    }
    if (!provider.hasData) {
      return _buildSetupState(context, provider);
    }
    return _buildMainContent(context, provider);
  }

  Widget _buildErrorState(BuildContext context, AppProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.instagramRed,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.error,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getSubTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => provider.initialize(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupState(BuildContext context, AppProvider provider) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          for (final profile in _debugPossibleDeletions(provider))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildPossibleDeletionCard(context, profile),
            ),
          SetupPanel(
            onShowGuide: () => _openExportGuide(context),
            onLoadJson: () => _pickAndLoadFiles(provider),
            onLoadArchive: () => _pickAndLoadArchive(provider),
            onLoadDrive: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const GoogleDriveScreen(),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMissingFileState(BuildContext context, AppProvider provider) {
    final missingFollowers = !provider.hasFollowersFile;
    final missingLabel = missingFollowers
        ? context.l10n.followersFileLabel
        : context.l10n.followingFileLabel;
    final missingFileName = missingFollowers
        ? 'followers_*.json'
        : 'following_*.json';
    final icon = missingFollowers
        ? Icons.people_alt_outlined
        : Icons.person_add_alt_1_outlined;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              context.l10n.missingFile,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.missingFileDescription(
                missingFollowers
                    ? context.l10n.followingFileLabel
                    : context.l10n.followersFileLabel,
                missingLabel,
                missingFileName,
              ),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.getSubTextColor(context),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 220,
              height: 190,
              child: FilledButton(
                onPressed: () => _pickAndLoadFiles(provider),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: const EdgeInsets.all(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.upload_file_outlined, size: 64),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.loadMissingFile((missingLabel).toString()),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _pickAndLoadArchive(provider),
              icon: const Icon(Icons.folder_zip_outlined),
              label: Text(context.l10n.orLoadZip),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openExportGuide(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => OnboardingScreen(
          mode: OnboardingMode.instagramExport,
          onComplete: () async {
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, AppProvider provider) {
    final users = provider.sortedNonFollowers;
    final currentArtifacts = {
      for (final user in users)
        if (InstagramUser.isExportArtifact(user.username)) user.username,
    };
    final profiles = currentArtifacts.isEmpty
        ? users
        : users
              .where((user) => !currentArtifacts.contains(user.username))
              .toList(growable: false);

    return FutureBuilder<List<UnfollowInterval>>(
      future: provider.savedTimeline,
      builder: (context, snapshot) {
        final latest = snapshot.connectionState == ConnectionState.done
            ? snapshot.data?.firstOrNull
            : null;
        final followers = provider.followers;
        final following = provider.following;
        final possibleDeletions = <TimelineProfile>[];
        final artifacts = {...currentArtifacts};
        for (final profile in [
          ..._debugPossibleDeletions(provider),
          ...?latest?.profiles.where(
            (profile) => profile.kind == TimelineProfileKind.possiblyDeleted,
          ),
        ]) {
          final username = profile.user.username;
          if (followers.containsKey(username) ||
              following.containsKey(username)) {
            continue;
          }
          if (InstagramUser.isExportArtifact(username)) {
            artifacts.add(username);
          } else {
            possibleDeletions.add(profile);
          }
        }
        final artifactNames = artifacts.toList(growable: false);
        return LayoutBuilder(
          builder: (context, constraints) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: StatsCounter(
                  count: provider.stats['visibleCount'] ?? 0,
                  zeroCountLabel: context.l10n.allDone,
                ),
              ),
              SliverToBoxAdapter(
                child: _buildControls(context, provider, profiles),
              ),
              if (possibleDeletions.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: possibleDeletions.length,
                    itemBuilder: (context, index) => _buildPossibleDeletionCard(
                      context,
                      possibleDeletions[index],
                    ),
                  ),
                ),
              if (profiles.isNotEmpty)
                _buildUserList(provider, profiles, constraints.maxWidth)
              else if (artifactNames.isEmpty)
                SliverToBoxAdapter(child: _buildEmptyState(context)),
              if (artifactNames.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: artifactNames.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) return const ExportArtifactsHeader();
                      final username = artifactNames[index - 1];
                      return ExportArtifactCard(
                        key: ValueKey(username),
                        username: username,
                        action: currentArtifacts.contains(username)
                            ? IconButton(
                                icon: const Icon(Icons.favorite_border),
                                tooltip: context.l10n.addToWhitelist,
                                onPressed: () =>
                                    provider.addToWhitelist(username),
                              )
                            : null,
                      );
                    },
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }

  Iterable<TimelineProfile> _debugPossibleDeletions(AppProvider provider) =>
      provider.debugTimeline
          .expand((interval) => interval.profiles)
          .where(
            (profile) => profile.kind == TimelineProfileKind.possiblyDeleted,
          );

  Widget _buildPossibleDeletionCard(
    BuildContext context,
    TimelineProfile profile,
  ) {
    final colors = Theme.of(context).colorScheme;
    final username = profile.user.username;
    return Card(
      key: ValueKey('possible-deletion-$username'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.person_off_outlined, color: colors.error),
        title: Text('@$username'),
        subtitle: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(
            label: Text(context.l10n.timelinePossiblyDeleted),
            backgroundColor: colors.error,
            labelStyle: TextStyle(color: colors.onError),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }

  Widget _buildControls(
    BuildContext context,
    AppProvider provider,
    List<InstagramUser> users,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final controlFill = AppTheme.toolbarControlFill(context);
    final controlBorder = BorderSide(color: colorScheme.outlineVariant);
    final actionStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      foregroundColor: colorScheme.onSurface,
      side: controlBorder,
      backgroundColor: controlFill,
      shape: const RoundedRectangleBorder(
        borderRadius: AppTheme.toolbarControlRadius,
      ),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    );
    final canFilter = users.any((user) => !user.username.startsWith('debug_'));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 56,
              child: Material(
                color: controlFill,
                shape: RoundedRectangleBorder(
                  borderRadius: AppTheme.toolbarControlRadius,
                  side: controlBorder,
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: PopupMenuButton<SortOption>(
                    borderRadius: AppTheme.toolbarControlRadius,
                    onSelected: provider.setSortOption,
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 4),
                    color: controlFill,
                    surfaceTintColor: Colors.transparent,
                    elevation: 8,
                    constraints: const BoxConstraints(
                      minWidth: 240,
                      maxWidth: 240,
                    ),
                    menuPadding: const EdgeInsets.all(8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: controlBorder,
                    ),
                    itemBuilder: (context) => SortOption.values.map((option) {
                      final title = switch (option) {
                        SortOption.dateDesc => context.l10n.sortDateDescending,
                        SortOption.dateAsc => context.l10n.sortDateAscending,
                        SortOption.alphaAsc =>
                          context.l10n.sortAlphabeticalAscending,
                        SortOption.alphaDesc =>
                          context.l10n.sortAlphabeticalDescending,
                      };
                      final subtitle = switch (option) {
                        SortOption.dateDesc => context.l10n.newestFirst,
                        SortOption.dateAsc => context.l10n.oldestFirst,
                        SortOption.alphaAsc || SortOption.alphaDesc => '',
                      };
                      final directionIcon = switch (option) {
                        SortOption.dateDesc ||
                        SortOption.alphaAsc => Icons.arrow_downward,
                        SortOption.dateAsc ||
                        SortOption.alphaDesc => Icons.arrow_upward,
                      };
                      final isSelected = option == provider.currentSort;

                      return PopupMenuItem(
                        value: option,
                        height: 56,
                        padding: EdgeInsets.zero,
                        child: SizedBox(
                          height: 56,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.onSurface.withValues(
                                      alpha: 0.12,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                if (option == SortOption.dateDesc ||
                                    option == SortOption.dateAsc)
                                  Icon(
                                    Icons.calendar_month_outlined,
                                    size: 26,
                                    color: colorScheme.onSurfaceVariant,
                                  )
                                else
                                  Text(
                                    option == SortOption.alphaAsc
                                        ? 'A\nZ'
                                        : 'Z\nA',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      height: 0.85,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                const SizedBox(width: 4),
                                Icon(
                                  directionIcon,
                                  size: 18,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.onSurface,
                                            ),
                                      ),
                                      if (subtitle.isNotEmpty)
                                        Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontSize: 12,
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check,
                                    color: Color(0xFF4CAF50),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    child: Row(
                      children: [
                        Icon(
                          Icons.sort,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            switch (provider.currentSort) {
                              SortOption.dateDesc => context.l10n.newest,
                              SortOption.dateAsc => context.l10n.oldest,
                              SortOption.alphaAsc => context.l10n.nameAscending,
                              SortOption.alphaDesc =>
                                context.l10n.nameDescending,
                            },
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox.square(
            dimension: 56,
            child: IconButton.outlined(
              tooltip: context.l10n.followerWhitelistTitle,
              icon: const Icon(Icons.filter_alt_outlined, size: 22),
              style: actionStyle,
              onPressed: canFilter
                  ? () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => FollowerWhitelistDialog(
                        usernames: users
                            .map((user) => user.username)
                            .where((name) => !name.startsWith('debug_'))
                            .toList(growable: false),
                        addProfiles: provider.addReportProfilesToWhitelist,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => _pickAndLoadFiles(provider, allowArchive: true),
            icon: const Icon(Icons.cloud_upload_outlined, size: 22),
            label: Text(context.l10n.importAction),
            style: actionStyle,
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndLoadFiles(
    AppProvider provider, {
    bool allowArchive = false,
  }) async {
    try {
      final files = allowArchive
          ? await DataService.pickInstagramFiles()
          : await DataService.pickJsonFiles();
      if (!mounted || files == null || files.isEmpty) return;
      if (allowArchive) {
        if (files.length == 1 &&
            files.single.name.toLowerCase().endsWith('.zip')) {
          await _loadSelectedArchive(provider, files.single);
          return;
        }
        if (!files.every((file) => file.name.toLowerCase().endsWith('.json'))) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.pickOneArchiveOrJson)),
          );
          return;
        }
      }
      final creationDate = await DataService.jsonFilesCreationDate(files);
      if (!mounted) return;
      final date = creationDate ?? await _pickExportDate();
      if (date == null || !mounted) return;
      await provider.loadJsonFiles(
        files,
        exportDate: date,
        resolveUsernameChanges: _resolveUsernameChanges,
      );
      await _showExportNoticeAfterImport(provider);
    } on DuplicateFollowerFileException catch (error) {
      await _showDuplicateFollowerFile(error.name);
    } catch (e) {
      if (!mounted) return;
      provider.setError(context.l10n.selectFilesError(e.toString()));
    }
  }

  Future<void> _pickAndLoadArchive(AppProvider provider) async {
    try {
      final archive = await DataService.pickInstagramArchive();
      if (archive != null && mounted) {
        await _loadSelectedArchive(provider, archive);
      }
    } on DuplicateFollowerFileException catch (error) {
      await _showDuplicateFollowerFile(error.name);
    } catch (e) {
      if (!mounted) return;
      provider.setError(context.l10n.selectArchiveError(e.toString()));
    }
  }

  Future<void> _showDuplicateFollowerFile(String filename) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.duplicateFollowerTitle),
        content: Text(context.l10n.duplicateFollowerDescription(filename)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _loadSelectedArchive(
    AppProvider provider,
    PlatformFile archive,
  ) async {
    final mode = provider.hasFollowersFile || provider.hasFollowingFile
        ? await _chooseArchiveImportMode()
        : ArchiveImportMode.all;
    if (mode == null || !mounted) return;
    final creationDate = await DataService.jsonFilesCreationDate([archive]);
    if (!mounted) return;
    final date = creationDate ?? await _pickExportDate();
    if (date == null || !mounted) return;
    await provider.loadInstagramArchive(
      archive,
      exportDate: date,
      mode: mode,
      resolveUsernameChanges: _resolveUsernameChanges,
    );
    await _showExportNoticeAfterImport(provider);
  }

  Future<ArchiveImportMode?> _chooseArchiveImportMode() =>
      showArchiveImportModeDialog(context);

  Future<void> _showExportNoticeAfterImport(AppProvider provider) async {
    if (!mounted || provider.errorMessage != null || !provider.hasData) return;
    await showInstagramExportNoticeIfNeeded(context);
  }

  Future<DateTime?> _pickExportDate() => showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2010),
    lastDate: DateTime.now(),
    helpText: context.l10n.exportDateHelp,
    cancelText: context.l10n.cancel,
    confirmText: context.l10n.importAction,
  );

  Future<Map<String, String>?> _resolveUsernameChanges(
    List<UsernameChangeCandidate> candidates,
  ) async {
    if (!mounted) return null;
    return showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UsernameChangesDialog(candidates: candidates),
    );
  }

  Widget _buildUserList(
    AppProvider provider,
    List<InstagramUser> users,
    double width,
  ) {
    final crossAxisCount = (width / 180).floor().clamp(2, 4);
    final ads = AdsService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([ads.adsEnabled, ads.canRequestAds]),
      builder: (context, grid) {
        if (!ads.adsEnabled.value ||
            !ads.canRequestAds.value ||
            !AdsService.isSupportedPlatform ||
            AdsService.nativeAdUnitId.isEmpty ||
            users.length <= 3 * crossAxisCount) {
          return grid!;
        }
        return _buildUserListWithAds(provider, users, width, crossAxisCount);
      },
      child: SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          _profileHorizontalPadding,
          8,
          _profileHorizontalPadding,
          8 + _profileSpacing,
        ),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: _profileSpacing,
            mainAxisSpacing: _profileSpacing,
            childAspectRatio: _profileAspectRatio,
          ),
          itemCount: users.length,
          itemBuilder: (context, index) =>
              _buildUserCard(provider, users[index]),
        ),
      ),
    );
  }

  Widget _buildUserListWithAds(
    AppProvider provider,
    List<InstagramUser> users,
    double width,
    int crossAxisCount,
  ) {
    final cellWidth =
        (width -
            2 * _profileHorizontalPadding -
            _profileSpacing * (crossAxisCount - 1)) /
        crossAxisCount;
    final cellHeight = cellWidth / _profileAspectRatio;
    if (_scheduledAdColumnCount != crossAxisCount ||
        _scheduledAdUserCount != users.length) {
      _scheduledAdUserCount = users.length;
      _scheduledAdColumnCount = crossAxisCount;
      final adOffsets = calculateAdInsertionOffsets(
        userCount: users.length,
        crossAxisCount: crossAxisCount,
        random: _adRandom,
      );
      final rows = (users.length + crossAxisCount - 1) ~/ crossAxisCount;
      final items = <int>[];
      var adIndex = 0;
      for (var row = 0; row < rows; row++) {
        if (adIndex < adOffsets.length &&
            adOffsets[adIndex] == row * crossAxisCount) {
          items.add(-(adIndex + 1));
          adIndex++;
        }
        items.add(row);
      }
      _scheduledFeedItems = items;
    }
    final feedItems = _scheduledFeedItems;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: _profileHorizontalPadding,
        vertical: 8,
      ),
      sliver: SliverList.builder(
        itemCount: feedItems.length,
        itemBuilder: (context, index) {
          final row = feedItems[index];
          if (row < 0) {
            return NativeAdCard(key: ValueKey('feed-native-ad-${-row - 1}'));
          }

          final start = row * crossAxisCount;
          final end = min(start + crossAxisCount, users.length);
          return Padding(
            padding: const EdgeInsets.only(bottom: _profileSpacing),
            child: Row(
              spacing: _profileSpacing,
              children: [
                for (var i = start; i < end; i++)
                  SizedBox(
                    width: cellWidth,
                    height: cellHeight,
                    child: _buildUserCard(provider, users[i]),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(AppProvider provider, InstagramUser user) {
    final username = user.username;
    return UserCard(
      key: ValueKey(username),
      user: user,
      isViewed: provider.isProfileViewed(username),
      onTap: () async {
        await provider.markProfileViewed(username);
        if (mounted) await _openInstagramProfile(username);
      },
      onWhitelist: () => provider.addToWhitelist(username),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 80,
              color: AppTheme.getSubTextColor(context),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.everyoneFollowsBack,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppTheme.getSubTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.noProfilesToReview,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getSubTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
