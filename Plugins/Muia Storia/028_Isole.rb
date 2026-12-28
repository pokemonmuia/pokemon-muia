#===============================================================================
# Muia - Storia: le isole dele palestre (mape 135-162)
#
# Dopo Bepi, ogni capopalestra te speta su la sua isola. Te ghe porta el
# controlor del Delfin Verde, dal Molo dei Bersaglieri (003_Scene.rb): ogni
# bolo verzi un'isola nova, e lui te speta sul molo per tornar indrio.
#
#   isola n (0-6):  mapa 135+n, palestra 142+n, Centro 149+n, Market 156+n
#
# Dentro i file dele mape xe solo le porte e i capipalestra; tuto el resto
# (gente, alenadori, enigmi) vien messo qua. I posti dele robe nele palestre xe
# in 033_Dati_Palestre.rb, i alenadori in 014_Palestra.rb.
#===============================================================================
module MuiaIsole
  PRIMA_ISOLA    = 135
  PRIMA_PALESTRA = 142
  PRIMO_CENTRO   = 149
  PRIMO_MARKET   = 156

  # nome, rivo sul molo, posto del controlor
  ISOLE = [
    ["Isola Bellezze Naturali", [21, 33], [22, 34]],
    ["Isola Lampo",             [15, 37], [16, 38]],
    ["Isola Brivido",           [28, 64], [29, 65]],
    ["Isola Mandrioi",          [14, 36], [15, 37]],
    ["Isola Ongia",             [23, 36], [24, 37]],
    ["Isola Trottola",          [22, 38], [23, 39]],
    ["Isola Bulli e Pupe",      [22, 39], [23, 40]]
  ]
  MOLO = [22, 64, 12, 2]   # mapa, x, y, direzion: davanti al controlor

  # Cartei de legno: isola => [x, y, scrita]
  CARTEI = {
    135 => [23, 30, "ISOLA BELLEZZE NATURALI. Palestra in alto, Centro Pokémon a sinistra, Market a destra. Se prega de no pestar i fiori."],
    136 => [17, 34, "ISOLA LAMPO. Palestra in alto a destra. Ocio ai fili: no tocar co le man bagnade."],
    137 => [26, 56, "ISOLA BRIVIDO, el giazaio in mezo al mar. Palestra in cima. Se consiglia la maia de lana."],
    138 => [16, 33, "ISOLA MANDRIOI. Palestra in alto. Silenzio: qualchedun qua dormi de tanto tempo."],
    139 => [22, 30, "ISOLA ONGIA. Palestra soto el vulcan, a destra. Proibì rostir luganighe su la lava."],
    140 => [24, 36, "ISOLA TROTTOLA. Palestra in mezo. Se te gira la testa, xe normal."],
    141 => [24, 36, "ISOLA BULLI E PUPE. Palestra in alto. Prima de sfidar qualchedun, scaldarse."]
  }

  # Pietre per far evolver i Pokémon: ogni Market vendi le sue
  PIETRE = {
    156 => [:LEAFSTONE, :SUNSTONE],    # Bellezze Naturali
    157 => [:THUNDERSTONE],            # Lampo
    158 => [:ICESTONE],                # Brivido
    159 => [:DUSKSTONE, :MOONSTONE],   # Mandrioi
    160 => [:FIRESTONE],               # Ongia
    161 => [:SHINYSTONE, :DAWNSTONE],  # Trottola
    162 => [:WATERSTONE, :OVALSTONE]   # Bulli e Pupe
  }

  # Gente su le isole e dentro Centri e Market:
  #   mapa => [[x, y, grafica, direzion, [frasi], regalo], ...]   regalo: [:OGETO, quanti]
  GENTE = {
    135 => [
      [20, 12, "trainer_AROMALADY", 2, ["Nives la conossi ogni fior per nome. Quel là xe Ucio, quel altro xe Mariuci.",
                                         "Drento la palestra xe un labirinto de siepi. Do fiori ga sede: dighe de bever, e le siepi se verzi."]],
      [10, 17, "NPC 11", 6, ["Son vignuda per una setimana de vacanza. Xe sie ani fa.",
                             "Ciol, mulo: le go racolte stamatina."], [:ORANBERRY, 3]],
      [30, 17, "NPC 10", 4, ["Mi son el giardinier. O meio, iero: qua le piante le se rangia de sole."]],
      [23, 27, "trainer_PICNICKER", 4, ["Nel'erba de sta isola xe solo Pokémon de tipo Erba. Se te ga un Pokémon de Fogo, xe la tua giornada!"]],
      [25, 24, "trainer_BUGCATCHER", 2, ["In mezo ala piaza xe una Rafflesia. Bela, ah? Ma no sta nasarla!"]],
      [18, 14, "trainer_TWINS", 2, ["Mi strapo i petai: el me ama, no el me ama...", "El me ama! ...Ma chi?"]]
    ],
    136 => [
      [30, 11, "trainer_ENGINEER", 2, ["La porta dela palestra xe blocada de do interutori, sconti drento i quadri.",
                                       "Co te trovi el primo, el secondo xe sempre in un quadro là rente. Se te sbagli, se ricominzia de capo."]],
      [12, 20, "NPC 12", 6, ["La boleta dela luce de sta isola? Gnente. La femo noi. Xe quela de Muia che paga per tuti!"]],
      [35, 22, "trainer_SCIENTIST", 4, ["Studio i fulmini. El fulmine studia mi. Finora vinci lu."], [:PARALYZEHEAL, 3]],
      [17, 33, "trainer_ROCKER", 4, ["Go tacà la chitara al generator. Una nota sola, e a Capodistria xe andada via la luce."]],
      [27, 21, "NPC 04", 2, ["Co go i cavei cussì driti no xe la paruchiera. Xe el tralicio."]],
      [19, 14, "Muia Pikachu", 2, ["Pika! ...El Pikachu ga le ganasse che fa scintile. Meio no carezarlo."]]
    ],
    137 => [
      [26, 16, "trainer_ESCURSIONISTA", 2, ["In palestra xe do piste de giazo. Co te parti, no te te fermi più fin che no te sbati contro qualcossa.",
                                            "El truco xe pensar prima de moverse. Mi no lo go fato, e go sbatù quaranta volte."]],
      [16, 52, "trainer_CORRIDOR", 6, ["Un giazaio in mezo al golfo! I sienziati no se lo spiega. Nane disi che xe perché el ga lassà la porta del congelador verta."]],
      [38, 53, "NPC 21", 4, ["Fazo la guardia ai iceberg. Fin desso nissun ga provà a robarli."], [:ICEHEAL, 3]],
      [30, 60, "trainer_SWIMMER_M", 4, ["El bagno? Go fato do minuti. Desso son qua che speto de sentirme de novo i pìe."]],
      [33, 35, "trainer_HIKER", 2, ["Su sti prati de giazo gira Pokémon che in tera ferma no te vedi mai. Meti in squadra un de Fogo o un de Lota."]],
      [25, 23, "trainer_TUBER2_M", 2, ["Go fato mi quel pupazo de neve! Lo go ciamà Tubo, perché el sta sempre fermo a vardar i altri."]]
    ],
    138 => [
      [20, 14, "trainer_CHANNELER", 2, ["Quatro lampade, quatro tombe. Prima de impizar, lezi quel che xe scrito su la piera.",
                                        "I morti xe pazienti, ma i ghe tien al'ordine."]],
      [8, 19, "NPC 10", 6, ["Mi son el becamorti. Lavor tranquilo: nissun se ga mai lamentà."]],
      [32, 20, "trainer_VECIA", 4, ["Vegno a portar i fiori a mio marì ogni domenica. Lu me ringrazia. La prima volta me son ciapada un spavento!"], [:REVIVE, 1]],
      [17, 32, "trainer_RUINMANIAC", 4, ["Go scavà tuta la note e go trovà una zuca. Po' la zuca me ga dito bonasera."]],
      [26, 20, "trainer_PSYCHIC_F", 2, ["Con un Pokémon Normal i spetri no te pol far gnente. Ma gnanca ti a lori!"]],
      [19, 17, "NPC 28", 2, ["Te son sicuro de esser rivà solo? No, disevo... perché drio de ti xe un."]]
    ],
    139 => [
      [33, 16, "trainer_BIKER", 2, ["Drento xe la lava. Quatro leve: ogni leva distuda do colade, ma se le iera za distudade la le impiza.",
                                    "Se te te confondi, vien fora e torna drento: el vulcan torna come prima."]],
      [8, 21, "NPC 09", 6, ["Cusino luganighe su la piera calda. Senza gas, senza boleta. Toni ne magna oto al giorno."], [:BURNHEAL, 3]],
      [26, 32, "trainer_HIKER", 4, ["El vulcan ruta ogni diese minuti. El ga magnà anca lu le luganighe."]],
      [25, 29, "trainer_CAMPER", 4, ["Go piantà la tenda qua perché iera caldin. Desso no go più la tenda."]],
      [26, 21, "trainer_SCIENTIST", 2, ["Con l'aqua e con la tera i Pokémon de Fogo xe a tera in un momento. Ma Toni lo sa: ocio al suo Charizard!"]],
      [20, 19, "NPC 19", 2, ["Vado in ongia: vol dir che vado de corsa. Qua no se cori per sport, se cori perché brusa per tera."]]
    ],
    140 => [
      [22, 23, "trainer_PSYCHIC_M", 2, ["Drento xe tute stanze serade e trotole per tera. Te monti su una e te rivi in un'altra stanza.",
                                        "Licia xe in quela de mezo, ma la strada no xe mai quela che par. Tien a mente de dove che te son passà."]],
      [13, 21, "NPC 14", 6, ["Son qua per far un giro. E un altro. E un altro."]],
      [27, 22, "trainer_JUGGLER", 4, ["Fazo girar oto piati in una volta. El nono el xe quel de mia mama, e quel lo go roto."], [:FULLHEAL, 2]],
      [24, 33, "trainer_LADY", 4, ["Savevo che te rivavi. Savevo anca che te me domandavi. E savevo che no gavevo gnente de dirte."]],
      [25, 24, "NPC 06", 2, ["Go magnà massa e po' go vardà la spiral. No sta far come mi."]],
      [19, 11, "trainer_GENTLEMAN", 2, ["Contro i Psichici ghe vol i Pokémon de tipo Buio, Spetro o Coleotero. Lo go leto ne la mia mente. E anca sul libreto."]]
    ],
    141 => [
      [20, 13, "trainer_BLACKBELT", 2, ["Prova de Pina: tre pesi su tre tapedi. Te li pol spinger ma no tirar: se te li meti in un canton, i resta là.",
                                        "Se te sbagli, tocheghe un peso e te pol rimeterli tuti a posto."]],
      [8, 25, "trainer_CRUSHGIRL", 6, ["Zento flessioni ogni matina. Pina ne fa dusento, e intanto la bevi el cafè."]],
      [33, 23, "trainer_CUEBALL", 4, ["El baston lo tegno per belezza. Mi fazo yoga."], [:XATTACK, 3]],
      [24, 35, "NPC 02", 4, ["De grande voio far el lotador! Mama disi che prima devo finir el minestron."]],
      [26, 22, "trainer_GAMBLER", 2, ["Sul ring no se scometi. ...Diese bori sul mulo novo. Ma no sta dirghelo a Pina."]],
      [19, 17, "NPC 13", 2, ["Ultima palestra, ah? Dopo de qua xe solo el Castel. Riposa ben, e fa la scorta al Market."]]
    ],
    # Centri Pokémon
    149 => [[3, 9, "NPC 11", 6, ["Qua xe cussì verde che me son indormenzada su la carega e me ga cressù una margherita in testa."]],
            [12, 7, "trainer_POKEMONBREEDER", 2, ["El Oddish de giorno dormi soto tera. Se te lo tiri su per le foie, el ziga come un disperà!"]]],
    150 => [[3, 9, "NPC 24", 6, ["Me son sentà un momento a caricar el telefonin. Desso son carico anca mi."]],
            [12, 7, "trainer_SUPERNERD", 2, ["El Magnemite xe atirà dal computer del Centro. Per quel ogni tanto el PC fa le bizze."]]],
    151 => [[3, 9, "trainer_SWIMMER_F", 6, ["No me movo de qua fin che no me torna el color nela facia."]],
            [12, 7, "NPC 20", 2, ["Qua i scalda con un Vulpix soto el banco. No xe vero, ma saria bel."]]],
    152 => [[3, 9, "NPC 21", 6, ["Speto el mio turno. Son qua del 1911."]],
            [12, 7, "trainer_POKEMANIAC", 2, ["L'infermiera disi che de note i Pokémon del Centro xe uno de più. E la matina uno de meno."]]],
    153 => [[3, 9, "trainer_BURGLAR", 6, ["Me son sentà sul divan. Iera quel fresco. Desso no xe più."]],
            [12, 7, "NPC 18", 2, ["Ogni sera el vulcan se impiza e noi vardemo. Xe meio dela television."]]],
    154 => [[3, 9, "NPC 16", 6, ["Son l'altra infermiera. O son sempre la stessa? Su sta isola no se sa mai."]],
            [12, 7, "trainer_BEAUTY", 2, ["El specio me ga dito che ogi vinzo. Ma no'l me ga dito cossa."]]],
    155 => [[3, 9, "trainer_TAMER", 6, ["Go mal de schena, de brazi, de gambe. Bel alenamento!"]],
            [12, 7, "NPC 23", 2, ["El Mankey de mio fradel ga roto tre porte. Co'l iera de bon umor."]]],
    # Market
    156 => [[13, 7, "NPC 08", 4, ["Go domandà un mazo de fiori. I me ga dà una Repel. Ma profumada."]]],
    157 => [[13, 7, "NPC 07", 4, ["Le pile le xe sempre finide. Su un'isola piena de corente!"]]],
    158 => [[13, 7, "NPC 27", 4, ["El reparto dei surgelai xe tuta l'isola."]]],
    159 => [[13, 7, "NPC 17", 4, ["El scontrin me xe rivà prima che pagassi. Qua xe tuto un fià strano."]]],
    160 => [[13, 7, "NPC 19", 4, ["El gelato? Se te lo compri qua, te lo bevi."]]],
    161 => [[13, 7, "NPC 22", 4, ["Son vignuda per el late e son andada via con una sfera de cristal. Come sempre."]]],
    162 => [[13, 7, "trainer_CRUSHGIRL", 4, ["I sachi de patate qua se compra a peso. E dopo te li porti a casa de corsa."]]]
  }

  # Quel che te disi el guardian al'entrada dele palestre
  GUARDIANI = {
    142 => ["Benvignù dala compagnia BELLEZZE NATURALI, tipo Erba. Nives xe in fondo al labirinto.",
            "Do siepi in fior te sera la strada. Trova i do fiori sechi e bagnili!"],
    143 => ["Benvignù dala compagnia LAMPO, tipo Eletro. Marieta te speta drio de do bariere.",
            "Per la prima, zerca i do interutori sconti nei quadri. Per la seconda xe una leva."],
    144 => ["Benvignù dala compagnia BRIVIDO, tipo Giazo. Nane xe in fondo, dopo le do piste.",
            "Sul giazo se va driti fin che no se sbati. Pensighe prima de partir!"],
    145 => ["Benvignù dala compagnia MANDRIOI, tipo Spetro. Gigi xe drio dei spiriti.",
            "I spiriti te lassa passar solo se te impizi le quatro lampade nel ordine giusto. Lezi el cartel."],
    146 => ["Benvignù dala compagnia ONGIA, tipo Fogo. Toni xe de là dela lava.",
            "Ogni leva cambia do colade: quele impizade se distuda, quele distudade se impiza."],
    147 => ["Benvignù dala compagnia TROTTOLA, tipo Psico. Licia xe ne la stanza de mezo.",
            "Monta su le trotole per cambiar stanza. Se te te perdi, prova de n'altra parte."],
    148 => ["Benvignù dala compagnia BULLI E PUPE, tipo Lota. Pina xe l'ultima, e la più dura.",
            "Per el porton ghe vol i tre pesi sui tre tapedi. Spinzi, ma no in canton!"]
  }

  TOMBE = ["Qua dormi la SIORA CATINA, nata nel 1874. \"La ga sempre dito la sua.\"",
           "Qua dormi BEPI DELA GROTA, nato nel 1791. \"Torno subito.\"",
           "Qua dormi NONA UCIA, nata nel 1912. \"Ve gavevo dito che stavo mal.\"",
           "Qua dormi CAPITAN ZORZI, nato nel 1650. \"El mar me conosseva.\""]
  ORDINE_LAMPADE = [3, 1, 0, 2]   # dal più vecio al più giovine

  module_function

  def isola(map_id);     return numero(map_id, PRIMA_ISOLA); end
  def palestra(map_id);  return numero(map_id, PRIMA_PALESTRA); end
  def centro(map_id);    return numero(map_id, PRIMO_CENTRO); end
  def mercato(map_id);   return numero(map_id, PRIMO_MARKET); end

  def numero(map_id, prima)
    n = map_id - prima
    return (0...ISOLE.length).include?(n) ? n : nil
  end

  #-----------------------------------------------------------------------------
  # El Delfin Verde
  #-----------------------------------------------------------------------------
  def verte
    return [MuiaStoria.medaje, ISOLE.length].min.clamp(0, ISOLE.length)
  end

  def vista?(n)
    return $game_self_switches[[PRIMA_ISOLA + n, 1801, "A"]] || MuiaStoria.medaje > n + 1
  end

  # Quel che la storia vol che te fazi prima de andar su un'isola nova (o nil)
  def fermo
    return nil if !MuiaStoria.respond_to?(:indizio_storia)
    indizio = MuiaStoria.indizio_storia
    return indizio if indizio
    # con 6 bolli el capitolo dele bande se verzi solo dopo la lota con Tubo
    return nil if MuiaStoria.medaje != 6 || MuiaStoria.scena_fata?(:bande) || MuiaStoria.sindaco_batù?
    return "Tubo gira in Via Roma col capuz. Fa' un giro là, prima."
  end

  def scegli_isola
    isole = (0...verte).to_a
    nova = isole.last
    motivo = (nova && !vista?(nova)) ? fermo : nil
    nomi = isole.map { |n| _INTL(ISOLE[n][0]) }
    nomi.push(_INTL("Resto qua"))
    scelta = pbMessage(_INTL("CONTROLOR: Su che isola te porto?"), nomi, nomi.length, nil, motivo ? 0 : nova)
    return if scelta < 0 || scelta >= isole.length
    if motivo && scelta == nova
      MuiaStoria.dì("CONTROLOR", _INTL("Là desso no se pol andar. Prima te ga de far una roba a Muia."))
      pbMessage(_INTL("{1}", motivo)) if motivo.is_a?(String)
      return
    end
    va(scelta)
  end

  def va(n)
    _nome, rivo, _capo = ISOLE[n]
    MuiaStoria.dì("CONTROLOR", _INTL("Monta su, mulo. E no sta spenzolarte!"))
    traversa(PRIMA_ISOLA + n, rivo[0], rivo[1], 8)
    $game_self_switches[[PRIMA_ISOLA + n, 1801, "A"]] = true
  end

  def traversa(map_id, x, y, dir)
    pbSEPlay("Elevator moving", 70, 80) rescue nil
    MuiaStoria.trasferisci(map_id, x, y, dir, false)
  end

  def controlor_isola
    MuiaStoria.dì("CONTROLOR", _INTL("Son qua che te speto, no sta preocuparte. Se torna a Muia?"))
    if pbConfirmMessage(_INTL("Te vol tornar al Molo dei Bersaglieri?"))
      traversa(*MOLO)
    else
      MuiaStoria.dì("CONTROLOR", _INTL("Fa con comodo. Mi intanto pesco."))
    end
  end

  #-----------------------------------------------------------------------------
  # Gente, Centri e Market
  #-----------------------------------------------------------------------------
  def parla(i)
    map_id = MuiaPersonagi.mapa_vera
    _x, _y, _gfx, _dir, frasi, regalo = GENTE[map_id][i]
    evento = pbMapInterpreter&.get_self
    chiave = [map_id, 1810 + i, "A"]
    MuiaStoria.gira_verso_zogador(evento) if evento
    if regalo && $game_self_switches[chiave]
      pbMessage(_INTL("{1}", _INTL(frasi[0])))
      return
    end
    frasi.each { |f| pbMessage(_INTL("{1}", _INTL(f))) }
    return if !regalo || !GameData::Item.exists?(regalo[0])
    pbMessage(_INTL("Ciol, questo te vignerà ben.")) if frasi.length == 1
    $game_self_switches[chiave] = true if pbReceiveItem(regalo[0], regalo[1])
  end

  def cartel
    pbMessage(_INTL("{1}", _INTL(CARTEI[MuiaPersonagi.mapa_vera][2])))
  end

  def infermiera
    MuiaStoria.dì("INFERMIERA", _INTL("Benvignù al Centro Pokémon!"))
    if !pbConfirmMessage(_INTL("Te vol che ghe demo una curada ai tui Pokémon?"))
      MuiaStoria.dì("INFERMIERA", _INTL("Va ben. Torna co te vol!"))
      return
    end
    pbSetPokemonCenter   # se te perdi, te torni qua
    $player.heal_party
    pbMEPlay("Pkmn healing")
    pbWait(1.8)
    MuiaStoria.dì("INFERMIERA", _INTL("Ecco fato, i xe come novi. In boca al lupo!"))
  end

  def venditor
    MuiaStoria.dì("VENDITOR", _INTL("Bondì! Tuta roba bona, vignuda col Delfin Verde."))
    pbPokemonMart(MuiaMondo.roba(:grande) + (PIETRE[MuiaPersonagi.mapa_vera] || []))
  end

  #-----------------------------------------------------------------------------
  # Palestre: robe comuni
  #-----------------------------------------------------------------------------
  def dati
    return PALESTRE[MuiaPersonagi.mapa_vera]
  end

  def stato(id, map_id = $game_map.map_id)
    return $game_self_switches[[map_id, id, "A"]] ? true : false
  end

  def cambia(id, valor, map_id = $game_map.map_id)
    $game_self_switches[[map_id, id, "A"]] = valor
    $game_map.need_refresh = true
  end

  def verzi(id, frase)
    pbSEPlay("Door slide") rescue nil
    cambia(id, true)
    pbMessage(_INTL("{1}", frase))
  end

  def guardian
    if MuiaStoria.medaje > dati[:bolli]
      MuiaStoria.dì("GUARDIAN", _INTL("Te ga za vinto qua, campion! El Delfin Verde te speta al molo."))
      return
    end
    GUARDIANI[MuiaPersonagi.mapa_vera].each { |f| MuiaStoria.dì("GUARDIAN", _INTL(f)) }
  end

  def cartel_palestra
    case MuiaPersonagi.mapa_vera
    when 145
      pbMessage(_INTL("Sul cartel xe scrito: \"I mandrioi vol la luce uno ala volta, dal più vecio al più giovine.\""))
    when 146
      pbMessage(_INTL("Sul cartel xe scrito: \"OGNI LEVA CAMBIA DO COLADE. LA DIREZION NO PAGA LE SCARPE BRUSADE.\""))
    when 148
      pbMessage(_INTL("Sul cartel xe scrito: \"TRE PESI SUI TRE TAPEDI ROSSI E EL PORTON SE VERZI. Se te sbagli, tocheghe un peso per rimeterli a posto.\""))
    end
  end

  #--- Bellezze Naturali: i fiori de bagnar ------------------------------------
  def fior(i)
    if stato(1840 + i)
      pbMessage(_INTL("El fior xe tuto contento."))
      return
    end
    pbMessage(_INTL("Un fior tuto seco. Rente xe un spinafior pien de aqua."))
    return if !pbConfirmMessage(_INTL("Te vol bagnarlo?"))
    pbSEPlay("Water berry plant") rescue nil
    cambia(1840 + i, true)
    pbWait(0.8)
    verzi(1850 + i, _INTL("El fior se verzi... e una siepe se tira de parte!"))
  end

  #--- Lampo: i interutori sconti ----------------------------------------------
  def meti_quadri
    quadri = dati[:quadri]
    @primo = rand(quadri.length)
    x, y = quadri[@primo]
    rente = quadri.each_index.select { |i| i != @primo && (quadri[i][0] - x).abs + (quadri[i][1] - y).abs <= 4 }
    @secondo = rente.sample
    @trovà = false
  end

  def quadro(i)
    if stato(1850)
      pbMessage(_INTL("Un quadro eletrico. La bariera xe za distudada."))
      return
    end
    meti_quadri if @primo.nil?
    if !@trovà
      if i == @primo
        @trovà = true
        pbSEPlay("GUI sel decision") rescue nil
        cambia(1860 + i, true)
        pbMessage(_INTL("Clic! Soto el sportel iera un interutor. El secondo dovessi esser là rente..."))
      else
        pbMessage(_INTL("Drento xe solo fili, polvere e un panin vecio."))
      end
    elsif i == @primo
      pbMessage(_INTL("Questo xe za impizà. Zerca el secondo, qua rente."))
    elsif i == @secondo
      cambia(1860 + i, true)
      verzi(1850, _INTL("Clic! Anca el secondo! La prima bariera se distuda!"))
    else
      pbSEPlay("GUI sel buzzer") rescue nil
      dati[:quadri].each_index { |k| cambia(1860 + k, false) }
      meti_quadri
      pbMessage(_INTL("Bzzz! Sbaglià. Se senti un clac: i interutori ga cambià posto!"))
    end
  end

  def leva_lampo
    if stato(1840)
      pbMessage(_INTL("La leva xe za zo."))
      return
    end
    cambia(1840, true)
    verzi(1851, _INTL("Te tiri zo la leva. La seconda bariera se distuda!"))
  end

  #--- Mandrioi: le lampade ----------------------------------------------------
  def tomba(i)
    pbMessage(_INTL("{1}", _INTL(TOMBE[i])))
  end

  def lampada(i)
    if stato(1840 + i)
      pbMessage(_INTL("La lampada xe za impizada."))
      return
    end
    return if !pbConfirmMessage(_INTL("Una lampada distudada. Te vol impizarla?"))
    impizade = (0..3).count { |k| stato(1840 + k) }
    if ORDINE_LAMPADE[impizade] != i
      pbSEPlay("GUI sel buzzer") rescue nil
      (0..3).each { |k| cambia(1840 + k, false) }
      pbMessage(_INTL("Un sofio giazà distuda tute le lampade. Una vose disi: \"No xe el suo turno...\""))
      return
    end
    pbSEPlay("GUI sel decision") rescue nil
    cambia(1840 + i, true)
    if impizade == 3
      verzi(1850, _INTL("Le quatro lampade fa ciaro. I spiriti se inchina e i sparissi."))
    else
      pbMessage(_INTL("La lampada se impiza. Una vose sussura: \"Bravo...\""))
    end
  end

  #--- Ongia: le colade --------------------------------------------------------
  # interutor "A" de una colada = la xe distudada
  def colada_id(colada, i)
    return 1860 + colada * 12 + i
  end

  def leva_lava(i)
    pbSEPlay("Mining iron") rescue nil
    cambia(1840 + i, !stato(1840 + i))
    dati[:leve][i][2].each do |c|
      dati[:colade][c].each_index { |k| cambia(colada_id(c, k), !stato(colada_id(c, k))) }
    end
    pbWait(0.3)
    pbMessage(_INTL("Clac! Se senti la lava che se movi..."))
  end

  def meti_lava(map_id)
    d = PALESTRE[map_id]
    4.times { |i| cambia(1840 + i, false, map_id) }
    d[:colade].each_with_index do |caselle, c|
      caselle.each_index { |k| cambia(colada_id(c, k), !d[:impizade].include?(c), map_id) }
    end
  end

  #--- Trottola: le trotole ----------------------------------------------------
  def trotola(i)
    _x, _y, tx, ty = dati[:trotole][i]
    pbSEPlay("Player jump") rescue nil
    [4, 8, 6, 2].each do |d|
      $game_player.direction = d
      pbWait(0.05)
    end
    MuiaStoria.trasferisci($game_map.map_id, tx, ty, 2, false)
  end

  #--- Bulli e Pupe: i pesi ----------------------------------------------------
  def peso(id)
    evento = $game_map.events[id]
    return if !evento
    if Input.trigger?(Input::USE)
      if stato(1850)
        pbMessage(_INTL("Un peso de zento chili. El sta ben dove che'l xe."))
      elsif pbConfirmMessage(_INTL("Te vol rimeter tuti i pesi al suo posto?"))
        pbFadeOutIn { rimeti_pesi }
      end
      return
    end
    return if stato(1850)
    dir = $game_player.direction
    nx = evento.x + (dir == 6 ? 1 : dir == 4 ? -1 : 0)
    ny = evento.y + (dir == 2 ? 1 : dir == 8 ? -1 : 0)
    x0, y0, x1, y1 = dati[:spazio]
    return if !nx.between?(x0, x1) || !ny.between?(y0, y1)
    return if !evento.can_move_in_direction?(dir)
    pbSEPlay("Strength push") rescue nil
    MuiaStoria.passi(evento, { 2 => PBMoveRoute::DOWN, 4 => PBMoveRoute::LEFT,
                               6 => PBMoveRoute::RIGHT, 8 => PBMoveRoute::UP }[dir])
    MuiaStoria.aspetta(evento)
    pesi = dati[:pesi].each_index.map { |i| $game_map.events[1840 + i] }
    return if !dati[:tapedi].all? { |x, y| pesi.any? { |p| p && p.x == x && p.y == y } }
    verzi(1850, _INTL("I tre pesi xe a posto. El porton se verzi!"))
  end

  def rimeti_pesi
    # dove che i nassi, anca se qualchedun li ga spostai col editor
    posti = dati[:pesi].each_index.filter_map do |i|
      evento = $game_map.events[1840 + i]
      nassi = evento&.instance_variable_get(:@event)
      next if !nassi
      evento.moveto(nassi.x, nassi.y)
      [nassi.x, nassi.y]
    end
    # el zogador podessi esser proprio su una de quele casele
    $game_player.moveto(10, dati[:spazio][3]) if posti.include?([$game_player.x, $game_player.y])
  end

  #-----------------------------------------------------------------------------
  # Eventi
  #-----------------------------------------------------------------------------
  def metti(map, id, pos, pagine, nome)
    MuiaStoria.metti(map, MuiaStoria.evento(id, pos[0], pos[1], pagine, nome))
  end

  def zonta(map_id, map)
    if (n = isola(map_id))
      metti(map, 1802, ISOLE[n][2], [{ gfx: "trainer_SAILOR", dir: 4, cmd: "MuiaIsole.controlor_isola" }], "Controlor del Delfin Verde")
      metti(map, 1803, CARTEI[map_id], [{ cmd: "MuiaIsole.cartel" }], "Cartel del'isola")
    elsif centro(map_id)
      metti(map, 1804, [7, 3], [{ gfx: "NPC 16", cmd: "MuiaIsole.infermiera" }], "Infermiera")
      metti(map, 1805, [13, 3], [{ cmd: "pbPokeCenterPC" }], "PC")
    elsif mercato(map_id)
      metti(map, 1804, [2, 4], [{ gfx: "NPC 15", cmd: "MuiaIsole.venditor" }], "Venditor")
    end
    (GENTE[map_id] || []).each_with_index do |(x, y, gfx, dir), i|
      metti(map, 1810 + i, [x, y], [{ gfx: gfx, dir: dir, cmd: "MuiaIsole.parla(#{i})" }], "Gente del'isola")
    end
    zonta_palestra(map_id, map) if PALESTRE[map_id]
  end

  def zonta_palestra(map_id, map)
    d = PALESTRE[map_id]
    metti(map, 1804, d[:guardian], [{ gfx: "NPC 15", cmd: "MuiaIsole.guardian" }], "Guardian dela palestra")
    metti(map, 1805, d[:cartel], [{ gfx: "Isole_cartel", cmd: "MuiaIsole.cartel_palestra" }], "Cartel dela palestra") if d[:cartel]
    via = { self: "A", through: true }
    (d[:fiori] || []).each_with_index do |p, i|
      metti(map, 1840 + i, p, [{ gfx: "Isole_fior", dir: 2, fix: true, cmd: "MuiaIsole.fior(#{i})" },
                               { gfx: "Isole_fior", dir: 4, fix: true, self: "A", cmd: "MuiaIsole.fior(#{i})" }], "Fior de bagnar")
    end
    (d[:siepi] || []).each_with_index do |p, i|
      metti(map, 1850 + i, p, [{ gfx: "Isole_siepe", fix: true }, via], "Siepe in fior")
    end
    (d[:quadri] || []).each_with_index do |p, i|
      metti(map, 1860 + i, p, [{ gfx: "Isole_quadro", dir: 2, fix: true, cmd: "MuiaIsole.quadro(#{i})" },
                               { gfx: "Isole_quadro", dir: 4, fix: true, self: "A", cmd: "MuiaIsole.quadro(#{i})" }], "Quadro eletrico")
    end
    if d[:leva]
      metti(map, 1840, d[:leva], [{ gfx: "Isole_leva", dir: 2, fix: true, cmd: "MuiaIsole.leva_lampo" },
                                  { gfx: "Isole_leva", dir: 4, fix: true, self: "A", cmd: "MuiaIsole.leva_lampo" }], "Leva")
    end
    (d[:cancei] || []).each_with_index do |p, i|
      metti(map, 1850 + i, p, [{ gfx: "Isole_corente", fix: true, step: true }, via], "Bariera de corente")
    end
    (d[:lampade] || []).each_with_index do |p, i|
      metti(map, 1840 + i, p, [{ gfx: "Isole_lampada", dir: 2, fix: true, cmd: "MuiaIsole.lampada(#{i})" },
                               { gfx: "Isole_lampada", dir: 4, fix: true, step: true, self: "A", cmd: "MuiaIsole.lampada(#{i})" }], "Lampada")
      metti(map, 1845 + i, d[:tombe][i], [{ gfx: "Isole_tomba", fix: true, cmd: "MuiaIsole.tomba(#{i})" }], "Tomba")
    end
    metti(map, 1850, d[:spirti], [{ gfx: "Isole_spirti", fix: true, step: true }, via], "Spiriti") if d[:spirti]
    (d[:leve] || []).each_with_index do |p, i|
      metti(map, 1840 + i, p, [{ gfx: "Isole_leva", dir: 2, fix: true, cmd: "MuiaIsole.leva_lava(#{i})" },
                               { gfx: "Isole_leva", dir: 4, fix: true, self: "A", cmd: "MuiaIsole.leva_lava(#{i})" }], "Leva dela lava")
    end
    (d[:colade] || []).each_with_index do |caselle, c|
      caselle.each_with_index do |p, k|
        metti(map, colada_id(c, k), p, [{ gfx: "Isole_lava", fix: true, step: true }, via], "Colada de lava")
      end
    end
    (d[:trotole] || []).each_with_index do |p, i|
      metti(map, 1840 + i, p, [{ trig: 1, through: true, cmd: "MuiaIsole.trotola(#{i})" }], "Trotola")
    end
    (d[:pesi] || []).each_with_index do |p, i|
      metti(map, 1840 + i, p, [{ gfx: "Isole_peso", fix: true, trig: 1, cmd: "MuiaIsole.peso(#{1840 + i})" }], "Peso")
    end
    metti(map, 1850, d[:porton], [{ gfx: "Isole_porton", fix: true }, via], "Porton") if d[:porton]
  end

  # Co te entri in palestra i enigmi no ancora risolti torna come al'inizio
  def entrà(map_id)
    case map_id
    when 143
      if !stato(1850)
        15.times { |k| cambia(1860 + k, false) }
        meti_quadri
      end
    when 145
      4.times { |k| cambia(1840 + k, false) } if !stato(1850)
    when 146
      meti_lava(map_id)
    end
  end

  # I capipalestra no gira più per Muia: i te speta su le isole
  IN_GIRO = { 96 => [3], 83 => [3], 78 => [1], 85 => [5], 86 => [3], 76 => [15], 115 => (4..10).to_a }

  def cava_veci(map_id, map)
    (IN_GIRO[map_id] || []).each do |id|
      map.events.delete(id) if map.events[id] && map.events[id].name[/capopal|nives|marieta|nane|gigi|toni|licia|pina/i]
    end
  end

  # Guardian dela Palestra Pacco: dopo Bepi el te manda al molo
  def guardian_pacco
    if MuiaStoria.medaje >= 8
      MuiaStoria.dì("GUARDIAN", _INTL("Te ga tuti e oto i bolli! Desso el Castel de Muia te speta."))
      return
    end
    MuiaStoria.dì("GUARDIAN", _INTL("Bepi te lo ga za batù. I altri capipalestra i se ga trasferì su le isole, ognidun con la sua compagnia."))
    MuiaStoria.dì("GUARDIAN", _INTL("Va' al Molo dei Bersaglieri e parla col controlor del Delfin Verde: el te porta su {1}.",
                                    _INTL(ISOLE[[MuiaStoria.medaje, 7].min - 1][0].sub("Isola", "l'Isola"))))
  end

  def guardian_novo(map)
    ev = map.events[2]
    return if !ev || !ev.name[/guardian/i] || ev.pages.length < 2
    ev.pages = [ev.pages[0], MuiaStoria.pagina(gfx: ev.pages[0].graphic.character_name, var: [28, 1], cmd: "MuiaIsole.guardian_pacco")]
  end
end

EventHandlers.add(:on_game_map_setup, :muia_isole,
  proc { |map_id, map, _tileset|
    MuiaIsole.cava_veci(map_id, map)
    MuiaIsole.guardian_novo(map) if map_id == 115
    MuiaIsole.zonta(map_id, map)
  }
)

EventHandlers.add(:on_enter_map, :muia_isole,
  proc { |vecia|
    MuiaIsole.entrà($game_map.map_id) if vecia != $game_map.map_id
  }
)
