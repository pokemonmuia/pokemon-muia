# PLOT
Femo un bel plot e altre idee del giogo:
## SCENE
### SCENA 1. (FATTA)
Location = Molo dei Bersaglieri (Map022), davanti la passerela del Delfin Verde
Plot = te son pena rivà a Muja col Delfin Verde. Te vien incontro un mulo del Comun che te disi che el sindaco te vol parlar subito, e el te compagna in Piazza Marconi (passagio svelto, con dissolvenza). In piazza el te mostra el Comun e el va via.
### SCENA 2. (FATTA)
Location = Comun de Muja (Map004, la porta xe in Piazza Marconi)
Plot = el sindaco Pochibori te disi "Te pensi de esser meio de mi?" e, qualsiasi roba te rispondi, "prima te ga de far esperienza". El te fa sceglier un pokemon sul tavolo e el te manda fora, dove te speta Dei ian. El te disi anca de l'ordinanza: nissun foresto ciapa el Delfin Verde senza i oto bolli.
### SCENA 2b. (FATTA, rifata 25/11) - La folla e Dei ian
Location = Piazza Marconi (Map042), apena te esci dal Comun (var 27 = 3)
Plot = otto muiesani te circonda e bisbiglia ("Te ga visto? Xe quel novo!", "El foresto! El vien de Trieste, se vedi dale scarpe"...). Riva DEI IAN (ex Dei ian, ex Dejan, evento 2 dela mapa) che li manda via e te spiega: ordinanza del sindaco Pochibori, oto bolli dele compagnie, Super 4 al Castel, sindaco. E le robe pratiche: vecie che cura, tabachin, schei anca dai selvadeghi, palestra al Pacco. Var 27 = 4.

### SCENA 2c. (FATTA) - Tubo
Location = Piazza Marconi
Plot = "FERMI TUTI! Polizia Locale!": TUBO, pulotto, studià a Trieste e mai digerì. Prima lota (se pol perder): Tubo ga el starter che bati el tuo. Dopo el te disi che senza el Libreto del Carneval al so posto de bloco no se passa. Dei ian te manda dala Siora Ornella in Bar de Zuppo. Var 27 = 5.

### SCENA 3. (FATTA) - El Libreto del Carneval
Location = Bar de Zuppo (Map080)
Plot = la SIORA ORNELLA del Comun fa merenda. La te timbra el Libreto solo se te ga almeno do pokemon (te insegna a ciapar e a comprar Poké Ball). Var 27 = 6.

### SCENA 4. (FATTA) - El posto de bloco
Location = Via Roma_2 (Map092, 53-54,14), in cima a Calle Puccini, soto la Salita dele Mure
Plot = per la sfilata del Carneval Via Roma xe transennada (spetadori e transenne in Map086 e Map088). L'unico passagio xe el posto de bloco de Tubo: te ghe mostri el Libreto, el disi che el timbro xe storto e te sfida. Se te vinci la sfilata finissi e le transenne sparissi. Var 27 = 7.

### SCENA 5. (FATTA) - I bolli
La prima sfida (Bepi) xe nela Palestra del Pacco (Map115). Le altre sete xe su le isole dele compagnie: te ghe porta el controlor del Delfin Verde dal Molo dei Bersaglieri (vedi tabela soto). Un'isola nova se verzi con ogni bollo, dopo che te ga visto el capitolo dela storia. Lungo la strada:
- dopo 2 bolli Tubo te ferma al Vecio Squero (cantier soto sequestro)
- con 3 bolli i pescadori te lassa passar sul molo C. Colombo
- con 4 bolli se toia la corda sule strade del Castel e Tubo te ferma su al Castel
- dopo 6 bolli Tubo te ferma in Via Roma
- facoltativo: i MULI DEL RION in Piazza S. Lucia (Map132: davanti al bar e nela strada de sora) no lassa passar fin che no te bati el capo; dentro ghe xe el Bar Santa Lucia (pokemon più rari)

### SCENA 5b. (FATTA) - Chi ga ciolto la Copa?
Un capitolo dopo ogni bollo, sempre in ordine (el prossimo no parti se no te ga visto quel prima). Dei ian e una telefonada te disi dove andar. Codice: `Plugins/Muia Storia/029_Motor_Scene.rb` (motor) e `031_Copa.rb` (dialoghi).

| Bolli | Dove | Cossa sucedi | MN |
|---|---|---|---|
| 1 | Piazza Marconi (42) | La Copa del Carneval xe sparida dal Comun, e con ela una pagina del'Anagrafe. Le compagnie se barufa, el sospetà te son ti | |
| 2 | Mandracchio (76) | I pescadori tira su el baseto: "1954 - De tuti. Per tuti." Odor de canfora | |
| 3 | Largo Caduti (130) | Soto una piera xe la foto dela prima sfilata. I Machop del cantier xe in siopero: te li sfidi | Spacaroccia (TM98, 3 copie) |
| 4 | Molo dei Bersaglieri (22) | Un Tentacruel blocca l'elica del Delfin Verde. In te l'elica xe el capel de Tubo | Surf |
| 5 | Piazza Marconi, Punta Molo (78), Giardinetti (96) | Tubo xe nato a Trieste: sospeso. El te conta la verità e te ghe trovi Argo, el suo can | Volo |
| 6 | Piazza dela Repubblica (85) | Dopo la lota in Via Roma: do contro do con Tubo de parte tua contro le bande de Cinghio e Henry, per un baul | Forza |
| 7 | Piazza S. Lucia (132) | La Copa la ga Nona Gigia, che xe la nona de Tubo | |
| 8 | Piazza Marconi | Le oto compagnie a una tavola sola. Tubo entra in te i Super 4 | |

La sagoma in nero (Nona Gigia) se vedi tre volte: Via Roma_2 (92), Giardinetti (96), Viale (106).
El Tajo: nono Bortolo (Calle Bernardis) te lo insegna co te ghe porti indrio el falzeto, che ghe ga fregà un Meowth ai Giardinetti (`032_Mission_Scenete.rb`). Le MN no le xe più in vendita nei bar.

### SCENA 5c. (FATTA, facoltativa) - I scout del Ricreatorio
Ricreatorio (94): col primo bollo, se te parli con Ucra o Josef e te zoghi, i ziga "SPARÌ!" e 21 scout se scondi per tute le mape. I te vedi solo se te ghe passi propio davanti (una casela). Premi a 7, 14 e 21 trovai; in fondo lota contro Ucra e Josef insieme. `030_Scout.rb`.

### SCENETE (FATTE, facoltative)
El parchegio (82, 1 bollo), el cocal ladro de panini (48, 2 bolli), la gara de clanfe (81, 3 bolli), el quiz del'osmiza (98, 4 bolli).

Numeri doprai: eventi 1601-1799, interutori 91-122 (liberi fin a 129), variabile 33.

### SCENA 6. (FATTA) - Super 4 e sindaco
Location = Castello di Muggia (Map131), soto el muro del Castel. In ordine: Nerina, Capitan Ugo, Nona Gigia e TUBO (el più forte, livei 56-58). Dopo, el sindaco Pochibori.

### FINALE "TORNA CASA" (FATTA, 2.33, plugin Muia Storia/034_Final.rb)
Location = Molo dei Bersaglieri (Map022), CONTROLOR del Delfin Verde, dopo el sindaco.
1. Molo: te firmi la fin dela ordinanza, Dei ian e Pochibori te saluda. Tubo riva de corsa col biglieto: el vien con ti, con Argo.
2. In golfo, al tramonto: Tubo in vintido ani no xe mai montà in barca. El te conta de quela sera a Punta Molo, co te son andà a zercarlo.
3. Davanti a Trieste, de note: "Chi smonta?" Sul Castel de Muia le oto compagnie scrivi TORNA CASA coi lumini. MORALE: "De dove che te son no xe dove che te nassi. Xe dove che, se te manchi, i te tien la carega." Nissun smonta (anca se te scegli "Smonto", Argo te tien la manega) e el Delfin torna indrio.
4. Festa al molo: Ornella scrivi in te el registro "Tubo. Nato a Trieste. De Muia." e la stessa riga per ti. Tubo no te ciama più foresto: "Amigo."
5. El Sindaco te nomina Citadin onorario de Muia. Titoli, "FIN." e zogo libero.
Dopo: Tubo e Argo resta sul molo, se zoga liberi a Muia e se pol rifar el giro col controlor.

### LE SQUADRE DE CINGHIO E HENRY (FATTA, 2.38, plugin Muia Storia/037-042)
1. Al Mandracchio, subito dopo la piaza, Cinghio (squadra blu, Kyogre) e Henry (squadra rossa, Groudon) i se peta. Te scegli con chi star, per sempre.
2. Dopo de quel te incontri i rivali su posti de passagio obligai, soli o in do. I compagni in giro (massimo tre al giorno) te cura o te regala qualcossa.
3. Finida la Lega te son sindaco per un giorno: bolete, fila in Comun, po' el ziel se dividi e la marea vien su.
4. Con Surf (o col canoto a forma de Lapras) te rivi sul isoloto: ti e el tuo capo contro quel'altro. Le do bestie se sveia, resta quela dela tua squadra e te la pol ciapar. El capo te regala la Master Ball e la pietra.
5. El mar torna zo, i do capi fa pase, e parti el final "Torna casa".

### ROBE DE CONTORNO
- Mapa de Muia: tolta (1.54), la mama no la dà più: tuti sa come che xe fata Muia.
- Case: 34 porte se verzi (interni Map123-127, chi che te trovi dipendi dala porta), le altre xe serade con frasi a caso. Lista in `Plugins/Muia Storia/005_Porte.rb`.
- Bar: Tendarossa (42: 26,2), Jimmy (42: 18,2), Santa Lucia (132: 6,14), Bar de Zuppo. Venditori de pokemon (anca leggendari), MT/MN, scambi. `006_Bar.rb`.
- Variabili e interuttori dela storia: var 27 trama, 29 lote con Tubo, 30 porta de casa, 31 bar; switch 81-88 (vedi `001_Base.rb`).

## DETTAGLI
### PALESTRE
In ordine de come che le se affronta: dall'ultima classificada alla vincitrice della sfilata 2026 del 72° Carneval. Ogni capopalestra no te sfida se no te ga el bollo de prima (el primo vol che te gabi passà el posto de bloco de Tubo). Squadre in PBS/trainers.txt, nomi provvisori.

| N. | Compagnia (posto 2026) | Tipo | Capopalestra | Livei | Dove (mapa) | Premio |
|---|---|---|---|---|---|---|
| 1 | La Bora (8°) | Volante | Bepi | 12-14 | Palestra Pacco (Map115) | MT40 Aeroassalto |
| 2 | Bellezze Naturali (7°) | Erba | Nives | 17-19 | Isola Bellezze Naturali (135, palestra 142) | MT09 Semitraglia |
| 3 | Lampo (6°) | Elettro | Marieta | 22-24 | Isola Lampo (136, palestra 143) | MT34 Ondashock |
| 4 | Brivido (5°) | Ghiaccio | Nane | 27-29 | Isola Brivido (137, palestra 144) | MT72 Slavina |
| 5 | Mandrioi (4°) | Spettro | Gigi | 32-34 | Isola Mandrioi (138, palestra 145) | MT30 Palla Ombra |
| 6 | Ongia (3°) | Fuoco | Toni | 37-39 | Isola Ongia (139, palestra 146) | MT35 Lanciafiamme |
| 7 | Trottola (2°) | Psico | Licia | 42-44 | Isola Trottola (140, palestra 147) | MT29 Psichico |
| 8 | Bulli e Pupe (1°) | Lotta | Pina | 47-50 | Isola Bulli e Pupe (141, palestra 148) | MT52 Focalcolpo |

Su ogni isola ghe xe anca el Centro Pokémon (149-155) e el Market (156-162). Enigmi, gente e alenadori: `Plugins/Muia Storia/028_Isole.rb`, `033_Dati_Palestre.rb` e `014_Palestra.rb`. Le mape 116-122 xe le vecie copie, no se le dopra più. Dopo l'ottava se impiza el switch 64 "Lega sbloccada".
I tipi xe sta sceglidi per compagnia (19/10). Nei PBS i capipalestra se ciama col nome della compagnia: LEADER_BORA, LEADER_BELLEZZE, LEADER_LAMPO, LEADER_BRIVIDO, LEADER_MANDRIOI, LEADER_ONGIA, LEADER_TROTTOLA, LEADER_BULLI.

### CASTEL
Castello di Muggia (Map131): se ghe va a pie, senza transizion, de Piazza Marconi, Mandracchio, Circolo della Vela e Piazza S. Lucia (Map132). El Castel xe in cima; corda sula scalinada, sule scale a destra e sula strada a sinistra fin al quarto bollo. La vecia mapa Castel de Muia (Map114) xe stada tolta nela 2.23: el numero 114 no va riusà.
La grafica del mastio e dele mura xe in fondo a `Outside_V7.png` (9 righe nove, tile 4528-4599).

### CASA DEL ZOGADOR
La casa (Map003, dove se torna quando i pokemon va KO) xe in Cul de Nave (Map087), porta in (7,9).

### LEGA E FINAL (plugin Muia Mondo)
Dopo l'otavo bollo (switch 64) al Castello di Muggia (Map131) soto el muro compar i Super 4 (Nerina, Capitan Ugo, Nona Gigia, Tubo, livei 52-58) e, davanti ale porte, el sindaco Pochibori (58-60); prima no i se vedi. Se bati uno ala volta, in ordine; se te perdi no se ricomincia da capo. Batù el Sindaco: Sala d'Onore e fine.
Vecie che cura, market, alenadori de strada e Banditor no xe nele mape .rxdata: i xe in `Plugins/Muia Mondo/script.rb` (liste con ID, mapa, x, y).
