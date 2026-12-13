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
import '../services/follower_tracking_service.dart';
import '../services/google_drive_service.dart';
import '../services/history_service.dart';
import '../services/profile_launcher.dart';
import '../services/reminder_service.dart';

class AppProvider extends ChangeNotifier {
  static const String _viewedProfilesKey = 'viewed_profiles';
  static const String _onboardingCompletedKey = 'onboarding_completed_v2';
  static const String _debugToolsEnabledKey = 'debug_tools_enabled';
  static const String _profileBrowserKey = 'open_profiles_in_browser';
  static const String _profilePhotosKey = 'show_profile_photos';
  static const String _autoWhitelistKey = 'auto_whitelist_on_import';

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
    final list = List<InstagramUser>.of(_nonFollowers);
    switch (_currentSort) {
      case SortOption.dateDesc:
        list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        break;
      case SortOption.dateAsc:
        list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        break;
      case SortOption.alphaAsc:
        list.sort(
          (a, b) =>
              a.username.toLowerCase().compareTo(b.username.toLowerCase()),
        );
        break;
      case SortOption.alphaDesc:
        list.sort(
          (a, b) =>
              b.username.toLowerCase().compareTo(a.username.toLowerCase()),
        );
        break;
    }
    _sortedNonFollowers = list;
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

    try {
      await FollowerTrackingService.clear();
      if (ReminderService.supported) {
        await ReminderService.cancelDebugNotification();
        await ReminderService.setEnabled(false);
        await ReminderService.setIntervalMonths(1);
      }
      await GoogleDriveService.instance.forget();
      await DataService.clearAppData();
      final preferences = await SharedPreferences.getInstance();
      await preferences.clear();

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

  // Load and process new JSON files
  Future<void> loadJsonFiles(
    List<dynamic> files, {
    DateTime? exportDate,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await DataService.saveJsonFiles(
        files.cast<PlatformFile>(),
        exportDate: exportDate,
        autoWhitelistOnImport: _autoWhitelistOnImport,
        resolveUsernameChanges: resolveUsernameChanges,
      );

      await _loadSavedFiles();
    } on DuplicateFollowerFileException {
      rethrow;
    } catch (e) {
      _errorMessage = AppStrings.current.loadFilesError((e).toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadInstagramArchive(
    PlatformFile archiveFile, {
    DateTime? exportDate,
    ArchiveImportMode mode = ArchiveImportMode.all,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await DataService.saveInstagramArchive(
        archiveFile,
        exportDate: exportDate,
        mode: mode,
        autoWhitelistOnImport: _autoWhitelistOnImport,
        resolveUsernameChanges: resolveUsernameChanges,
      );
      await _loadSavedFiles();
    } on DuplicateFollowerFileException {
      rethrow;
    } catch (e) {
      _errorMessage = AppStrings.current.loadArchiveError((e).toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadSavedFiles() async {
    final snapshot = await DataService.loadAppData(sort: _currentSort);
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
    _sortedNonFollowers = snapshot.sortedNonFollowers;
    _stats = snapshot.stats;
    _hasData = _hasFollowersFile && _hasFollowingFile;
  }

  Future<void> loadDriveFiles(
    Map<String, List<int>> files, {
    required DateTime exportDate,
    required ArchiveImportMode mode,
    String? driveExportId,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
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
        autoWhitelistOnImport: _autoWhitelistOnImport,
        resolveUsernameChanges: resolveUsernameChanges,
      );
      await _loadSavedFiles();
    } on DuplicateFollowerFileException {
      rethrow;
    } catch (error) {
      _errorMessage = AppStrings.current.loadFilesError(error.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshImportedData() async {
    if (_isLoading) return;
    await _loadSavedFiles();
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
    final added = usernames
        .where(
          (name) =>
              _following.containsKey(name) &&
              !_followers.containsKey(name) &&
              !_whitelist.contains(name),
        )
        .toSet();
    if (added.isEmpty) return 0;

    final updated = {..._whitelist, ...added};
    await DataService.saveWhitelist(updated);
    _whitelist = updated;
    _recomputeData();
    return added.length;
  }

  void addToWhitelist(String username) {
    if (_debugFollowing.containsKey(username)) {
      _debugWhitelist.add(username);
      _recomputeData();
      return;
    }
    _whitelist.add(username);
    _saveWhitelist();
    _recomputeData();
  }

  // Remove user from whitelist
  void removeFromWhitelist(String username) {
    if (_debugWhitelist.remove(username)) {
      _recomputeData();
      return;
    }
    _whitelist.remove(username);
    _saveWhitelist();
    _recomputeData();
  }

  // Clear entire whitelist
  void clearWhitelist() {
    _debugWhitelist.clear();
    _whitelist.clear();
    _saveWhitelist();
    _recomputeData();
  }

  Future<void> _saveWhitelist() async {
    try {
      await DataService.saveWhitelist(_whitelist);
    } catch (error) {
      setError(AppStrings.current.saveWhitelistError((error).toString()));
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
