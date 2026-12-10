# Collegamento Google Drive

L'app Android usa Google Identity Services (`AuthorizationClient`) e le API REST Drive v3. Non richiede un backend, un client secret nell'APK o un file `google-services.json`.

## Configurazione Google Cloud

1. Crea un progetto in [Google Cloud Console](https://console.cloud.google.com/) e abilita **Google Drive API**.
2. In **Google Auth Platform**, configura nome InstaLander, email di supporto, pagina del progetto e informativa privacy. Il repository pubblica l'informativa in `docs/index.html`; aggiorna la pagina pubblicata prima di distribuire questa integrazione.
3. Configura il pubblico come esterno. Durante i test aggiungi il tuo account Google agli utenti di test.
4. Aggiungi lo scope `https://www.googleapis.com/auth/drive.readonly`. Serve per trovare e scaricare esportazioni create da Instagram. `drive.file` non concede automaticamente l'accesso a tutti i nuovi file creati da servizi terzi.
5. Crea un client OAuth **Android** con pacchetto `com.simpledevperson.instalander` e SHA-1 del certificato che firma l'APK installato. Per Google Play usa il certificato di **firma dell'app** della Play Console, non soltanto quello della chiave di caricamento. Registra separatamente gli eventuali certificati di debug e degli APK locali.
6. Non occorre inserire l'ID del client Android nel codice: Google associa autorizzazione, pacchetto e certificato. Un errore `drive_not_configured` indica un problema con questa configurazione per la build installata.
7. Prima della distribuzione pubblica completa la verifica richiesta da Google per gli scope Drive limitati. Aggiungere gli utenti di test non equivale alla verifica OAuth per la pubblicazione.

Per leggere lo SHA-1 di un APK firmato:

La build locale verificata usa pacchetto `com.simpledevperson.instalander` e certificato SHA-1 `0E:8B:7F:87:F0:08:BF:4C:51:1D:24:EE:0C:4B:34:05:1B:B2:A3:87`. Questo valore identifica gli APK firmati localmente; verifica separatamente il certificato della distribuzione Google Play.

```powershell
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

Riferimenti: [autorizzazione Android](https://developer.android.com/identity/authorization), [scope Drive e verifica](https://developers.google.com/workspace/drive/api/guides/api-specific-auth).

## Uso nell'app

- Apri **Impostazioni → Google Drive**, oppure **Google Drive** nella schermata iniziale d'importazione.
- Collega l'account Google con autorizzazione di sola lettura.
- L’app cerca automaticamente nella root di Drive le cartelle `meta-AAAA-Mmm-GG-oo-mm-ss` e gli ZIP con lo stesso schema, ordinandoli dalla data più recente. La ricerca viene ripetuta a ogni apertura della schermata e aggiornamento, anche se in precedenza era stata selezionata una cartella diversa. Tocca una delle esportazioni per importarla senza aprire le sottocartelle. Home permette di sfogliare manualmente gli altri file.
- Tocca uno ZIP per importarlo, oppure **Importa questa esportazione** per raccogliere i JSON di una singola esportazione, anche dalle sottocartelle `connections/followers_and_following`.
- Sono supportati anche singoli ZIP dentro una cartella Meta. Se una cartella contiene più esportazioni, seleziona quella specifica: l'app rifiuta di fonderle. Tutti i file `followers_*.json` dello stesso gruppo vengono importati insieme.
- Con dati già importati vengono proposte le scelte **Solo follower** e **Ricomincia da zero**. Duplicati, date e cambi di username seguono le stesse regole delle importazioni locali. Per le esportazioni Meta viene usata la data nel nome; altrimenti si usano le date dei file. Il calendario compare solo quando non si può determinare la data.
- **Controlla nuove esportazioni** rilegge Drive quando Instagram ha terminato il trasferimento. L’importazione manuale resta disponibile. Dopo una prima importazione di follower e seguiti puoi attivare **Importazione automatica da Drive** nelle impostazioni: controlla all’apertura/ripresa dell’app, con un intervallo minimo di 15 minuti tra i controlli. **Controlla anche ad app chiusa** abilita un’attività Android breve, con frequenza giornaliera, settimanale o mensile; il mese segue il calendario. Non viene mantenuto un servizio permanente. Android può posticipare l’esecuzione in base a rete e batteria.
- I file importati con questo collegamento mostrano un tag **Google Drive** in **Timeline → File importati**. Le vecchie importazioni mantengono la provenienza precedente.
- Il limite è 128 MB per download, per gruppo di JSON e per contenuto JSON estratto da uno ZIP. Per esportazioni con molti media seleziona la cartella dei soli follower e seguiti.

## Importazione automatica

- Le due opzioni sono disattivate inizialmente. Disattivare il controllo ad app chiusa conserva il controllo all’apertura; disattivare l’importazione automatica o scollegare Drive annulla le attività pianificate.
- Usa un account Drive con esportazioni di un solo profilo Instagram: il nome `meta-…` non identifica il proprietario del profilo.
- Dopo la prima importazione manuale vengono aggiornati solo i follower, in ordine cronologico, preservando seguiti e cronologia. Non viene mai eseguito un ripristino automatico.
- Si leggono prima i metadati; per le cartelle con JSON si scaricano soltanto i file dei follower, mentre gli ZIP vanno scaricati per intero. I file devono risultare invariati tra due osservazioni distanti almeno 15 minuti, e vengono ricontrollati dopo il download. Questo riduce il rischio di leggere un trasferimento ancora in corso; Drive non fornisce un segnale specifico di completamento del trasferimento Meta. Il controllo ad app chiusa può effettuare fino a due ricontrolli dopo 30 minuti, poi riprende la frequenza scelta.
- Ogni esecuzione esamina al massimo quattro esportazioni nuove; gli ID già importati e i contenuti invariati evitano importazioni duplicate. Le attività terminano dopo il controllo, con un limite complessivo di quattro minuti.
- Date mancanti, esportazioni ambigue, cambi di username da confermare e richieste di rinnovo del consenso vengono lasciati alla schermata Drive. Il controllo automatico non apre popup Google in background.
- Scritture di cronologia e whitelist vengono serializzate anche tra il motore Flutter dell’interfaccia e quello temporaneo dell’attività Android. I riferimenti di provenienza Drive sono salvati insieme all’importazione.

## Dati e accesso

Le richieste HTTPS di lettura vanno direttamente a Google. L'app conserva localmente email dell’account, ultima cartella, preferenze di sincronizzazione e ricevute locali dei controlli. I token rimangono in memoria e nella cache gestita dai servizi Google; non vengono scritti nelle preferenze Flutter. I dati dei follower e il controllo dei duplicati vengono gestiti dal normale archivio locale dell'app.

**Scollega Google Drive** revoca l'accesso tramite Google e cancella i riferimenti locali. **Cancella tutti i dati** rimuove i riferimenti locali al collegamento insieme alle importazioni. Per revocare anche il consenso dall'account Google usa prima **Scollega**, oppure la gestione delle app collegate nel tuo account Google. L'app non modifica né elimina file sul Drive.

Il collegamento reale richiede un progetto OAuth configurato e un account Google che conceda l'accesso. I test automatizzati usano risposte Drive simulate: non sostituiscono il collaudo con l'account e l'esportazione reali.
