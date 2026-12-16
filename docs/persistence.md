# Persistenza e recupero dei dati

Le importazioni e le modifiche della whitelist passano da `HistoryService.write`.
La coda Dart serializza le operazioni del singolo engine; il lock Android
`history_lock` coordina anche l'engine di sincronizzazione Drive. I callback di
conferma dell'importazione non devono avviare altre operazioni che richiedono
lo stesso lock.

## File dell'app

- `import_history.json` conserva gli snapshot e la whitelist all'ultima
  importazione. Ogni riscrittura atomica genera una nuova `revision`.
- `whitelist_state.json` contiene le modifiche successive della whitelist e
  delle esclusioni automatiche. È valido soltanto per la revisione indicata.
  L'importazione legge questo valore sotto lock e lo incorpora nella nuova
  cronologia. Il vecchio file diventa quindi inapplicabile senza richiedere
  una transazione su due file.
- `import_current.cache` è una copia derivata dell'ultimo snapshot e dei
  contatori. Si ricostruisce se assente, danneggiata o appartenente a un'altra
  revisione. Non viene inclusa nei backup esportati.

Le vecchie cronologie senza `revision` e le esportazioni JSON precedenti
rimangono leggibili. La prima importazione aggiorna il formato della cronologia.
Per i file senza revisione l'overlay è legato alla data di modifica e alla
dimensione; i backup conservano anche le date originali dei file.

Le aggiunte e rimozioni della whitelist sono operazioni sul valore persistito
più recente, non sostituzioni di una copia conservata dalla UI. L'azzeramento
della whitelist è invece una sostituzione intenzionale. Un refresh attende i
salvataggi pendenti e verifica che la revisione non sia cambiata durante la
lettura prima di applicare il risultato.

## Backup, ripristino e reset

Il backup include l'overlay della whitelist e continua ad accettare gli archivi
precedenti. Un ripristino conserva lo stato precedente nella directory
`.instalander-state-restore`; se fallisce anche il rollback, l'avvio successivo
riprova il recupero.

Un reset esplicito ha precedenza su quel recupero. Prima di cancellare i dati
scrive il marker `.instalander-state-reset`, sospende le attività native,
cancella file e preferenze, azzera le pianificazioni native e rimuove il vecchio
journal. Il marker viene eliminato per ultimo. Se il processo si interrompe,
l'avvio completa il reset invece di ripristinare dati che l'utente ha cancellato.

## Importazioni e sincronizzazione

Il controllo dei duplicati considera l'insieme dei file follower: una parte
immutata può appartenere a un'esportazione nuova. Per i JSON selezionati a mano
si mantiene anche la protezione contro la selezione di un sottoinsieme di parti
già importate. ZIP e Drive stabiliscono l'insieme completo dei file.

Un controllo automatico esamina al massimo quattro esportazioni, comprese quelle
con ricevuta di elaborazione. Un cursore permette ai controlli successivi di
proseguire. La sessione limita inoltre le richieste HTTP e il tempo di rete,
riutilizza le connessioni e mantiene le verifiche di stabilità prima e dopo il
download. Gli upload ancora in corso e i possibili cambi di nome richiedono
rispettivamente un nuovo controllo o la conferma manuale.
