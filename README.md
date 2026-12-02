# pokemon_muia
Fan game Pokémon ambientà a Muia, fatto con Pokémon Essentials v21.1 e RPG Maker XP.

> 🎮 **Zoga online (computer e telefono):** https://pokemonmuia.github.io/pokemon-muia/gioca/
> Se aggiorna da solo a ogni push su `main`. Dettagli in [Zogar online](#zogar-online).

- [Te spiego](#te-spiego)
  - [La prima volta](#la-prima-volta)
  - [Ogni volta che te lavori](#ogni-volta-che-te-lavori)
  - [Come provar el zogo](#come-provar-el-zogo)
  - [Zogar online](#zogar-online)
- [Cosa ghe xe in sta cartela](#cosa-ghe-xe-in-sta-cartela)
- [Traduzion](#traduzion)
- [AGGIORNAMENTI](#aggiornamenti)
- [IDEE](#idee)

La trama e i dettagli del zogo (scene, palestre) xe in [PLOT.md](PLOT.md).

---

## Te spiego
Qua dentro ghe metemo tuta la roba e dovessi sincronizzarse in automatico, oppur te la scarighi ogni volta che tanto pesa poco!

### La prima volta
Solo che te ga de scarigarte la app de githbu che te trovi a sto link [qua](https://desktop.github.com/download/)! 

Dopo te inserissi la mail e la password che te mando per telegram e xe fatta.
Nel senso che te scarigherà la cartella de qualche parte e dopo basta che te verzi el zogo da quella cartella e ghe semo mulon (sul mio la ga messa in C:\Users\die-lab\Documents\GitHub\pokemon_muia\ quindi sul tuo immagino sia una roba simile)!

In curto:
1. Scariga [GitHub Desktop](https://desktop.github.com/download/) e fa el login.
2. *File → Clone repository* e sceglier `pokemonmuia/pokemon_muia.v1`.
3. Verzi el zogo dalla cartella che el te ga creà.

### Ogni volta che te lavori
Ogni volta che te vol far modifiche, prima de iniziar a farle te ga de andar sull'app e far fetch origin, in alto a destra, e dopo **pull origin** (el fetch solo controla se ghe xe novità, el pull le scariga davero), cussi se mi go fatto modifiche dall'ultima volta allora non se le perdemo e te lavori su quelle. 
Quando te le ga finide inveze te ga 1. de far ctrl+s sul zogo, ma questo za te sa. 2. de tornar sull'app de github, riempir el campo "Summary(required)" 3. far "commit to main" e 4. premer "push origin". E XE FATTA!

| Quando | Cosa far su GitHub Desktop |
|---|---|
| Prima de iniziar | **Fetch origin**, dopo **Pull origin** |
| Dopo ver finì | Ctrl+S sul zogo → scriver el **Summary** → **Commit to main** → **Push origin** |

> **Versione del zogo:** el numero xe in `version.txt` (1.01, 1.02, ...) e el compar in basso a destra nel titolo. Ogni push lo alza de 0.01: se te lavori con Claude Code lo fa lu (regola in `CLAUDE.md`), se te fa push da GitHub Desktop lo alza GitHub da solo poco dopo. Per questo, **prima de lavorar fe sempre Pull origin**. No cambiar mai i numeri (ID) de mape, switch, variabili, ogeti o pokemon za esistenti: zontè quei novi in fondo, cussì i salvataggi veci funziona ancora.

> **Ocio:** se lavoremo tuti e due sulla **stessa mapa** nello stesso momento, una delle due modifiche se perdi (i file delle mape no se pol unir). Disemose prima chi lavora su cosa, anca quando se crea mape nove.

### Come provar el zogo
- Per zogar basta verzer `Game.exe`, no serve instalar gnente.
- Senza Windows (Mac, telefono) se zoga online dal link qua sotto.
- Per modificar mape ed eventi se verzi `Game.rxproj` (RPG Maker XP).
- Se se ga cambià qualcossa nella cartela `PBS` (Pokémon, allenatori, strumenti...), bisogna far partir el zogo da RPG Maker con **F12** (Playtest): cussì el zogo ricompila i dati. Dopo far commit e push anca dei file `.dat` cambiai nella cartela `Data`.

### Zogar online
**Link:** https://pokemonmuia.github.io/pokemon-muia/gioca/

- Va su Chrome, Firefox e sul telefono (provà su Android, iPhone ancora de provar). No serve instalar gnente.
- **Se aggiorna da solo:** a ogni push su `main` GitHub rifà el pacchetto e lo ripubblica in 2-3 minuti (se vedi nella scheda *Actions* del repo, "Sito GitHub Pages"). Se el browser mostra ancora la version vecia, ricarica forzando (Cmd/Ctrl+Shift+R) o speta 10 minuti.
- La prima volta el scariga el zogo (circa 70 MB) e lo tien salvà nel browser; dopo se scariga de novo solo quando el zogo cambia. Dopo aver premù **Gioca** ghe vol circa 30 secondi per partir: la bara rossa te disi a che punto el xe.
- **I salvataggi** resta nel browser de quel computer/telefono (no i se passa da un dispositivo all'altro). Se te cancelli i dati del sito, te perdi anca quei. Per questo:
  - nel menu de pausa ghe xe **Salva Online** (el salvataggio de sempre, nel browser) e **Salva File**, che salva e in più fa un file tuo (`pokemon-muia-<nome>.json`). Su **Chrome e Edge** (anca sul telefono) la prima volta te scegli dove meterlo e dopo el se aggiorna da solo a ogni Salva File (se te riverzi la pagina, el browser pol domandar de novo el permesso con un tocco). Su **Firefox, Safari e iPhone** el browser no lo permette: ogni Salva File scarica una copia nova, tien quela più nova. Su `Game.exe` el file va nela cartela dei salvataggi e se lo ricarica dal menu iniziale con **Carica File** (el zogo lo cerca nela cartela dei salvataggi, in quela del zogo, in Download, sul Desktop e in Documenti).
  - nella schermata de **Gioca**, subito soto el botón, **Carica salvataggio** ciol sia el file de Salva File che la copia vecia; dopo se preme Gioca e el zogo domanda se doprarlo. Se el salvataggio xe de una versione massa diversa e no se verzi più, el zogo te riporta dove che te iera coi tui Pokémon (saccoccia, soldi, medaie e storia compresi).
  - **Salva una copia dei salvataggi** scarica ancora tuti i salvataggi del browser in un file `.json`. Se ghe xe za dei salvataggi, quei con lo stesso nome vien sostituii e ghe resta una copia vecia `.prima.bak`. Su iPhone no xe ancora provà.
- **Tasti sul computer** (uguai anca su `Game.exe`, grazie al plugin *Muia Tasti*): frecie per caminar, Z o Spazio (o Invio) = A (conferma), X = B (indrio e corer), Esc verzi e sera el menu, D menu rapido.
- **Sul telefono:** te disi de girarlo in orizontal; a sinistra la crose, a destra A (conferma) e B (indrio/corer), in alto SELECT (menu rapido) e START (menu).
- **Multiplayer nel browser e sul telefono:** dal menù de pausa *Zogo insieme → Zogo online*. Passa da un server su Render (vedi `server/LEGGIMI.md`); se el dorme, ghe vol circa un minuto a svejarse. Su `Game.exe` resta anca el zogo in locale.
- Per la version online i Pokémon che el zogo no dopra (no xe in incontri, allenatori, mape, eventi o plugin, gnanca come evoluzion) resta fora, cussì el se carga prima. La lista se rifà da sola a ogni push; se un Pokémon manca per sbaglio, compar el "?" ma el zogo no se ferma.
- La pagina xe in `web/gioca/` e el lavoro de GitHub in `.github/workflows/pages.yml`. Se se verzi el link con `?debug` in fondo, nella console del browser se vedi tuti i messaggi del motor.

---

## Cosa ghe xe in sta cartela
| Cartela / file | Cosa xe |
|---|---|
| `Data/` | Mape, eventi e dati compilai del zogo (no se verzi a man) |
| `PBS/` | Dati de testo: Pokémon, mosse, strumenti, allenatori, incontri |
| `Graphics/`, `Audio/`, `Fonts/` | Grafica, musiche e caratteri |
| `Plugins/` | Plugin (multiplayer, rainefallUtils, Muia Livelli Selvatici, Muia Tasti, Muia File...) |
| `Text_italiano_core/` | Traduzion italiana dei menu e dei messaggi del motor |
| `Strumenti/` | Script de aiuto (per esempio per compilar la traduzion) |
| `web/gioca/` | La pagina per zogar online (vedi [Zogar online](#zogar-online)) |
| `PLOT.md` | Trama, scene e palestre |

---

## Traduzion
- Nomi de mosse, strumenti e abilità messi a posto coi nomi ufficiai italiani (quei fatti col chatbot gaveva tanti sbagli). Le mosse de esplorazion in dialeto (Tajo, Svolo, Sburton, Onda Granda...) xe restade.
- Pokédex, forme dei Pokémon e porzioni dei strumenti in italian.
- Menu, lote e messaggi del motor in italian: el file xe Text_italiano_core/SCRIPT_TEXTS.txt (riga in inglese, sotto la traduzion). Dopo ver cambià qualcossa, compilar con Debug > Files > "Compile translated text" > Text_italiano_core (o con Strumenti/compila_traduzione.rb).
- Restano in inglese solo i menu del Debug.

---

# AGGIORNAMENTI
Dovemo ricordarse de aggiornar questo file con le robe che femo sul giogo (nove mappe, novi personaggi).
In piu, dovemo metterse nella sezion sotto, delle idee, quel che pensavimo de far.

Formato: data (GGMMAAAA) e cosa xe sta fatto, le robe più nove in fondo.

- **08102026** Novo repository pokemon_muia.v1. Zontà i 8 capipalestra de Muia (Roccia, Erba, Acqua, Elettricità, Veleno, Fuoco, Psico, Ghiaccio) con le squadre in PBS/trainers.txt e grafica provvisoria. Ordine e livei in PLOT.md.
- **08102026** Zogo in italian (dettagli nella sezion [Traduzion](#traduzion)).
- **08102026** Riordinà l'albero delle mape in RPG Maker: tute le vie de Muia sotto la cartela `=== MUIA ===` (Map111), tute le mape demo de Essentials sotto `=== DEMO ESSENTIALS ===` (Map112). No xe sta cancelà gnente e i colegamenti xe uguai a prima. Le mape demo ancora doprade (casa del zogador, Lab, isole dell'Autista) le ga `[IN USO]` nel nome.
- **08102026** Nova mapa **Piazza Santa Lucia** (Map113), a destra de Piazza Marconi: xe el continuo de la via de Calle Parini (Bassa), de la via in alto a destra de Piazza Marconi e de la caleta bassa de Piazza Marconi. Spazio in cemento in mezo, case tuto intorno, do bar co la tenda zala e panchine. Le cali verso nord, est e sud le xe serade coi coni: de là continuerà le prossime mape (anca el castel). No la riva al Circolo de la Vela.
- **19102026** Inizio dela trama nei eventi (dettagli in [PLOT.md](PLOT.md), scene 1, 2 e 2b). Un zogo novo parti dall'intro e te rivi sul Molo dei Bersaglieri col Delfin Verde; un mulo del Comun te compagna in Piazza Marconi; drento el Comun (Map004, ex Lab) el sindaco te disi de far esperienza e el te fa sceglier el starter; fora te speta Dejan che te spiega palestre, Super 4 e sindaco. L'evento de Polidori in piazza (switch 59) no compar più, le sue batude le disi el sindaco drento. El Quick start de debug xe sta fermà (no cancelà).
- **19102026** Intro più curta (solo pokemon, omo/baba e nome) e nel Comun el zogador camina fin dal sindaco (prima restava bloccà soto la barriera).
- **19102026** Le **8 palestre** (Map115-Map122), una per compagnia del Carneval, in ordine dall'ultima alla vincitrice della sfilata 2026, con livei che cressi (12 fin a 50). Porte in Via della Torre, Giardinetti D'Europa, Vecchio Squero, Ricreatorio, Caliterna, Piazza della Repubblica, Via Roma e Mandracchio. Tabela in [PLOT.md](PLOT.md).
- **19102026** **Castel de Muia** (Map114) tornà, ma desso collegà a nord de Piazza Santa Lucia (tolti i coni), come in realtà (Calle Volta → Calle Lauri). Tornade anca le righe de mura in fondo a `Outside_V7.png` e in `Tilesets.rxdata`. PBS e `.dat` za aggiornai.
- **19102026** Novi tipi delle palestre: La Bora Volante, Bellezze Naturali Erba, Lampo Elettro, Brivido Ghiaccio, Mandrioi Spettro, Ongia Fuoco, Trottola Psico, Bulli e Pupe Lotta (stessi livei e posti). Squadre nove in PBS/trainers.txt, capipalestra rinominai per compagnia (LEADER_BORA...) anca nella grafica. **Bisogna far partir el zogo con F12 da RPG Maker** la prima volta, per ricompilar i allenatori.
- **20102026** La palestra 1 (La Bora) xe stada spostada in **Caliterna**: seconda porta seguendo la strada che vien dal Mandracchio (l'edificio zalo e rosso, 57,10), con la porta disegnada e un cartel sulla finestra. Via la porta vecia in Via della Torre. Dejan desso te disi dove xe la prima palestra.
- **20102026** La **casa del zogador** (Map003, punto de rinascita) desso xe in **Cul de Nave**, porta in (7,9). Prima la porta portava ancora a Lappet Town.
- **20102026** **Castel de Muia rifato** come quel vero (foto de Google Maps): mastio quadrato coi merli, mura, scalinata, punto panoramico, vila, parcheggio. Se riva dale **scale tra Mandracchio_2 e Circolo della Vela**; tolto el colegamento con Piazza Santa Lucia (tornai i coni). Zontade 9 righe in fondo a `Outside_V7.png` per el mastio e le mura.
- **20102026** **Sprite dei personaggi**: Polidori (anca versione de Carneval), Sandra Omo, Cinghio, Gianna e Henry. Sprite de lota in `Graphics/Trainers` (SINDACO, SINDACO_CARNEVAL, CINGHIO, HENRY, GIANNA, SANDRA_OMO, con i tipi de allenador in PBS/trainer_types.txt) e ritrati grandi in `Graphics/Pictures/ritratto_*.png`. Nel'intro Polidori xe al posto del professor Oak e el se presenta; el so ritrato compar quando el parla nel Comun, e quel de Cinghio al Mandracchio.
- **11112026** Repository rinominà da pokemon_muia.v1 a pokemon-muia; el vecio repository pokemon_muia xe sta cancelà. Zontà die-lab come collaboradori.
- **12112026** **Video de intro** al posto dela vecia schermata del titolo: dopo le do schermate col stema del Comun parti `Movies/intro.ogv` (dal mondo fin a Muia, col logo) con soto la musica del titolo. Co finissi de comparir el logo vien fora "Daghe, fraca spazio!" che lampeggia; a la fine del video resta l'ultimo fotogramma (`Graphics/Titles/intro_end.png`) col "Daghe, fraca spazio!" vero, e premendo se va nel zogo. Se pol saltar el video con Invio o Esc (se va drito a la fine). El video xe 512x384 con le bande nere sora e soto (l'original xe 3:2); el codice xe in `UI_SplashesAndTitleScreen`. Se el video no parti, resta la schermata del titolo vecia (`title.png`). In Debug (F12 da RPG Maker) no se lo vedi, perché là le schermate de avvio vien saltade.
- **15112026** **Pokédex dal sindaco con la scena**: dopo la scelta del pokemon el sindaco te ciama davanti a lu, el ciol el Pokédex de drio de lu e el te lo dà; desso el Pokédex compar anca nel menu (Pokédex nazional, coi pokemon che te ga za). Lote: **Biava / Saccoccia / Pokémon / Scampa** (Saccoccia anca nel menu). Tradote le ultime frasi in inglese (la batuda de la nona resta in inglese apposta): laboratorio (cartei e balle), telefonada del sindaco (prima "Professor Oak"), meteoriti de Deoxys a Molo T, autista del Mandracchio.
- **15112026** **Casa del zogador pulida** (Map003): via i eventi de la demo (anca quel che ativava el debug e dava tute le medaie), resta solo la mama e de sora el PC, che la prima volta ga dentro 10 Poké Ball. El **Pokédex** desso lo dà el sindaco nel laboratorio (Map004) subito dopo che te ga scelto el pokemon. Plugin novo **Muia Tasti**: stessi tasti sul computer sia online che su `Game.exe`. ⚠️ Prima de verzer RPG Maker fe *Pull origin*, se no se perdi ste modifiche a Map003 e Map004.
- **15112026** **El zogo se zoga online** dal link https://pokemonmuia.github.io/pokemon-muia/gioca/ (computer e telefono, coi tasti a schermo), e el se aggiorna da solo a ogni push su `main`. Tuto spiegà in [Zogar online](#zogar-online).
- **17112026** **Versioni e salvataggi**: el zogo desso ga un numero de versione (`version.txt`, se parti dalla **1.01**) che se vedi nel titolo e che cressi de 0.01 a ogni push. I salvataggi fati con una versione vecia se verzi ancora: prima de cambiarli el zogo ghe fa una copia (`Game.rxdata.v<versione>.bak`) e, se servi, el li sistema con le "conversioni" del plugin novo **Muia Aggiornamenti**. Per ricompilar i plugin senza RPG Maker: `ruby Strumenti/compila_plugin.rb`.
- **17112026** **Copia dei salvataggi nel browser**: nella schermata de **Gioca** (versione web) ghe xe i botoni *Salva una copia dei salvataggi* e *Carica una copia*. Cussì se pol far un backup, o portar i salvataggi su un altro telefono o computer, anca se se cancela i dati del sito. Versione 1.02.
- **17112026** **App sul telefono**: la pagina de **Gioca** desso se pol instalar come app (su Chrome: menù ⋮ → *Installa app* / *Aggiungi a schermata Home*) e se verzi anca senza connession. Co ghe xe la rete se ciapa sempre la versione più nova, senza dover svodar la cache; senza rete se usa l'ultima copia. El zogo e i salvataggi i resta dove i iera. Versione 1.03.
- **17112026** **Zogo insieme (Link Play) in dialeto**: tuti i testi del menù e dei messaggi del multiplayer (zogo in locale/online, scambi, lote, lota a quatro) desso xe in dialeto. Versione 1.04.
- **17112026** **Prova rete (temporanea)**: nel menù de pausa ghe xe "Prova rete", che serve solo a capir se el multiplayer pol andar nel browser. Dopo el test la se toia. Versione 1.05.
- **17112026** **Prova rete 2**: la "Prova rete" desso verifica anca un ponte tra el zogo e la pagina (el browser no gà socket). Versione 1.06.
- **17112026** **Prova rete 3**: la "Prova rete" desso scrive più dettagli su dove el zogo pol scriver file nel browser. Versione 1.07.
- **17112026** **Prova rete 4**: la "Prova rete" desso prova el ponte tra zogo e pagina dentro la cartela dei salvataggi, con messaggi più curti. Versione 1.08.
- **17112026** **Prova rete 5**: el ponte tra zogo e pagina desso dopra un nome novo par ogni messagio e la prova mostra cossa vedi nella cartela. Versione 1.09.
- **17112026** **Multiplayer nel browser**: el zogo online ora funziona anca dal browser e dal telefono, tramite un server (cartela `server/`) e un ponte tra zogo e pagina. Tolta la "Prova rete". Nel menù *Zogo insieme* dal browser ghe xe solo *Zogo online*. Versione 1.10.
- **17112026** **Multiplayer nel browser più leggero**: el zogo online dal browser manda e riceve meno spesso (10 volte al secondo) e legge la cartela dei file con meno fatica, cussì el va meno a scatti. Versione 1.12.
- **17112026** **Misure del multiplayer (temporanee)**: el zogo scrive nella console del browser (con `?debug`) quanto ghe mete ogni fase e come cambia el stato dei zogadori, par capir cossa xe lento. Versione 1.13.
- **18112026** **Multiplayer senza ritardi**: el zogo desso lexe tuti i messagi del server in una volta (prima uno par fotogramma, e dopo un menù o una lota i altri zogadori se vedeva in ritardo), manda i so dati una volta sola par fotogramma, e el server no se confonde più se l'orologio del PC xe indrio o avanti. Versione 1.14.
- **18112026** **Multiplayer più fluido**: i altri zogadori se move liscio a ogni fotogramma (prima i feva mezza strada e i se fermava), el zogo indovina dove i va intanto che riva el prossimo messagio, el server manda solo quel che xe cambià e 15 volte al secondo anca dal browser. Desso se passa *attraverso* i altri zogadori (par parlarghe se ghe sta davanti e se schicia A, come prima). Versione 1.15.
- **18112026** **Messagi tra zogadori più svelti**: inviti, risposte, scambi e lote online parte subito (prima i spetava el giro de invio del zogo e po' quel del server, a ogni passo). Versione 1.16.
- **18112026** **Nome con la tastiera vera**: quando el zogo domanda un nome no ghe xe più la tastiera del zogo: sul PC se scrive con la tastiera del PC, nel browser vien fora una casela (sul telefono con la tastiera del telefono) e se conferma con Invio. **Esci dal gioco** desso domanda se te son sicuro; nel browser la pagina se sera (o torna al sito) invece de finir in un menu strano. Nell'intro el Pokémon del professor xe un **Abra** invece del Marill. Sul sito el boton grando desso xe **Zoga el zogo**. Versione 1.17.
- **18112026** **Intro**: alla domanda "omo o baba" se vedi subito el personagio (Omo = el mulo, Baba = la mula, Fluido = Abra) mentre te move el cursor. **Testo veloce** de base par chi taca una partida nova. **Nome**: la casela par scriver el nome desso xe in stile Pokémon. **Tasti**: in *Conza el zogo* ghe xe *Tasti*, par sceglier do tasti par ogni azion (Conferma, Indrio, Menu/Esci, Funzion, Menu rapido); **Esc** sulla mapa verzi el menu e nei menu torna indrio. Sul telefono resta i tasti a schermo. Versione 1.18.
- **18112026** **Frecie**: sul PC le frecie torna a funzionar sempre nel browser (prima dopo la casela del nome no le andava più) e desso anca le se pol cambiar in *Conza el zogo* → *Tasti* (Su, Zo, Sinistra, Destra, do tasti par ognidun). **Telefono**: se el zogo no se verzi (schermata nera de RetroArch con "Failed to initialize"), la pagina buta via la copia del zogo salvada nel browser, la riscarica e riprova da sola; i salvataggi no se toca. Versione 1.19.
- **18112026** **Frecie sistemade**: nella 1.19 le frecie del PC e la crose del telefono no le andava. Desso le funziona subito, come prima, e se pol sempre cambiarle in *Conza el zogo* → *Tasti*. Versione 1.20.
- **21112026** **Server più vicin**: el server del multiplayer desso xe a Francoforte invece che in America, cussì i messagi tra zogadori riva circa 150 millisecondi prima (i altri zogadori se move più liscio, inviti, scambi e lote parte prima). Versione 1.23.
- **21112026** **Multiplayer nel browser senza ingorghi**: el zogo no lexe più tuta la cartela dei messagi ogni do fotogrammi (nel browser questo bloca el zogo, e più el rallentava più i altri zogadori rivava in ritardo): adesso el va a colpo sicuro sul prossimo messagio, e i messagi vecchi vien tolti prima. Nella console (con `?debug`) desso se vedi anca el *ping*. Versione 1.25.
- **24112026** **Muja se impiza**: 6 **vecie che cura** i pokemon come al Centro Pokémon (Giardinetti, Piazza Marconi, Caliterna, Via Borgolauro, Viale XXV Aprile, Via S. Giovanni). 3 **market**: el tabachin in Piazza de fronte al Comun, la botega de Via Mazzarei e el Magazin Grande de Via Singolo; più medaje te ga, più roba i vendi. 16 **alenadori** in Caliterna, ai Giardinetti, nele calli e vizin a ogni palestra: no i te ferma, la lota parti solo se te ghe parli. Al **Castel** dopo l'otava medaja te speta i **Super 4** e el **Sindaco**, con la Sala d'Onore alla fine: el zogo se pol finir! In piazza el **Banditor** te disi dove andar. Versione 1.26.
- **24112026** **Vecie e market più riconossibili**: tute le vecie che cura xe la stessa siora coi cavei grisi, i market ga el comesso in divisa blu e el Banditor la divisa del Comun. Versione 1.27.
- **25112026** **Storia nova: "El Foresto"** (plugin novo **Muia Storia**, tuto spiegà in [PLOT.md](PLOT.md)). Te son un foresto rivà da Trieste col Delfin Verde: el sindaco (desso **Pochibori**) ga firmà un'ordinanza e per tornar a casa te servi i **oto bolli** dele compagnie del Carneval, bater i **Super 4** e el sindaco. Fora del Comun te speta una **folla che bisbiglia** ("xe quel novo", "el foresto"...), riva **Fulvio** (ex Dejan) che te spiega tuto (vecie, tabachin, schei, palestra) e salta fora **Tubo**, el pulotto dela Polizia Locale: el xe el **rivale**, el te ferma in piazza, al posto de bloco, al Squero, al Castel, in Via Roma e alla fine el xe **un dei Super 4** (al posto de Marco; Capitan Ugo xe el secondo).
- **25112026** **Blochi lungo la strada**: per la **sfilata del Carneval** Via Roma xe transennada (spetadori e transenne) fin che no te passi el **posto de bloco de Tubo** in cima a Calle Parini; per passar te servi el **Libreto del Carneval** dela **Siora Ornella** (in Bar de Zuppo, la lo dà solo a chi ga almeno do pokemon). I **pescadori** sul molo C. Colombo te lassa passar con 3 bolli, la **corda** sule scale del Castel se toia con 4. In **Santa Lucia** i **muli del rion** no te lassa entrar fin che no te bati el so capo. Al **Molo dei Bersaglieri** el **controlor** del Delfin Verde te fa partir solo dopo el sindaco: là ghe xe el **finale**.
- **25112026** **Alenadori de strada** spostai secondo la storia (i compar quando te rivi al punto giusto) e coi pokemon **tra 4 livei soto e 2 sora** el tuo più forte (e za evoludi se el livel xe alto). **Schei anca dai pokemon selvadeghi** (livel x 3 circa, la metà se te lo ciapi).
- **25112026** **Porte e case**: tute le porte dele mape de fora desso fa qualcossa: quasi tute xe serade con una frase simpatica, **34 case** se verzi (5 interni novi, Map123-127) con gente che ciacola e qualche regalo (anca la **MN del Tajo** dal nono Bortolo in cale, dopo el primo bollo). **Bar** in Piazza Marconi (**Tendarossa** e **Jimmy**), in **Santa Lucia** e in **Bar de Zuppo**: se vendi **pokemon** (anca **leggendari**, rari e cari), **MT e MN**, e se fa **scambi**; dopo ogni compra la roba cambia a caso.
- **25112026** **Mapa de Muia nova** (Graphics/UI/Town Map/mapRegion0.png, fata dale mape vere del zogo, con le frazioni e Trieste): te la dà la **mama** la prima volta che te va KO. Svolo verso le vecie.
- **25112026** **Pulizia**: tolte tute le mape dela demo de Essentials, l'**Autista** del Mandracchio che ghe portava e le 7 copie vece dele palestre (Map116-122). Chi gaveva salvà su una de quele mape riparti dal Molo. I salvataggi che gaveva za parlà con Dejan salta el prologo novo.
- **25112026** **Versione web**: schermata d'avvio **animada** (el Delfin Verde che traversa el golfo verso Muia, coi Wingull), niente più nero; bara de caricamento nova con un **Wingull che svola drio la bara**, botoni più bei.
- **25112026** **Prova automatica**: el workflow *Test notte* (branch `test-notte`) verzi el zogo in Chrome senza schermo, fa tuta la storia da solo col plugin `Strumenti/test/Muia Test` (che NO xe nel zogo vero) e salva log e foto nel branch `test-risultati`. Versione 1.29.
- **25112026** Fulvio desso se ciama **Dei ian**. Tute le scrite dei dialoghi (anca la folla in piazza) xe nere: prima qualchedune vigniva fora bianche e no se leseva. Versione 1.30.
- **25112026** I bisbigli dela folla in piazza xe in **azzurrin**, el resto dei dialoghi resta nero. Versione 1.32.
- **25112026** **La leggenda del Campari**: la prima lota con Tubo in piazza xe fata apposta per esser dura (dala 1.38: el starter che bati el tuo, liv. 6). Nei bar (Bar de Zuppo, Tendarossa, Jimmy) un vecio conta che chi la vinci ga un **Campari pagà**: se te la ga vinta, el te mostra un **codice** (CAMPARI-xxxxx-xx) da far veder al bar, e el te regala 3 Caramele Rare.
- **25112026** **Pokemon selvadeghi dela 1a ala 4a generazion**: nel'erba e in acqua, 35 volte su 100 salta fora un pokemon a caso dela 1a-4a generazion (i più dificili da ciapar xe anca più rari, e se el livel xe alto i xe za evoludi), e **1 volta su 5000** un **leggendario**. Versione 1.33.
- **25112026** **Versione web: se zoga anca in verticale** sul telefono: el zogo in alto e i tasti soto (croce, A, B, SELECT, START), come un Game Boy. No ghe xe più l'invito a girar el telefono; in orizzontale resta tuto come prima. Versione 1.34.
- **25112026** **Intro nova**: no ghe xe più el sindaco (cussì no lo spoileremo, se lo vedi solo in Comun): te acoglie el vecio **Professor Rock** (dala 1.43 el se ciama **Professor Oak**), 112 ani, dentiera e Pokédex a gettoni. El resto (omo, baba o fluido, el nome) xe come prima. Versione 1.35.
- **25112026** **Scarpe da corsa subito**: dopo el giro con Dei ian in piazza riva la **mama** ("ieri al marcà ghe iera i sconti!") e la te dà le scarpe da corsa: tien premù B per corer. Chi xe za più avanti nela storia le ga in automatico. Versione 1.36.
- **25112026** Verticale sistemà: el zogo xe in cima al schermo e i tasti soto, su sfondo nero (prima el zogo restava in mezo e i tasti ghe stava sora). Versione 1.37.
- **25112026** Sistemadi tre robe in piazza: la **mama** desso la riva da **in cima ala piazza** (Calle Parini) e la se ne va de là, cussì te vedi la strada per **Cul de Nave**; **Tubo** no ghe passa più sora al Banditor; e la **prima lota con Tubo** xe più giusta: un pokemon solo, el **starter contrario al tuo**, un livel sora (liv. 6). Dura ma se pol. Versione 1.38.
- **25112026** **Versione web: sfondo animado nel caricamento**: intanto che el zogo se carica se vedi **Muia dal'alto** che se movi (nuvole con l'ombra, foschia, pescadori che va fora, gabiani) e che pian pian passa **dala matina ala note** seguendo la bara: a metà caricamento vien sera, se impiza le luci in cità e nel golfo se intravedi un **leggendario** che nuda soto l'acqua. Tuto in `web/gioca/sfondi/` (circa 420 KB); se qualcossa no va, resta la schermata a pixel de prima. Versione 1.39.
- **25112026** **Tubo ribilancià**: la **prima lota** in piazza xe un **un contro un**: el starter che bati el tuo, come nei rivali veri. La xe QUASI impossibile (calcolà su 1,5 milioni de lote simulade: la se vinci una volta su qualche mila), per questo ghe xe la leggenda del Campari. Dopo, Tubo xe un rival normal: la squadra cressi con la storia e i sui pokemon xe **1-2 livei sora** el tuo più forte. Versione 1.40.
- **25112026** Schermata d'inizio dela versione web più pulida: via la scrita *Pokémon Muia* e *El Foresto*, resta solo el boton **Gioca**. Le frasi che gira soto no anticipa più gnente dela storia (per quel ghe xe el video de l'intro). Versione 1.41.
- **25112026** Versione web: via la vecia animazion a pixel del caricamento, desso se verzi subito con **Muia vista dal'alto** che passa dala matina ala note. Versione 1.42.
- **26112026** El vecio del'intro desso se ciama **Professor Oak** (prima Professor Rock). Versione 1.43.
- **27112026** **Multiplayer più svelto e liscio**: i altri zogadori desso camina a **caselle**, coi passi veri del zogo (stessa animazion dei NPC, camina, corri e bici ala velocità giusta) invece de inseguir la posizion: anca col ritardo de la rete i se move liscio. Ogni passo parte subito (prima se spetava el giro de invio), el server lo passa subito ai altri (prima fin a 70 ms de atesa) e i messagi xe la metà, cussì el browser fadiga meno. In `?debug` el *ping* desso xe l'andata e ritorno vero. Versione 1.44.
- **27112026** Versione web: se el zogo no se verzi, desso se vedi el **motivo vero** del erore (prima solo "[object ErrorEvent]"). Versione 1.45.
- **27112026** **Lote online**: desso le parti anca dal browser e dal telefono (dopo la sielta dei pokemon la lota no scominsiava mai: el server no saveva lexer la squadra). Vale anca par la lota a quatro. **Mama**: in piazza la riva **de corsa** coi passi veri (prima la pareva che la svolassi) e la scampa via de corsa. Versione 1.46.
- **27112026** **Multiplayer più sicuro**: le squadre che riva dai altri zogadori desso se lexe come dati e basta (prima el zogo le eseguiva come codice, e un zogador malintenzionà podeva far far al to zogo quel che el voleva). Sistemai anca i pokemon con una **letera in man**, che online no se podeva ricostruir. Versione 1.47.
- **28112026** **Versione web più lisia sul telefono**: se el zogo partiva svelto (za salvà nel browser), el sfondo animado del caricamento podeva restar acceso soto el zogo e rubarghe forza (corsa e testi che rallentava); desso el se ferma sempre. Sul telefono la pagina controla i messagi del multiplayer ogni 25 ms invece de 12. Misurà col test automatico, anca con un telefono finto: 40 fotogrami al secondo su tute le mape (el massimo de RPG Maker XP). Versione 1.50.
- **28112026** I **tasti dele lote** desso xe in muiesan anca nela grafica: **BIAVA / POKéMON / SACCOCCIA / SCAMPA** (prima FIGHT / BAG / RUN), coi stessi colori e la stessa scrita a pixel. Versione 1.51.
- **28112026** La **mama** desso camina (e cori) movendo i pie come tuti: el so sprite gaveva 4 fotogrami tuti uguai. Sistemadi anca i altri personagi fermi (NPC 03, 10, 17, 20, 21, 22, 23, 27): quando i sta fermi i xe uguai a prima. Per farlo su altri sprite: `python3 Strumenti/camminata_sprite.py entrada.png uscida.png`. Versione 1.52.
- **28112026** **Tubo in cima a Calle Parini**: no se podeva parlarghe (el iera sula riga de confin con Calle Parini Alta, che xe n'altra mapa, e in RPG Maker no se parla con chi xe sula mapa de fianco). Desso el sta una casela più in su, dentro Via Roma_2: te ghe parli, el vardi el Libreto e la storia va avanti. **Condivision esperienza automatica**: dopo ogni lota (selvadeghi e alenadori) i pokemon che no ga lotà ciapa la metà dela esperienza. Se un alenador te ga batù, per 24 ore la rivincita con lu no ga la condivision. **Alenadori de strada**: 24 ore dopo che te li ga batui, i torna a lotar (no capipalestra, Super 4, sindaco e Tubo). Le lote online con altri zogadori no da mai esperienza. Versione 1.53.
- **30112026** **Salva File**: nel menu de pausa *Salva* diventa **Salva Online** (quel de sempre) e ghe xe la vose nova **Salva File**, che fa anca un file de salvataggio tuo da ricaricar con **Carica salvataggio** (soto el botón *Gioca* nela pagina online) o con **Carica File** nel menu iniziale de `Game.exe` (dettagli in [Zogar online](#zogar-online)). El file ga drento el salvataggio intiero e un riassunto (posto, Pokémon, saccoccia, soldi, medaie, switch e variabili), cussì el va ben anca quando el zogo cambia versione. Plugin novo **Muia File**. **Via la mapa de Muia**: la mama no la dà più dopo el primo KO (tuti sa come che xe fata Muia) e chi la gaveva no la ga più nela saccoccia. Versione 1.54.
- **01122026** **Lote**: tasti in alto **BIAVA | POKéMON**, soto **SACCOCCIA | SCAMPA**. **Gnente più disobedienza**: i tui pokemon ubidissi sempre, anca se i xe alti de livel e te ga pochi bolli. **Avversari un livel più bassi**: alenadori de strada (da 5 soto a 1 sora el tuo più forte, prima da 4 soto a 2 sora), Tubo (el starter 1 sora, i altri al tuo livel) e i muli de Santa Lucia. Versione 1.55.
- **02122026** **Avvio più svelto**: prima del menu iniziale el zogo domanda ala pagina se te ga caricà un file de salvataggio; desso la pagina ghe risponde subito (prima la podeva far spetar fin mezo secondo e più). Se la risposta tarda, in mezo al schermo **rotola una Poké Ball** con una frase ("Varo se te ga un salvataggio…", "Cerco el Libreto in scarsela…", "Un atimo, che finisso el caffè…"). Versione 1.56.
- **02122026** **Livei dei alenadori come prima** (quei dela 1.53): la disobedienza resta tolta, i pokemon te ubidissi sempre a qualsiasi livel, anca con zero bolli. Versione 1.57.
- **02122026** **Alenadori in palestra**: come nei zoghi veri, prima de ogni capopalestra ghe xe do alenadori dela so compagnia del Carneval (16 in tuto, coi pokemon del tipo dela compagnia e un fià più bassi del capo). I te vedi de lontan e i vien a sfidarte; per rivar al capo se ga de passar davanti a tuti e do. La mama desso te ciama **"Ciao Picio!"**. Versione 1.58.
- **02122026** **Lote online che no se pianta**: i do zogadori calcola la lota ognun per conto suo e i podeva andar fora de passo (numeri a caso che cambiava se la conession tremava un atimo, o chi va prima quando i pokemon ga la stessa velocità), e alora ognun spetava l'altro per sempre. Sistemà tuti do. Se una lota resta ferma su "Speto che..." più de 45 secondi, se pol **tignir premù B** per finirla. Tuti do i zogadori ga de gaver la stessa versione (ricarighè la pagina). Versione 1.59.
- **02122026** **Carica salvataggio nel menu del zogo**: soto *Nuova partita* ghe xe *Carica salvataggio*. Nel browser se verzi una finestra: tochi *Sceglì el file* e te sielzi el file che te ga salvà con *Salva File* (anca se el vien de un altro telefono o computer). Se el file no xe giusto, la finestra te lo disi e te pol sceglier un altro. Dopo el zogo te domanda se doprarlo al posto del salvataggio che ghe xe e el menu se riverzi: sceglì *Continua*. Su Game.exe el posto de *Carica File* xe adesso el stesso (soto Nuova partita). Versione 1.60.
- **02122026** **Strumenti nele lote online**: quando un zogador doprava un strumento (Pozion, Rivitalizante, bache...), al'altro rivava el strumento ma no a quale pokemon el iera: el so zogo se rompeva e tuti do restava fermi su "Speto che...". Desso riva anca el pokemon giusto. In più la mossa parti sempre, anca se la conession trema un atimo. Ricarighè la pagina tuti do. Versione 1.61.
- **02122026** **Anticheat (versione nova)**: apena te son in mapa dopo Continua, el zogo varda se i Pokémon, la saccoccia e el tempo de zogo ga senso. Se i conti no torna, el Sindaco Pochibori te lo disi e el zogo tira fora l'ultimo salvataggio onesto (`Game.rxdata.buono.bak`, se rinova a ogni Continua e Salva bon): te porta al titolo e con Continua te riparti de quel. El salvataggio sospeto resta in `Game.rxdata.sospeto.bak`. Anca el file de *Salva File* ga una firma: se i lo toca a man, no vien caricà. Stavolta no se toca la lettura dei salvataggi, e se el zogo se ciude mentre el controla, a la volta dopo el controlo salta (do volte de fila e se spenze da solo).
- **02122026** **Torna el Pokégear**: la mama lo dà dopo el primo KO (*"almeno no te se perdi più, foresto"*), o quando te torni a casa col primo bollo se no te ga mai perso. Drento:
  - **Mapa**: tuta Muia vera, fata coi tile dele mape e con le mape colegade come nel debug, e ti in mezo (crose rossa). Freze per moverse, A per tornar su de ti, B per serar; in alto el nome dela mapa dove te son e de quela soto el cursor. Se te son in una casa, la mapa te fa veder dove che te iera fora.
  - **Telefono**: la mama (con le so frasi) e i **alenadori de strada** che, dopo che te li ga batui, te dà el so numero. Ciamandoli i torna subito a sfidarte senza spetar le 24 ore: **una volta sola per alenador**.
  - **Jukebox**: quel de sempre.
- **02122026** **Livei dei alenadori**: anca i alenadori dele mape, quei in palestra e i **capipalestra** sta nel stesso limite dei alenadori de strada: el pokemon più forte dela so squadra xe tra 4 livei soto e 2 sora el tuo più forte (la squadra se sposta tuta insieme e, se serve, i pokemon xe za evolui). Super 4, sindaco e Tubo resta come i xe. Versione 1.63.
- Quando le mape cambia (buchi tapai, mape nove), la mapa del Pokégear se rifà con: `ruby Strumenti/mapa_mondo/esporta.rb > /tmp/mondo.json && python3 Strumenti/mapa_mondo/disegna.py /tmp/mondo.json && ruby Strumenti/compila_plugin.rb` (o domandè a Claude).
- **02122026** **Alenadori in palestra**: i sui pokemon desso segue el tuo livel come i alenadori de strada (ognun tra 4 soto e 2 sora el tuo pokemon più forte, e se serve i xe za evolui), no più livei fissi. Versione 1.65.

# IDEE
- **02032026** La centrale elettrica de Grignan con Zapdos dentro.ù
