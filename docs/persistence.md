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

## Spazio occupato e pulizia

L'app controlla i propri dati di report e Timeline all'apertura e dopo gli
aggiornamenti. Oltre 50 MiB, se esistono importazioni vecchie eliminabili, propone
la pulizia al massimo una volta a settimana. La pulizia automatica è disattivata
per impostazione iniziale e si può attivare nel popup o nelle impostazioni.
Riutilizza i controlli già esistenti, senza aggiungere servizi permanenti.

Vengono conservati gli ultimi 12 mesi, le ultime due importazioni dei follower,
l'ultimo stato completo e un eventuale punto di partenza per il confronto.
Il primo snapshot conservato è un `checkpoint`: mantiene anche gli elenchi
ereditati da importazioni eliminate, necessari per ricostruire correttamente i
dati se l'utente rimuove successivamente un file dalla Timeline.

`historicalFollowers` conserva il solo insieme dei nomi già presenti tra i
follower nelle importazioni eliminate. Serve a evitare che una futura importazione
classifichi un vecchio unfollow come un profilo che non ha mai seguito l'utente.
Non contiene ulteriori snapshot o timestamp. La whitelist e le sue esclusioni
automatiche vengono conservate. La pulizia avviene sotto il lock condiviso e non
tocca esportazioni esterne, cartelle Drive o journal di ripristino.

Una notifica nativa segnala le importazioni Drive riuscite, anche quando il
controllo termina in attesa di altre esportazioni. Non viene inviata per controlli
senza aggiornamenti, importazioni annullate o fallite. Il permesso viene richiesto
in primo piano; il suo rifiuto non impedisce l'importazione.


La schermata «Spazio e cronologia», nella sezione dedicata delle impostazioni,
mostra separatamente i file importati, la cache derivata su disco e le immagini
in memoria. Il totale dei file non include il pacchetto di installazione dell'app
né la RAM. La cache delle immagini comprende i byte delle foto profilo conservati
dal servizio e le immagini decodificate nella cache Flutter.

La cancellazione delle immagini invalida anche le anteprime già montate e le
richieste pendenti, evitando che la cache si ripopoli subito. La cache dei dati è
ricostruibile e può essere cancellata indipendentemente dallo storico.
La rimozione completa dei file importati richiede conferma, sospende la
sincronizzazione Drive e conserva impostazioni e whitelist. Le sorgenti legacy
vengono rimosse prima della cronologia, così un'interruzione non può farle
ricomparire come dati importati all'avvio successivo.
