# InstaLander 0.9.7 McConaughey
Alright, alright, alright.

Novità rispetto a 0.9.6 · build 2045.

- **Scala delle icone adattive** corretta: il logo usa margini proporzionali del 16,7% per lato, mantenendo proporzioni costanti quando il launcher cambia la dimensione dell’icona.
- **Cambio tra icona chiara e scura** reso più robusto: la scelta viene salvata prima di modificare gli alias Android e ripristinata se l’aggiornamento fallisce.
- Le richieste di cambio icona vengono applicate in ordine, attendendo il caricamento iniziale delle preferenze.
- Su Android 13 e successivi, gli alias vengono aggiornati insieme; gli avvii dell’app non aggiornano inutilmente il launcher quando l’icona è già quella selezionata.
- Rimossa l’icona rotonda globale fissa, mantenendo quella specifica di ciascuna variante.

## Download

- InstaLander-0.9.7-universal.apk per tutti i dispositivi supportati.
- APK dedicati per ARM64, ARM a 32 bit e x86 a 64 bit.
- InstaLander-0.9.7.aab per la distribuzione tramite store.
- SHA256SUMS.txt con i checksum dei cinque pacchetti.

Android minimo: 8.0 (API 26).
