import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/debug_app_state.dart';
import '../models/import_snapshot.dart';
import '../models/user.dart';
import '../models/username_change.dart';
import '../services/app_state_service.dart';
import '../services/data_service.dart';
import '../services/debug_data_service.dart';
import '../services/drive_auto_import_service.dart';
import '../services/follower_tracking_service.dart';
import '../services/google_drive_service.dart';
import '../services/history_service.dart';
import '../services/profile_launcher.dart';
import '../services/profile_photo_service.dart';
import '../services/reminder_service.dart';
import '../services/storage_cleanup_service.dart';

class AppProvider extends ChangeNotifier {
  static const String _viewedProfilesKey = 'viewed_profiles';
  static const String _onboardingCompletedKey = 'onboarding_completed_v2';
  static const String _debugToolsEnabledKey = 'debug_tools_enabled';
  static const String _profileBrowserKey = 'open_profiles_in_browser';
  static const String _profilePhotosKey = 'show_profile_photos';
  static const String _autoWhitelistKey = 'auto_whitelist_on_import';
  int _dataGeneration = 0;
  String? _loadedRevision;
  Future<void> _pendingWhitelist = Future<void>.value();

  bool _recoveredStateOnStartup = false;
  bool get recoveredStateOnStartup => _recoveredStateOnStartup;

  DebugAppState captureDebugState() => DebugAppState(
    sort: _currentSort,
    followers: Map.of(_debugFollowers),
    following: Map.of(_debugFollowing),
    whitelist: Set.of(_debugWhitelist),
    viewed: Set.of(_debugViewedProfiles),
    timeline: List.of(_debugTimeline),
    profileChanges: _debugProfileChanges,
  );

  void applyDebugState(DebugAppState state) {
    _currentSort = state.sort;
    _debugFollowers = Map.of(state.followers);
    _debugFollowing = Map.of(state.following);
    _debugWhitelist = Set.of(state.whitelist);
    _debugViewedProfiles
      ..clear()
      ..addAll(state.viewed);
    _debugTimeline = List.of(state.timeline);
    _debugProfileChanges = state.profileChanges;
    _recomputeData();
  }

  Future<void> reloadAfterStateRestore(DebugAppState state) async {
    ProfilePhotoService.instance.clearCache();
    _currentSort = state.sort;
    await initialize();
    applyDebugState(state);
  }

  bool _autoWhitelistOnImport = true;
  bool get autoWhitelistOnImport => _autoWhitelistOnImport;

  Future<void> setAutoWhitelistOnImport(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_autoWhitelistKey, value)) {
      throw StateError(AppStrings.current.cannotSavePreference);
    }
    _autoWhitelistOnImport = value;
    notifyListeners();
  }

  bool _openProfilesInBrowser = false;
  bool get openProfilesInBrowser => _openProfilesInBrowser;

  Future<void> setOpenProfilesInBrowser(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_profileBrowserKey, value)) {
      throw StateError(AppStrings.current.cannotSavePreference);
    }
    _openProfilesInBrowser = value;
    notifyListeners();
  }

  Future<bool> openProfile(String username) =>
      ProfileLauncher.open(username, inBrowser: _openProfilesInBrowser);

  bool _showProfilePhotos = true;
  bool get showProfilePhotos => _showProfilePhotos;

  Future<void> setShowProfilePhotos(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_profilePhotosKey, value)) {
      throw StateError(AppStrings.current.cannotSavePreference);
    }
    _showProfilePhotos = value;
    notifyListeners();
  }

  bool _debugToolsEnabled = false;
  bool get debugToolsEnabled => _debugToolsEnabled;

  Future<void> enableDebugTools() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_debugToolsEnabledKey, true);
    _debugToolsEnabled = true;
    notifyListeners();
  }

  Future<void> hideDebugTools() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_debugToolsEnabledKey, false)) {
      throw StateError(AppStrings.current.cannotSavePreference);
    }
    _debugToolsEnabled = false;
    notifyListeners();
  }

  // Data
  Map<String, InstagramUser> _followers = {};
  Map<String, InstagramUser> _following = {};
  Set<String> _whitelist = {};
  Set<String> _viewedProfiles = {};
  List<InstagramUser> _nonFollowers = [];
  List<InstagramUser> _sortedNonFollowers = [];
  Map<String, int> _stats = {};
  int _followerSnapshotCount = 0;
  Future<List<UnfollowInterval>>? _savedTimeline;
  Future<List<ImportFileEntry>>? _savedImports;
  Map<String, InstagramUser> _debugFollowers = {};
  Map<String, InstagramUser> _debugFollowing = {};
  Set<String> _debugWhitelist = {};
  final Set<String> _debugViewedProfiles = {};
  List<UnfollowInterval> _debugTimeline = [];
  UnfollowInterval? _debugProfileChanges;

  void populateDebugProfileChanges() {
    _debugProfileChanges = DebugDataService().profileChanges();
    notifyListeners();
  }

  void populateDebugTimeline() {
    _debugTimeline = DebugDataService().timeline();
    notifyListeners();
  }

  void populateDebugWhitelist() {
    _debugWhitelist.addAll(DebugDataService().profiles('whitelist', 15).keys);
    _recomputeData();
  }

  void populateDebugReport() {
    final (followers, following) = DebugDataService().report();
    _debugWhitelist.removeAll(_debugFollowing.keys);
    _debugFollowers = followers;
    _debugFollowing = following;
    _errorMessage = null;
    _recomputeData();
  }

  void _clearDebugData() {
    _debugFollowers = {};
    _debugFollowing = {};
    _debugWhitelist = {};
    _debugTimeline = [];
    _debugProfileChanges = null;
    _debugViewedProfiles.clear();
  }

  bool _monthlyReminder = false;
  int _reminderIntervalMonths = 1;
  int get reminderIntervalMonths => _reminderIntervalMonths;
  Future<void> setReminderIntervalMonths(int months) async {
    await ReminderService.setIntervalMonths(months);
    _reminderIntervalMonths = months;
    notifyListeners();
  }

  bool get monthlyReminder => _monthlyReminder;
  List<UnfollowInterval> get debugTimeline => [
    ?_debugProfileChanges,
    ..._debugTimeline,
  ];

  Future<List<UnfollowInterval>>? get savedTimeline =>
      _followerSnapshotCount < 2
      ? null
      : _savedTimeline ??= HistoryService.loadTimeline();

  Future<List<ImportFileEntry>> get savedImports =>
      _savedImports ??= HistoryService.listImportedFiles();

  void retryImports() {
    _savedImports = null;
    notifyListeners();
  }

  Future<void> removeImportedFile(ImportFileEntry entry) async {
    _setLoading(true);
    try {
      await HistoryService.removeImportedFile(entry);
      await _loadSavedFiles();
    } finally {
      _setLoading(false);
    }
  }

  void retryTimeline() {
    _savedTimeline = null;
    notifyListeners();
  }

  Future<bool> setMonthlyReminder(bool enabled) async {
    final result = await ReminderService.setEnabled(enabled);
    _monthlyReminder = result;
    notifyListeners();
    return result == enabled;
  }

  // UI State
  SortOption _currentSort = SortOption.dateDesc;
  bool _isLoading = true;
  bool _hasData = false;
  bool _hasFollowersFile = false;
  bool _hasFollowingFile = false;
  bool _hasCompletedOnboarding = false;
  String? _errorMessage;

  // Getters
  Map<String, InstagramUser> get followers => _debugFollowers.isEmpty
      ? _followers
      : {..._followers, ..._debugFollowers};
  Map<String, InstagramUser> get following => _debugFollowing.isEmpty
      ? _following
      : {..._following, ..._debugFollowing};
  Set<String> get whitelist => _debugWhitelist.isEmpty
      ? _whitelist
      : {..._whitelist, ..._debugWhitelist};
  List<InstagramUser> get nonFollowers => _nonFollowers;
  Map<String, int> get stats => _stats;
  SortOption get currentSort => _currentSort;
  bool get isLoading => _isLoading;
  bool get hasData => _hasData || _debugFollowing.isNotEmpty;
  bool get hasFollowersFile => _hasFollowersFile || _debugFollowing.isNotEmpty;
  bool get hasFollowingFile => _hasFollowingFile || _debugFollowing.isNotEmpty;
  bool get hasPartialData => hasFollowersFile != hasFollowingFile;
  bool get shouldShowOnboarding =>
      !_isLoading && !hasData && !_hasCompletedOnboarding;
  String? get errorMessage => _errorMessage;

  List<InstagramUser> get sortedNonFollowers => _sortedNonFollowers;

  void _updateSortedNonFollowers() {
    _sortedNonFollowers = DataService.sortUsers(_nonFollowers, _currentSort);
  }

  // Initialize app data
  Future<void> initialize() async {
    _errorMessage = null;
    if (!_isLoading) _setLoading(true);

    try {
      final recovered = await AppStateService.instance.recover();
      _recoveredStateOnStartup = recovered != null;
      if (recovered != null) _currentSort = recovered.sort;
      await Future.wait([
        _loadSavedFiles(),
        _loadPreferences(),
        _loadReminderSettings(),
      ]);
      if (recovered != null) applyDebugState(recovered);
    } catch (e) {
      _errorMessage = AppStrings.current.initializationError((e).toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    _viewedProfiles =
        preferences.getStringList(_viewedProfilesKey)?.toSet() ?? {};
    _hasCompletedOnboarding =
        preferences.getBool(_onboardingCompletedKey) ?? false;
    _debugToolsEnabled = preferences.getBool(_debugToolsEnabledKey) ?? false;
    _openProfilesInBrowser = preferences.getBool(_profileBrowserKey) ?? false;
    _showProfilePhotos = preferences.getBool(_profilePhotosKey) ?? true;
    _autoWhitelistOnImport = preferences.getBool(_autoWhitelistKey) ?? true;
  }

  Future<void> _loadReminderSettings() async {
    try {
      _monthlyReminder = await ReminderService.isEnabled();
      _reminderIntervalMonths = await ReminderService.getIntervalMonths();
    } on Exception {
      _monthlyReminder = false;
    }
  }

  Future<void> completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingCompletedKey, true);
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _setLoading(true);
    _dataGeneration++;

    try {
      await FollowerTrackingService.clear();
      if (ReminderService.supported) {
        await ReminderService.cancelDebugNotification();
        await ReminderService.setEnabled(false);
        await ReminderService.setIntervalMonths(1);
      }
      await GoogleDriveService.instance.forget();
      await _pendingWhitelist;
      await DataService.clearAppData();
      _loadedRevision = null;
      ProfilePhotoService.instance.clearCache();

      _followers = {};
      _following = {};
      _whitelist = {};
      _viewedProfiles = {};
      _nonFollowers = [];
      _sortedNonFollowers = [];
      _stats = DataService.getStats(_followers, _following, _whitelist);
      _followerSnapshotCount = 0;
      _savedTimeline = null;
      _savedImports = null;
      _clearDebugData();
      _monthlyReminder = false;
      _reminderIntervalMonths = 1;
      _currentSort = SortOption.dateDesc;
      _hasData = false;
      _hasFollowersFile = false;
      _hasFollowingFile = false;
      _hasCompletedOnboarding = false;
      _debugToolsEnabled = false;
      _openProfilesInBrowser = false;
      _showProfilePhotos = true;
      _autoWhitelistOnImport = true;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      _errorMessage = AppStrings.current.deleteDataError((error).toString());
      _setLoading(false);
      rethrow;
    }
  }

  Future<void> _runImport(
    Future<void> Function() action,
    String Function(String) errorMessage, {
    bool fromDrive = false,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _dataGeneration++;
    try {
      final before = fromDrive ? await DataService.dataRevision() : null;
      await action();
      final driveImported =
          fromDrive && before != await DataService.dataRevision();
      try {
        await StorageCleanupService.instance.runAutomatic(force: true);
      } on Exception catch (error) {
        debugPrint('Automatic storage cleanup deferred: $error');
      }
      await _loadSavedFiles();
      ProfilePhotoService.instance.clearFollowerCounts();
      if (driveImported) await DriveAutoImportService.instance.notifyUpdated(1);
    } on DuplicateFollowerFileException {
      rethrow;
    } catch (error) {
      _errorMessage = errorMessage(error.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadJsonFiles(
    List<dynamic> files, {
    DateTime? exportDate,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) => _runImport(
    () => DataService.saveJsonFiles(
      files.cast<PlatformFile>(),
      exportDate: exportDate,
      autoWhitelistOnImport: _autoWhitelistOnImport,
      resolveUsernameChanges: resolveUsernameChanges,
    ),
    AppStrings.current.loadFilesError,
  );

  Future<void> loadInstagramArchive(
    PlatformFile archiveFile, {
    DateTime? exportDate,
    ArchiveImportMode mode = ArchiveImportMode.all,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) => _runImport(
    () => DataService.saveInstagramArchive(
      archiveFile,
      exportDate: exportDate,
      mode: mode,
      autoWhitelistOnImport: _autoWhitelistOnImport,
      resolveUsernameChanges: resolveUsernameChanges,
    ),
    AppStrings.current.loadArchiveError,
  );

  Future<void> _loadSavedFiles({bool onlyIfChanged = false}) async {
    await _pendingWhitelist;
    final generation = _dataGeneration;
    final revision = await DataService.dataRevision();
    if (onlyIfChanged && revision == _loadedRevision) return;
    final snapshot = await DataService.loadAppData(sort: _currentSort);
    final after = await DataService.dataRevision();
    if (generation != _dataGeneration || revision != after) {
      return _loadSavedFiles(onlyIfChanged: onlyIfChanged);
    }
    if (_loadedRevision != revision) {
      StorageCleanupService.instance.dataChanged();
    }
    _loadedRevision = revision;
    _clearDebugData();
    _hasFollowersFile = snapshot.hasFollowersFile;
    _hasFollowingFile = snapshot.hasFollowingFile;
    _followers = snapshot.followers;
    _following = snapshot.following;
    _whitelist = Set.of(snapshot.whitelist);
    _followerSnapshotCount = snapshot.followerSnapshotCount;
    _savedTimeline = null;
    _savedImports = null;
    _nonFollowers = snapshot.nonFollowers;
    _sortedNonFollowers = snapshot.sort == _currentSort
        ? snapshot.sortedNonFollowers
        : DataService.sortUsers(_nonFollowers, _currentSort);
    _stats = snapshot.stats;
    _hasData = _hasFollowersFile && _hasFollowingFile;
  }

  Future<void> loadDriveFiles(
    Map<String, List<int>> files, {
    required DateTime exportDate,
    required ArchiveImportMode mode,
    String? driveExportId,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) => _runImport(
    () async {
      final selected = Map<String, List<int>>.of(files);
      if (mode == ArchiveImportMode.followersOnly) {
        selected.removeWhere(
          (name, _) => !name.toLowerCase().startsWith('followers'),
        );
      }
      await HistoryService.importFiles(
        selected,
        date: exportDate,
        fromGoogleDrive: true,
        driveExportId: driveExportId,
        restartHistory: mode == ArchiveImportMode.restart,
        completeExport: true,
        autoWhitelistOnImport: _autoWhitelistOnImport,
        resolveUsernameChanges: resolveUsernameChanges,
      );
    },
    AppStrings.current.loadFilesError,
    fromDrive: true,
  );

  Future<StorageCleanupResult> cleanOldData() async {
    _setLoading(true);
    _dataGeneration++;
    try {
      await _pendingWhitelist;
      final result = await StorageCleanupService.instance.clean();
      await _loadSavedFiles();
      return result;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> clearImportedData() async {
    _setLoading(true);
    _dataGeneration++;
    try {
      await _pendingWhitelist;
      final drive = DriveAutoImportService.instance;
      final settings = await drive.settings();
      if (settings.enabled) {
        await drive.configure(
          enabled: false,
          background: settings.background,
          interval: settings.interval,
        );
      }
      await StorageCleanupService.instance.clearImports();
      await _loadSavedFiles();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshImportedData() async {
    if (_isLoading) return;
    await _loadSavedFiles(onlyIfChanged: true);
    notifyListeners();
  }

  // Recompute derived data
  void _recomputeData() {
    _nonFollowers = DataService.computeNonFollowers(
      followers,
      following,
      whitelist,
    );
    _updateSortedNonFollowers();
    _stats = DataService.getStats(followers, following, whitelist);
    notifyListeners();
  }

  // Change sort option
  void setSortOption(SortOption option) {
    if (_currentSort == option) return;
    _currentSort = option;
    _updateSortedNonFollowers();
    notifyListeners();
  }

  // Add user to whitelist
  Future<int> addReportProfilesToWhitelist(Set<String> usernames) async {
    if (_isLoading) return 0;
    final added = usernames
        .where(
          (name) =>
              _following.containsKey(name) &&
              !_followers.containsKey(name) &&
              !_whitelist.contains(name),
        )
        .toSet();
    if (added.isEmpty) return 0;

    await _saveWhitelist(add: added, throwOnError: true);
    return added.length;
  }

  void addToWhitelist(String username) {
    if (_debugFollowing.containsKey(username)) {
      _debugWhitelist.add(username);
      _recomputeData();
      return;
    }
    if (_isLoading) return;
    _whitelist.add(username);
    _saveWhitelist(add: {username});
    _recomputeData();
  }

  // Remove user from whitelist
  void removeFromWhitelist(String username) {
    if (_debugWhitelist.remove(username)) {
      _recomputeData();
      return;
    }
    if (_isLoading) return;
    _whitelist.remove(username);
    _saveWhitelist(remove: {username});
    _recomputeData();
  }

  // Clear entire whitelist
  void clearWhitelist() {
    _debugWhitelist.clear();
    if (_isLoading) {
      _recomputeData();
      return;
    }
    _whitelist.clear();
    _saveWhitelist(clear: true);
    _recomputeData();
  }

  Future<void> _saveWhitelist({
    Set<String> add = const {},
    Set<String> remove = const {},
    bool clear = false,
    bool throwOnError = false,
  }) async {
    final generation = ++_dataGeneration;
    final save = _pendingWhitelist.then((_) async {
      final updated = await DataService.updateWhitelist(
        add: add,
        remove: remove,
        clear: clear,
      );
      if (generation == _dataGeneration) {
        _whitelist = updated;
        _recomputeData();
      }
    });
    _pendingWhitelist = save.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    try {
      await save;
    } catch (error) {
      await _loadSavedFiles();
      setError(AppStrings.current.saveWhitelistError((error).toString()));
      if (throwOnError) rethrow;
    }
  }

  // Check if user is in whitelist
  bool isInWhitelist(String username) => whitelist.contains(username);

  bool isProfileViewed(String username) =>
      _viewedProfiles.contains(username) ||
      _debugViewedProfiles.contains(username);

  Future<void> markProfileViewed(String username) async {
    if (_debugFollowing.containsKey(username) ||
        _debugWhitelist.contains(username)) {
      _debugViewedProfiles.add(username);
      notifyListeners();
      return;
    }
    if (!_viewedProfiles.add(username)) return;

    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _viewedProfilesKey,
      _viewedProfiles.toList(),
    );
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
}
