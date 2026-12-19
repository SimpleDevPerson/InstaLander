// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get driveTitle => 'Google Drive';

  @override
  String get driveDescription =>
      'Find and import the exports Instagram saves to Google Drive. Use folders containing JSON files or ZIP archives.';

  @override
  String get driveConnect => 'Connect Google Drive';

  @override
  String get driveDisconnect => 'Disconnect Google Drive';

  @override
  String get driveRefresh => 'Check for new exports';

  @override
  String get driveRoot => 'My Drive';

  @override
  String get driveImportFolder => 'Import this export';

  @override
  String get driveImportModeTitle => 'How would you like to import the export?';

  @override
  String get driveEmpty =>
      'No folders, ZIP archives or follower and following lists found here. Refresh when your Instagram export is ready.';

  @override
  String get driveImportComplete => 'Export imported from Google Drive.';

  @override
  String get driveChooseFolder =>
      'Select a more specific folder containing a single Instagram export.';

  @override
  String get driveNotConfigured =>
      'Google Drive connection has not been configured for this version of the app yet.';

  @override
  String get driveError =>
      'Unable to read Google Drive. Check your connection and try again.';

  @override
  String get driveNoFiles =>
      'No follower lists were found in this export. Open the folder containing followers_*.json or select its ZIP archive.';

  @override
  String get driveMultipleExports =>
      'This folder contains multiple exports. Open the subfolder for the export you want to import.';

  @override
  String get driveTooLarge =>
      'The export exceeds the 128 MB limit. Choose a folder or ZIP containing only followers and following.';

  @override
  String get drivePermission =>
      'Drive access is not authorized. Check the connection permissions and try again.';

  @override
  String get driveNotFound =>
      'The folder or file is no longer available. Return to My Drive and select it again.';

  @override
  String get driveRateLimited =>
      'Google Drive has temporarily limited requests. Try again in a few minutes.';

  @override
  String get timelineHelpTitle => 'How to read the Timeline';

  @override
  String timelineNewFollowers(int count) {
    return '$count new';
  }

  @override
  String timelineLostFollowers(int count) {
    return '$count lost';
  }

  @override
  String get archiveImportTitle => 'How would you like to import the ZIP?';

  @override
  String get archiveFollowersOnly => 'Followers only';

  @override
  String get archiveFollowersOnlyDescription =>
      'Update followers and keep your following list, history and whitelist.';

  @override
  String get archiveRestart => 'Start over';

  @override
  String get archiveRestartDescription =>
      'Import followers and following, deleting your previous history and whitelist.';

  @override
  String get archiveRestartRequiresBoth =>
      'To start over, the ZIP must contain both followers and following.';

  @override
  String timelineFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files imported',
      one: '1 file imported',
    );
    return '$_temp0';
  }

  @override
  String get duplicateFollowerTitle => 'Followers file already imported';

  @override
  String duplicateFollowerDescription(String arg0) {
    return 'You already imported “$arg0”. The import was blocked. Select files from a new export.';
  }

  @override
  String get timelineProfilesView => 'Profiles';

  @override
  String get timelineFilesView => 'Imported files';

  @override
  String get timelineFilesEmpty => 'You haven’t imported any files yet.';

  @override
  String get timelineLegacyImport => 'Previous import';

  @override
  String get timelineRemoveFile => 'Remove import';

  @override
  String timelineRemoveFileDescription(String arg0) {
    return 'Remove “$arg0” from history? The Report and Timeline will be recalculated from the remaining files.';
  }

  @override
  String get timelineRemoveFileError => 'Unable to remove the import.';

  @override
  String get exportArtifacts => 'Instagram export artifacts';

  @override
  String get addToWhitelist => 'Add to whitelist';

  @override
  String get pickInstagramFilesTitle =>
      'Select Instagram JSON files or a ZIP archive';

  @override
  String get pickOneArchiveOrJson =>
      'Select one ZIP archive or one or more JSON files.';

  @override
  String get followerWhitelistTitle => 'Filter by follower count';

  @override
  String get followerWhitelistDescription =>
      'Automatically adds all profiles with more followers than the set threshold to the whitelist. This may take a few minutes.';

  @override
  String get followerWhitelistThreshold => 'Follower threshold';

  @override
  String get followerWhitelistStart => 'Check and add';

  @override
  String followerWhitelistProgress(String arg0, String arg1) {
    return 'Profiles checked: $arg0 of $arg1';
  }

  @override
  String followerWhitelistResult(String arg0, String arg1) {
    return 'Added to the whitelist: $arg0. Count unavailable: $arg1.';
  }

  @override
  String get followerWhitelistRateLimited =>
      'Instagram limited requests. The scan stopped and saved the matches it had already found.';

  @override
  String get sortDateDescendingLong => 'Date descending (Newest first)';

  @override
  String get sortDateAscendingLong => 'Date ascending (Oldest first)';

  @override
  String get sortAlphabeticalAscending => 'Alphabetical (A–Z)';

  @override
  String get sortAlphabeticalDescending => 'Alphabetical (Z–A)';

  @override
  String get cannotSavePreference => 'Unable to save the preference';

  @override
  String initializationError(String arg0) {
    return 'Initialization error: $arg0';
  }

  @override
  String deleteDataError(String arg0) {
    return 'Unable to delete data: $arg0';
  }

  @override
  String loadFilesError(String arg0) {
    return 'Unable to load files: $arg0';
  }

  @override
  String loadArchiveError(String arg0) {
    return 'Unable to load ZIP archive: $arg0';
  }

  @override
  String saveWhitelistError(String arg0) {
    return 'Unable to save whitelist: $arg0';
  }

  @override
  String get originalIcon => 'Instander light';

  @override
  String get darkIcon => 'Instander dark';

  @override
  String get systemDefault => 'System default';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get cannotOpenProfile => 'Unable to open the profile.';

  @override
  String get report => 'Report';

  @override
  String get timeline => 'Timeline';

  @override
  String get whitelist => 'Whitelist';

  @override
  String get settings => 'Settings';

  @override
  String get reportTitlePrefix => 'Your ';

  @override
  String get reportTitleEmphasis => 'unfollower';

  @override
  String get reportTitleSuffix => ' report';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get followersFileLabel => 'followers';

  @override
  String get followingFileLabel => 'following';

  @override
  String get missingFile => 'A file is missing';

  @override
  String loadMissingFile(String arg0) {
    return 'Load file\n$arg0';
  }

  @override
  String get orLoadZip => 'Or load a ZIP archive';

  @override
  String get allDone => 'All done!';

  @override
  String get sortDateDescending => 'Date descending';

  @override
  String get sortDateAscending => 'Date ascending';

  @override
  String get newestFirst => '(Newest first)';

  @override
  String get oldestFirst => '(Oldest first)';

  @override
  String get newest => 'Newest';

  @override
  String get oldest => 'Oldest';

  @override
  String get nameAscending => 'Name A–Z';

  @override
  String get nameDescending => 'Name Z–A';

  @override
  String selectFilesError(String arg0) {
    return 'Unable to select files: $arg0';
  }

  @override
  String selectArchiveError(String arg0) {
    return 'Unable to select ZIP archive: $arg0';
  }

  @override
  String get exportDateHelp =>
      'Instagram export date (not individual follow dates)';

  @override
  String get cancel => 'Cancel';

  @override
  String get importAction => 'Import';

  @override
  String get everyoneFollowsBack => 'Everyone follows you back! 🎉';

  @override
  String get noProfilesToReview => 'There are no profiles to review.';

  @override
  String get onboardingStep1of4 => 'STEP 1 OF 4';

  @override
  String get privateReportTitle => 'Your report, kept private.';

  @override
  String get privateReportDescription =>
      'InstaLander compares followers and following to show who doesn’t follow you back. Comparisons run on your device, without logging into Instagram or asking for your password. Use local files or choose to connect Google Drive.';

  @override
  String get onboardingStep2of4 => 'STEP 2 OF 4';

  @override
  String get loadReportTitle => 'Load and explore your report';

  @override
  String get loadReportDescription =>
      'Import Instagram JSON files or a ZIP from your device without connecting an account. Alternatively, use Google Drive to receive scheduled exports and enable automatic importing in Settings. The export guide explains both methods. In the Report, you can sort accounts and open their Instagram profiles.';

  @override
  String get onboardingStep3of4 => 'STEP 3 OF 4';

  @override
  String get chooseWhitelistTitle => 'Choose who to keep in your whitelist';

  @override
  String get chooseWhitelistDescription =>
      'Want to keep following someone who doesn’t follow you back? Add them to your whitelist to exclude them from the Report. Your choices stay in place when you import new data from your device or Google Drive. Review and remove them in the Whitelist tab.';

  @override
  String get onboardingStep4of4 => 'STEP 4 OF 4';

  @override
  String get timelineIntroTitle => 'Track changes in the timeline';

  @override
  String get timelineIntroDescription =>
      'After each new import, whether manual or automatic from Google Drive, the Timeline compares exports and shows new and lost followers. View comparison intervals and imported files, including which ones came from Drive. The exact unfollow date isn’t available.';

  @override
  String get exportStep1of6 => 'STEP 1 OF 6';

  @override
  String get accountsCenterTitle => 'Open Accounts Center';

  @override
  String get accountsCenterDescription =>
      'Open Instagram, go to your profile and tap the ≡ menu at the top. Open Accounts Center.';

  @override
  String get exportStep2of6 => 'STEP 2 OF 6';

  @override
  String get requestDataTitle => 'Request a copy of your data';

  @override
  String get requestDataDescription =>
      'Open “Your information and permissions” and choose “Export your information”, then “Create export”. Select your Instagram account.';

  @override
  String get exportStep3of6 => 'STEP 3 OF 6';

  @override
  String get chooseJsonTitle => 'Choose JSON format';

  @override
  String get chooseJsonDescription =>
      'In the export options, choose JSON format, then submit the request.';

  @override
  String get exportStep4of6 => 'STEP 4 OF 6';

  @override
  String get exportDateRangeTitle => 'Choose “All time” as the date range';

  @override
  String get exportDateRangeDescription =>
      'Select “Export to device”. In the export options, open “Date range” and select “All time”. This includes your full lists of followers and accounts you follow.';

  @override
  String get downloadArchiveTitle => 'Download and extract the archive';

  @override
  String get downloadArchiveDescription =>
      'When Instagram tells you the export is ready, download the ZIP. Load the archive directly into the app, or extract it and select all followers_*.json and following_*.json files, usually in the followers_and_following folder.';

  @override
  String saveOnboardingError(String arg0) {
    return 'Unable to save completion: $arg0';
  }

  @override
  String get back => 'Back';

  @override
  String get backToReport => 'Back to report';

  @override
  String get startApp => 'Continue to the app';

  @override
  String get next => 'Next';

  @override
  String get oneTapToDeveloper => 'One more tap to enable developer mode';

  @override
  String tapsToDeveloper(String arg0) {
    return '$arg0 more taps to enable developer mode';
  }

  @override
  String get enablingDeveloper => 'Enabling developer mode…';

  @override
  String get developerEnabled => 'Developer mode enabled';

  @override
  String get developerEnableError =>
      'Unable to enable developer mode. Try again.';

  @override
  String get appearance => 'Appearance';

  @override
  String get materialThemeDescription => 'Material 3 layout and components';

  @override
  String get oneUiThemeDescription => 'One UI interface with pill navigation';

  @override
  String get brightness => 'Brightness';

  @override
  String get brightnessDescription =>
      'Choose a fixed brightness or follow your device.';

  @override
  String get system => 'System';

  @override
  String get appIcon => 'App icon';

  @override
  String get lightIcon => 'Instander light';

  @override
  String get lightIconDescription => 'A familiar face.';

  @override
  String get darkIconTitle => 'Instander dark';

  @override
  String get darkIconDescription => 'Black is the new black';

  @override
  String get behavior => 'Behavior';

  @override
  String get openProfilesInBrowser => 'Open profiles in the browser';

  @override
  String get showProfilePhotos => 'Show profile photos';

  @override
  String get showProfilePhotosDescription =>
      'Look for photos on public Instagram pages. Show initials when a photo is unavailable.';

  @override
  String get openBrowserDescription => 'Use your device\'s default browser.';

  @override
  String get openInstagramDescription =>
      'Use the Instagram app, or the browser if it isn\'t installed.';

  @override
  String get savePreferenceError => 'Unable to save the preference.';

  @override
  String get autoWhitelist => 'Automatic whitelist on import';

  @override
  String get autoWhitelistDescription =>
      'From the second follower export, adds accounts you already followed that have never appeared in your imported followers. Accounts that unfollow you stay in the Report.';

  @override
  String get followerTrackingNotifications => 'Notifications';

  @override
  String get followerTrackingAutomatic => 'Automatic check';

  @override
  String get followerTrackingDescription =>
      'Checks the follower count when enabled and once a day after that. You’ll only be notified when the count decreases. Increases are recorded without notifications. With this setting off, the app doesn’t run in the background to check followers.';

  @override
  String get followerTrackingChooseProfile =>
      'Add a profile to turn on tracking.';

  @override
  String get followerTrackingAdd => 'Add tracked profile';

  @override
  String get followerTrackingEdit => 'Edit tracked profile';

  @override
  String get followerTrackingRemove => 'Remove tracked profile';

  @override
  String get followerTrackingUsername => 'Instagram username';

  @override
  String get followerTrackingInvalidUsername =>
      'Enter a valid Instagram username.';

  @override
  String get followerTrackingSave => 'Save';

  @override
  String get followerTrackingUnavailable =>
      'Unable to turn on tracking. Check that notifications are allowed in Android settings.';

  @override
  String get followerTrackingError => 'Unable to update tracking settings.';

  @override
  String get instagramReminder => 'Instagram reminder';

  @override
  String get reminderDescription =>
      'Remember to request a download of your information. Local notification; no need to keep the app open.';

  @override
  String get androidOnly => 'Available in the Android app.';

  @override
  String get allowReminderNotifications =>
      'Allow notifications in system settings to enable reminders.';

  @override
  String setReminderError(String arg0) {
    return 'Unable to set the reminder: $arg0';
  }

  @override
  String saveReminderFrequencyError(String arg0) {
    return 'Unable to save the frequency: $arg0';
  }

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get project => 'Project';

  @override
  String get advertisingPrivacy => 'Advertising privacy';

  @override
  String get manageConsent => 'Manage consent preferences';

  @override
  String get noConsentOptions =>
      'Advertising consent options are not available at the moment.';

  @override
  String get cannotOpenRepository => 'Unable to open the repository';

  @override
  String get testNotificationScheduled => 'Test notification scheduled.';

  @override
  String get testNotificationSent => 'Test notification sent.';

  @override
  String get allowTestNotifications =>
      'Allow InstaLander notifications in system settings.';

  @override
  String get testNotificationError =>
      'Unable to send or schedule the test notification.';

  @override
  String testDataAdded(String arg0) {
    return 'Test data added: $arg0';
  }

  @override
  String get buildMode => 'Build mode';

  @override
  String get debugDataDescription =>
      'Generate random profiles with the debug_ prefix. Test data is temporary: it disappears when you restart or import new JSON files. Imported data is preserved.';

  @override
  String get advertising => 'Advertising';

  @override
  String get advertisingDescription => 'Show ads after the required consent.';

  @override
  String get populateTimeline => 'Populate timeline';

  @override
  String get populateTimelineDescription =>
      'Add sample intervals and unfollows';

  @override
  String get populateWhitelist => 'Populate whitelist';

  @override
  String get populateWhitelistDescription =>
      'Add sample profiles to the whitelist';

  @override
  String get populateReport => 'Populate report';

  @override
  String get populateReportDescription =>
      'Generate random followers and following';

  @override
  String get sendTestNotification => 'Send test notification';

  @override
  String get sendTestNotificationDescription =>
      'Show a notification on your device now';

  @override
  String get scheduleTestNotification => 'Schedule test notification';

  @override
  String get scheduleTestNotificationDescription => 'Choose any delay';

  @override
  String get clearAllData => 'Clear all data';

  @override
  String get clearAllDataDescription =>
      'Remove imported files, timeline, whitelist, reminders and preferences';

  @override
  String changeIconError(String arg0) {
    return 'Unable to change the icon: $arg0';
  }

  @override
  String get clearAllDataTitle => 'Clear all data?';

  @override
  String get clearAllDataConfirmation =>
      'Imported files, timeline, reminder, whitelist, reviewed profiles and preferences will be deleted. This cannot be undone.';

  @override
  String get clearEverything => 'Clear everything';

  @override
  String clearAllDataError(String arg0) {
    return 'Unable to clear data: $arg0';
  }

  @override
  String get timelineDescription =>
      'The Timeline compares two follower exports, showing changes over that interval without identifying the exact time of an unfollow.\n\nThe green pill shows new followers; the red pill shows profiles no longer present. Counts add new followers first, then subtract losses. The intermediate total explains the balance; it is not a measurement at a specific time.\n\nConfirmed username changes do not count as new or lost followers. A profile also absent from an updated following list may have been deleted.\n\nIn “Imported files” you can view and remove imports. The Report and Timeline are recalculated using the remaining files.';

  @override
  String get populateProfileChanges => 'Populate profile changes';

  @override
  String get populateProfileChangesDescription =>
      'Add renamed and possibly deleted profiles to the timeline';

  @override
  String get timelineRenamed => 'Username changed';

  @override
  String get timelinePossiblyDeleted => 'Possibly deleted';

  @override
  String timelinePreviousUsername(String arg0) {
    return 'Previously: $arg0';
  }

  @override
  String get timelineEmpty =>
      'Load two follower exports to start your timeline.';

  @override
  String get noUnfollows => 'No unfollows';

  @override
  String get oneLostFollower => '1 profile no longer following you';

  @override
  String lostFollowers(String arg0) {
    return '$arg0 profiles no longer following you';
  }

  @override
  String get exportComparison => 'Export comparison';

  @override
  String get estimatedDate => 'Start date estimated from the old JSON file.';

  @override
  String dateInterval(String arg0, String arg1) {
    return 'From $arg0 to $arg1';
  }

  @override
  String get from => 'from';

  @override
  String get to => 'to';

  @override
  String get whitelistCountLabel => 'Whitelisted profiles:';

  @override
  String get whitelistCountSemantics => 'Whitelisted profiles';

  @override
  String get listView => 'List';

  @override
  String get gridView => 'Grid';

  @override
  String get clearWhitelist => 'Clear whitelist';

  @override
  String get searchProfile => 'Search profiles';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noProfilesFound => 'No profiles found';

  @override
  String get emptyWhitelist => 'Your whitelist is empty';

  @override
  String get emptyWhitelistDescription =>
      'Add profiles to your whitelist to exclude them\nfrom the non-follower list.\n\nYou can add profiles from the Report\nby tapping the heart icon\non a profile\'s card.';

  @override
  String get openProfile => 'Open profile';

  @override
  String get removeFromWhitelist => 'Remove from whitelist';

  @override
  String get remove => 'Remove';

  @override
  String get excludedFromReport => 'Excluded from the report';

  @override
  String get openInstagramProfile => 'Open Instagram profile';

  @override
  String get clearWhitelistConfirmation =>
      'Are you sure you want to remove every profile from your whitelist? This cannot be undone.';

  @override
  String get clearWhitelistAction => 'Clear all';

  @override
  String duplicateArchiveFile(String arg0) {
    return 'Duplicate file name in archive: $arg0';
  }

  @override
  String unreadableArchiveFile(String arg0) {
    return 'Unable to read $arg0 in the archive';
  }

  @override
  String get noArchiveFiles =>
      'No followers*.json or following*.json files were found in the archive';

  @override
  String get pickJsonTitle =>
      'Select Instagram JSON files (followers_*.json, following_*.json)';

  @override
  String get pickArchiveTitle => 'Select your Instagram ZIP archive';

  @override
  String get selectValidFiles => 'Select followers*.json or following*.json';

  @override
  String get chronologicalImportError =>
      'The date must be the same as or later than the last import.';

  @override
  String get invalidProfileMatch => 'Invalid or duplicate profile match.';

  @override
  String invalidInstagramFormat(String arg0) {
    return 'Invalid Instagram format: $arg0';
  }

  @override
  String unrecognizedProfiles(String arg0) {
    return 'No recognizable profiles in $arg0';
  }

  @override
  String get notificationDelay => 'Delay';

  @override
  String get invalidNotificationDelay => 'Enter a valid positive delay.';

  @override
  String get timeUnit => 'Time unit';

  @override
  String get milliseconds => 'Milliseconds';

  @override
  String get seconds => 'Seconds';

  @override
  String get minutes => 'Minutes';

  @override
  String get hours => 'Hours';

  @override
  String get days => 'Days';

  @override
  String get notificationDelayDescription =>
      'Decimal values are accepted. A new schedule replaces the previous test notification. Android may delay delivery to save battery.';

  @override
  String get schedule => 'Schedule';

  @override
  String get ghostProfilesTitle => 'Possible “ghost” profiles';

  @override
  String get ghostProfilesDescription =>
      'Instagram JSON exports may contain “ghost” profiles: accounts you no longer follow or that have been deleted.\n\nThese inconsistencies come from Instagram\'s data, not an app error. InstaLander processes the information in the files you upload.';

  @override
  String get gotIt => 'Got it';

  @override
  String get ad => 'Ad';

  @override
  String get adUnavailable => 'Ad unavailable';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyThreeMonths => 'Every 3 months';

  @override
  String get everySixMonths => 'Every 6 months';

  @override
  String get required => 'Required';

  @override
  String get setUpReport => 'Set up your report';

  @override
  String get setUpReportDescription =>
      'To get started, add your Instagram JSON files containing your followers and the accounts you follow.';

  @override
  String get requiredFiles => 'REQUIRED FILES';

  @override
  String get standardJson => 'Standard JSON format';

  @override
  String get exportGuide => 'How to export your Instagram information';

  @override
  String get loadJson => 'Load JSON';

  @override
  String get loadZip => 'Load ZIP archive';

  @override
  String get reviewCountLabel => 'To review:';

  @override
  String get reviewCountSemantics => 'Profiles to review';

  @override
  String get possibleUsernameChanges => 'Possible username changes';

  @override
  String get usernameChangesDescription =>
      'These profiles share the same follow timestamp. They might be the same person, but this isn\'t certain. Only select matches you recognize; the rest will remain separate.';

  @override
  String followDate(String arg0) {
    return 'Followed: $arg0';
  }

  @override
  String get newUsername => 'New username';

  @override
  String get noMatch => 'Don\'t match';

  @override
  String get cancelImport => 'Cancel import';

  @override
  String get ignoreAll => 'Ignore all';

  @override
  String get confirmImport => 'Confirm and import';

  @override
  String get unknownDate => 'Unknown date';

  @override
  String get profileDetails => 'Profile details';

  @override
  String get followedOn => 'Followed on';

  @override
  String get doesNotFollowBack => 'Doesn\'t follow you back';

  @override
  String get dragToSelect => 'Drag your finger over an action to select it';

  @override
  String get manageWhitelist => '📋 Manage whitelist';

  @override
  String get yourWhitelist => 'Your whitelist';

  @override
  String get whitelistIsEmpty => 'Your whitelist is empty.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System (automatic)';

  @override
  String get languageDescription =>
      'Choose the app language or follow your phone.';

  @override
  String missingFileDescription(String arg0, String arg1, String arg2) {
    return 'We found your $arg0 file. To create your report, also load the $arg1 file ($arg2).';
  }

  @override
  String removeWhitelistConfirmation(String arg0) {
    return 'Remove \"$arg0\" from your whitelist?\nIt will appear in the non-follower list again.';
  }

  @override
  String get hideDebug => 'Hide debug options';

  @override
  String get hideDebugDescription =>
      'You can show them again by tapping the version 10 times.';

  @override
  String get debugHidden => 'Debug options hidden.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyDescription => 'How data is used and stored';

  @override
  String get cannotOpenPrivacyPolicy => 'Unable to open the privacy policy.';

  @override
  String get whiteIcon => 'Smiley face light';

  @override
  String get whiteIconDescription => 'Smiling is good for you.';

  @override
  String get glowDarkIcon => 'Smiley face dark';

  @override
  String get glowDarkIconDescription => 'Come to the dark side.';

  @override
  String get exportStep5of6 => 'STEP 5 OF 6';

  @override
  String get exportStep6of6 => 'STEP 6 OF 6';

  @override
  String get selectFollowDataTitle => 'Choose only followers and following';

  @override
  String get selectFollowDataDescription =>
      'Deselect every category, then select only the one for followers and following. You do not need messages, photos, videos or other information: InstaLander only uses these lists to create your report.';

  @override
  String get skip => 'Skip';

  @override
  String get driveDiscover => 'Your exports';

  @override
  String get driveDiscoverDescription =>
      'Exports saved by Instagram are listed newest first. Tap a card to import one.';

  @override
  String get driveNoExports =>
      'Instagram may still be transferring your export. Check again later or browse Drive for your files.';

  @override
  String get driveSyncTitle => 'Automatic Drive import';

  @override
  String get driveSyncDescription =>
      'Check Drive when opening the app and update followers while keeping your history. Keep exports for a single Instagram profile in the connected Drive account.';

  @override
  String get driveSyncSetup =>
      'Connect Google Drive and complete an initial followers and following import. If saving fails, check your Drive connection.';

  @override
  String get driveSyncBackground => 'Also check when the app is closed';

  @override
  String get driveSyncBackgroundDescription =>
      'Android runs a brief check when a connection and sufficient battery are available. Timing is approximate: the system may delay it.';

  @override
  String get driveSyncDaily => 'Daily';

  @override
  String get driveSyncWeekly => 'Weekly';

  @override
  String get driveSyncMonthly => 'Monthly';

  @override
  String get driveSyncPending =>
      'Export awaiting verification: files must remain unchanged between two checks before importing. At most two short follow-up checks run when the app is closed.';

  @override
  String get driveSyncAttention =>
      'Open Google Drive in the app to complete the import or reconnect. Username changes require confirmation.';

  @override
  String get driveSettingsDescription => 'Account, exports and imports';

  @override
  String get driveIntroTitle => 'Your exports, within reach';

  @override
  String get driveReadOnly => 'Read only';

  @override
  String get driveConnectedAccount => 'Connected account';

  @override
  String get driveAccountOptions => 'Account options';

  @override
  String get driveExports => 'Exports';

  @override
  String get driveBrowse => 'Browse Drive';

  @override
  String get driveBrowseDescription =>
      'Open a folder to explore it or select a ZIP. For JSON files, import the export folder to include all parts.';

  @override
  String get driveLatest => 'Latest';

  @override
  String get driveFolder => 'Folder';

  @override
  String get driveZip => 'ZIP archive';

  @override
  String driveExportDate(String date) {
    return 'Export from $date';
  }

  @override
  String get driveConnecting => 'Connecting to Google Drive…';

  @override
  String get driveLoading => 'Finding your files…';

  @override
  String get driveImporting => 'Importing…';

  @override
  String get driveErrorTitle => 'Something went wrong';

  @override
  String get driveNoExportsTitle => 'No exports available';

  @override
  String get driveEmptyTitle => 'No files to import';

  @override
  String get replayOnboarding => 'Replay onboarding';

  @override
  String get replayOnboardingDescription => 'Show the app introduction again';

  @override
  String get replayExportGuide => 'Replay export guide';

  @override
  String get replayExportGuideDescription =>
      'Review the steps to export your Instagram data';

  @override
  String get backToSettings => 'Back to settings';

  @override
  String get stateExport => 'Export app state';

  @override
  String get stateExportDescription =>
      'Save data, preferences and debug data to a ZIP archive';

  @override
  String get stateImport => 'Import app state';

  @override
  String get stateImportDescription =>
      'Restore data, preferences and debug data from a ZIP archive';

  @override
  String get stateImportTitle => 'Restore app state?';

  @override
  String get stateImportConfirmation =>
      'The current app state will be replaced by the selected file. Google Drive may require you to reconnect.';

  @override
  String get stateRestore => 'Restore';

  @override
  String get stateRestoring => 'Restoring app state…';

  @override
  String get stateExported => 'App state exported.';

  @override
  String get stateImported => 'App state restored.';

  @override
  String get stateInvalid =>
      'This file is not a valid or compatible InstaLander state archive.';

  @override
  String get stateTooLarge => 'The state archive exceeds the 128 MB limit.';

  @override
  String get stateTransferError =>
      'The operation failed. Try again; if restoration was interrupted, reopen the app to recover the previous state.';

  @override
  String get exportMethodTitle => 'How do you want to export your data?';

  @override
  String get exportMethodDescription =>
      'Choose where to save your Instagram information. We’ll guide you through your chosen method.';

  @override
  String get exportDriveDescription =>
      'Schedule automatic daily, weekly or monthly exports to Google Drive. Connect your Google account to InstaLander to import them.';

  @override
  String get exportLocalTitle => 'Local';

  @override
  String get exportLocalDescription =>
      'No account needs to be connected to InstaLander. Download your Instagram export to your device and import the files manually.';

  @override
  String get exportChangeMethod => 'Change method';

  @override
  String get driveGuideDestinationTitle => 'Choose Google Drive and a schedule';

  @override
  String get driveGuideDestinationDescription =>
      'Select “Export to external service”, choose Google Drive and set a daily, weekly or monthly frequency. If asked, choose how long exports should continue. Connect the Google account where you want to receive the files.';

  @override
  String get driveGuideDataTitle => 'Include only followers and following';

  @override
  String get driveGuideDataDescription =>
      'On the confirmation screen, open “Customize information”. Deselect everything and keep only followers and following. Set the date range to “All time” and the format to JSON so InstaLander can read the complete lists.';

  @override
  String get driveGuideStartTitle => 'Start your export to Drive';

  @override
  String get driveGuideStartDescription =>
      'Check your account, destination and schedule, then start the export. Confirm with your password if Instagram asks. Wait for Meta to finish the transfer: the files may not appear in Google Drive immediately.';

  @override
  String get driveGuideImportTitle => 'Connect Drive to InstaLander';

  @override
  String get driveGuideImportDescription =>
      'Return to InstaLander and open Settings → Google Drive. Connect the same Google account and import the available export. You can then enable automatic importing and choose how often to check, including while the app is closed. This setting is separate from the export schedule you chose on Instagram.';

  @override
  String get appIconChangeNotice =>
      'The icon changes when you return to your phone’s Home screen.';

  @override
  String get storageTitle => 'Storage and history';

  @override
  String get storageHighTitle => 'Free up app storage';

  @override
  String storageUsage(String size) {
    return 'Report and Timeline data use $size MB.';
  }

  @override
  String storageCleanupDescription(int count) {
    return 'Imports older than 12 months that can be removed: $count. The last two follower imports, comparison data, current report and whitelist will be kept. Original files on your phone and Google Drive will not be touched.';
  }

  @override
  String get storageNothingOld =>
      'There are no old imports to remove. The current report and the last two imports are always kept.';

  @override
  String get storageAutomatic => 'Automatic history cleanup';

  @override
  String get storageAutomaticDescription =>
      'When opening the app or after an import, if data exceeds 50 MB, remove history older than 12 months. Keep the report, whitelist and last two follower imports.';

  @override
  String get storageCleanAction => 'Clean up old data';

  @override
  String get storageSave => 'Save';

  @override
  String storageCleaned(int count) {
    return 'Cleanup complete. Imports removed: $count.';
  }

  @override
  String get storageCleanupError =>
      'Cleanup could not be completed. Try again later.';

  @override
  String get storageSection => 'Storage';

  @override
  String get storageSettingsDescription =>
      'Manage imported files, cache and temporary images.';

  @override
  String get storageDiskTotal => 'Files and cache on this device';

  @override
  String get storageFiles => 'Imported files';

  @override
  String get storageFilesDescription =>
      'Uploaded exports and report history. Your whitelist and settings are kept.';

  @override
  String get storageDeleteFiles => 'Delete imported files';

  @override
  String get storageDeleteFilesConfirmation =>
      'Imported data and Timeline history will be deleted. Import an export to rebuild the report. Automatic Drive sync will be paused. Your whitelist, settings and original files on your phone and Google Drive will be kept.';

  @override
  String get storageCache => 'Data cache';

  @override
  String get storageCacheDescription =>
      'Temporary data that makes reports load faster. It can be recreated without losing history.';

  @override
  String get storageClearCache => 'Clear cache';

  @override
  String get storagePhotos => 'Previews and images';

  @override
  String get storagePhotosDescription =>
      'Profile photos and interface images temporarily kept in memory. Clearing them does not affect followers or imported files.';

  @override
  String get storageClearPhotos => 'Remove previews';

  @override
  String get storageMemoryBadge => 'RAM';

  @override
  String get storageScopeNote =>
      'The total covers imported files and data cache, not the app installation. Images are a temporary RAM cache and are counted separately.';

  @override
  String get storageMaintenance => 'Maintenance';

  @override
  String get storageOldDataDescription =>
      'Keep the last 12 months and the data needed for comparisons.';

  @override
  String get storageCategoryCleared => 'Category cleared.';
}
