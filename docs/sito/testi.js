// Tutti i testi del sito, nelle tre lingue
const TESTI = {
  it: {
    nome: 'Italiano', scorri: 'Scorri per inserire la cartuccia', spazio: 'Scorri o premi Spazio', accendi: 'Scorri per accendere', info: ['La trama', 'Il trailer'], chiudi: 'Chiudi il trailer',
    menu: ['Info', 'Gioca', 'News', 'Classifica', 'Supporta', 'Impostazioni'], continua: 'Continua',
    aiuto: '▲▼ scegli · A apri', dialogo: 'A avanti · B indietro',
    trama: [
      'Arrivi a Muia col Delfino Verde. Al molo ti aspetta un ragazzo del Comune: il sindaco ti vuole vedere subito.',
      "Il sindaco Pochibori ti dà il tuo primo Pokémon e un'ordinanza: nessun foresto riprende il battello senza gli otto bolli.",
      "I bolli li danno le otto compagnie del Carnevale. La prima è in paese, le altre hanno un'isola ciascuna, con la sua palestra.",
      'In giro comandano due bande, quella di Cinghio e quella di Henry. Prima o poi dovrai scegliere da che parte stare.',
      'Poi la Coppa del Carnevale sparisce dal Comune. E il primo sospettato sei tu.'],
    cl: { testa: ['#', 'Nome', 'Tempo', 'Squadra'], carico: 'Carico i tempi…', vuota: 'Nessuno ha ancora finito la storia. Il primo posto è libero.', errore: 'Non riesco a caricare la classifica, riprova più tardi.', come: 'Come si entra',
      punti: ['Basta giocare: il gioco conta il tempo da solo, dall\'inizio della partita.', 'Il tempo si ferma prima dei titoli di coda.', 'Dopo i titoli il gioco ti chiede se vuoi comparire qui, e con che nome. Se non vuoi, non si vede niente.', 'Ogni partita conta una volta sola.'] },
    nw: { nuova: 'Nuova', versione: 'Versione', carico: 'Carico le novità…', errore: 'Non riesco a caricare le novità, riprova più tardi.', altre: '◀ ▶ altre versioni · B elenco' },
    su: { presto: 'presto', chiusoTitolo: 'Non ancora disponibile', chiuso: 'Presto potrai scriverci da qui le tue idee e quello che non va. Pokémon Muia è gratis e lo resta.', intro: 'Pokémon Muia è gratis e lo resta. Hai un\'idea o qualcosa non va? Scrivicelo.', nome: 'Nome (facoltativo)', testo: 'Cosa vorresti migliorare?', manda: 'Manda la richiesta', vuoto: 'Scrivi prima la tua richiesta.', invio: 'La mando…', fatta: 'Ricevuta, grazie!', aspetta: 'Aspetta qualche secondo prima di mandarne un\'altra.', errore: 'Non sono riuscito a mandarla. Il testo resta scritto qui: riprova più tardi.', crediti: 'Fatto dalla Cypress Hill Crew. Fan game non ufficiale, non affiliato a Nintendo, Creatures o Game Freak.' },
    im: { scocca: 'Colore scocca', tasti: 'Colore tasti', schedina: 'Colore schedina', lingua: 'Lingua', forma: 'Console', suoni: 'Suoni', sposta: 'Tasti e schermo', azzera: 'Ripristina tutto', apri: 'Sposta', ok: 'Vai',
      forme: { auto: 'Automatica', v: 'Verticale', o: 'Orizzontale' }, altro: 'Scegli un altro colore' },
    esci: 'Esci', modifica: 'Sposta i tasti', fatto: 'Fatto', reset: 'Ripristina',
    servizio: { suono: 'Suono', livelli: ['Spento', 'Piano', 'Medio', 'Forte'], luce: 'Luminosità', intero: 'Schermo intero', ruota: 'Gira la console', riduci: 'Torna alla console' },
    parti: { schermo: 'Schermo', croce: 'Croce', a: 'Tasto A', b: 'Tasto B', select: 'Select', start: 'Start', marchio: 'Logo', griglia: 'Altoparlante', griglia2: 'Altoparlante' },
    carica: 'Muia si sveglia…'
  },
  vec: {
    nome: 'Triestin', scorri: 'Scori per infilar la cassetta', spazio: 'Scori o fraca Spazio', accendi: 'Scori per impizar', info: ['La storia', 'El trailer'], chiudi: 'Sera el trailer',
    menu: ['Info', 'Zoga', 'Novità', 'Classifica', 'Dà na man', 'Impostazion'], continua: 'Va avanti',
    aiuto: '▲▼ scegli · A verzi', dialogo: 'A avanti · B indrio',
    trama: [
      'Te rivi a Muia col Delfin Verde. Sul molo te speta un mulo del Comun: el sindaco te vol veder subito.',
      "El sindaco Pochibori te dà el tuo primo Pokémon e un'ordinanza: nissun foresto ciapa el Delfin Verde senza i oto bolli.",
      "I bolli li dà le oto compagnie del Carneval. La prima xe in paese, le altre ga un'isola per una, con la sua palestra.",
      'In giro comanda do bande, quela de Cinghio e quela de Henry. Prima o dopo te ga de sceglier de che parte star.',
      'Dopo la Copa del Carneval sparissi dal Comun. E el primo sospeto te son ti.'],
    cl: { testa: ['#', 'Nome', 'Tempo', 'Squadra'], carico: 'Speta, ciapo i tempi…', vuota: 'Nissun ga ancora finì la storia. El primo posto xe libero.', errore: 'No rivo a ciapar la classifica, prova più tardi.', come: 'Come se entra',
      punti: ["Se zoga e basta: el zogo conta el tempo da solo, dal'inizio dela partita.", 'El tempo se ferma prima dei titoli de coda.', 'Dopo i titoli el zogo te domanda se te vol comparir qua, e con che nome. Se no te vol, no se vedi gnente.', 'Ogni partita conta una volta sola.'] },
    nw: { nuova: 'Nova', versione: 'Version', carico: 'Speta, ciapo le novità…', errore: 'No rivo a ciapar le novità, prova più tardi.', altre: '◀ ▶ altre version · B lista' },
    su: { presto: 'presto', chiusoTitolo: 'No xe ancora pronto', chiuso: 'Presto te poderà scriverne de qua le tue idee e quel che no va. Pokémon Muia xe gratis e el resta gratis.', intro: 'Pokémon Muia xe gratis e el resta gratis. Te ga un\'idea o qualcossa no va? Scrivine.', nome: 'Nome (se te vol)', testo: 'Cossa te vol che meioremo?', manda: 'Manda la richiesta', vuoto: 'Scrivi prima la tua richiesta.', invio: 'La mando…', fatta: 'Rivada, grazie!', aspetta: 'Speta un poco prima de mandarne un\'altra.', errore: 'No son riussì a mandarla. El testo resta scrito qua: prova più tardi.', crediti: 'Fato dala Cypress Hill Crew. Fan game no uficial, che no ga gnente a che far con Nintendo, Creatures o Game Freak.' },
    im: { scocca: 'Color dela scoca', tasti: 'Color dei tasti', schedina: 'Color dela schedina', lingua: 'Lingua', forma: 'Console', suoni: 'Suoni', sposta: 'Tasti e schermo', azzera: 'Torna come prima', apri: 'Sposta', ok: 'Va',
      forme: { auto: 'De sola', v: 'In pie', o: 'Longa' }, altro: 'Scegli un altro color' },
    esci: 'Va fora', modifica: 'Sposta i tasti', fatto: 'Fato', reset: 'Come prima',
    servizio: { suono: 'Sono', livelli: ['Distudà', 'Pian', 'Medio', 'Forte'], luce: 'Luminosità', intero: 'Schermo intiero', ruota: 'Gira la console', riduci: 'Torna ala console' },
    parti: { schermo: 'Schermo', croce: 'Crose', a: 'Tasto A', b: 'Tasto B', select: 'Select', start: 'Start', marchio: 'Logo', griglia: 'Altoparlante', griglia2: 'Altoparlante' },
    carica: 'Muia se sveia…'
  },
  en: {
    nome: 'English', scorri: 'Scroll to insert the cartridge', spazio: 'Scroll or press Space', accendi: 'Scroll to turn on', info: ['The story', 'The trailer'], chiudi: 'Close the trailer',
    menu: ['Info', 'Play', 'News', 'Leaderboard', 'Support', 'Settings'], continua: 'Resume',
    aiuto: '▲▼ choose · A open', dialogo: 'A next · B back',
    trama: [
      'You arrive in Muia on the Delfino Verde ferry. A lad from the town hall is waiting on the pier: the mayor wants to see you now.',
      'Mayor Pochibori hands you your first Pokémon and an order: no outsider boards the ferry again without the eight stamps.',
      'The stamps come from the eight Carnival companies. The first is in town, each of the others has its own island and gym.',
      "Two gangs run the streets, Cinghio's and Henry's. Sooner or later you will have to pick a side.",
      'Then the Carnival Cup vanishes from the town hall. And the first suspect is you.'],
    cl: { testa: ['#', 'Name', 'Time', 'Team'], carico: 'Loading times…', vuota: 'Nobody has finished the story yet. First place is up for grabs.', errore: 'Could not load the leaderboard, try again later.', come: 'How to get on it',
      punti: ['Just play: the game keeps the time by itself, from the start of your playthrough.', 'The clock stops before the credits.', "After the credits the game asks whether you want to appear here, and under which name. If you don't, nothing is shown.", 'Each playthrough counts once.'] },
    nw: { nuova: 'New', versione: 'Version', carico: 'Loading news…', errore: 'Could not load the news, try again later.', altre: '◀ ▶ other versions · B list' },
    su: { presto: 'soon', chiusoTitolo: 'Not available yet', chiuso: 'Soon you will be able to send us your ideas and report problems from here. Pokémon Muia is free and stays free.', intro: 'Pokémon Muia is free and stays free. Got an idea, or found something wrong? Tell us.', nome: 'Name (optional)', testo: 'What should we improve?', manda: 'Send your request', vuoto: 'Write your request first.', invio: 'Sending…', fatta: 'Got it, thank you!', aspetta: 'Wait a few seconds before sending another one.', errore: 'It could not be sent. Your text stays here: try again later.', crediti: 'Made by the Cypress Hill Crew. Unofficial fan game, not affiliated with Nintendo, Creatures or Game Freak.' },
    im: { scocca: 'Shell colour', tasti: 'Button colour', schedina: 'Cartridge colour', lingua: 'Language', forma: 'Console', suoni: 'Sounds', sposta: 'Buttons and screen', azzera: 'Reset everything', apri: 'Move', ok: 'Go',
      forme: { auto: 'Automatic', v: 'Upright', o: 'Wide' }, altro: 'Pick another colour' },
    esci: 'Exit', modifica: 'Move buttons', fatto: 'Done', reset: 'Reset',
    servizio: { suono: 'Sound', livelli: ['Off', 'Low', 'Medium', 'Loud'], luce: 'Brightness', intero: 'Full screen', ruota: 'Rotate the console', riduci: 'Back to the console' },
    parti: { schermo: 'Screen', croce: 'D-pad', a: 'Button A', b: 'Button B', select: 'Select', start: 'Start', marchio: 'Logo', griglia: 'Speaker', griglia2: 'Speaker' },
    carica: 'Muia is waking up…'
  }
};
