# InstaLander 0.9.11 McConaughey
Alright, alright, alright.

Novità rispetto a 0.9.10 · build 2049.

- **Notifiche Google Drive:** una notifica segnala gli aggiornamenti riusciti del report, sia automatici sia manuali. Nessuna notifica per controlli senza nuovi dati, importazioni annullate o duplicati.
- **Spazio e cronologia:** nuova sezione dedicata nelle impostazioni e schermata con riepilogo grafico dello spazio occupato. File importati, cache dei dati e immagini temporanee in RAM sono mostrati separatamente e possono essere puliti in modo indipendente.
- La cancellazione completa dei file importati richiede conferma, sospende la sincronizzazione automatica Drive e conserva whitelist e impostazioni. Le esportazioni originali sul telefono e su Google Drive non vengono modificate.
- **Pulizia dello storico:** oltre 50 MB di dati, se esistono importazioni vecchie eliminabili, l’app propone una pulizia. Vengono conservati gli ultimi 12 mesi, le ultime due importazioni dei follower e i dati necessari al report e ai confronti.
- Pulizia automatica facoltativa, attivabile nel popup o nella nuova schermata. Gli avvisi vengono distanziati e non viene aggiunto un servizio permanente in background.
- Conservate le informazioni necessarie per riconoscere vecchi unfollow e cambi di nome dopo la pulizia; aggiornati anche backup e recupero dei dati.
- Interfaccia e notifiche disponibili in italiano, inglese e spagnolo. Verificato il layout della nuova schermata anche con testo ingrandito.
- **229 test Flutter e 6 test Android** superati; analisi Flutter e lint Android senza errori.

## Download

- InstaLander-0.9.11-universal.apk per tutti i dispositivi supportati.
- APK dedicati per ARM64, ARM a 32 bit e x86 a 64 bit.
- InstaLander-0.9.11.aab per la distribuzione tramite store.
- SHA256SUMS.txt con i checksum dei cinque pacchetti.

Android minimo: 8.0 (API 26).
