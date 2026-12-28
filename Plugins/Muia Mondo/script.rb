#===============================================================================
# Muia - Mondo: vecie che cura, market, alenadori de strada e Lega del Castel
#
# I personaggi de 'sto plugin NO i xe dentro i file Data/MapXXX.rxdata: i vien
# zontadi alla mapa quando la se carica (EventHandler :on_game_map_setup).
# Cussì no se toca i file binari dele mape (che no se pol unir con git) e chi
# che lavora in RPG Maker sule mape no ga conflitti.
#
# Come zontar un personaggio: una riga nela lista giusta qua soto.
#   - ID: numeri dal 901 in su, MAI riusar o rinumerar un ID (i salvataggi
#     ricorda chi te ga batù tramite l'interuttor locale "A" de [mapa, ID]).
#   - Se una casela xe sbagliada (personaggio dentro un muro), basta cambiar
#     x e y.
#   - Se in RPG Maker se zonta un evento con lo stesso ID, vinci quel de RPG
#     Maker e questo no vien zontà.
#===============================================================================
module MuiaMondo
  GRAFICA_VECIA = "NPC 14"   # signora coi cavei grisi, uguale per tute

  # [ID, mapa, x, y, nome per i messagi]
  VECIE = [
    [901,  96,  8, 10, "Siora Nives dei Giardinetti"],
    [902,  42, 46,  6, "Siora Pina dela Piazza"],
    [903,  81, 30,  9, "Siora Gema de Caliterna"],
    [904, 109, 13, 17, "Siora Bruna de Borgolauro"],
    [905, 106, 10, 30, "Siora Maria del Viale"],
    [906,  98, 15,  9, "Siora Rosa de San Giovanni"],
    [907, 132,  6, 23, "Siora Anita de Santa Lucia"]
  ]

  # [ID, mapa, x, y, tipo, grafica, direzion]
  MARKET = [
    [921,  42, 27,  5, :tabachin, "NPC 15", 2],   # Tabachin de fronte al Comun
    [922, 105, 10, 20, :botega,   "NPC 15", 2],   # Botega de Via Mazzarei
    [923, 100, 16,  9, :grande,   "NPC 15", 2]    # Magazin Grande de Via Singolo
  ]

  # Alenadori de strada, piazzai secondo la storia.
  # [ID, mapa, x, y, tipo, nome, specie, frase prima, frase dopo, [trama minima, medaje minime]]
  # I livei NO i xe fissi: ogni pokemon xe tra 4 soto e 2 sora el to più forte
  # (vedi LIVEL_SOTO/LIVEL_SORA), e se el livel xe alto el vien za evolù.
  # Un alenador compar solo quando la storia xe rivada al punto giusto.
  LIVEL_SOTO = 4
  LIVEL_SORA = 2
  ALENADORI = [
    # --- Centro storico, dopo la prima lota con Tubo ---
    [957, 76, 10, 7, :YOUNGSTER, "Mulo Kevin", [:RATTATA, :ZIGZAGOON],
     "Ti te son el foresto? Mi son el mulo più forte del Mandracchio! ...Dopo Pina. E dopo mio fradel.",
     "Bon, bon. Ma no sta dirghe a mio fradel.", [5, 0]],
    [941, 81, 20,  8, :YOUNGSTER,  "Mattia", [:PIDGEY, :SPEAROW],
     "I mii usei vola sora Caliterna da quando i xe nati. Ti, inveze, te son pena sbarcà!",
     "Va ben, va ben... te son più bravo de mi.", [5, 0]],
    [942, 81, 45, 10, :LASS,       "Giulia",  [:WINGULL, :PIKIPEK],
     "In Caliterna tira sempre vento: i mii usei xe abituadi. E ti, foresto, te son abituà ala bora?",
     "Mona mi a sfidarte...", [5, 0]],
    [943, 89, 10, 14, :BUGCATCHER, "Nicolò",  [:CATERPIE, :WEEDLE, :VENIPEDE],
     "Nele cali se trova le bestiole più bele! Anca i foresti, ogni tanto.",
     "Le mie bestiole ga bisogno de riposar.", [5, 0]],
    [944, 89, 24, 14, :PICNICKER,  "Elisa",   [:BUNEARY, :SKITTY],
     "Te passi per la mia cale? Qua i foresti paga el pedagio: una lota!",
     "Bon, passa pur. Gratis, per stavolta.", [5, 0]],
    [958, 87, 10, 13, :CAMPER,     "Ivan",    [:POOCHYENA, :HOOTHOOT],
     "Cul de Nave xe el posto più bel de Muia. Per forza: ghe abito mi!",
     "Te pol abitarghe anche ti, va ben. Ma solo de giorno.", [5, 0]],
    # --- Piazza S. Lucia ---
    [1451, 132,  1, 21, :GAMBLER,   "Sior Nini",  [:MEOWTH, :VOLTORB],
     "Son sentà soto 'sto ombrelon del 1998. Chi perdi paga el spritz, foresto!",
     "Va ben, pago mi. Ma doman te torni.", [5, 0]],
    [1452, 132, 14, 29, :PAINTER,   "Pitor Livio", [:SMEARGLE, :CASTFORM],
     "Sto piturando i muri del Castel, e ti te me fa ombra! Desso te fazo un ritrato... in lota!",
     "El quadro xe vignù mal. Come la lota.", [5, 0]],
    [1453, 132,  7, 35, :CRUSHGIRL, "Nadia",      [:MACHOP, :MEDITITE],
     "Mi in 'sta cale me aleno dale sie de matina. I vizini me odia. Vien, che fazemo rumor!",
     "Ogi go saltà la colazion, se vedi.", [5, 0]],
    # --- Dopo el posto de bloco de Tubo ---
    [945, 90, 12, 12, :CAMPER,     "Luca",    [:GEODUDE, :ROLYCOLY],
     "Calle Puccini xe tuta sassi, come i mii pokemon! E come la testa de Tubo.",
     "Me son sgretolà...", [7, 0]],
    [946, 90, 21, 12, :HIKER,      "Franco",  [:ROGGENROLA, :ONIX],
     "Su e zo per 'ste cale go le gambe de fero! Ti, foresto, te ga za el fià grosso?",
     "Meio che torno in osmiza.", [7, 0]],
    [947, 93, 15,  7, :BLACKBELT,  "Stefano", [:MACHOP, :MAKUHITA],
     "La Salita dele Mure me la fazo tuti i giorni de corsa! Desso che Tubo ga tolto el bloco, xe tuta mia.",
     "Ahia... ogi no xe giornada.", [7, 0]],
    [959, 92, 30,  8, :BIKER,      "Rico",    [:GRIMER, :KOFFING, :GROWLITHE],
     "Via Roma xe verta! Finalmente posso tornar a far rumor col motorin!",
     "Me se ga spento el motor.", [7, 0]],
    [960, 97, 20, 35, :COOLTRAINER_M, "Davide", [:SNORUNT, :SPHEAL, :MANKEY],
     "Te va al Pacco a sfidar le compagnie? Prima fa' un fià de alenamento con mi!",
     "Bel, te me ga fato sudar. Va', che Bepi te speta.", [7, 0]],
    # --- Lungomare Venezia (dopo el posto de bloco) ---
    [969, 128, 10, 22, :SAILOR,    "Marinaio Dario", [:WINGULL, :TENTACOOL, :KRABBY],
     "In marina se lavora, mulo, no se fa turismo! Ma una lota la fazo volentieri.",
     "Torno a lustrar el yacht del paron.", [7, 0]],
    [970, 128, 30, 3, :PICNICKER,  "Chiara",  [:HOPPIP, :SUNKERN, :SKITTY],
     "Su la colina sora el Lungomare Venezia se vedi tuto el golfo. E anca i foresti che riva!",
     "Bela lota. Ciapa el sol, che te son palido.", [7, 0]],
    # --- Dopo el primo bollo: Giardinetti (Nives) ---
    [948, 96,  6, 22, :AROMALADY,  "Sara",    [:ODDISH, :BELLSPROUT, :FOMANTIS],
     "Nives xe vignuda a bagnar le rose. Mi inveze bagno i foresti!",
     "Che pecà, i fiori xe sfioridi.", [7, 1]],
    [949, 96, 20,  6, :BUGCATCHER, "Tommaso", [:BUTTERFREE, :COMBEE, :NINCADA],
     "I Giardinetti xe pieni de bestie: le go ciapade tute! Manca solo un foresto.",
     "Torno a cercarghe nel'erba.", [7, 1]],
    # --- Prima a Muggia Vecia, desso al bloco e al Castel (dopo el secondo bollo) ---
    [971, 110, 12,  8, :HIKER,      "Escursionista Bruno", [:GEODUDE, :NIDORANmA, :SANDSHREW],
     "Volevo andar su a Muggia Vecia a piedi, e i ga serà la strada! Alora lotemo, che son za scaldà.",
     "Go i scarponi novi e nissuna colina. Che vita.", [7, 2]],
    [972, 131, 29, 13, :BIRDKEEPER, "Ornitologa Lia", [:PIDGEOTTO, :STARLY, :HOOTHOOT],
     "Qua su i usei vola sora el Castel da sete secoli. I mii, da tre setimane.",
     "I mii usei va a riposarse sula tore.", [7, 2]],
    # --- Dopo el secondo: Vecio Squero (Marieta) ---
    [950, 83, 10,  6, :SAILOR,     "Bruno",   [:TENTACOOL, :KRABBY, :WINGULL],
     "Al Squero se riparava le barche. Mi riparo i foresti dopo che li bato!",
     "Me toca riparar la mia barca, desso.", [7, 2]],
    # --- Dopo el terzo: Molo C. Colombo (Nane) ---
    [967, 78, 20,  3, :FISHERMAN,  "Pescador Gino", [:MAGIKARP, :TENTACOOL, :HORSEA],
     "Te ga passà i pescadori in cima al molo? Alora te ga i bolli giusti. Vedemo se te ga anche la cana!",
     "Ogi no ciapa gnente. Gnanca le lote.", [7, 3]],
    [968, 78, 40,  4, :SWIMMER_F,  "Ariana",  [:STARYU, :GOLDEEN, :WINGULL],
     "Nodo dal molo C. Colombo fin a Trieste ogni estate. Per tornar ciapo el Delfin, come ti. Ah, no, ti no te pol!",
     "Me ga vignù un crampo...", [7, 3]],
    # --- Dopo el quarto: Castel (Gigi) ---
    [952, 131, 31, 3, :CHANNELER, "Ondina",  [:MISDREAVUS, :SHUPPET, :GASTLY],
     "Dopo mezanote al Castel se senti robe strane... Anche de giorno, a dir la verità.",
     "I spiriti se ga calmà.", [7, 4]],
    # --- Dopo el quinto e el sesto: Piazza dela Repubblica, Ricreatorio, Via Roma ---
    [953, 85, 10,  8, :BIKER,      "Rico Senior", [:GROWLITHE, :PONYTA, :SANDSHREW],
     "Rombo rombo! Toni dela Ongia el xe mio amigo de spritz. Prima de lu, te bevi mi!",
     "Me se ga spento el motor.", [7, 5]],
    [951, 94, 11,  8, :COOLTRAINER_F, "Martina", [:SNOVER, :SWINUB, :MANKEY],
     "Al Ricreatorio se zoga, ma mi zogo sul serio! Anca coi foresti.",
     "Bel, te me ga fato sudar.", [7, 5]],
    [954, 86, 10,  8, :PSYCHIC_F,  "Licia Jr.", [:ABRA, :GIRAFARIG, :MEDITITE],
     "Go za visto come che finirà... o forsi no. Ti te diventi sindaco? Le carte disi: 'mah'.",
     "No lo gavevo previsto!", [7, 6]],
    # --- Dopo el setimo: Mandracchio (Pina) ---
    [955, 76, 30,  7, :FISHERMAN,  "Bepi Pescador", [:MAGIKARP, :SEAKING, :SHELLDER],
     "Qua al Mandracchio pesco solo pokemon grossi! E stasera, un foresto.",
     "Ogi no ciapa gnente.", [7, 7]],
    [956, 76, 45, 10, :BLACKBELT,  "Nino",    [:MACHOP, :TYROGUE, :MANKEY],
     "Pina me ga alenà: prima de ela te ga de passar de mi! Zento flessioni e una lota.",
     "Va', che Pina te speta.", [7, 7]],
    # --- Vie che prima iera vode (ID 2350-2357) ---
    [2350, 77, 30, 10, :SAILOR, "Marinaio Ezio", [:KRABBY, :WINGULL],
     "Per passar sul mio pontil se paga l'ormegio. O se lota. De solito i lota.",
     "Va ben, ormegio gratis. Ma no sta lassar la cana in giro.", [7, 0]],
    [2351, 79, 41, 36, :FISHERMAN, "Pescador Nereo", [:MAGIKARP, :GOLDEEN],
     "Son qua de tre ore e go ciapà solo un stival. Dame almeno una lota!",
     "Bon. El stival iera più fortunà de mi.", [7, 0]],
    [2352, 99, 17, 3, :SUPERNERD, "Primo dela clase", [:ABRA, :NATU],
     "Go studià tute le debolezze a memoria! La tua se vedi za in fazza.",
     "Questa no iera sul libro...", [7, 0]],
    [2353, 103, 16, 4, :BIKER, "Willy", [:KOFFING, :PONYTA],
     "Go el motorin in ofizina, cussì son nervoso. Molila de vardarme e lota!",
     "Desso son nervoso e go anca perso.", [7, 0]],
    [2354, 104, 9, 45, :LADY, "Siora Contessa", [:SKITTY, :SNUBBULL],
     "Mi no loto con chi che ga le scarpe sporche. ...Bon, per ogi fazo eccezion.",
     "I mii Pokémon xe de raza. No i xe abituai a perder, poveri.", [7, 0]],
    [2355, 107, 8, 27, :CRUSHGIRL, "Vanda", [:MACHOP, :MEDITITE],
     "Sul campeto comando mi! Chi perdi va a cior el balon in strada.",
     "Va ben, vado mi a cior el balon.", [7, 0]],
    [2356, 110, 8, 29, :RUINMANIAC, "Scavador Ottone", [:SANDSHREW, :GEODUDE],
     "Sto zercando i Romani. Go trovà do bulloni e una forchetta. E desso ti!",
     "Torno a scavar. Forsi soto la forchetta ghe xe el cortel.", [7, 0]],
    [2357, 109, 8, 37, :PICNICKER, "Marisa", [:SENTRET, :ODDISH],
     "Me go sentà sul erba un momento solo. Iera le nove de matina. Lotemo, che me sveio!",
     "Son sveia. Pecà.", [7, 0]],
    # --- In mar tra le isole (035_Mar.rb): nodadori e gente sui banchi de sabia ---
    [2001, 165, 21, 29, :SWIMMER2_M, "Dario", [:STARYU, :KRABBY, :HORSEA],
     "Te son vignù fin qua nodando? Bravo. Mi son partì de Punta Oltra e no me ricordo più perché.",
     "Desso me ricordo! Gavevo la pasta sul fogo.", [7, 4]],
    [2002, 163, 15, 82, :SWIMMER2_F, "Noemi", [:SHELLDER, :SLOWPOKE, :STARYU],
     "Oltra i scoi no se va, xe mar averto. Ma qua drento comando mi!",
     "Go bevù un poco de mar. Xe salà.", [7, 4]],
    [2003, 166, 3, 24, :SWIMMER2_M, "Ucio", [:TENTACOOL, :WINGULL, :QWILFISH],
     "Ogi la corente xe forte. I mii Pokémon ancora de più!",
     "La corente iera dela tua parte.", [7, 4]],
    [2004, 168, 20, 81, :FISHERMAN, "Marcelo", [:SPHEAL, :SHELLDER, :WAILMER],
     "Qua l'aqua xe giazada: el pesse lo ciapo za surgelà!",
     "Torno a casa. Me se ga giazà anca i mustaci.", [7, 5]],
    [2005, 169, 24, 9, :SWIMMER2_F, "Alda", [:SEEL, :SPHEAL, :LAPRAS],
     "Mi me bagno anca de genaio! E ti te tremi za?",
     "Desso sì che go fredo.", [7, 5]],
    [2006, 170, 11, 47, :SAILOR, "Berto", [:CHINCHOU, :MACHOP, :MANTYKE],
     "Son qua che speto el Delfin Verde. El xe in ritardo de quatro ani.",
     "Se te lo vedi, dighe che son ancora qua.", [7, 5]],
    [2007, 171, 13, 5, :SWIMMER2_F, "Sonia", [:CHINCHOU, :QWILFISH, :RELICANTH],
     "De note qua soto se vedi le luci. No xe pessi. Forsi.",
     "Te son meio ti dele mie luci.", [7, 6]],
    [2008, 172, 21, 13, :SWIMMER2_M, "Igor", [:TENTACOOL, :CHINCHOU, :GOLDEEN],
     "Go sentì dir che su quela isola ghe xe i spiriti. Mi resto in aqua, grazie.",
     "Bon, i spiriti me fa meno paura de ti.", [7, 4]],
    [2009, 173, 24, 21, :SWIMMER2_F, "Marisa", [:BUIZEL, :WINGULL, :PSYDUCK],
     "El Valon de Muia xe la mia piscina! Per passar se paga: una lota!",
     "Va ben, te go fato el sconto.", [7, 4]],
    [2010, 178, 8, 36, :SAILOR, "Lucio", [:MACHOP, :WINGULL, :BUIZEL],
     "La mia barca xe andada a fondo. Ma la barca iera de mio cugin, quindi va ben cussì.",
     "Anca la mia squadra xe andada a fondo.", [7, 4]],
    [2011, 177, 27, 9, :SWIMMER2_M, "Fabio", [:FINNEON, :REMORAID, :SHELLOS],
     "Ocio ala nave granda! La fa certe onde che te rivi a Trieste senza voler.",
     "Un'onda cussì no la go mai vista.", [7, 4]],
    [2012, 174, 9, 92, :SWIMMER2_M, "Renzo", [:LUVDISC, :CORSOLA, :CARVANHA],
     "Go trovà un coral bellissimo. El iera un Corsola. El me ga morsigà.",
     "I Corsola me ga tradì.", [7, 6]],
    [2013, 180, 8, 84, :SWIMMER2_F, "Giada", [:CARVANHA, :HORSEA, :WAILMER],
     "Più in là ghe xe solo scoi e cocai. Te tocherà lotar con mi!",
     "I cocai ridi de mi.", [7, 7]],
    [2014, 181, 24, 12, :FISHERMAN, "Sergio", [:GYARADOS, :REMORAID, :CARVANHA],
     "Speta... speta... el becà! Ah no, te son ti. Bon, lotemo!",
     "Sto pesse iera massa grosso per mi.", [7, 7]]
  ]

  # Lega del Castel: [ID, x, y, tipo, nome, squadra, frase prima, frase dopo]
  # I sta soto el muro del Castel (Castello di Muggia) e i se vedi solo con oto bolli
  LEGA_MAPA = 131
  LEGA = [
    [961, 16, 2, :ELITEFOUR_Lorelei, "Nerina dei Super 4",
     [[:LAPRAS, 52], [:DEWGONG, 52], [:SLOWBRO, 53], [:CLOYSTER, 53], [:JYNX, 54]],
     "Son la prima dei Super 4. El mar de Muia xe con mi!", "Te son forte. Va' avanti."],
    [962, 18, 2, :ELITEFOUR_Lance, "Capitan Ugo dei Super 4",
     [[:GYARADOS, 53], [:DRAGONAIR, 53], [:AERODACTYL, 54], [:KINGDRA, 54], [:SALAMENCE, 55]],
     "Go navigà sete mari e go visto sete draghi. Ti te sarà l'otavo?", "Te ga el cuor de un vero muiesan."],
    [963, 24, 2, :ELITEFOUR_Agatha, "Nona Gigia dei Super 4",
     [[:GENGAR, 54], [:MISMAGIUS, 54], [:DUSKNOIR, 55], [:CHANDELURE, 55], [:GENGAR, 56]],
     "Go visto passar sete sindaci, mulo. Desso vedemo ti.", "Ah, i giovini de ogi..."],
    [964, 26, 2, :TUBO, "Tubo dei Super 4", :tubo,
     "Te lo gavevo dito che ghe iera uno che te conossevi ben! Ultimo dei Super 4: TUBO, Polizia Locale!",
     "...Va ben. Te ga vinto. Va' dal sindaco. Ma prima... fame un autografo. Per mio cugin."]
  ]
  SINDACO = [965, 21, 2, :CHAMPION, "el Sindaco Pochibori",
    [[:PIDGEOT, 58], [:ALAKAZAM, 58], [:RHYPERIOR, 58], [:ARCANINE, 59], [:STARMIE, 59], [:CHARIZARD, 60]],
    "Te ricordi? 'Te pensi de esser meio de mi?' Desso vedemo se te ga fato esperienza!",
    "No ghe credo... Muia ga un novo sindaco!"]

  # Banditor in Piazza Marconi: el te disi dove andar in base ale medaje
  BANDITOR = [966, 42, 29, 10, "NPC 01"]
  CONSIGLI = [
    "La prima sfida xe nela Palestra Pacco, in Via Gabriele D'annunzio. Bepi dela Bora te speta dentro.",
    "Nives te speta su l'Isola Bellezze Naturali. Va' al Molo dei Bersaglieri: el controlor del Delfin Verde te porta su le isole.",
    "Marieta te speta su l'Isola Lampo. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Nane te speta su l'Isola Brivido, in cima al giazaio. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Gigi te speta su l'Isola Mandrioi, tra tombe e zuche. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Toni te speta su l'Isola Ongia, soto el vulcan. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Licia te speta su l'Isola Trottola. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Pina te speta su l'Isola Bulli e Pupe, l'ultima. El Delfin Verde parti dal Molo dei Bersaglieri.",
    "Te ga tuti e oto i bolli! Va' al Castel de Muia: là te speta i Super 4 e el sindaco Pochibori."
  ]

  def self.banditor
    pbMessage(_INTL("BANDITOR: Sentì, sentì! Novità de Muia!"))
    if $game_variables[27] < 4
      pbMessage(_INTL("BANDITOR: Ti te son quel novo? Prima va' parlar col sindaco in Comun e con Dei ian."))
    elsif $game_variables[27] < 7
      pbMessage(_INTL("BANDITOR: Per via dela sfilata Via Roma xe transennada. Siora Ornella del Comun xe in Bar de Zuppo, e Tubo fa el posto de bloco in cima a Calle Puccini."))
    elsif batù?(SINDACO[0], LEGA_MAPA)
      pbMessage(_INTL("BANDITOR: {1}", _INTL(MuiaStoria.dove_andar)))
    else
      pbMessage(_INTL("BANDITOR: {1}", CONSIGLI[[$player.badge_count, 8].min]))
      pbMessage(_INTL("BANDITOR: Se te ga i pokemon strachi, le vecie de Muia te li cura. Per comprar roba ghe xe el tabachin qua de fronte."))
    end
  end

  #-----------------------------------------------------------------------------
  # Creazion dei eventi
  #-----------------------------------------------------------------------------
  def self.evento(id, x, y, grafica, comando, direzion = 2, medaje = 0)
    ev = RPG::Event.new(x, y)
    ev.id   = id
    ev.name = "Muia Mondo #{id}"
    pagina = ev.pages[0]
    pagina.graphic.character_name = grafica
    pagina.graphic.direction      = direzion
    if medaje > 0           # se vedi solo co tuti 'sti bolli (variabile 28)
      pagina.condition.variable_valid = true
      pagina.condition.variable_id    = 28
      pagina.condition.variable_value = medaje
    end
    pagina.trigger   = 0    # se parla col tasto de azion: nissun te ferma
    pagina.move_type = 0
    pagina.list = [RPG::EventCommand.new(355, 0, [comando]),
                   RPG::EventCommand.new(0, 0, [])]
    return ev
  end

  def self.metti(map, ev)
    return if map.events[ev.id]   # un evento fato in RPG Maker vinci sempre
    map.events[ev.id] = ev
  end

  def self.zonta(map_id, map)
    VECIE.each do |id, m, x, y, _nome|
      next if m != map_id
      metti(map, evento(id, x, y, GRAFICA_VECIA, "MuiaMondo.vecia(#{id})"))
    end
    MARKET.each do |id, m, x, y, _tipo, grafica, dir|
      next if m != map_id
      metti(map, evento(id, x, y, grafica, "MuiaMondo.market(#{id})", dir))
    end
    ALENADORI.each do |id, m, x, y, tipo, *_resto, cond|
      next if m != map_id
      next if !alenador_visibile?(cond)
      metti(map, evento(id, x, y, grafica_alenador(tipo), "MuiaMondo.alenador(#{id})"))
    end
    if map_id == BANDITOR[1]
      id, _m, x, y, grafica = BANDITOR
      metti(map, evento(id, x, y, grafica, "MuiaMondo.banditor"))
    end
    if map_id == LEGA_MAPA
      LEGA.each do |id, x, y, tipo, *_resto|
        metti(map, evento(id, x, y, grafica_alenador(tipo), "MuiaMondo.lega(#{id})", 2, 8))
      end
      id, x, y = SINDACO
      metti(map, evento(id, x, y, "trainer_POLIDORI", "MuiaMondo.sindaco", 2, 8))   # grafica del sindaco Pochibori
    end
  end

  def self.grafica_alenador(tipo)
    nome = "trainer_#{tipo}"
    return nome if pbResolveBitmap("Graphics/Characters/" + nome)
    return "NPC 01"
  end

  #-----------------------------------------------------------------------------
  # Vecie che cura
  #-----------------------------------------------------------------------------
  def self.vecia(id)
    nome = VECIE.find { |v| v[0] == id }&.at(4) || "Siora"
    pbMessage(_INTL("{1}: Oh, povero mulo, i tui pokemon xe tuti strachi!", nome))
    if pbConfirmMessage(_INTL("Te vol che te li meto a posto mi, come al Centro Pokémon?"))
      pbMEPlay("Pkmn healing")
      $player.heal_party
      pbWait(1.5)
      pbMessage(_INTL("Ecco qua, i xe come novi! Un toco de strucolo e via."))
      pbMessage(_INTL("Torna quando te vol, mi son sempre qua."))
    else
      pbMessage(_INTL("Come te vol. Ma no sta strussiarli massa!"))
    end
  end

  #-----------------------------------------------------------------------------
  # Market: la roba in vendita cressi con le medaje
  #-----------------------------------------------------------------------------
  def self.roba(tipo)
    medaje = $player.badge_count
    lista = [:POKEBALL, :POTION, :ANTIDOTE, :PARALYZEHEAL, :AWAKENING, :REPEL]
    lista += [:GREATBALL, :SUPERPOTION, :BURNHEAL, :ICEHEAL, :ESCAPEROPE] if medaje >= 2 || tipo == :grande
    lista += [:HYPERPOTION, :SUPERREPEL, :REVIVE, :FULLHEAL] if medaje >= 4
    lista += [:ULTRABALL, :MAXREPEL] if medaje >= 5
    lista += [:MAXPOTION] if medaje >= 6
    lista += [:FULLRESTORE] if medaje >= 7
    lista += [:NETBALL, :DIVEBALL, :NESTBALL, :REPEATBALL, :TIMERBALL, :XATTACK, :XDEFENSE, :XSPEED] if tipo == :grande
    return lista.uniq.select { |i| GameData::Item.exists?(i) }
  end

  def self.market(id)
    tipo = MARKET.find { |m| m[0] == id }&.at(4) || :botega
    case tipo
    when :tabachin
      pbMessage(_INTL("Benvignù in tabachin! Sigarete no te ne vendo, ma Poké Ball sì."))
    when :grande
      pbMessage(_INTL("Benvignù al Magazin Grande de Via Singolo! Qua ghe xe de tuto."))
    else
      pbMessage(_INTL("Bondì! Cossa te serve?"))
    end
    pbPokemonMart(roba(tipo))
  end

  #-----------------------------------------------------------------------------
  # Alenadori: la lota parti SOLO se te ghe parli ti
  #-----------------------------------------------------------------------------
  def self.batù?(id, map_id = $game_map.map_id)
    return $game_self_switches[[map_id, id, "A"]]
  end

  def self.segna_batù(id, map_id = $game_map.map_id)
    $game_self_switches[[map_id, id, "A"]] = true
    $game_map.need_refresh = true
  end

  def self.fa_alenador(tipo, nome, squadra, frase_dopo)
    alenador = NPCTrainer.new(nome, tipo)
    squadra.each do |specie, livel|
      next if !GameData::Species.exists?(specie)
      alenador.party.push(MuiaStoria.fa_pokemon(specie, livel, alenador))
    end
    alenador.lose_text = frase_dopo
    return alenador
  end

  def self.lota(id, tipo, nome, squadra, prima, dopo)
    if batù?(id)
      pbMessage(_INTL("{1}: {2}", nome, dopo))
      return true
    end
    pbMessage(_INTL("{1}: {2}", nome, prima))
    return false if !pbConfirmMessage(_INTL("Te vol lotar con {1}?", nome))
    alenador = fa_alenador(tipo, nome, squadra, dopo)
    MuiaStoria.alza_squadra(alenador, 1) if LEGA.any? { |a| a[0] == id }   # la Lega no xe mai più debole de ti
    vinto = TrainerBattle.start(alenador)
    segna_batù(id) if vinto
    return vinto
  end

  def self.alenador_visibile?(cond)
    return true if !cond.is_a?(Array)
    trama = $game_variables[27] || 0
    return trama >= cond[0] && $player.badge_count >= cond[1]
  end

  # Squadra de un alenador de strada: livei vizin al to pokemon più forte
  def self.squadra_scalada(specie)
    max = MuiaStoria.livel_max
    return specie.map { |sp| [sp, max - LIVEL_SOTO + rand(LIVEL_SOTO + LIVEL_SORA + 1)] }
  end

  def self.alenador(id)
    dati = ALENADORI.find { |a| a[0] == id }
    return if !dati
    _id, _m, _x, _y, tipo, nome, specie, prima, dopo = dati
    lota(id, tipo, nome, squadra_scalada(specie), prima, dopo)
  end

  #-----------------------------------------------------------------------------
  # Lega: Super 4 e Sindaco al Castel (dopo l'otava medaja, switch 64)
  #-----------------------------------------------------------------------------
  LEGA_SWITCH = 64

  def self.lega_verta?
    return $game_switches[LEGA_SWITCH] || $player.badge_count >= 8
  end

  def self.lega(id)
    dati = LEGA.find { |a| a[0] == id }
    return if !dati
    _id, _x, _y, tipo, nome, squadra, prima, dopo = dati
    if !lega_verta?
      pbMessage(_INTL("{1}: Torna quando te gavarà tuti e oto i bolli dele compagnie del Carneval.", nome))
      return
    end
    indice = LEGA.index(dati)
    if indice > 0 && !batù?(LEGA[indice - 1][0], LEGA_MAPA)
      pbMessage(_INTL("{1}: Prima te ga de bater {2}.", nome, LEGA[indice - 1][4]))
      return
    end
    if squadra == :tubo
      MuiaStoria.lega_tubo(id, nome, prima, dopo)
      return
    end
    lota(id, tipo, nome, squadra, prima, dopo)
  end

  def self.sindaco
    id, _x, _y, tipo, nome, squadra, prima, dopo = SINDACO
    if batù?(id, LEGA_MAPA)
      pbMessage(_INTL("{1}: {2}", nome, _INTL(MuiaStoria.pochibori_al_castel)))
      return
    end
    if !lega_verta? || !LEGA.all? { |a| batù?(a[0], LEGA_MAPA) }
      pbMessage(_INTL("{1}: El porton del Castel xe serà. Prima bati i Super 4, dopo parlemo.", nome))
      return
    end
    pbMessage(_INTL("{1}: {2}", nome, prima))
    return if !pbConfirmMessage(_INTL("Te son pronto per la lota finale?"))
    alenador = fa_alenador(tipo, nome, squadra, dopo)
    MuiaStoria.alza_squadra(alenador, 2)
    if TrainerBattle.start(alenador)
      segna_batù(id)
      pbMessage(_INTL("{1}: Va ben, va ben. Muia xe tua.", nome))
      MuiaStoria.dei_ian_al_castel
      pbMessage(_INTL("DEI IAN: Te ghe la ga fata! Te son el novo sindaco de Muia!"))
      pbMessage(_INTL("SINDACO POCHIBORI: Ma no xe finida. Un sindaco no xe sindaco fin che no el se senta su la carega. Te speto in COMUN, in PIAZZA MARCONI."))
      pbMessage(_INTL("SINDACO POCHIBORI: Porta una pena. Anzi, do. E un panin, che la fila xe longa."))
      MuiaStoria.aggiorna rescue nil
      pbHallOfFameEntry
      MuiaStoria.dei_ian_va_via
      pbMessage(_INTL("Va' in COMUN, in PIAZZA MARCONI: la carega de sindaco xe tua."))
    end
  end
end

EventHandlers.add(:on_game_map_setup, :muia_mondo,
  proc { |map_id, map, _tileset|
    MuiaMondo.zonta(map_id, map)
  }
)
