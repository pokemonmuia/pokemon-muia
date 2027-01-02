# Pokémon Muia: regole per l'assistente

Fan game Pokémon ambientato a Muggia, fatto con Pokémon Essentials v21.1 (RPG Maker XP + mkxp-z). Ci lavorano due persone, spesso con Claude Code, direttamente su `main`. Testi del gioco e README in dialetto muggesano.

## Versione: alzala a ogni push

La versione del gioco è in `version.txt` (solo il numero, es. `1.01`). Il gioco la legge all'avvio (plugin `Muia Aggiornamenti`) e la scrive in ogni salvataggio.

1. Prima di lavorare: `git pull`.
2. Prima di ogni push su `main`: `git pull` di nuovo, poi alza `version.txt` di 0.01 nel commit (1.01 → 1.02 … 1.09 → 1.10 … 1.99 → 2.00). Un solo aumento per push, anche se il push contiene più commit.
3. Sempre due cifre dopo il punto: Essentials confronta le versioni cifra per cifra, quindi `1.1` al posto di `1.10` rompe l'ordine.
4. Conflitto su `version.txt`: prendi il numero più alto tra i due e aggiungi 0.01.
5. Se qualcuno fa push senza alzarla (per esempio da GitHub Desktop dopo aver lavorato in RPG Maker), la alza il workflow `.github/workflows/pages.yml` con un commit automatico "Versione X (automatica)". Per questo bisogna sempre fare pull prima di lavorare.

## Salvataggi che restano validi

I giocatori tengono i salvataggi tra una versione e l'altra. Quindi:

- Non rinumerare né riusare ID esistenti di mappe, switch, variabili, oggetti, specie, mosse o allenatori. Le cose nuove vanno in fondo.
- Se una modifica rende sbagliato un salvataggio vecchio (mappa rifatta o tolta, variabile che cambia significato, oggetto rimosso), aggiungi una conversione in fondo a `Plugins/Muia Aggiornamenti/script.rb` con `game_version` uguale alla versione che stai per pubblicare. C'è un esempio commentato.
- Prima di convertire, il gioco copia il salvataggio in `Game.rxdata.v<versione vecchia>.bak`.

## Plugin

`Game.exe` e la versione web caricano i plugin solo da `Data/PluginScripts.rxdata`, non dai file in `Plugins/`. Essentials lo ricompila solo provando il gioco da RPG Maker. Dopo aver cambiato o aggiunto un plugin, lancia `ruby Strumenti/compila_plugin.rb` e committa anche `Data/PluginScripts.rxdata`.

## Mappe e file binari

I file `.rxdata` non si possono unire. Prima di toccare una mappa, chiedi chi ci sta lavorando; non modificare mappe che l'utente non ha nominato.

## README

Ogni modifica che si vede nel gioco va aggiunta in fondo a `# AGGIORNAMENTI` nel README, in dialetto, con la data (formato `ggmmaaaa`).

La riga deve finire con `Versione X.YY.`: da lì `Strumenti/novita.py` ricava le News del sito (ultime 5 versioni, col pallino rosso per chi non le ha ancora viste). Se puoi, aggiungi anche titolo e testo in italiano e inglese in `Strumenti/novita_tradotte.json`; senza, si vede il testo in dialetto.

## Server multiplayer

La cartella `server/` fa girare il server del plugin *Voltseon's Multiplayer Solution* (file `001_Base/001_VMS_Config.rb` e `006_Integrated_Server/001_VMS_Integrated_Server.rb`) fuori dal gioco, per la versione web (vedi `server/LEGGIMI.md`). Se modifichi quei due file, tieni conto che il server li carica da solo con un piccolo adattamento (`server/muia_server.rb`). Il lato browser sta in `web/gioca/ponte.ts` e `Plugins/Voltseon's Multiplayer Solution/001_Base/004_VMS_Web_Bridge.rb`: il protocollo dei file è descritto in testa a entrambi e va tenuto uguale.

## Sito

La pagina principale (`docs/index.html`, `docs/sito/`) è una console disegnata in HTML, CSS e JS semplici. "Gioca" apre `/gioca/` in un riquadro dentro lo schermo, stessa origine e stessi salvataggi: le due pagine si parlano con `window.muiaCornice` (docs/sito/sito.js) e `window.muiaGioco` (web/gioca/main.ts), descritti in cima a `web/gioca/index.html`. `/gioca/` deve continuare a funzionare anche aperta da sola (app installata, e ripiego se il riquadro non parte). `docs/sw.js` mette le intestazioni COOP/COEP che servono al motore.

Apertura: tutto dipende dalla posizione dello scroll (`scena()` in `docs/sito/sito.js`): prima il logo (`animaLogo`), poi cartuccia e console. `infila()` manda avanti lo scroll da sola fino a `FERMO`, dove la console è pronta ma spenta ("Premi A per accendere"): si accende solo con A (`premiA()`), non scorrendo. Chi scorre comanda lui. Il trailer (`docs/sito/img/teaser-*`) si apre solo da Info.

Lingua: si parte in triestino (`BASE.lingua`), italiano e inglese si scelgono in Impostazioni o con `?lingua=it|en`.

Beta: finché `BETA = true` in `docs/sito/sito.js` ci sono la scritta BETA sotto al logo (solo in apertura), il benvenuto per i beta tester (la prima volta dopo l'accensione, poi sta in Info) e il menu che parte da Info. Dopo il benvenuto c'è il giro dei tasti e del menu (vista `giro`), una volta sola (`visto` in localStorage `muia-sito`). Il modulo delle segnalazioni, alla voce Segnalazioni (`supporta` nel codice; finita la beta tornerà Supporta) (`docs/SUPABASE.md`) si accende a parte, con `SEGNALAZIONI = true`. Si toglie mettendo `false`, solo quando lo dicono gli autori.

Joystick: i tasti scelti in Impostazioni → Joystick stanno in localStorage `muia-joystick` (una mappa per modello). Li leggono sia `docs/sito/sito.js` (`mappaDi`) sia `web/gioca/controller.ts` (`tastiDe`): formato e tasti di partenza vanno tenuti uguali. Dal gioco si cambiano in "Conza el zogo" → Joystick (`mostraJoystick` in `controller.ts`, aperta dal plugin `Muia Tasti` col file `muia_tasti_`).

Account: `docs/sito/account.js` tiene accesso, partita online, impostazioni e conteggio dei giocatori, per la pagina principale e per `/gioca/` (che da sola carica lo stesso file). Si spegne con `ATTIVO = false`; passaggi e SQL in `docs/SUPABASE.md`. Se cambiano le chiavi di localStorage delle impostazioni o la cartella del salvataggio, va aggiornato anche lì. Prova in casa: `?conto=indirizzo,chiave` su localhost.

Tasti spostati: stanno in `S.pezzi` (localStorage `muia-sito`), uno schema per la console verticale e uno per l'orizzontale, misurati nel formato del gioco. Il pulsante con le quattro frecce c'è da quando la console è accesa. Il menu usa gli stessi posti; da spenta la console ha i tasti di partenza, perché le facce 3D dell'apertura sono disegnate così.
