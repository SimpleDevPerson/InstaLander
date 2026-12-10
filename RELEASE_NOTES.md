# InstaLander 0.9.5 McConaughey
Alright, alright, alright.

Novità rispetto a 0.9.4 · build 2043.

- Collegamento facoltativo a **Google Drive** in sola lettura per importare le esportazioni Instagram da cartelle o ZIP.
- Rilevamento delle cartelle `meta-…` nella root di Drive, ordinate dalla più recente, e tag **Google Drive** nella Timeline dei file importati.
- **Importazione automatica** all’apertura dell’app, con un’opzione separata per i controlli ad app chiusa ogni giorno, settimana o mese. Le opzioni sono inizialmente disattivate.
- Dopo la prima importazione manuale di follower e seguiti, l’automazione aggiorna soltanto i follower e conserva la cronologia. Prima del download verifica la stabilità dei file; per i JSON separati scarica solo quelli dei follower.
- Controlli Android brevi e differibili secondo rete e batteria, con protezione dalle importazioni duplicate e dalle scritture contemporanee nella cronologia. Date mancanti, cambi di username da confermare e rinnovo del consenso restano nella schermata Drive.
- Istruzioni OAuth, pagina di presentazione e informativa privacy aggiornate. Il collegamento richiede un client OAuth Android configurato per pacchetto e certificato della build installata.
- Corretta la versione mostrata nelle impostazioni.

## Download

- InstaLander-0.9.5-universal.apk per tutti i dispositivi supportati.
- APK dedicati per ARM64, ARM a 32 bit e x86 a 64 bit.
- InstaLander-0.9.5.aab per la distribuzione tramite store.
- SHA256SUMS.txt con i checksum dei cinque pacchetti.

Android minimo: 8.0 (API 26).
