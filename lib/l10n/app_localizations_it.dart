// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get driveTitle => 'Google Drive';

  @override
  String get driveDescription =>
      'Trova e importa le esportazioni salvate da Instagram su Google Drive. Puoi usare cartelle con file JSON oppure archivi ZIP.';

  @override
  String get driveConnect => 'Collega Google Drive';

  @override
  String get driveDisconnect => 'Scollega Google Drive';

  @override
  String get driveRefresh => 'Controlla nuove esportazioni';

  @override
  String get driveRoot => 'Il mio Drive';

  @override
  String get driveImportFolder => 'Importa questa esportazione';

  @override
  String get driveImportModeTitle => 'Come vuoi importare l’esportazione?';

  @override
  String get driveEmpty =>
      'Nessuna cartella, archivio ZIP o lista di follower e seguiti trovata qui. Aggiorna quando l’esportazione di Instagram è pronta.';

  @override
  String get driveImportComplete => 'Esportazione importata da Google Drive.';

  @override
  String get driveChooseFolder =>
      'Seleziona una cartella più specifica che contenga una sola esportazione Instagram.';

  @override
  String get driveNotConfigured =>
      'Il collegamento a Google Drive non è ancora configurato per questa versione dell’app.';

  @override
  String get driveError =>
      'Impossibile leggere Google Drive. Controlla la connessione e riprova.';

  @override
  String get driveNoFiles =>
      'Non sono state trovate liste di follower in questa esportazione. Apri la cartella che contiene followers_*.json oppure scegli il relativo ZIP.';

  @override
  String get driveMultipleExports =>
      'Questa cartella contiene più esportazioni. Apri la sottocartella dell’esportazione da importare.';

  @override
  String get driveTooLarge =>
      'L’esportazione supera il limite di 128 MB. Scegli una cartella o uno ZIP con solo follower e seguiti.';

  @override
  String get drivePermission =>
      'Accesso a Drive non autorizzato. Verifica i permessi del collegamento e riprova.';

  @override
  String get driveNotFound =>
      'La cartella o il file non è più disponibile. Torna a Il mio Drive e selezionalo di nuovo.';

  @override
  String get driveRateLimited =>
      'Google Drive ha temporaneamente limitato le richieste. Riprova tra qualche minuto.';

  @override
  String get timelineHelpTitle => 'Come leggere la Timeline';

  @override
  String timelineNewFollowers(int count) {
    return '$count nuovi';
  }

  @override
  String timelineLostFollowers(int count) {
    return '$count persi';
  }

  @override
  String get archiveImportTitle => 'Come vuoi importare lo ZIP?';

  @override
  String get archiveFollowersOnly => 'Solo follower';

  @override
  String get archiveFollowersOnlyDescription =>
      'Aggiorna i follower e conserva i seguiti, la cronologia e la whitelist.';

  @override
  String get archiveRestart => 'Ricomincia da zero';

  @override
  String get archiveRestartDescription =>
      'Importa follower e seguiti, eliminando la cronologia e la whitelist precedenti.';

  @override
  String get archiveRestartRequiresBoth =>
      'Per ricominciare da zero, lo ZIP deve contenere sia i follower sia i seguiti.';

  @override
  String timelineFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file caricati',
      one: '1 file caricato',
    );
    return '$_temp0';
  }

  @override
  String get duplicateFollowerTitle => 'File follower già importato';

  @override
  String duplicateFollowerDescription(String arg0) {
    return 'Hai già importato «$arg0». L’importazione è stata bloccata. Seleziona i file di una nuova esportazione.';
  }

  @override
  String get timelineProfilesView => 'Profili';

  @override
  String get timelineFilesView => 'File importati';

  @override
  String get timelineFilesEmpty => 'Non hai ancora importato file.';

  @override
  String get timelineLegacyImport => 'Importazione precedente';

  @override
  String get timelineRemoveFile => 'Rimuovi importazione';

  @override
  String timelineRemoveFileDescription(String arg0) {
    return 'Vuoi rimuovere «$arg0» dalla cronologia? Il Report e la Timeline verranno ricalcolati con i file rimasti.';
  }

  @override
  String get timelineRemoveFileError => 'Impossibile rimuovere l’importazione.';

  @override
  String get exportArtifacts => 'Artefatti dell’esportazione di Instagram';

  @override
  String get addToWhitelist => 'Aggiungi alla whitelist';

  @override
  String get pickInstagramFilesTitle =>
      'Seleziona file JSON o un archivio ZIP di Instagram';

  @override
  String get pickOneArchiveOrJson =>
      'Seleziona un solo archivio ZIP oppure uno o più file JSON.';

  @override
  String get followerWhitelistTitle => 'Filtro per numero di follower';

  @override
  String get followerWhitelistDescription =>
      'Permette di inserire automaticamente nella whitelist tutti i profili con un numero di follower superiore alla soglia impostata. Potrebbe richiedere qualche minuto.';

  @override
  String get followerWhitelistThreshold => 'Soglia follower';

  @override
  String get followerWhitelistStart => 'Controlla e aggiungi';

  @override
  String followerWhitelistProgress(String arg0, String arg1) {
    return 'Profili controllati: $arg0 di $arg1';
  }

  @override
  String followerWhitelistResult(String arg0, String arg1) {
    return 'Aggiunti alla whitelist: $arg0. Conteggio non disponibile: $arg1.';
  }

  @override
  String get followerWhitelistRateLimited =>
      'Instagram ha limitato le richieste. Il controllo si è fermato e ha salvato le corrispondenze già trovate.';

  @override
  String get sortDateDescendingLong => 'Data decrescente (Più recenti prima)';

  @override
  String get sortDateAscendingLong => 'Data crescente (Più vecchi prima)';

  @override
  String get sortAlphabeticalAscending => 'Alfabetico (A-Z)';

  @override
  String get sortAlphabeticalDescending => 'Alfabetico (Z-A)';

  @override
  String get cannotSavePreference => 'Impossibile salvare la preferenza';

  @override
  String initializationError(String arg0) {
    return 'Errore durante l\'inizializzazione: $arg0';
  }

  @override
  String deleteDataError(String arg0) {
    return 'Errore durante l’eliminazione dei dati: $arg0';
  }

  @override
  String loadFilesError(String arg0) {
    return 'Errore durante il caricamento dei file: $arg0';
  }

  @override
  String loadArchiveError(String arg0) {
    return 'Errore durante il caricamento dell’archivio ZIP: $arg0';
  }

  @override
  String saveWhitelistError(String arg0) {
    return 'Impossibile salvare la whitelist: $arg0';
  }

  @override
  String get originalIcon => 'Instander chiara';

  @override
  String get darkIcon => 'Instander scura';

  @override
  String get systemDefault => 'Predefinito di sistema';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get cannotOpenProfile => 'Impossibile aprire il profilo.';

  @override
  String get report => 'Report';

  @override
  String get timeline => 'Timeline';

  @override
  String get whitelist => 'Whitelist';

  @override
  String get settings => 'Impostazioni';

  @override
  String get reportTitlePrefix => 'Il tuo ';

  @override
  String get reportTitleEmphasis => 'unfollower';

  @override
  String get reportTitleSuffix => ' report';

  @override
  String get error => 'Errore';

  @override
  String get retry => 'Riprova';

  @override
  String get followersFileLabel => 'dei follower';

  @override
  String get followingFileLabel => 'dei seguiti';

  @override
  String get missingFile => 'Manca un file';

  @override
  String loadMissingFile(String arg0) {
    return 'Carica file\n$arg0';
  }

  @override
  String get orLoadZip => 'Oppure carica un archivio ZIP';

  @override
  String get allDone => 'Tutto a posto!';

  @override
  String get sortDateDescending => 'Data decrescente';

  @override
  String get sortDateAscending => 'Data crescente';

  @override
  String get newestFirst => '(Più recenti prima)';

  @override
  String get oldestFirst => '(Più vecchi prima)';

  @override
  String get newest => 'Più recenti';

  @override
  String get oldest => 'Più vecchi';

  @override
  String get nameAscending => 'Nome A-Z';

  @override
  String get nameDescending => 'Nome Z-A';

  @override
  String selectFilesError(String arg0) {
    return 'Errore selezione file: $arg0';
  }

  @override
  String selectArchiveError(String arg0) {
    return 'Errore selezione archivio ZIP: $arg0';
  }

  @override
  String get exportDateHelp =>
      'Data dell’esportazione Instagram (non la data dei singoli follow)';

  @override
  String get cancel => 'Annulla';

  @override
  String get importAction => 'Importa';

  @override
  String get everyoneFollowsBack => 'Tutti ricambiano il follow! 🎉';

  @override
  String get noProfilesToReview => 'Non ci sono profili da controllare.';

  @override
  String get onboardingStep1of4 => 'PASSAGGIO 1 DI 4';

  @override
  String get privateReportTitle => 'Il tuo report, privato.';

  @override
  String get privateReportDescription =>
      'InstaLander confronta follower e seguiti per mostrarti chi non ricambia il follow. Il confronto avviene sul dispositivo, senza accedere a Instagram né chiederti la password. Puoi usare file locali oppure scegliere di collegare Google Drive.';

  @override
  String get onboardingStep2of4 => 'PASSAGGIO 2 DI 4';

  @override
  String get loadReportTitle => 'Carica e consulta il report';

  @override
  String get loadReportDescription =>
      'Importa i file JSON o lo ZIP di Instagram dal dispositivo, senza collegare account. In alternativa, usa Google Drive per ricevere esportazioni periodiche e attiva l’importazione automatica nelle Impostazioni. La guida all’esportazione spiega entrambi i metodi. Nel Report puoi ordinare i profili e aprirli su Instagram.';

  @override
  String get onboardingStep3of4 => 'PASSAGGIO 3 DI 4';

  @override
  String get chooseWhitelistTitle => 'Scegli chi tenere nella whitelist';

  @override
  String get chooseWhitelistDescription =>
      'Vuoi continuare a seguire qualcuno anche se non ti segue? Aggiungilo alla whitelist per escluderlo dal Report. Le tue scelte vengono mantenute anche quando importi nuovi dati, dal dispositivo o da Google Drive. Puoi rivederle e rimuoverle nella scheda Whitelist.';

  @override
  String get onboardingStep4of4 => 'PASSAGGIO 4 DI 4';

  @override
  String get timelineIntroTitle => 'Segui i cambiamenti nella timeline';

  @override
  String get timelineIntroDescription =>
      'A ogni nuova importazione, manuale o automatica da Google Drive, la Timeline confronta le esportazioni e mostra i follower nuovi e quelli persi. Puoi consultare gli intervalli e i file importati, riconoscendo quelli provenienti da Drive. La data esatta dell’unfollow non è disponibile.';

  @override
  String get exportStep1of6 => 'PASSAGGIO 1 DI 6';

  @override
  String get accountsCenterTitle => 'Apri il Centro gestione account';

  @override
  String get accountsCenterDescription =>
      'Apri Instagram, vai sul tuo profilo e tocca il menu ≡ in alto. Entra nel Centro gestione account.';

  @override
  String get exportStep2of6 => 'PASSAGGIO 2 DI 6';

  @override
  String get requestDataTitle => 'Richiedi una copia dei dati';

  @override
  String get requestDataDescription =>
      'Apri “Le tue informazioni e autorizzazioni” e scegli “Esporta le tue informazioni”, poi “Crea esportazione”. Seleziona il tuo account Instagram.';

  @override
  String get exportStep3of6 => 'PASSAGGIO 3 DI 6';

  @override
  String get chooseJsonTitle => 'Scegli il formato JSON';

  @override
  String get chooseJsonDescription =>
      'Nelle opzioni di esportazione scegli il formato JSON, poi invia la richiesta.';

  @override
  String get exportStep4of6 => 'PASSAGGIO 4 DI 6';

  @override
  String get exportDateRangeTitle => 'Scegli «Sempre» come intervallo';

  @override
  String get exportDateRangeDescription =>
      'Seleziona «Esporta sul dispositivo». Nelle opzioni di esportazione, apri «Intervallo di date» e seleziona «Sempre». Così Instagram include l’intera lista dei follower e dei seguiti.';

  @override
  String get downloadArchiveTitle => 'Scarica ed estrai l’archivio';

  @override
  String get downloadArchiveDescription =>
      'Quando Instagram ti avvisa che l’esportazione è pronta, scarica lo ZIP. Puoi caricare direttamente l’archivio nell’app oppure estrarlo e selezionare tutti i file followers_*.json e following_*.json, di solito nella cartella followers_and_following.';

  @override
  String saveOnboardingError(String arg0) {
    return 'Impossibile salvare il completamento: $arg0';
  }

  @override
  String get back => 'Indietro';

  @override
  String get backToReport => 'Torna al report';

  @override
  String get startApp => 'Procedi nell\'app';

  @override
  String get next => 'Avanti';

  @override
  String get oneTapToDeveloper =>
      'Ancora un tocco per attivare la modalità sviluppatore';

  @override
  String tapsToDeveloper(String arg0) {
    return 'Ancora $arg0 tocchi per attivare la modalità sviluppatore';
  }

  @override
  String get enablingDeveloper => 'Attivazione della modalità sviluppatore…';

  @override
  String get developerEnabled => 'Modalità sviluppatore attivata';

  @override
  String get developerEnableError =>
      'Impossibile attivare la modalità sviluppatore. Riprova.';

  @override
  String get appearance => 'Aspetto';

  @override
  String get materialThemeDescription => 'Layout e componenti Material 3';

  @override
  String get oneUiThemeDescription =>
      'Interfaccia One UI con navigazione a pillola';

  @override
  String get brightness => 'Luminosità';

  @override
  String get brightnessDescription =>
      'Scegli una luminosità fissa oppure segui il dispositivo.';

  @override
  String get system => 'Sistema';

  @override
  String get appIcon => 'Icona dell’app';

  @override
  String get lightIcon => 'Instander chiara';

  @override
  String get lightIconDescription => 'Un volto familiare.';

  @override
  String get darkIconTitle => 'Instander scura';

  @override
  String get darkIconDescription => 'Black is the new black';

  @override
  String get behavior => 'Comportamento';

  @override
  String get openProfilesInBrowser => 'Apri i profili nel browser';

  @override
  String get showProfilePhotos => 'Mostra le foto profilo';

  @override
  String get showProfilePhotosDescription =>
      'Cerca le foto sulle pagine pubbliche di Instagram. Se non sono disponibili, mostra le iniziali.';

  @override
  String get openBrowserDescription =>
      'Usa il browser predefinito del dispositivo.';

  @override
  String get openInstagramDescription =>
      'Usa l’app Instagram; se non è installata, usa il browser.';

  @override
  String get savePreferenceError => 'Impossibile salvare la preferenza.';

  @override
  String get autoWhitelist => 'Whitelist automatica all’importazione';

  @override
  String get autoWhitelistDescription =>
      'Dalla seconda esportazione dei follower, aggiunge i profili che seguivi già e che non risultano mai tra i follower importati. Chi smette di seguirti resta nel Report.';

  @override
  String get followerTrackingNotifications => 'Notifiche';

  @override
  String get followerTrackingAutomatic => 'Controllo automatico';

  @override
  String get followerTrackingDescription =>
      'Controlla il numero di follower all’attivazione e poi una volta al giorno. Ti avvisa solo quando il conteggio diminuisce. Gli aumenti vengono registrati senza notifiche. Con il toggle disattivato, l’app non gira in background per controllare i follower.';

  @override
  String get followerTrackingChooseProfile =>
      'Aggiungi un profilo per attivare il tracciamento.';

  @override
  String get followerTrackingAdd => 'Aggiungi profilo tracciato';

  @override
  String get followerTrackingEdit => 'Modifica profilo tracciato';

  @override
  String get followerTrackingRemove => 'Rimuovi profilo tracciato';

  @override
  String get followerTrackingUsername => 'Nome utente Instagram';

  @override
  String get followerTrackingInvalidUsername =>
      'Inserisci un nome utente Instagram valido.';

  @override
  String get followerTrackingSave => 'Salva';

  @override
  String get followerTrackingUnavailable =>
      'Impossibile attivare il tracciamento. Controlla che le notifiche siano consentite nelle impostazioni di Android.';

  @override
  String get followerTrackingError =>
      'Impossibile aggiornare le impostazioni di tracciamento.';

  @override
  String get instagramReminder => 'Promemoria Instagram';

  @override
  String get reminderDescription =>
      'Ricorda di richiedere il download delle tue informazioni. Notifica locale, senza mantenere l’app attiva.';

  @override
  String get androidOnly => 'Disponibile nell’app Android.';

  @override
  String get allowReminderNotifications =>
      'Consenti le notifiche nelle impostazioni di sistema per attivare il promemoria.';

  @override
  String setReminderError(String arg0) {
    return 'Impossibile impostare il promemoria: $arg0';
  }

  @override
  String saveReminderFrequencyError(String arg0) {
    return 'Impossibile salvare la frequenza: $arg0';
  }

  @override
  String get about => 'Informazioni';

  @override
  String get version => 'Versione';

  @override
  String get project => 'Progetto';

  @override
  String get advertisingPrivacy => 'Privacy pubblicitaria';

  @override
  String get manageConsent => 'Gestisci le preferenze di consenso';

  @override
  String get noConsentOptions =>
      'Al momento non sono disponibili opzioni di consenso pubblicitario.';

  @override
  String get cannotOpenRepository => 'Impossibile aprire la repository';

  @override
  String get testNotificationScheduled => 'Notifica di prova programmata.';

  @override
  String get testNotificationSent => 'Notifica di prova inviata.';

  @override
  String get allowTestNotifications =>
      'Consenti le notifiche di InstaLander nelle impostazioni di sistema.';

  @override
  String get testNotificationError =>
      'Impossibile inviare o programmare la notifica di prova.';

  @override
  String testDataAdded(String arg0) {
    return 'Dati di prova aggiunti: $arg0';
  }

  @override
  String get buildMode => 'Modalità di compilazione';

  @override
  String get debugDataDescription =>
      'Genera profili casuali con prefisso debug_. I dati di prova sono temporanei: scompaiono al riavvio o quando importi nuovi JSON. I dati importati restano conservati.';

  @override
  String get advertising => 'Pubblicità';

  @override
  String get advertisingDescription =>
      'Mostra gli annunci nel report, dopo il consenso richiesto.';

  @override
  String get populateTimeline => 'Popola timeline';

  @override
  String get populateTimelineDescription =>
      'Aggiungi intervalli e unfollow di prova';

  @override
  String get populateWhitelist => 'Popola whitelist';

  @override
  String get populateWhitelistDescription =>
      'Aggiungi profili di prova alla whitelist';

  @override
  String get populateReport => 'Popola report';

  @override
  String get populateReportDescription => 'Genera follower e seguiti di prova';

  @override
  String get sendTestNotification => 'Invia notifica di prova';

  @override
  String get sendTestNotificationDescription =>
      'Mostra subito una notifica sul dispositivo';

  @override
  String get scheduleTestNotification => 'Programma notifica di prova';

  @override
  String get scheduleTestNotificationDescription =>
      'Scegli liberamente il tempo di attesa';

  @override
  String get clearAllData => 'Cancella tutti i dati';

  @override
  String get clearAllDataDescription =>
      'Rimuove file importati, timeline, whitelist, promemoria e preferenze';

  @override
  String changeIconError(String arg0) {
    return 'Impossibile cambiare icona: $arg0';
  }

  @override
  String get clearAllDataTitle => 'Cancellare tutti i dati?';

  @override
  String get clearAllDataConfirmation =>
      'Verranno eliminati i file importati, la timeline, il promemoria, la whitelist, i profili controllati e le preferenze. L’operazione non può essere annullata.';

  @override
  String get clearEverything => 'Cancella tutto';

  @override
  String clearAllDataError(String arg0) {
    return 'Impossibile cancellare i dati: $arg0';
  }

  @override
  String get timelineDescription =>
      'La Timeline confronta due esportazioni dei follower: mostra cosa è cambiato nell’intervallo, senza indicare il momento esatto degli unfollow.\n\nLa pillola verde indica i nuovi follower, quella rossa i profili non più presenti. I conteggi aggiungono prima i nuovi e sottraggono poi i persi: il totale intermedio serve a spiegare il saldo, non rappresenta una rilevazione nel tempo.\n\nI cambi di nome confermati non contano come nuovi follower o perdite. Un profilo assente anche dai seguiti aggiornati potrebbe essere stato cancellato.\n\nIn “File importati” puoi vedere e rimuovere le importazioni. Report e Timeline vengono ricalcolati con i file rimasti.';

  @override
  String get populateProfileChanges => 'Popola cambi di profilo';

  @override
  String get populateProfileChangesDescription =>
      'Aggiungi alla timeline profili rinominati e possibilmente cancellati';

  @override
  String get timelineRenamed => 'Nome cambiato';

  @override
  String get timelinePossiblyDeleted => 'Possibile cancellazione';

  @override
  String timelinePreviousUsername(String arg0) {
    return 'Prima: $arg0';
  }

  @override
  String get timelineEmpty =>
      'Carica due esportazioni dei follower per iniziare la timeline.';

  @override
  String get noUnfollows => 'Nessun unfollow';

  @override
  String get oneLostFollower => '1 profilo non più tra i follower';

  @override
  String lostFollowers(String arg0) {
    return '$arg0 profili non più tra i follower';
  }

  @override
  String get exportComparison => 'Confronto tra esportazioni';

  @override
  String get estimatedDate => 'Data iniziale stimata dal vecchio JSON.';

  @override
  String dateInterval(String arg0, String arg1) {
    return 'Dal $arg0 al $arg1';
  }

  @override
  String get from => 'dal';

  @override
  String get to => 'al';

  @override
  String get whitelistCountLabel => 'Profili in whitelist:';

  @override
  String get whitelistCountSemantics => 'Profili in whitelist';

  @override
  String get listView => 'Lista';

  @override
  String get gridView => 'Griglia';

  @override
  String get clearWhitelist => 'Svuota whitelist';

  @override
  String get searchProfile => 'Cerca un profilo';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get noProfilesFound => 'Nessun profilo trovato';

  @override
  String get emptyWhitelist => 'Whitelist vuota';

  @override
  String get emptyWhitelistDescription =>
      'Aggiungi profili alla whitelist per escluderli\ndall\'elenco dei non-follower.\n\nPuoi aggiungere profili dalla schermata\nprincipale toccando l\'icona del cuore\nsulla card di un profilo.';

  @override
  String get openProfile => 'Apri profilo';

  @override
  String get removeFromWhitelist => 'Rimuovi dalla whitelist';

  @override
  String get remove => 'Rimuovi';

  @override
  String get excludedFromReport => 'Escluso dal report';

  @override
  String get openInstagramProfile => 'Apri profilo Instagram';

  @override
  String get clearWhitelistConfirmation =>
      'Sei sicuro di voler rimuovere tutti i profili dalla whitelist? Questa azione non può essere annullata.';

  @override
  String get clearWhitelistAction => 'Svuota tutto';

  @override
  String duplicateArchiveFile(String arg0) {
    return 'Nome file duplicato nell’archivio: $arg0';
  }

  @override
  String unreadableArchiveFile(String arg0) {
    return 'Impossibile leggere il file $arg0 nell’archivio';
  }

  @override
  String get noArchiveFiles =>
      'Nell’archivio non sono stati trovati file followers*.json o following*.json';

  @override
  String get pickJsonTitle =>
      'Seleziona file JSON di Instagram (followers_*.json, following_*.json)';

  @override
  String get pickArchiveTitle => 'Seleziona l’archivio ZIP di Instagram';

  @override
  String get selectValidFiles => 'Seleziona followers*.json o following*.json';

  @override
  String get chronologicalImportError =>
      'La data deve essere uguale o successiva all’ultima importazione.';

  @override
  String get invalidProfileMatch =>
      'Associazione dei profili non valida o duplicata.';

  @override
  String invalidInstagramFormat(String arg0) {
    return 'Formato Instagram non valido: $arg0';
  }

  @override
  String unrecognizedProfiles(String arg0) {
    return 'Nessun profilo riconoscibile in $arg0';
  }

  @override
  String get notificationDelay => 'Tempo di attesa';

  @override
  String get invalidNotificationDelay => 'Inserisci un tempo positivo valido.';

  @override
  String get timeUnit => 'Unità di tempo';

  @override
  String get milliseconds => 'Millisecondi';

  @override
  String get seconds => 'Secondi';

  @override
  String get minutes => 'Minuti';

  @override
  String get hours => 'Ore';

  @override
  String get days => 'Giorni';

  @override
  String get notificationDelayDescription =>
      'Puoi inserire anche valori decimali. La nuova programmazione sostituisce la precedente notifica di prova. Android può ritardare la consegna per risparmiare batteria.';

  @override
  String get schedule => 'Programma';

  @override
  String get ghostProfilesTitle => 'Possibili profili “fantasma”';

  @override
  String get ghostProfilesDescription =>
      'Nei JSON esportati da Instagram possono comparire profili “fantasma”: account che non segui più oppure che sono stati eliminati.\n\nQueste incongruenze dipendono dai dati forniti da Instagram, non da un errore dell’app. InstaLander elabora le informazioni presenti nei file che hai caricato.';

  @override
  String get gotIt => 'Ho capito';

  @override
  String get ad => 'Annuncio';

  @override
  String get adUnavailable => 'Annuncio non disponibile';

  @override
  String get everyMonth => 'Ogni mese';

  @override
  String get everyThreeMonths => 'Ogni 3 mesi';

  @override
  String get everySixMonths => 'Ogni 6 mesi';

  @override
  String get required => 'Richiesto';

  @override
  String get setUpReport => 'Configura il report';

  @override
  String get setUpReportDescription =>
      'Per iniziare, aggiungi i file JSON di Instagram con i tuoi follower e i profili che segui.';

  @override
  String get requiredFiles => 'FILE NECESSARI';

  @override
  String get standardJson => 'Formato JSON standard';

  @override
  String get exportGuide => 'Come esportare le informazioni da Instagram';

  @override
  String get loadJson => 'Carica JSON';

  @override
  String get loadZip => 'Carica archivio ZIP';

  @override
  String get reviewCountLabel => 'Da controllare:';

  @override
  String get reviewCountSemantics => 'Profili da controllare';

  @override
  String get possibleUsernameChanges => 'Possibili cambi di username';

  @override
  String get usernameChangesDescription =>
      'Questi profili hanno lo stesso timestamp di follow. Potrebbero essere la stessa persona, ma non è una certezza. Scegli solo le associazioni che riconosci; le altre resteranno separate.';

  @override
  String followDate(String arg0) {
    return 'Follow: $arg0';
  }

  @override
  String get newUsername => 'Nuovo username';

  @override
  String get noMatch => 'Non associare';

  @override
  String get cancelImport => 'Annulla importazione';

  @override
  String get ignoreAll => 'Ignora tutte';

  @override
  String get confirmImport => 'Conferma e importa';

  @override
  String get unknownDate => 'Data sconosciuta';

  @override
  String get profileDetails => 'Dettagli del profilo';

  @override
  String get followedOn => 'Seguito il';

  @override
  String get doesNotFollowBack => 'Non ti segue';

  @override
  String get dragToSelect => 'Trascina il dito su un’azione per selezionarla';

  @override
  String get manageWhitelist => '📋 Gestisci Whitelist';

  @override
  String get yourWhitelist => 'La tua Whitelist';

  @override
  String get whitelistIsEmpty => 'La whitelist è vuota.';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Sistema (automatica)';

  @override
  String get languageDescription =>
      'Scegli la lingua dell’app oppure segui quella del telefono.';

  @override
  String missingFileDescription(String arg0, String arg1, String arg2) {
    return 'Abbiamo rilevato il file $arg0. Per creare il report, carica anche il file $arg1 ($arg2).';
  }

  @override
  String removeWhitelistConfirmation(String arg0) {
    return 'Vuoi rimuovere \"$arg0\" dalla whitelist?\nTornerà a comparire nell\'elenco dei non-follower.';
  }

  @override
  String get hideDebug => 'Nascondi opzioni di debug';

  @override
  String get hideDebugDescription =>
      'Puoi mostrarle di nuovo con 10 tocchi sulla versione.';

  @override
  String get debugHidden => 'Opzioni di debug nascoste.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get privacyPolicyDescription =>
      'Come vengono utilizzati e conservati i dati';

  @override
  String get cannotOpenPrivacyPolicy =>
      'Impossibile aprire l’informativa sulla privacy.';

  @override
  String get whiteIcon => 'Smiley face chiara';

  @override
  String get whiteIconDescription => 'Sorridere fa bene.';

  @override
  String get glowDarkIcon => 'Smiley face scura';

  @override
  String get glowDarkIconDescription => 'Passa al lato oscuro.';

  @override
  String get exportStep5of6 => 'PASSAGGIO 5 DI 6';

  @override
  String get exportStep6of6 => 'PASSAGGIO 6 DI 6';

  @override
  String get selectFollowDataTitle => 'Seleziona solo follower e seguiti';

  @override
  String get selectFollowDataDescription =>
      'Deseleziona tutte le voci, quindi seleziona solo la categoria relativa a follower e seguiti. Non servono messaggi, foto, video o altre informazioni: InstaLander usa solo questi elenchi per creare il report.';

  @override
  String get skip => 'Salta';

  @override
  String get driveDiscover => 'Le tue esportazioni';

  @override
  String get driveDiscoverDescription =>
      'Le esportazioni salvate da Instagram sono ordinate dalla più recente. Tocca una scheda per importarla.';

  @override
  String get driveNoExports =>
      'Il trasferimento da Instagram potrebbe essere ancora in corso. Controlla più tardi oppure cerca i file in Drive.';

  @override
  String get driveSyncTitle => 'Importazione automatica da Drive';

  @override
  String get driveSyncDescription =>
      'Controlla Drive all’apertura dell’app e aggiorna solo i follower, mantenendo la cronologia. Usa le esportazioni di un solo profilo Instagram nell’account Drive collegato.';

  @override
  String get driveSyncSetup =>
      'Collega Google Drive e completa una prima importazione di follower e seguiti. Se il salvataggio non riesce, verifica il collegamento a Drive.';

  @override
  String get driveSyncBackground => 'Controlla anche ad app chiusa';

  @override
  String get driveSyncBackgroundDescription =>
      'Android esegue un controllo breve con una connessione disponibile e batteria sufficiente. La frequenza è indicativa: il sistema può posticiparlo.';

  @override
  String get driveSyncDaily => 'Ogni giorno';

  @override
  String get driveSyncWeekly => 'Ogni settimana';

  @override
  String get driveSyncMonthly => 'Ogni mese';

  @override
  String get driveSyncPending =>
      'Esportazione in attesa di verifica: i file devono restare invariati tra due controlli prima dell’importazione. Ad app chiusa sono previsti al massimo due ricontrolli ravvicinati.';

  @override
  String get driveSyncAttention =>
      'Apri Google Drive nell’app per completare l’importazione o rinnovare il collegamento. I cambi di username richiedono una conferma.';

  @override
  String get driveSettingsDescription => 'Account, esportazioni e importazione';

  @override
  String get driveIntroTitle => 'Le tue esportazioni, a portata di mano';

  @override
  String get driveReadOnly => 'Solo lettura';

  @override
  String get driveConnectedAccount => 'Account collegato';

  @override
  String get driveAccountOptions => 'Opzioni account';

  @override
  String get driveExports => 'Esportazioni';

  @override
  String get driveBrowse => 'Sfoglia Drive';

  @override
  String get driveBrowseDescription =>
      'Apri una cartella per esplorarla o seleziona uno ZIP. Per i file JSON, importa la cartella dell’esportazione per includere tutte le parti.';

  @override
  String get driveLatest => 'Più recente';

  @override
  String get driveFolder => 'Cartella';

  @override
  String get driveZip => 'Archivio ZIP';

  @override
  String driveExportDate(String date) {
    return 'Esportazione del $date';
  }

  @override
  String get driveConnecting => 'Collegamento a Google Drive…';

  @override
  String get driveLoading => 'Ricerca dei file in corso…';

  @override
  String get driveImporting => 'Importazione in corso…';

  @override
  String get driveErrorTitle => 'Qualcosa non ha funzionato';

  @override
  String get driveNoExportsTitle => 'Nessuna esportazione disponibile';

  @override
  String get driveEmptyTitle => 'Nessun file da importare';

  @override
  String get replayOnboarding => 'Rivedi onboarding';

  @override
  String get replayOnboardingDescription =>
      'Mostra nuovamente la presentazione dell’app';

  @override
  String get replayExportGuide => 'Rivedi guida all’esportazione';

  @override
  String get replayExportGuideDescription =>
      'Ripercorri i passaggi per esportare i dati da Instagram';

  @override
  String get backToSettings => 'Torna alle impostazioni';

  @override
  String get stateExport => 'Esporta stato dell’app';

  @override
  String get stateExportDescription =>
      'Salva dati, preferenze e dati di debug in un archivio ZIP';

  @override
  String get stateImport => 'Importa stato dell’app';

  @override
  String get stateImportDescription =>
      'Ripristina dati, preferenze e dati di debug da un archivio ZIP';

  @override
  String get stateImportTitle => 'Ripristinare lo stato dell’app?';

  @override
  String get stateImportConfirmation =>
      'Lo stato attuale dell’app verrà sostituito con quello del file selezionato. Google Drive potrebbe richiedere un nuovo collegamento.';

  @override
  String get stateRestore => 'Ripristina';

  @override
  String get stateRestoring => 'Ripristino dello stato in corso…';

  @override
  String get stateExported => 'Stato dell’app esportato.';

  @override
  String get stateImported => 'Stato dell’app ripristinato.';

  @override
  String get stateInvalid =>
      'Il file non è un archivio di stato InstaLander valido o compatibile.';

  @override
  String get stateTooLarge => 'L’archivio di stato supera il limite di 128 MB.';

  @override
  String get stateTransferError =>
      'Operazione non riuscita. Riprova; se il ripristino è stato interrotto, riapri l’app per recuperare lo stato precedente.';

  @override
  String get exportMethodTitle => 'Come vuoi esportare i dati?';

  @override
  String get exportMethodDescription =>
      'Scegli dove salvare le informazioni di Instagram. Ti guideremo nei passaggi del metodo scelto.';

  @override
  String get exportDriveDescription =>
      'Imposta esportazioni automatiche giornaliere, settimanali o mensili su Google Drive. Collega il tuo account Google a InstaLander per importarle.';

  @override
  String get exportLocalTitle => 'Locale';

  @override
  String get exportLocalDescription =>
      'Non richiede di collegare alcun account a InstaLander. Scarica l’esportazione da Instagram sul dispositivo e importa i file manualmente.';

  @override
  String get exportChangeMethod => 'Cambia metodo';

  @override
  String get driveGuideDestinationTitle => 'Scegli Google Drive e la frequenza';

  @override
  String get driveGuideDestinationDescription =>
      'Seleziona «Esporta su un servizio esterno», scegli Google Drive e imposta una frequenza giornaliera, settimanale o mensile. Se richiesto, scegli anche la durata delle esportazioni. Collega l’account Google su cui vuoi ricevere i file.';

  @override
  String get driveGuideDataTitle => 'Includi solo follower e seguiti';

  @override
  String get driveGuideDataDescription =>
      'Nella schermata di conferma apri «Personalizza informazioni». Deseleziona tutto e mantieni solo follower e seguiti. Imposta l’intervallo di date su «Sempre» e il formato su JSON, così InstaLander può leggere gli elenchi completi.';

  @override
  String get driveGuideStartTitle => 'Avvia l’esportazione su Drive';

  @override
  String get driveGuideStartDescription =>
      'Controlla account, destinazione e frequenza, poi avvia l’esportazione. Se Instagram lo richiede, conferma con la password. Attendi che Meta completi il trasferimento: i file potrebbero non essere subito disponibili su Google Drive.';

  @override
  String get driveGuideImportTitle => 'Collega Drive a InstaLander';

  @override
  String get driveGuideImportDescription =>
      'Torna in InstaLander e apri Impostazioni → Google Drive. Collega lo stesso account Google e importa l’esportazione disponibile. Puoi poi attivare l’importazione automatica e scegliere la frequenza dei controlli, anche ad app chiusa. Questa impostazione è separata dalla frequenza di esportazione scelta su Instagram.';

  @override
  String get appIconChangeNotice =>
      'Il cambio icona viene applicato quando torni alla schermata Home del telefono.';

  @override
  String get storageTitle => 'Spazio e cronologia';

  @override
  String get storageHighTitle => 'Libera spazio nell’app';

  @override
  String storageUsage(String size) {
    return 'I dati di report e Timeline occupano $size MB.';
  }

  @override
  String storageCleanupDescription(int count) {
    return 'Importazioni più vecchie di 12 mesi eliminabili: $count. Verranno conservate le ultime due importazioni dei follower, i dati necessari ai confronti, il report attuale e la whitelist. I file originali sul telefono e su Google Drive non verranno toccati.';
  }

  @override
  String get storageNothingOld =>
      'Non ci sono importazioni vecchie eliminabili. Il report attuale e le ultime due importazioni vengono sempre conservati.';

  @override
  String get storageAutomatic => 'Pulizia automatica della cronologia';

  @override
  String get storageAutomaticDescription =>
      'All’apertura o dopo un’importazione, se i dati superano 50 MB, elimina la cronologia più vecchia di 12 mesi. Conserva il report, la whitelist e le ultime due importazioni dei follower.';

  @override
  String get storageCleanAction => 'Pulisci dati vecchi';

  @override
  String get storageSave => 'Salva';

  @override
  String storageCleaned(int count) {
    return 'Pulizia completata. Importazioni eliminate: $count.';
  }

  @override
  String get storageCleanupError =>
      'Non è stato possibile completare la pulizia. Riprova più tardi.';

  @override
  String get storageSection => 'Spazio occupato';

  @override
  String get storageSettingsDescription =>
      'Gestisci file importati, cache e immagini temporanee.';

  @override
  String get storageDiskTotal => 'File e cache sul dispositivo';

  @override
  String get storageFiles => 'File importati';

  @override
  String get storageFilesDescription =>
      'Esportazioni caricate e cronologia del report. La whitelist e le impostazioni vengono conservate.';

  @override
  String get storageDeleteFiles => 'Elimina file importati';

  @override
  String get storageDeleteFilesConfirmation =>
      'Verranno cancellati i dati importati e la cronologia della Timeline. Per ricreare il report dovrai importare un’esportazione. La sincronizzazione automatica Drive verrà sospesa. Whitelist, impostazioni e file originali sul telefono e su Google Drive saranno conservati.';

  @override
  String get storageCache => 'Cache dei dati';

  @override
  String get storageCacheDescription =>
      'Dati temporanei che velocizzano il caricamento del report. Possono essere ricreati senza perdere la cronologia.';

  @override
  String get storageClearCache => 'Svuota cache';

  @override
  String get storagePhotos => 'Anteprime e immagini';

  @override
  String get storagePhotosDescription =>
      'Foto profilo e immagini dell’interfaccia mantenute temporaneamente in memoria. La cancellazione non modifica follower o file importati.';

  @override
  String get storageClearPhotos => 'Rimuovi anteprime';

  @override
  String get storageMemoryBadge => 'RAM';

  @override
  String get storageScopeNote =>
      'Il totale riguarda file importati e cache dei dati, non l’installazione dell’app. Le immagini sono una cache temporanea in RAM e sono conteggiate separatamente.';

  @override
  String get storageMaintenance => 'Manutenzione';

  @override
  String get storageOldDataDescription =>
      'Conserva gli ultimi 12 mesi e i dati necessari ai confronti.';

  @override
  String get storageCategoryCleared => 'Categoria ripulita.';
}
