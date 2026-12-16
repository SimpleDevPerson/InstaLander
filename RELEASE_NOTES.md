# InstaLander 0.9.10 McConaughey
Alright, alright, alright.

Novità rispetto a 0.9.9 · build 2048.

- **Persistenza e reset:** la cancellazione dei dati ha precedenza sul recupero di un ripristino interrotto, evitando che dati eliminati ricompaiano all’avvio successivo.
- **Whitelist:** modifiche applicate ai dati persistiti più recenti, per preservare gli aggiornamenti concorrenti della sincronizzazione. Salvataggio separato dalla cronologia completa e incluso nei backup.
- **Importazioni multipart:** accettate le nuove esportazioni con singole parti invariate, mantenendo i controlli contro duplicati completi e selezioni JSON incomplete.
- **Google Drive:** scansioni automatiche limitate, avanzamento tra le cartelle con un cursore, ricerca mirata delle esportazioni Meta e riuso delle connessioni.
- **Prestazioni e memoria:** cache dello stato corrente, limiti per le importazioni JSON/ZIP, cache delle foto con espulsione dei dati meno recenti e scadenza dei conteggi follower. Spostate altre operazioni pesanti fuori dall’interfaccia.
- **Android:** corretta la configurazione degli splash per le diverse versioni di Android e mantenute disponibili tutte le lingue delle notifiche nelle installazioni da Play Store.
- Logo dell’icona impostato al **64%**. Rimossi codice, risorse e una dipendenza inutilizzati; versione nelle impostazioni ricavata dall’app installata.
- Verifica completata con **213 test Flutter e 6 test Android** superati; analisi Flutter e lint Android senza errori.

## Download

- InstaLander-0.9.10-universal.apk per tutti i dispositivi supportati.
- APK dedicati per ARM64, ARM a 32 bit e x86 a 64 bit.
- InstaLander-0.9.10.aab per la distribuzione tramite store.
- SHA256SUMS.txt con i checksum dei cinque pacchetti.

Android minimo: 8.0 (API 26).
