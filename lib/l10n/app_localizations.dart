import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('it'),
  ];

  /// No description provided for @driveTitle.
  ///
  /// In it, this message translates to:
  /// **'Google Drive'**
  String get driveTitle;

  /// No description provided for @driveDescription.
  ///
  /// In it, this message translates to:
  /// **'Trova e importa le esportazioni salvate da Instagram su Google Drive. Puoi usare cartelle con file JSON oppure archivi ZIP.'**
  String get driveDescription;

  /// No description provided for @driveConnect.
  ///
  /// In it, this message translates to:
  /// **'Collega Google Drive'**
  String get driveConnect;

  /// No description provided for @driveDisconnect.
  ///
  /// In it, this message translates to:
  /// **'Scollega Google Drive'**
  String get driveDisconnect;

  /// No description provided for @driveRefresh.
  ///
  /// In it, this message translates to:
  /// **'Controlla nuove esportazioni'**
  String get driveRefresh;

  /// No description provided for @driveRoot.
  ///
  /// In it, this message translates to:
  /// **'Il mio Drive'**
  String get driveRoot;

  /// No description provided for @driveImportFolder.
  ///
  /// In it, this message translates to:
  /// **'Importa questa esportazione'**
  String get driveImportFolder;

  /// No description provided for @driveImportModeTitle.
  ///
  /// In it, this message translates to:
  /// **'Come vuoi importare l’esportazione?'**
  String get driveImportModeTitle;

  /// No description provided for @driveEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna cartella, archivio ZIP o lista di follower e seguiti trovata qui. Aggiorna quando l’esportazione di Instagram è pronta.'**
  String get driveEmpty;

  /// No description provided for @driveImportComplete.
  ///
  /// In it, this message translates to:
  /// **'Esportazione importata da Google Drive.'**
  String get driveImportComplete;

  /// No description provided for @driveChooseFolder.
  ///
  /// In it, this message translates to:
  /// **'Seleziona una cartella più specifica che contenga una sola esportazione Instagram.'**
  String get driveChooseFolder;

  /// No description provided for @driveNotConfigured.
  ///
  /// In it, this message translates to:
  /// **'Il collegamento a Google Drive non è ancora configurato per questa versione dell’app.'**
  String get driveNotConfigured;

  /// No description provided for @driveError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere Google Drive. Controlla la connessione e riprova.'**
  String get driveError;

  /// No description provided for @driveNoFiles.
  ///
  /// In it, this message translates to:
  /// **'Non sono state trovate liste di follower in questa esportazione. Apri la cartella che contiene followers_*.json oppure scegli il relativo ZIP.'**
  String get driveNoFiles;

  /// No description provided for @driveMultipleExports.
  ///
  /// In it, this message translates to:
  /// **'Questa cartella contiene più esportazioni. Apri la sottocartella dell’esportazione da importare.'**
  String get driveMultipleExports;

  /// No description provided for @driveTooLarge.
  ///
  /// In it, this message translates to:
  /// **'L’esportazione supera il limite di 128 MB. Scegli una cartella o uno ZIP con solo follower e seguiti.'**
  String get driveTooLarge;

  /// No description provided for @drivePermission.
  ///
  /// In it, this message translates to:
  /// **'Accesso a Drive non autorizzato. Verifica i permessi del collegamento e riprova.'**
  String get drivePermission;

  /// No description provided for @driveNotFound.
  ///
  /// In it, this message translates to:
  /// **'La cartella o il file non è più disponibile. Torna a Il mio Drive e selezionalo di nuovo.'**
  String get driveNotFound;

  /// No description provided for @driveRateLimited.
  ///
  /// In it, this message translates to:
  /// **'Google Drive ha temporaneamente limitato le richieste. Riprova tra qualche minuto.'**
  String get driveRateLimited;

  /// No description provided for @timelineHelpTitle.
  ///
  /// In it, this message translates to:
  /// **'Come leggere la Timeline'**
  String get timelineHelpTitle;

  /// No description provided for @timelineNewFollowers.
  ///
  /// In it, this message translates to:
  /// **'{count} nuovi'**
  String timelineNewFollowers(int count);

  /// No description provided for @timelineLostFollowers.
  ///
  /// In it, this message translates to:
  /// **'{count} persi'**
  String timelineLostFollowers(int count);

  /// No description provided for @archiveImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Come vuoi importare lo ZIP?'**
  String get archiveImportTitle;

  /// No description provided for @archiveFollowersOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo follower'**
  String get archiveFollowersOnly;

  /// No description provided for @archiveFollowersOnlyDescription.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna i follower e conserva i seguiti, la cronologia e la whitelist.'**
  String get archiveFollowersOnlyDescription;

  /// No description provided for @archiveRestart.
  ///
  /// In it, this message translates to:
  /// **'Ricomincia da zero'**
  String get archiveRestart;

  /// No description provided for @archiveRestartDescription.
  ///
  /// In it, this message translates to:
  /// **'Importa follower e seguiti, eliminando la cronologia e la whitelist precedenti.'**
  String get archiveRestartDescription;

  /// No description provided for @archiveRestartRequiresBoth.
  ///
  /// In it, this message translates to:
  /// **'Per ricominciare da zero, lo ZIP deve contenere sia i follower sia i seguiti.'**
  String get archiveRestartRequiresBoth;

  /// No description provided for @timelineFileCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 file caricato} other{{count} file caricati}}'**
  String timelineFileCount(int count);

  /// No description provided for @duplicateFollowerTitle.
  ///
  /// In it, this message translates to:
  /// **'File follower già importato'**
  String get duplicateFollowerTitle;

  /// No description provided for @duplicateFollowerDescription.
  ///
  /// In it, this message translates to:
  /// **'Hai già importato «{arg0}». L’importazione è stata bloccata. Seleziona i file di una nuova esportazione.'**
  String duplicateFollowerDescription(String arg0);

  /// No description provided for @timelineProfilesView.
  ///
  /// In it, this message translates to:
  /// **'Profili'**
  String get timelineProfilesView;

  /// No description provided for @timelineFilesView.
  ///
  /// In it, this message translates to:
  /// **'File importati'**
  String get timelineFilesView;

  /// No description provided for @timelineFilesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora importato file.'**
  String get timelineFilesEmpty;

  /// No description provided for @timelineLegacyImport.
  ///
  /// In it, this message translates to:
  /// **'Importazione precedente'**
  String get timelineLegacyImport;

  /// No description provided for @timelineRemoveFile.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi importazione'**
  String get timelineRemoveFile;

  /// No description provided for @timelineRemoveFileDescription.
  ///
  /// In it, this message translates to:
  /// **'Vuoi rimuovere «{arg0}» dalla cronologia? Il Report e la Timeline verranno ricalcolati con i file rimasti.'**
  String timelineRemoveFileDescription(String arg0);

  /// No description provided for @timelineRemoveFileError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile rimuovere l’importazione.'**
  String get timelineRemoveFileError;

  /// No description provided for @exportArtifacts.
  ///
  /// In it, this message translates to:
  /// **'Artefatti dell’esportazione di Instagram'**
  String get exportArtifacts;

  /// No description provided for @addToWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi alla whitelist'**
  String get addToWhitelist;

  /// No description provided for @pickInstagramFilesTitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona file JSON o un archivio ZIP di Instagram'**
  String get pickInstagramFilesTitle;

  /// No description provided for @pickOneArchiveOrJson.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un solo archivio ZIP oppure uno o più file JSON.'**
  String get pickOneArchiveOrJson;

  /// No description provided for @followerWhitelistTitle.
  ///
  /// In it, this message translates to:
  /// **'Filtro per numero di follower'**
  String get followerWhitelistTitle;

  /// No description provided for @followerWhitelistDescription.
  ///
  /// In it, this message translates to:
  /// **'Permette di inserire automaticamente nella whitelist tutti i profili con un numero di follower superiore alla soglia impostata. Potrebbe richiedere qualche minuto.'**
  String get followerWhitelistDescription;

  /// No description provided for @followerWhitelistThreshold.
  ///
  /// In it, this message translates to:
  /// **'Soglia follower'**
  String get followerWhitelistThreshold;

  /// No description provided for @followerWhitelistStart.
  ///
  /// In it, this message translates to:
  /// **'Controlla e aggiungi'**
  String get followerWhitelistStart;

  /// No description provided for @followerWhitelistProgress.
  ///
  /// In it, this message translates to:
  /// **'Profili controllati: {arg0} di {arg1}'**
  String followerWhitelistProgress(String arg0, String arg1);

  /// No description provided for @followerWhitelistResult.
  ///
  /// In it, this message translates to:
  /// **'Aggiunti alla whitelist: {arg0}. Conteggio non disponibile: {arg1}.'**
  String followerWhitelistResult(String arg0, String arg1);

  /// No description provided for @followerWhitelistRateLimited.
  ///
  /// In it, this message translates to:
  /// **'Instagram ha limitato le richieste. Il controllo si è fermato e ha salvato le corrispondenze già trovate.'**
  String get followerWhitelistRateLimited;

  /// No description provided for @sortDateDescendingLong.
  ///
  /// In it, this message translates to:
  /// **'Data decrescente (Più recenti prima)'**
  String get sortDateDescendingLong;

  /// No description provided for @sortDateAscendingLong.
  ///
  /// In it, this message translates to:
  /// **'Data crescente (Più vecchi prima)'**
  String get sortDateAscendingLong;

  /// No description provided for @sortAlphabeticalAscending.
  ///
  /// In it, this message translates to:
  /// **'Alfabetico (A-Z)'**
  String get sortAlphabeticalAscending;

  /// No description provided for @sortAlphabeticalDescending.
  ///
  /// In it, this message translates to:
  /// **'Alfabetico (Z-A)'**
  String get sortAlphabeticalDescending;

  /// No description provided for @cannotSavePreference.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare la preferenza'**
  String get cannotSavePreference;

  /// No description provided for @initializationError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l\'inizializzazione: {arg0}'**
  String initializationError(String arg0);

  /// No description provided for @deleteDataError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l’eliminazione dei dati: {arg0}'**
  String deleteDataError(String arg0);

  /// No description provided for @loadFilesError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il caricamento dei file: {arg0}'**
  String loadFilesError(String arg0);

  /// No description provided for @loadArchiveError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il caricamento dell’archivio ZIP: {arg0}'**
  String loadArchiveError(String arg0);

  /// No description provided for @saveWhitelistError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare la whitelist: {arg0}'**
  String saveWhitelistError(String arg0);

  /// No description provided for @originalIcon.
  ///
  /// In it, this message translates to:
  /// **'Instander chiara'**
  String get originalIcon;

  /// No description provided for @darkIcon.
  ///
  /// In it, this message translates to:
  /// **'Instander scura'**
  String get darkIcon;

  /// No description provided for @systemDefault.
  ///
  /// In it, this message translates to:
  /// **'Predefinito di sistema'**
  String get systemDefault;

  /// No description provided for @light.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get dark;

  /// No description provided for @cannotOpenProfile.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il profilo.'**
  String get cannotOpenProfile;

  /// No description provided for @report.
  ///
  /// In it, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @timeline.
  ///
  /// In it, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @whitelist.
  ///
  /// In it, this message translates to:
  /// **'Whitelist'**
  String get whitelist;

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @reportTitlePrefix.
  ///
  /// In it, this message translates to:
  /// **'Il tuo '**
  String get reportTitlePrefix;

  /// No description provided for @reportTitleEmphasis.
  ///
  /// In it, this message translates to:
  /// **'unfollower'**
  String get reportTitleEmphasis;

  /// No description provided for @reportTitleSuffix.
  ///
  /// In it, this message translates to:
  /// **' report'**
  String get reportTitleSuffix;

  /// No description provided for @error.
  ///
  /// In it, this message translates to:
  /// **'Errore'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get retry;

  /// No description provided for @followersFileLabel.
  ///
  /// In it, this message translates to:
  /// **'dei follower'**
  String get followersFileLabel;

  /// No description provided for @followingFileLabel.
  ///
  /// In it, this message translates to:
  /// **'dei seguiti'**
  String get followingFileLabel;

  /// No description provided for @missingFile.
  ///
  /// In it, this message translates to:
  /// **'Manca un file'**
  String get missingFile;

  /// No description provided for @loadMissingFile.
  ///
  /// In it, this message translates to:
  /// **'Carica file\n{arg0}'**
  String loadMissingFile(String arg0);

  /// No description provided for @orLoadZip.
  ///
  /// In it, this message translates to:
  /// **'Oppure carica un archivio ZIP'**
  String get orLoadZip;

  /// No description provided for @allDone.
  ///
  /// In it, this message translates to:
  /// **'Tutto a posto!'**
  String get allDone;

  /// No description provided for @sortDateDescending.
  ///
  /// In it, this message translates to:
  /// **'Data decrescente'**
  String get sortDateDescending;

  /// No description provided for @sortDateAscending.
  ///
  /// In it, this message translates to:
  /// **'Data crescente'**
  String get sortDateAscending;

  /// No description provided for @newestFirst.
  ///
  /// In it, this message translates to:
  /// **'(Più recenti prima)'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In it, this message translates to:
  /// **'(Più vecchi prima)'**
  String get oldestFirst;

  /// No description provided for @newest.
  ///
  /// In it, this message translates to:
  /// **'Più recenti'**
  String get newest;

  /// No description provided for @oldest.
  ///
  /// In it, this message translates to:
  /// **'Più vecchi'**
  String get oldest;

  /// No description provided for @nameAscending.
  ///
  /// In it, this message translates to:
  /// **'Nome A-Z'**
  String get nameAscending;

  /// No description provided for @nameDescending.
  ///
  /// In it, this message translates to:
  /// **'Nome Z-A'**
  String get nameDescending;

  /// No description provided for @selectFilesError.
  ///
  /// In it, this message translates to:
  /// **'Errore selezione file: {arg0}'**
  String selectFilesError(String arg0);

  /// No description provided for @selectArchiveError.
  ///
  /// In it, this message translates to:
  /// **'Errore selezione archivio ZIP: {arg0}'**
  String selectArchiveError(String arg0);

  /// No description provided for @exportDateHelp.
  ///
  /// In it, this message translates to:
  /// **'Data dell’esportazione Instagram (non la data dei singoli follow)'**
  String get exportDateHelp;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @importAction.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get importAction;

  /// No description provided for @everyoneFollowsBack.
  ///
  /// In it, this message translates to:
  /// **'Tutti ricambiano il follow! 🎉'**
  String get everyoneFollowsBack;

  /// No description provided for @noProfilesToReview.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono profili da controllare.'**
  String get noProfilesToReview;

  /// No description provided for @onboardingStep1of4.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 1 DI 4'**
  String get onboardingStep1of4;

  /// No description provided for @privateReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo report, privato.'**
  String get privateReportTitle;

  /// No description provided for @privateReportDescription.
  ///
  /// In it, this message translates to:
  /// **'InstaLander confronta follower e seguiti per mostrarti chi non ricambia il follow. Il confronto avviene sul dispositivo, senza accedere a Instagram né chiederti la password. Puoi usare file locali oppure scegliere di collegare Google Drive.'**
  String get privateReportDescription;

  /// No description provided for @onboardingStep2of4.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 2 DI 4'**
  String get onboardingStep2of4;

  /// No description provided for @loadReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Carica e consulta il report'**
  String get loadReportTitle;

  /// No description provided for @loadReportDescription.
  ///
  /// In it, this message translates to:
  /// **'Importa i file JSON o lo ZIP di Instagram dal dispositivo, senza collegare account. In alternativa, usa Google Drive per ricevere esportazioni periodiche e attiva l’importazione automatica nelle Impostazioni. La guida all’esportazione spiega entrambi i metodi. Nel Report puoi ordinare i profili e aprirli su Instagram.'**
  String get loadReportDescription;

  /// No description provided for @onboardingStep3of4.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 3 DI 4'**
  String get onboardingStep3of4;

  /// No description provided for @chooseWhitelistTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli chi tenere nella whitelist'**
  String get chooseWhitelistTitle;

  /// No description provided for @chooseWhitelistDescription.
  ///
  /// In it, this message translates to:
  /// **'Vuoi continuare a seguire qualcuno anche se non ti segue? Aggiungilo alla whitelist per escluderlo dal Report. Le tue scelte vengono mantenute anche quando importi nuovi dati, dal dispositivo o da Google Drive. Puoi rivederle e rimuoverle nella scheda Whitelist.'**
  String get chooseWhitelistDescription;

  /// No description provided for @onboardingStep4of4.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 4 DI 4'**
  String get onboardingStep4of4;

  /// No description provided for @timelineIntroTitle.
  ///
  /// In it, this message translates to:
  /// **'Segui i cambiamenti nella timeline'**
  String get timelineIntroTitle;

  /// No description provided for @timelineIntroDescription.
  ///
  /// In it, this message translates to:
  /// **'A ogni nuova importazione, manuale o automatica da Google Drive, la Timeline confronta le esportazioni e mostra i follower nuovi e quelli persi. Puoi consultare gli intervalli e i file importati, riconoscendo quelli provenienti da Drive. La data esatta dell’unfollow non è disponibile.'**
  String get timelineIntroDescription;

  /// No description provided for @exportStep1of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 1 DI 6'**
  String get exportStep1of6;

  /// No description provided for @accountsCenterTitle.
  ///
  /// In it, this message translates to:
  /// **'Apri il Centro gestione account'**
  String get accountsCenterTitle;

  /// No description provided for @accountsCenterDescription.
  ///
  /// In it, this message translates to:
  /// **'Apri Instagram, vai sul tuo profilo e tocca il menu ≡ in alto. Entra nel Centro gestione account.'**
  String get accountsCenterDescription;

  /// No description provided for @exportStep2of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 2 DI 6'**
  String get exportStep2of6;

  /// No description provided for @requestDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Richiedi una copia dei dati'**
  String get requestDataTitle;

  /// No description provided for @requestDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Apri “Le tue informazioni e autorizzazioni” e scegli “Esporta le tue informazioni”, poi “Crea esportazione”. Seleziona il tuo account Instagram.'**
  String get requestDataDescription;

  /// No description provided for @exportStep3of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 3 DI 6'**
  String get exportStep3of6;

  /// No description provided for @chooseJsonTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli il formato JSON'**
  String get chooseJsonTitle;

  /// No description provided for @chooseJsonDescription.
  ///
  /// In it, this message translates to:
  /// **'Nelle opzioni di esportazione scegli il formato JSON, poi invia la richiesta.'**
  String get chooseJsonDescription;

  /// No description provided for @exportStep4of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 4 DI 6'**
  String get exportStep4of6;

  /// No description provided for @exportDateRangeTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli «Sempre» come intervallo'**
  String get exportDateRangeTitle;

  /// No description provided for @exportDateRangeDescription.
  ///
  /// In it, this message translates to:
  /// **'Seleziona «Esporta sul dispositivo». Nelle opzioni di esportazione, apri «Intervallo di date» e seleziona «Sempre». Così Instagram include l’intera lista dei follower e dei seguiti.'**
  String get exportDateRangeDescription;

  /// No description provided for @downloadArchiveTitle.
  ///
  /// In it, this message translates to:
  /// **'Scarica ed estrai l’archivio'**
  String get downloadArchiveTitle;

  /// No description provided for @downloadArchiveDescription.
  ///
  /// In it, this message translates to:
  /// **'Quando Instagram ti avvisa che l’esportazione è pronta, scarica lo ZIP. Puoi caricare direttamente l’archivio nell’app oppure estrarlo e selezionare tutti i file followers_*.json e following_*.json, di solito nella cartella followers_and_following.'**
  String get downloadArchiveDescription;

  /// No description provided for @saveOnboardingError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare il completamento: {arg0}'**
  String saveOnboardingError(String arg0);

  /// No description provided for @back.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get back;

  /// No description provided for @backToReport.
  ///
  /// In it, this message translates to:
  /// **'Torna al report'**
  String get backToReport;

  /// No description provided for @startApp.
  ///
  /// In it, this message translates to:
  /// **'Procedi nell\'app'**
  String get startApp;

  /// No description provided for @next.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get next;

  /// No description provided for @oneTapToDeveloper.
  ///
  /// In it, this message translates to:
  /// **'Ancora un tocco per attivare la modalità sviluppatore'**
  String get oneTapToDeveloper;

  /// No description provided for @tapsToDeveloper.
  ///
  /// In it, this message translates to:
  /// **'Ancora {arg0} tocchi per attivare la modalità sviluppatore'**
  String tapsToDeveloper(String arg0);

  /// No description provided for @enablingDeveloper.
  ///
  /// In it, this message translates to:
  /// **'Attivazione della modalità sviluppatore…'**
  String get enablingDeveloper;

  /// No description provided for @developerEnabled.
  ///
  /// In it, this message translates to:
  /// **'Modalità sviluppatore attivata'**
  String get developerEnabled;

  /// No description provided for @developerEnableError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile attivare la modalità sviluppatore. Riprova.'**
  String get developerEnableError;

  /// No description provided for @appearance.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get appearance;

  /// No description provided for @materialThemeDescription.
  ///
  /// In it, this message translates to:
  /// **'Layout e componenti Material 3'**
  String get materialThemeDescription;

  /// No description provided for @oneUiThemeDescription.
  ///
  /// In it, this message translates to:
  /// **'Interfaccia One UI con navigazione a pillola'**
  String get oneUiThemeDescription;

  /// No description provided for @brightness.
  ///
  /// In it, this message translates to:
  /// **'Luminosità'**
  String get brightness;

  /// No description provided for @brightnessDescription.
  ///
  /// In it, this message translates to:
  /// **'Scegli una luminosità fissa oppure segui il dispositivo.'**
  String get brightnessDescription;

  /// No description provided for @system.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @appIcon.
  ///
  /// In it, this message translates to:
  /// **'Icona dell’app'**
  String get appIcon;

  /// No description provided for @lightIcon.
  ///
  /// In it, this message translates to:
  /// **'Instander chiara'**
  String get lightIcon;

  /// No description provided for @lightIconDescription.
  ///
  /// In it, this message translates to:
  /// **'Un volto familiare.'**
  String get lightIconDescription;

  /// No description provided for @darkIconTitle.
  ///
  /// In it, this message translates to:
  /// **'Instander scura'**
  String get darkIconTitle;

  /// No description provided for @darkIconDescription.
  ///
  /// In it, this message translates to:
  /// **'Black is the new black'**
  String get darkIconDescription;

  /// No description provided for @behavior.
  ///
  /// In it, this message translates to:
  /// **'Comportamento'**
  String get behavior;

  /// No description provided for @openProfilesInBrowser.
  ///
  /// In it, this message translates to:
  /// **'Apri i profili nel browser'**
  String get openProfilesInBrowser;

  /// No description provided for @showProfilePhotos.
  ///
  /// In it, this message translates to:
  /// **'Mostra le foto profilo'**
  String get showProfilePhotos;

  /// No description provided for @showProfilePhotosDescription.
  ///
  /// In it, this message translates to:
  /// **'Cerca le foto sulle pagine pubbliche di Instagram. Se non sono disponibili, mostra le iniziali.'**
  String get showProfilePhotosDescription;

  /// No description provided for @openBrowserDescription.
  ///
  /// In it, this message translates to:
  /// **'Usa il browser predefinito del dispositivo.'**
  String get openBrowserDescription;

  /// No description provided for @openInstagramDescription.
  ///
  /// In it, this message translates to:
  /// **'Usa l’app Instagram; se non è installata, usa il browser.'**
  String get openInstagramDescription;

  /// No description provided for @savePreferenceError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare la preferenza.'**
  String get savePreferenceError;

  /// No description provided for @autoWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Whitelist automatica all’importazione'**
  String get autoWhitelist;

  /// No description provided for @autoWhitelistDescription.
  ///
  /// In it, this message translates to:
  /// **'Dalla seconda esportazione dei follower, aggiunge i profili che seguivi già e che non risultano mai tra i follower importati. Chi smette di seguirti resta nel Report.'**
  String get autoWhitelistDescription;

  /// No description provided for @followerTrackingNotifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get followerTrackingNotifications;

  /// No description provided for @followerTrackingAutomatic.
  ///
  /// In it, this message translates to:
  /// **'Controllo automatico'**
  String get followerTrackingAutomatic;

  /// No description provided for @followerTrackingDescription.
  ///
  /// In it, this message translates to:
  /// **'Controlla il numero di follower all’attivazione e poi una volta al giorno. Ti avvisa solo quando il conteggio diminuisce. Gli aumenti vengono registrati senza notifiche. Con il toggle disattivato, l’app non gira in background per controllare i follower.'**
  String get followerTrackingDescription;

  /// No description provided for @followerTrackingChooseProfile.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un profilo per attivare il tracciamento.'**
  String get followerTrackingChooseProfile;

  /// No description provided for @followerTrackingAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi profilo tracciato'**
  String get followerTrackingAdd;

  /// No description provided for @followerTrackingEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica profilo tracciato'**
  String get followerTrackingEdit;

  /// No description provided for @followerTrackingRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi profilo tracciato'**
  String get followerTrackingRemove;

  /// No description provided for @followerTrackingUsername.
  ///
  /// In it, this message translates to:
  /// **'Nome utente Instagram'**
  String get followerTrackingUsername;

  /// No description provided for @followerTrackingInvalidUsername.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un nome utente Instagram valido.'**
  String get followerTrackingInvalidUsername;

  /// No description provided for @followerTrackingSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get followerTrackingSave;

  /// No description provided for @followerTrackingUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Impossibile attivare il tracciamento. Controlla che le notifiche siano consentite nelle impostazioni di Android.'**
  String get followerTrackingUnavailable;

  /// No description provided for @followerTrackingError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aggiornare le impostazioni di tracciamento.'**
  String get followerTrackingError;

  /// No description provided for @instagramReminder.
  ///
  /// In it, this message translates to:
  /// **'Promemoria Instagram'**
  String get instagramReminder;

  /// No description provided for @reminderDescription.
  ///
  /// In it, this message translates to:
  /// **'Ricorda di richiedere il download delle tue informazioni. Notifica locale, senza mantenere l’app attiva.'**
  String get reminderDescription;

  /// No description provided for @androidOnly.
  ///
  /// In it, this message translates to:
  /// **'Disponibile nell’app Android.'**
  String get androidOnly;

  /// No description provided for @allowReminderNotifications.
  ///
  /// In it, this message translates to:
  /// **'Consenti le notifiche nelle impostazioni di sistema per attivare il promemoria.'**
  String get allowReminderNotifications;

  /// No description provided for @setReminderError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile impostare il promemoria: {arg0}'**
  String setReminderError(String arg0);

  /// No description provided for @saveReminderFrequencyError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare la frequenza: {arg0}'**
  String saveReminderFrequencyError(String arg0);

  /// No description provided for @about.
  ///
  /// In it, this message translates to:
  /// **'Informazioni'**
  String get about;

  /// No description provided for @version.
  ///
  /// In it, this message translates to:
  /// **'Versione'**
  String get version;

  /// No description provided for @project.
  ///
  /// In it, this message translates to:
  /// **'Progetto'**
  String get project;

  /// No description provided for @advertisingPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Privacy pubblicitaria'**
  String get advertisingPrivacy;

  /// No description provided for @manageConsent.
  ///
  /// In it, this message translates to:
  /// **'Gestisci le preferenze di consenso'**
  String get manageConsent;

  /// No description provided for @noConsentOptions.
  ///
  /// In it, this message translates to:
  /// **'Al momento non sono disponibili opzioni di consenso pubblicitario.'**
  String get noConsentOptions;

  /// No description provided for @cannotOpenRepository.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire la repository'**
  String get cannotOpenRepository;

  /// No description provided for @testNotificationScheduled.
  ///
  /// In it, this message translates to:
  /// **'Notifica di prova programmata.'**
  String get testNotificationScheduled;

  /// No description provided for @testNotificationSent.
  ///
  /// In it, this message translates to:
  /// **'Notifica di prova inviata.'**
  String get testNotificationSent;

  /// No description provided for @allowTestNotifications.
  ///
  /// In it, this message translates to:
  /// **'Consenti le notifiche di InstaLander nelle impostazioni di sistema.'**
  String get allowTestNotifications;

  /// No description provided for @testNotificationError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile inviare o programmare la notifica di prova.'**
  String get testNotificationError;

  /// No description provided for @testDataAdded.
  ///
  /// In it, this message translates to:
  /// **'Dati di prova aggiunti: {arg0}'**
  String testDataAdded(String arg0);

  /// No description provided for @buildMode.
  ///
  /// In it, this message translates to:
  /// **'Modalità di compilazione'**
  String get buildMode;

  /// No description provided for @debugDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Genera profili casuali con prefisso debug_. I dati di prova sono temporanei: scompaiono al riavvio o quando importi nuovi JSON. I dati importati restano conservati.'**
  String get debugDataDescription;

  /// No description provided for @advertising.
  ///
  /// In it, this message translates to:
  /// **'Pubblicità'**
  String get advertising;

  /// No description provided for @advertisingDescription.
  ///
  /// In it, this message translates to:
  /// **'Mostra gli annunci nel report, dopo il consenso richiesto.'**
  String get advertisingDescription;

  /// No description provided for @populateTimeline.
  ///
  /// In it, this message translates to:
  /// **'Popola timeline'**
  String get populateTimeline;

  /// No description provided for @populateTimelineDescription.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi intervalli e unfollow di prova'**
  String get populateTimelineDescription;

  /// No description provided for @populateWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Popola whitelist'**
  String get populateWhitelist;

  /// No description provided for @populateWhitelistDescription.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi profili di prova alla whitelist'**
  String get populateWhitelistDescription;

  /// No description provided for @populateReport.
  ///
  /// In it, this message translates to:
  /// **'Popola report'**
  String get populateReport;

  /// No description provided for @populateReportDescription.
  ///
  /// In it, this message translates to:
  /// **'Genera follower e seguiti di prova'**
  String get populateReportDescription;

  /// No description provided for @sendTestNotification.
  ///
  /// In it, this message translates to:
  /// **'Invia notifica di prova'**
  String get sendTestNotification;

  /// No description provided for @sendTestNotificationDescription.
  ///
  /// In it, this message translates to:
  /// **'Mostra subito una notifica sul dispositivo'**
  String get sendTestNotificationDescription;

  /// No description provided for @scheduleTestNotification.
  ///
  /// In it, this message translates to:
  /// **'Programma notifica di prova'**
  String get scheduleTestNotification;

  /// No description provided for @scheduleTestNotificationDescription.
  ///
  /// In it, this message translates to:
  /// **'Scegli liberamente il tempo di attesa'**
  String get scheduleTestNotificationDescription;

  /// No description provided for @clearAllData.
  ///
  /// In it, this message translates to:
  /// **'Cancella tutti i dati'**
  String get clearAllData;

  /// No description provided for @clearAllDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Rimuove file importati, timeline, whitelist, promemoria e preferenze'**
  String get clearAllDataDescription;

  /// No description provided for @changeIconError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile cambiare icona: {arg0}'**
  String changeIconError(String arg0);

  /// No description provided for @clearAllDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Cancellare tutti i dati?'**
  String get clearAllDataTitle;

  /// No description provided for @clearAllDataConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminati i file importati, la timeline, il promemoria, la whitelist, i profili controllati e le preferenze. L’operazione non può essere annullata.'**
  String get clearAllDataConfirmation;

  /// No description provided for @clearEverything.
  ///
  /// In it, this message translates to:
  /// **'Cancella tutto'**
  String get clearEverything;

  /// No description provided for @clearAllDataError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile cancellare i dati: {arg0}'**
  String clearAllDataError(String arg0);

  /// No description provided for @timelineDescription.
  ///
  /// In it, this message translates to:
  /// **'La Timeline confronta due esportazioni dei follower: mostra cosa è cambiato nell’intervallo, senza indicare il momento esatto degli unfollow.\n\nLa pillola verde indica i nuovi follower, quella rossa i profili non più presenti. I conteggi aggiungono prima i nuovi e sottraggono poi i persi: il totale intermedio serve a spiegare il saldo, non rappresenta una rilevazione nel tempo.\n\nI cambi di nome confermati non contano come nuovi follower o perdite. Un profilo assente anche dai seguiti aggiornati potrebbe essere stato cancellato.\n\nIn “File importati” puoi vedere e rimuovere le importazioni. Report e Timeline vengono ricalcolati con i file rimasti.'**
  String get timelineDescription;

  /// No description provided for @populateProfileChanges.
  ///
  /// In it, this message translates to:
  /// **'Popola cambi di profilo'**
  String get populateProfileChanges;

  /// No description provided for @populateProfileChangesDescription.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi alla timeline profili rinominati e possibilmente cancellati'**
  String get populateProfileChangesDescription;

  /// No description provided for @timelineRenamed.
  ///
  /// In it, this message translates to:
  /// **'Nome cambiato'**
  String get timelineRenamed;

  /// No description provided for @timelinePossiblyDeleted.
  ///
  /// In it, this message translates to:
  /// **'Possibile cancellazione'**
  String get timelinePossiblyDeleted;

  /// No description provided for @timelinePreviousUsername.
  ///
  /// In it, this message translates to:
  /// **'Prima: {arg0}'**
  String timelinePreviousUsername(String arg0);

  /// No description provided for @timelineEmpty.
  ///
  /// In it, this message translates to:
  /// **'Carica due esportazioni dei follower per iniziare la timeline.'**
  String get timelineEmpty;

  /// No description provided for @noUnfollows.
  ///
  /// In it, this message translates to:
  /// **'Nessun unfollow'**
  String get noUnfollows;

  /// No description provided for @oneLostFollower.
  ///
  /// In it, this message translates to:
  /// **'1 profilo non più tra i follower'**
  String get oneLostFollower;

  /// No description provided for @lostFollowers.
  ///
  /// In it, this message translates to:
  /// **'{arg0} profili non più tra i follower'**
  String lostFollowers(String arg0);

  /// No description provided for @exportComparison.
  ///
  /// In it, this message translates to:
  /// **'Confronto tra esportazioni'**
  String get exportComparison;

  /// No description provided for @estimatedDate.
  ///
  /// In it, this message translates to:
  /// **'Data iniziale stimata dal vecchio JSON.'**
  String get estimatedDate;

  /// No description provided for @dateInterval.
  ///
  /// In it, this message translates to:
  /// **'Dal {arg0} al {arg1}'**
  String dateInterval(String arg0, String arg1);

  /// No description provided for @from.
  ///
  /// In it, this message translates to:
  /// **'dal'**
  String get from;

  /// No description provided for @to.
  ///
  /// In it, this message translates to:
  /// **'al'**
  String get to;

  /// No description provided for @whitelistCountLabel.
  ///
  /// In it, this message translates to:
  /// **'Profili in whitelist:'**
  String get whitelistCountLabel;

  /// No description provided for @whitelistCountSemantics.
  ///
  /// In it, this message translates to:
  /// **'Profili in whitelist'**
  String get whitelistCountSemantics;

  /// No description provided for @listView.
  ///
  /// In it, this message translates to:
  /// **'Lista'**
  String get listView;

  /// No description provided for @gridView.
  ///
  /// In it, this message translates to:
  /// **'Griglia'**
  String get gridView;

  /// No description provided for @clearWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Svuota whitelist'**
  String get clearWhitelist;

  /// No description provided for @searchProfile.
  ///
  /// In it, this message translates to:
  /// **'Cerca un profilo'**
  String get searchProfile;

  /// No description provided for @clearSearch.
  ///
  /// In it, this message translates to:
  /// **'Cancella ricerca'**
  String get clearSearch;

  /// No description provided for @noProfilesFound.
  ///
  /// In it, this message translates to:
  /// **'Nessun profilo trovato'**
  String get noProfilesFound;

  /// No description provided for @emptyWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Whitelist vuota'**
  String get emptyWhitelist;

  /// No description provided for @emptyWhitelistDescription.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi profili alla whitelist per escluderli\ndall\'elenco dei non-follower.\n\nPuoi aggiungere profili dalla schermata\nprincipale toccando l\'icona del cuore\nsulla card di un profilo.'**
  String get emptyWhitelistDescription;

  /// No description provided for @openProfile.
  ///
  /// In it, this message translates to:
  /// **'Apri profilo'**
  String get openProfile;

  /// No description provided for @removeFromWhitelist.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi dalla whitelist'**
  String get removeFromWhitelist;

  /// No description provided for @remove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get remove;

  /// No description provided for @excludedFromReport.
  ///
  /// In it, this message translates to:
  /// **'Escluso dal report'**
  String get excludedFromReport;

  /// No description provided for @openInstagramProfile.
  ///
  /// In it, this message translates to:
  /// **'Apri profilo Instagram'**
  String get openInstagramProfile;

  /// No description provided for @clearWhitelistConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler rimuovere tutti i profili dalla whitelist? Questa azione non può essere annullata.'**
  String get clearWhitelistConfirmation;

  /// No description provided for @clearWhitelistAction.
  ///
  /// In it, this message translates to:
  /// **'Svuota tutto'**
  String get clearWhitelistAction;

  /// No description provided for @duplicateArchiveFile.
  ///
  /// In it, this message translates to:
  /// **'Nome file duplicato nell’archivio: {arg0}'**
  String duplicateArchiveFile(String arg0);

  /// No description provided for @unreadableArchiveFile.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere il file {arg0} nell’archivio'**
  String unreadableArchiveFile(String arg0);

  /// No description provided for @noArchiveFiles.
  ///
  /// In it, this message translates to:
  /// **'Nell’archivio non sono stati trovati file followers*.json o following*.json'**
  String get noArchiveFiles;

  /// No description provided for @pickJsonTitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona file JSON di Instagram (followers_*.json, following_*.json)'**
  String get pickJsonTitle;

  /// No description provided for @pickArchiveTitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona l’archivio ZIP di Instagram'**
  String get pickArchiveTitle;

  /// No description provided for @selectValidFiles.
  ///
  /// In it, this message translates to:
  /// **'Seleziona followers*.json o following*.json'**
  String get selectValidFiles;

  /// No description provided for @chronologicalImportError.
  ///
  /// In it, this message translates to:
  /// **'La data deve essere uguale o successiva all’ultima importazione.'**
  String get chronologicalImportError;

  /// No description provided for @invalidProfileMatch.
  ///
  /// In it, this message translates to:
  /// **'Associazione dei profili non valida o duplicata.'**
  String get invalidProfileMatch;

  /// No description provided for @invalidInstagramFormat.
  ///
  /// In it, this message translates to:
  /// **'Formato Instagram non valido: {arg0}'**
  String invalidInstagramFormat(String arg0);

  /// No description provided for @unrecognizedProfiles.
  ///
  /// In it, this message translates to:
  /// **'Nessun profilo riconoscibile in {arg0}'**
  String unrecognizedProfiles(String arg0);

  /// No description provided for @notificationDelay.
  ///
  /// In it, this message translates to:
  /// **'Tempo di attesa'**
  String get notificationDelay;

  /// No description provided for @invalidNotificationDelay.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un tempo positivo valido.'**
  String get invalidNotificationDelay;

  /// No description provided for @timeUnit.
  ///
  /// In it, this message translates to:
  /// **'Unità di tempo'**
  String get timeUnit;

  /// No description provided for @milliseconds.
  ///
  /// In it, this message translates to:
  /// **'Millisecondi'**
  String get milliseconds;

  /// No description provided for @seconds.
  ///
  /// In it, this message translates to:
  /// **'Secondi'**
  String get seconds;

  /// No description provided for @minutes.
  ///
  /// In it, this message translates to:
  /// **'Minuti'**
  String get minutes;

  /// No description provided for @hours.
  ///
  /// In it, this message translates to:
  /// **'Ore'**
  String get hours;

  /// No description provided for @days.
  ///
  /// In it, this message translates to:
  /// **'Giorni'**
  String get days;

  /// No description provided for @notificationDelayDescription.
  ///
  /// In it, this message translates to:
  /// **'Puoi inserire anche valori decimali. La nuova programmazione sostituisce la precedente notifica di prova. Android può ritardare la consegna per risparmiare batteria.'**
  String get notificationDelayDescription;

  /// No description provided for @schedule.
  ///
  /// In it, this message translates to:
  /// **'Programma'**
  String get schedule;

  /// No description provided for @ghostProfilesTitle.
  ///
  /// In it, this message translates to:
  /// **'Possibili profili “fantasma”'**
  String get ghostProfilesTitle;

  /// No description provided for @ghostProfilesDescription.
  ///
  /// In it, this message translates to:
  /// **'Nei JSON esportati da Instagram possono comparire profili “fantasma”: account che non segui più oppure che sono stati eliminati.\n\nQueste incongruenze dipendono dai dati forniti da Instagram, non da un errore dell’app. InstaLander elabora le informazioni presenti nei file che hai caricato.'**
  String get ghostProfilesDescription;

  /// No description provided for @gotIt.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get gotIt;

  /// No description provided for @ad.
  ///
  /// In it, this message translates to:
  /// **'Annuncio'**
  String get ad;

  /// No description provided for @adUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Annuncio non disponibile'**
  String get adUnavailable;

  /// No description provided for @everyMonth.
  ///
  /// In it, this message translates to:
  /// **'Ogni mese'**
  String get everyMonth;

  /// No description provided for @everyThreeMonths.
  ///
  /// In it, this message translates to:
  /// **'Ogni 3 mesi'**
  String get everyThreeMonths;

  /// No description provided for @everySixMonths.
  ///
  /// In it, this message translates to:
  /// **'Ogni 6 mesi'**
  String get everySixMonths;

  /// No description provided for @required.
  ///
  /// In it, this message translates to:
  /// **'Richiesto'**
  String get required;

  /// No description provided for @setUpReport.
  ///
  /// In it, this message translates to:
  /// **'Configura il report'**
  String get setUpReport;

  /// No description provided for @setUpReportDescription.
  ///
  /// In it, this message translates to:
  /// **'Per iniziare, aggiungi i file JSON di Instagram con i tuoi follower e i profili che segui.'**
  String get setUpReportDescription;

  /// No description provided for @requiredFiles.
  ///
  /// In it, this message translates to:
  /// **'FILE NECESSARI'**
  String get requiredFiles;

  /// No description provided for @standardJson.
  ///
  /// In it, this message translates to:
  /// **'Formato JSON standard'**
  String get standardJson;

  /// No description provided for @exportGuide.
  ///
  /// In it, this message translates to:
  /// **'Come esportare le informazioni da Instagram'**
  String get exportGuide;

  /// No description provided for @loadJson.
  ///
  /// In it, this message translates to:
  /// **'Carica JSON'**
  String get loadJson;

  /// No description provided for @loadZip.
  ///
  /// In it, this message translates to:
  /// **'Carica archivio ZIP'**
  String get loadZip;

  /// No description provided for @reviewCountLabel.
  ///
  /// In it, this message translates to:
  /// **'Da controllare:'**
  String get reviewCountLabel;

  /// No description provided for @reviewCountSemantics.
  ///
  /// In it, this message translates to:
  /// **'Profili da controllare'**
  String get reviewCountSemantics;

  /// No description provided for @possibleUsernameChanges.
  ///
  /// In it, this message translates to:
  /// **'Possibili cambi di username'**
  String get possibleUsernameChanges;

  /// No description provided for @usernameChangesDescription.
  ///
  /// In it, this message translates to:
  /// **'Questi profili hanno lo stesso timestamp di follow. Potrebbero essere la stessa persona, ma non è una certezza. Scegli solo le associazioni che riconosci; le altre resteranno separate.'**
  String get usernameChangesDescription;

  /// No description provided for @followDate.
  ///
  /// In it, this message translates to:
  /// **'Follow: {arg0}'**
  String followDate(String arg0);

  /// No description provided for @newUsername.
  ///
  /// In it, this message translates to:
  /// **'Nuovo username'**
  String get newUsername;

  /// No description provided for @noMatch.
  ///
  /// In it, this message translates to:
  /// **'Non associare'**
  String get noMatch;

  /// No description provided for @cancelImport.
  ///
  /// In it, this message translates to:
  /// **'Annulla importazione'**
  String get cancelImport;

  /// No description provided for @ignoreAll.
  ///
  /// In it, this message translates to:
  /// **'Ignora tutte'**
  String get ignoreAll;

  /// No description provided for @confirmImport.
  ///
  /// In it, this message translates to:
  /// **'Conferma e importa'**
  String get confirmImport;

  /// No description provided for @unknownDate.
  ///
  /// In it, this message translates to:
  /// **'Data sconosciuta'**
  String get unknownDate;

  /// No description provided for @profileDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli del profilo'**
  String get profileDetails;

  /// No description provided for @followedOn.
  ///
  /// In it, this message translates to:
  /// **'Seguito il'**
  String get followedOn;

  /// No description provided for @doesNotFollowBack.
  ///
  /// In it, this message translates to:
  /// **'Non ti segue'**
  String get doesNotFollowBack;

  /// No description provided for @dragToSelect.
  ///
  /// In it, this message translates to:
  /// **'Trascina il dito su un’azione per selezionarla'**
  String get dragToSelect;

  /// No description provided for @manageWhitelist.
  ///
  /// In it, this message translates to:
  /// **'📋 Gestisci Whitelist'**
  String get manageWhitelist;

  /// No description provided for @yourWhitelist.
  ///
  /// In it, this message translates to:
  /// **'La tua Whitelist'**
  String get yourWhitelist;

  /// No description provided for @whitelistIsEmpty.
  ///
  /// In it, this message translates to:
  /// **'La whitelist è vuota.'**
  String get whitelistIsEmpty;

  /// No description provided for @language.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema (automatica)'**
  String get languageSystem;

  /// No description provided for @languageDescription.
  ///
  /// In it, this message translates to:
  /// **'Scegli la lingua dell’app oppure segui quella del telefono.'**
  String get languageDescription;

  /// No description provided for @missingFileDescription.
  ///
  /// In it, this message translates to:
  /// **'Abbiamo rilevato il file {arg0}. Per creare il report, carica anche il file {arg1} ({arg2}).'**
  String missingFileDescription(String arg0, String arg1, String arg2);

  /// No description provided for @removeWhitelistConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Vuoi rimuovere \"{arg0}\" dalla whitelist?\nTornerà a comparire nell\'elenco dei non-follower.'**
  String removeWhitelistConfirmation(String arg0);

  /// No description provided for @hideDebug.
  ///
  /// In it, this message translates to:
  /// **'Nascondi opzioni di debug'**
  String get hideDebug;

  /// No description provided for @hideDebugDescription.
  ///
  /// In it, this message translates to:
  /// **'Puoi mostrarle di nuovo con 10 tocchi sulla versione.'**
  String get hideDebugDescription;

  /// No description provided for @debugHidden.
  ///
  /// In it, this message translates to:
  /// **'Opzioni di debug nascoste.'**
  String get debugHidden;

  /// No description provided for @privacyPolicy.
  ///
  /// In it, this message translates to:
  /// **'Informativa sulla privacy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyDescription.
  ///
  /// In it, this message translates to:
  /// **'Come vengono utilizzati e conservati i dati'**
  String get privacyPolicyDescription;

  /// No description provided for @cannotOpenPrivacyPolicy.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire l’informativa sulla privacy.'**
  String get cannotOpenPrivacyPolicy;

  /// No description provided for @whiteIcon.
  ///
  /// In it, this message translates to:
  /// **'Smiley face chiara'**
  String get whiteIcon;

  /// No description provided for @whiteIconDescription.
  ///
  /// In it, this message translates to:
  /// **'Sorridere fa bene.'**
  String get whiteIconDescription;

  /// No description provided for @glowDarkIcon.
  ///
  /// In it, this message translates to:
  /// **'Smiley face scura'**
  String get glowDarkIcon;

  /// No description provided for @glowDarkIconDescription.
  ///
  /// In it, this message translates to:
  /// **'Passa al lato oscuro.'**
  String get glowDarkIconDescription;

  /// No description provided for @exportStep5of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 5 DI 6'**
  String get exportStep5of6;

  /// No description provided for @exportStep6of6.
  ///
  /// In it, this message translates to:
  /// **'PASSAGGIO 6 DI 6'**
  String get exportStep6of6;

  /// No description provided for @selectFollowDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona solo follower e seguiti'**
  String get selectFollowDataTitle;

  /// No description provided for @selectFollowDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Deseleziona tutte le voci, quindi seleziona solo la categoria relativa a follower e seguiti. Non servono messaggi, foto, video o altre informazioni: InstaLander usa solo questi elenchi per creare il report.'**
  String get selectFollowDataDescription;

  /// No description provided for @skip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get skip;

  /// No description provided for @driveDiscover.
  ///
  /// In it, this message translates to:
  /// **'Le tue esportazioni'**
  String get driveDiscover;

  /// No description provided for @driveDiscoverDescription.
  ///
  /// In it, this message translates to:
  /// **'Le esportazioni salvate da Instagram sono ordinate dalla più recente. Tocca una scheda per importarla.'**
  String get driveDiscoverDescription;

  /// No description provided for @driveNoExports.
  ///
  /// In it, this message translates to:
  /// **'Il trasferimento da Instagram potrebbe essere ancora in corso. Controlla più tardi oppure cerca i file in Drive.'**
  String get driveNoExports;

  /// No description provided for @driveSyncTitle.
  ///
  /// In it, this message translates to:
  /// **'Importazione automatica da Drive'**
  String get driveSyncTitle;

  /// No description provided for @driveSyncDescription.
  ///
  /// In it, this message translates to:
  /// **'Controlla Drive all’apertura dell’app e aggiorna solo i follower, mantenendo la cronologia. Usa le esportazioni di un solo profilo Instagram nell’account Drive collegato.'**
  String get driveSyncDescription;

  /// No description provided for @driveSyncSetup.
  ///
  /// In it, this message translates to:
  /// **'Collega Google Drive e completa una prima importazione di follower e seguiti. Se il salvataggio non riesce, verifica il collegamento a Drive.'**
  String get driveSyncSetup;

  /// No description provided for @driveSyncBackground.
  ///
  /// In it, this message translates to:
  /// **'Controlla anche ad app chiusa'**
  String get driveSyncBackground;

  /// No description provided for @driveSyncBackgroundDescription.
  ///
  /// In it, this message translates to:
  /// **'Android esegue un controllo breve con una connessione disponibile e batteria sufficiente. La frequenza è indicativa: il sistema può posticiparlo.'**
  String get driveSyncBackgroundDescription;

  /// No description provided for @driveSyncDaily.
  ///
  /// In it, this message translates to:
  /// **'Ogni giorno'**
  String get driveSyncDaily;

  /// No description provided for @driveSyncWeekly.
  ///
  /// In it, this message translates to:
  /// **'Ogni settimana'**
  String get driveSyncWeekly;

  /// No description provided for @driveSyncMonthly.
  ///
  /// In it, this message translates to:
  /// **'Ogni mese'**
  String get driveSyncMonthly;

  /// No description provided for @driveSyncPending.
  ///
  /// In it, this message translates to:
  /// **'Esportazione in attesa di verifica: i file devono restare invariati tra due controlli prima dell’importazione. Ad app chiusa sono previsti al massimo due ricontrolli ravvicinati.'**
  String get driveSyncPending;

  /// No description provided for @driveSyncAttention.
  ///
  /// In it, this message translates to:
  /// **'Apri Google Drive nell’app per completare l’importazione o rinnovare il collegamento. I cambi di username richiedono una conferma.'**
  String get driveSyncAttention;

  /// No description provided for @driveSettingsDescription.
  ///
  /// In it, this message translates to:
  /// **'Account, esportazioni e importazione'**
  String get driveSettingsDescription;

  /// No description provided for @driveIntroTitle.
  ///
  /// In it, this message translates to:
  /// **'Le tue esportazioni, a portata di mano'**
  String get driveIntroTitle;

  /// No description provided for @driveReadOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo lettura'**
  String get driveReadOnly;

  /// No description provided for @driveConnectedAccount.
  ///
  /// In it, this message translates to:
  /// **'Account collegato'**
  String get driveConnectedAccount;

  /// No description provided for @driveAccountOptions.
  ///
  /// In it, this message translates to:
  /// **'Opzioni account'**
  String get driveAccountOptions;

  /// No description provided for @driveExports.
  ///
  /// In it, this message translates to:
  /// **'Esportazioni'**
  String get driveExports;

  /// No description provided for @driveBrowse.
  ///
  /// In it, this message translates to:
  /// **'Sfoglia Drive'**
  String get driveBrowse;

  /// No description provided for @driveBrowseDescription.
  ///
  /// In it, this message translates to:
  /// **'Apri una cartella per esplorarla o seleziona uno ZIP. Per i file JSON, importa la cartella dell’esportazione per includere tutte le parti.'**
  String get driveBrowseDescription;

  /// No description provided for @driveLatest.
  ///
  /// In it, this message translates to:
  /// **'Più recente'**
  String get driveLatest;

  /// No description provided for @driveFolder.
  ///
  /// In it, this message translates to:
  /// **'Cartella'**
  String get driveFolder;

  /// No description provided for @driveZip.
  ///
  /// In it, this message translates to:
  /// **'Archivio ZIP'**
  String get driveZip;

  /// No description provided for @driveExportDate.
  ///
  /// In it, this message translates to:
  /// **'Esportazione del {date}'**
  String driveExportDate(String date);

  /// No description provided for @driveConnecting.
  ///
  /// In it, this message translates to:
  /// **'Collegamento a Google Drive…'**
  String get driveConnecting;

  /// No description provided for @driveLoading.
  ///
  /// In it, this message translates to:
  /// **'Ricerca dei file in corso…'**
  String get driveLoading;

  /// No description provided for @driveImporting.
  ///
  /// In it, this message translates to:
  /// **'Importazione in corso…'**
  String get driveImporting;

  /// No description provided for @driveErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa non ha funzionato'**
  String get driveErrorTitle;

  /// No description provided for @driveNoExportsTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna esportazione disponibile'**
  String get driveNoExportsTitle;

  /// No description provided for @driveEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun file da importare'**
  String get driveEmptyTitle;

  /// No description provided for @replayOnboarding.
  ///
  /// In it, this message translates to:
  /// **'Rivedi onboarding'**
  String get replayOnboarding;

  /// No description provided for @replayOnboardingDescription.
  ///
  /// In it, this message translates to:
  /// **'Mostra nuovamente la presentazione dell’app'**
  String get replayOnboardingDescription;

  /// No description provided for @replayExportGuide.
  ///
  /// In it, this message translates to:
  /// **'Rivedi guida all’esportazione'**
  String get replayExportGuide;

  /// No description provided for @replayExportGuideDescription.
  ///
  /// In it, this message translates to:
  /// **'Ripercorri i passaggi per esportare i dati da Instagram'**
  String get replayExportGuideDescription;

  /// No description provided for @backToSettings.
  ///
  /// In it, this message translates to:
  /// **'Torna alle impostazioni'**
  String get backToSettings;

  /// No description provided for @stateExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta stato dell’app'**
  String get stateExport;

  /// No description provided for @stateExportDescription.
  ///
  /// In it, this message translates to:
  /// **'Salva dati, preferenze e dati di debug in un archivio ZIP'**
  String get stateExportDescription;

  /// No description provided for @stateImport.
  ///
  /// In it, this message translates to:
  /// **'Importa stato dell’app'**
  String get stateImport;

  /// No description provided for @stateImportDescription.
  ///
  /// In it, this message translates to:
  /// **'Ripristina dati, preferenze e dati di debug da un archivio ZIP'**
  String get stateImportDescription;

  /// No description provided for @stateImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Ripristinare lo stato dell’app?'**
  String get stateImportTitle;

  /// No description provided for @stateImportConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Lo stato attuale dell’app verrà sostituito con quello del file selezionato. Google Drive potrebbe richiedere un nuovo collegamento.'**
  String get stateImportConfirmation;

  /// No description provided for @stateRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get stateRestore;

  /// No description provided for @stateRestoring.
  ///
  /// In it, this message translates to:
  /// **'Ripristino dello stato in corso…'**
  String get stateRestoring;

  /// No description provided for @stateExported.
  ///
  /// In it, this message translates to:
  /// **'Stato dell’app esportato.'**
  String get stateExported;

  /// No description provided for @stateImported.
  ///
  /// In it, this message translates to:
  /// **'Stato dell’app ripristinato.'**
  String get stateImported;

  /// No description provided for @stateInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il file non è un archivio di stato InstaLander valido o compatibile.'**
  String get stateInvalid;

  /// No description provided for @stateTooLarge.
  ///
  /// In it, this message translates to:
  /// **'L’archivio di stato supera il limite di 128 MB.'**
  String get stateTooLarge;

  /// No description provided for @stateTransferError.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita. Riprova; se il ripristino è stato interrotto, riapri l’app per recuperare lo stato precedente.'**
  String get stateTransferError;

  /// No description provided for @exportMethodTitle.
  ///
  /// In it, this message translates to:
  /// **'Come vuoi esportare i dati?'**
  String get exportMethodTitle;

  /// No description provided for @exportMethodDescription.
  ///
  /// In it, this message translates to:
  /// **'Scegli dove salvare le informazioni di Instagram. Ti guideremo nei passaggi del metodo scelto.'**
  String get exportMethodDescription;

  /// No description provided for @exportDriveDescription.
  ///
  /// In it, this message translates to:
  /// **'Imposta esportazioni automatiche giornaliere, settimanali o mensili su Google Drive. Collega il tuo account Google a InstaLander per importarle.'**
  String get exportDriveDescription;

  /// No description provided for @exportLocalTitle.
  ///
  /// In it, this message translates to:
  /// **'Locale'**
  String get exportLocalTitle;

  /// No description provided for @exportLocalDescription.
  ///
  /// In it, this message translates to:
  /// **'Non richiede di collegare alcun account a InstaLander. Scarica l’esportazione da Instagram sul dispositivo e importa i file manualmente.'**
  String get exportLocalDescription;

  /// No description provided for @exportChangeMethod.
  ///
  /// In it, this message translates to:
  /// **'Cambia metodo'**
  String get exportChangeMethod;

  /// No description provided for @driveGuideDestinationTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli Google Drive e la frequenza'**
  String get driveGuideDestinationTitle;

  /// No description provided for @driveGuideDestinationDescription.
  ///
  /// In it, this message translates to:
  /// **'Seleziona «Esporta su un servizio esterno», scegli Google Drive e imposta una frequenza giornaliera, settimanale o mensile. Se richiesto, scegli anche la durata delle esportazioni. Collega l’account Google su cui vuoi ricevere i file.'**
  String get driveGuideDestinationDescription;

  /// No description provided for @driveGuideDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Includi solo follower e seguiti'**
  String get driveGuideDataTitle;

  /// No description provided for @driveGuideDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Nella schermata di conferma apri «Personalizza informazioni». Deseleziona tutto e mantieni solo follower e seguiti. Imposta l’intervallo di date su «Sempre» e il formato su JSON, così InstaLander può leggere gli elenchi completi.'**
  String get driveGuideDataDescription;

  /// No description provided for @driveGuideStartTitle.
  ///
  /// In it, this message translates to:
  /// **'Avvia l’esportazione su Drive'**
  String get driveGuideStartTitle;

  /// No description provided for @driveGuideStartDescription.
  ///
  /// In it, this message translates to:
  /// **'Controlla account, destinazione e frequenza, poi avvia l’esportazione. Se Instagram lo richiede, conferma con la password. Attendi che Meta completi il trasferimento: i file potrebbero non essere subito disponibili su Google Drive.'**
  String get driveGuideStartDescription;

  /// No description provided for @driveGuideImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Collega Drive a InstaLander'**
  String get driveGuideImportTitle;

  /// No description provided for @driveGuideImportDescription.
  ///
  /// In it, this message translates to:
  /// **'Torna in InstaLander e apri Impostazioni → Google Drive. Collega lo stesso account Google e importa l’esportazione disponibile. Puoi poi attivare l’importazione automatica e scegliere la frequenza dei controlli, anche ad app chiusa. Questa impostazione è separata dalla frequenza di esportazione scelta su Instagram.'**
  String get driveGuideImportDescription;

  /// No description provided for @appIconChangeNotice.
  ///
  /// In it, this message translates to:
  /// **'Il cambio icona viene applicato quando torni alla schermata Home del telefono.'**
  String get appIconChangeNotice;

  /// No description provided for @storageTitle.
  ///
  /// In it, this message translates to:
  /// **'Spazio e cronologia'**
  String get storageTitle;

  /// No description provided for @storageHighTitle.
  ///
  /// In it, this message translates to:
  /// **'Libera spazio nell’app'**
  String get storageHighTitle;

  /// No description provided for @storageUsage.
  ///
  /// In it, this message translates to:
  /// **'I dati di report e Timeline occupano {size} MB.'**
  String storageUsage(String size);

  /// No description provided for @storageCleanupDescription.
  ///
  /// In it, this message translates to:
  /// **'Importazioni più vecchie di 12 mesi eliminabili: {count}. Verranno conservate le ultime due importazioni dei follower, i dati necessari ai confronti, il report attuale e la whitelist. I file originali sul telefono e su Google Drive non verranno toccati.'**
  String storageCleanupDescription(int count);

  /// No description provided for @storageNothingOld.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono importazioni vecchie eliminabili. Il report attuale e le ultime due importazioni vengono sempre conservati.'**
  String get storageNothingOld;

  /// No description provided for @storageAutomatic.
  ///
  /// In it, this message translates to:
  /// **'Pulizia automatica della cronologia'**
  String get storageAutomatic;

  /// No description provided for @storageAutomaticDescription.
  ///
  /// In it, this message translates to:
  /// **'All’apertura o dopo un’importazione, se i dati superano 50 MB, elimina la cronologia più vecchia di 12 mesi. Conserva il report, la whitelist e le ultime due importazioni dei follower.'**
  String get storageAutomaticDescription;

  /// No description provided for @storageCleanAction.
  ///
  /// In it, this message translates to:
  /// **'Pulisci dati vecchi'**
  String get storageCleanAction;

  /// No description provided for @storageSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get storageSave;

  /// No description provided for @storageCleaned.
  ///
  /// In it, this message translates to:
  /// **'Pulizia completata. Importazioni eliminate: {count}.'**
  String storageCleaned(int count);

  /// No description provided for @storageCleanupError.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile completare la pulizia. Riprova più tardi.'**
  String get storageCleanupError;

  /// No description provided for @storageSection.
  ///
  /// In it, this message translates to:
  /// **'Spazio occupato'**
  String get storageSection;

  /// No description provided for @storageSettingsDescription.
  ///
  /// In it, this message translates to:
  /// **'Gestisci file importati, cache e immagini temporanee.'**
  String get storageSettingsDescription;

  /// No description provided for @storageDiskTotal.
  ///
  /// In it, this message translates to:
  /// **'File e cache sul dispositivo'**
  String get storageDiskTotal;

  /// No description provided for @storageFiles.
  ///
  /// In it, this message translates to:
  /// **'File importati'**
  String get storageFiles;

  /// No description provided for @storageFilesDescription.
  ///
  /// In it, this message translates to:
  /// **'Esportazioni caricate e cronologia del report. La whitelist e le impostazioni vengono conservate.'**
  String get storageFilesDescription;

  /// No description provided for @storageDeleteFiles.
  ///
  /// In it, this message translates to:
  /// **'Elimina file importati'**
  String get storageDeleteFiles;

  /// No description provided for @storageDeleteFilesConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Verranno cancellati i dati importati e la cronologia della Timeline. Per ricreare il report dovrai importare un’esportazione. La sincronizzazione automatica Drive verrà sospesa. Whitelist, impostazioni e file originali sul telefono e su Google Drive saranno conservati.'**
  String get storageDeleteFilesConfirmation;

  /// No description provided for @storageCache.
  ///
  /// In it, this message translates to:
  /// **'Cache dei dati'**
  String get storageCache;

  /// No description provided for @storageCacheDescription.
  ///
  /// In it, this message translates to:
  /// **'Dati temporanei che velocizzano il caricamento del report. Possono essere ricreati senza perdere la cronologia.'**
  String get storageCacheDescription;

  /// No description provided for @storageClearCache.
  ///
  /// In it, this message translates to:
  /// **'Svuota cache'**
  String get storageClearCache;

  /// No description provided for @storagePhotos.
  ///
  /// In it, this message translates to:
  /// **'Anteprime e immagini'**
  String get storagePhotos;

  /// No description provided for @storagePhotosDescription.
  ///
  /// In it, this message translates to:
  /// **'Foto profilo e immagini dell’interfaccia mantenute temporaneamente in memoria. La cancellazione non modifica follower o file importati.'**
  String get storagePhotosDescription;

  /// No description provided for @storageClearPhotos.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi anteprime'**
  String get storageClearPhotos;

  /// No description provided for @storageMemoryBadge.
  ///
  /// In it, this message translates to:
  /// **'RAM'**
  String get storageMemoryBadge;

  /// No description provided for @storageScopeNote.
  ///
  /// In it, this message translates to:
  /// **'Il totale riguarda file importati e cache dei dati, non l’installazione dell’app. Le immagini sono una cache temporanea in RAM e sono conteggiate separatamente.'**
  String get storageScopeNote;

  /// No description provided for @storageMaintenance.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione'**
  String get storageMaintenance;

  /// No description provided for @storageOldDataDescription.
  ///
  /// In it, this message translates to:
  /// **'Conserva gli ultimi 12 mesi e i dati necessari ai confronti.'**
  String get storageOldDataDescription;

  /// No description provided for @storageCategoryCleared.
  ///
  /// In it, this message translates to:
  /// **'Categoria ripulita.'**
  String get storageCategoryCleared;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
