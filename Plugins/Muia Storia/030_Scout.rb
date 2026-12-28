#===============================================================================
# Muia - Storia: i scout del Ricreatorio (mapa 94)
#
# Ucra, Josef e i scout in cercio xe eventi dela mapa (fati de Man): qua se
# ghe zonta solo cossa che nassi dopo. Col primo bollo, se te disi de sì a un
# dei do, lori ziga "SPARÌ!" e i 21 scout se scondi per tuta Muia. Ognun vedi
# solo la casela davanti ("Trainer(1)"): se te ghe passi davanti parti la lota.
#   7 trovai, 14 trovai e tuti e 21: premio de Ucra. In fondo la lota finale
#   contro Ucra e Josef insieme; dopo i scout torna in cercio.
#
# I posti xe tuti cantoni con una sola entrada: nissun sera la strada.
#===============================================================================
module MuiaStoria
  MAPA_RICREATORIO = 94
  SW_SCOUT         = 91   # i scout xe sconti in giro (se distuda co te ga finì)
  SW_SCOUT_FINE    = 92   # zogo finì, Ucra e Josef batui
  EV_UCRA          = 3
  EV_JOSEF         = 4

  # [ID, mapa, x, y, direzion, tipo, nome, squadra, indizio, frase prima, frase dopo]
  SCOUT = [
    [1601,  94, 30,  1, 2, :CAMPER,    "Pierin",   [:ZIGZAGOON],
     "Un xe cussì pigro che nol xe gnanca andà fora del Ricreatorio.",
     "Ma come?! Son sconto a diese metri del campo! Nissun varda mai vizin!", "Uffa. La prossima volta vado fin in Carso."],
    [1602,  42, 25, 22, 2, :PICNICKER, "Marta",    [:PICHU],
     "Una la se ga infilà in te una cale vizin al Comun.",
     "Ssst! Se el sindaco me trova qua, el fa un'ordinanza contro i scout!", "Va ben, vado. Ma ti no te me ga visto."],
    [1603,  76,  2, 12, 6, :CAMPER,    "Gianni",   [:POOCHYENA],
     "Un xe al Mandracchio, tacà al muro dele case.",
     "Son una statua. Le statue no parla. ...Orpo, go parlà!", "Dovevo studiar de più de statua."],
    [1604,  48,  6, 17, 4, :PICNICKER, "Irene",    [:KRABBY, :WINGULL],
     "Una la ga trovà un casoto vizin ai scoi, sul molo.",
     "Drio 'sto casoto no me trovava gnanca mia mama!", "Mia mama me gavessi trovà. La ga un radar."],
    [1605,  79,  4, 36, 8, :CAMPER,    "Tomaso",   [:SHELLOS],
     "Un xe al Circolo dela Vela, in riva, dove che xe i pontili.",
     "Fermo! Se te me fa cascar in mar te me paghi le scarpe!", "Le scarpe xe sute. L'onor xe bagnà."],
    [1606,  77,  9, 20, 6, :CAMPER,    "Alessio",  [:HORSEA, :STARYU],
     "Un ga caminà su un pontil fin che xe finì el pontil.",
     "In fondo al pontil no vien mai nissun! Cossa te fa qua?", "Desso me toca far tuto el pontil indrio."],
    [1607, 128,  0, 37, 6, :PICNICKER, "Caterina", [:MARILL, :PSYDUCK],
     "Una xe rivada fin al Lungomare Venezia, in te la piazeta in riva al mar. A pie no se ghe riva: ghe vol el Surf.",
     "Go nodà un'ora per sconderme qua! No xe giusto!", "Un'ora per rivar e un'ora per tornar. Son ancora tuta bagnada."],
    [1608,  81, 17,  1, 8, :CAMPER,    "Erik",     [:GEODUDE],
     "Un se ga rampigà sora i sassi de Caliterna.",
     "Mi de qua sora vedo tuto! Ti no te... ah. Te son drio de mi.", "Vardavo de l'altra parte."],
    [1609,  97,  8, 22, 2, :PICNICKER, "Linda",    [:ODDISH, :SEWADDLE],
     "Una la xe nel verde de Via D'Annunzio, in mezo ai cespi.",
     "Son un cespo! Un cespo col fazoleto al colo!", "Iera el fazoleto, vero? Lo savevo."],
    [1610, 106, 17, 32, 4, :CAMPER,    "Denis",    [:CATERPIE, :PINECO],
     "Un xe in Viale, soto un albero grando vizin ala casa zala.",
     "Stavo contando le formighe. Son rivà a quatrozento e do!", "Ecco, desso go perso el conto."],
    [1611, 107, 15, 18, 6, :PICNICKER, "Sofia",    [:SKITTY],
     "Una la xe in San Giovanni, drio de una casa col teto blu.",
     "Te ga trovà mi, ma no te troverà mai mio fradel. El xe in alto. Orpo.", "No go dito niente. Niente de niente."],
    [1612,  96,  3,  4, 8, :CAMPER,    "Matija",   [:SENTRET, :LEDYBA],
     "Un xe ai Giardinetti, tra i alberi e i copi.",
     "Dobar dan! Mi son de Capodistria e nissun conossi 'sto posto meio de mi!", "Hvala, te son bravo. Vien a trovarme."],
    [1613,  95, 15, 21, 6, :PICNICKER, "Giada",    [:CHERUBI],
     "Una la xe al Parco giochi, drio dela siepe.",
     "Gavevo portà anche la merenda, per restar qua fin a Pasqua!", "Vol dir che la merenda la magno desso."],
    [1614,  99,  6, 16, 4, :CAMPER,    "Andrea",   [:HOOTHOOT, :SPINARAK],
     "Un xe soto un albero enorme in San Giovanni.",
     "Zito! Son drio far amicizia con un Hoothoot. El me ga dito 'uh'.", "Uh. Vol dir 'go perso' in Hoothoot."],
    [1615, 101,  4,  3, 4, :PICNICKER, "Nicole",   [:LOTAD, :WOOPER],
     "Una la sta al fresco dela fontana, vizin al market.",
     "Vado a cior una bibita e torno... ah no, te me ga za trovà.", "Almeno la bibita me la compro."],
    [1616, 105,  3,  7, 4, :CAMPER,    "Samuel",   [:SUNKERN, :SEEDOT],
     "Un xe in te i orti de Via Mazzarei.",
     "Son qua tra i radici. El paron del orto pensa che son un spaventapasseri.", "Do ore fermo cussì. Gnanca un passero."],
    [1617, 102, 27,  5, 8, :PICNICKER, "Vanessa",  [:MUNCHLAX],
     "Una la ga sentì odor de persuto in Piazzale Foschiatti.",
     "No son sconta, son in osmiza! Cioè... sì, son sconta. In osmiza.", "Un altro toco de persuto e vado."],
    [1618, 130,  4, 25, 6, :CAMPER,    "Lorenzo",  [:VOLTORB],
     "Un xe in Largo Caduti, dove che xe i coni dei lavori.",
     "Go messo i coni per far finta che ghe xe un cantier! Furbo, ah?", "I coni li lasso. Nissun se nacorzi."],
    [1619,  87,  4,  7, 8, :PICNICKER, "Elena",    [:MEOWTH],
     "Una la xe in Cul de Nave, vizinissima a casa tua.",
     "Tua mama me ga portà anche el te coi biscoti! La xe un amor!", "I biscoti iera boni. La lota meno."],
    [1620,  92, 34,  1, 6, :CAMPER,    "Kristian", [:SHROOMISH, :NINCADA],
     "Un xe sora Via Roma, tacà al muro in mezo al verde.",
     "Alt! Parola d'ordine! ...No la so gnanca mi, la go dismentigada.", "La parola d'ordine iera 'jota'. Me xe tornada desso."],
    [1621, 129,  0, 35, 8, :PICNICKER, "Aurora",   [:EEVEE],
     "La più brava de tuti la xe andada su, a Muggia Vecia.",
     "Do bolli te servi solo per rivar fin qua! Son la regina del sconderse!", "La regina te saluda. Che fadiga tornar zo, desso."]
  ]

  PREMI_SCOUT = { 7 => [:GREATBALL, 5], 14 => [:RARECANDY, 3], 21 => [:LUCKYEGG, 1] }

  def self.scout_batù?(d)
    return $game_self_switches[[d[1], d[0], "A"]] ? true : false
  end

  def self.scout_trovai
    return SCOUT.count { |d| scout_batù?(d) }
  end

  def self.zonta_scout(map_id, map)
    if map_id == MAPA_RICREATORIO
      # Cercio svodo co i scout xe in giro
      map.events.each_value do |ev|
        ev.pages.push(pagina({ sw: SW_SCOUT, through: true })) if ev.name.to_s.start_with?("Scout_")
      end
      { EV_UCRA => :ucra, EV_JOSEF => :josef }.each do |id, chi|
        ev = map.events[id]
        next if !ev
        # le so frasi resta quele dela mapa: qua se zonta solo el comando in fondo
        prima = ev.pages[0]
        fin = prima.list.pop
        prima.list.push(RPG::EventCommand.new(355, 0, ["MuiaStoria.scout_invito(:#{chi})"]), fin)
        gfx = { gfx: prima.graphic.character_name, dir: prima.graphic.direction }
        ev.pages.push(pagina(gfx.merge(sw: SW_SCOUT, cmd: "MuiaStoria.scout_conto(:#{chi})")))
        ev.pages.push(pagina(gfx.merge(sw: SW_SCOUT_FINE, cmd: "MuiaStoria.scout_fin(:#{chi})")))
      end
    end
    SCOUT.each do |id, m, x, y, dir, tipo, nome|
      next if m != map_id
      metti(map, evento(id, x, y, [
        { through: true },
        { sw: SW_SCOUT, gfx: "trainer_#{tipo}", dir: dir, trig: 2, cmd: "MuiaStoria.scout_lota(#{id})" },
        { self: "A", through: true }
      ], "Scout #{nome} Trainer(1)"))
    end
  end

  def self.nome_scout(chi)
    return chi == :ucra ? "UCRA" : "JOSEF"
  end

  #-----------------------------------------------------------------------------
  # "Te vol zogar con noi?"
  #-----------------------------------------------------------------------------
  def self.scout_invito(chi)
    nome = nome_scout(chi)
    if trama < 7 || medaje < 1
      dì(nome, _INTL("Ah, ma no te ga gnanca un bollo sul Libreto! Bati Bepi dela Bora e dopo torna: cussì xe più bel."))
      return
    end
    dì(nome, _INTL("Se zoga a sconderse. Lori xe in {1}, ti te son un. Muia xe tuta bona: cali, moli, osmize...", SCOUT.length))
    dì(nome, _INTL("Se te ghe passi propio davanti, i te vedi e i te sfida. Chi vien trovà e perdi, torna a casa a far merenda."))
    if !pbConfirmMessage(_INTL("Te zoghi con lori?"))
      dì(nome, _INTL("Come te vol. Alora femo un altro giro de canzoni. Se te cambi idea semo qua."))
      return
    end
    altro = (chi == :ucra) ? "JOSEF" : "UCRA"
    dì(nome, _INTL("Muli! Orece! El foresto zoga!"))
    dì(altro, _INTL("Un... do... tre..."))
    pbSEPlay("Exclaim") rescue nil
    dì(nome, _INTL("SPARÌ!!!"))
    scout_scampa
    $game_switches[SW_SCOUT] = true
    aggiorna
    pbWait(0.4)
    dì(altro, _INTL("...Orpo, che svelti. Doman i ghe manca tuti a scola, me sa."))
    dì(nome, _INTL("Bon, tocca a ti. Ogni tanto vien qua, che te conto quanti che te ga trovà e te dago una drita."))
  end

  # Tuti via de corsa, ognun lontan del centro del cercio
  def self.scout_scampa
    muli = $game_map.events.values.select { |e| e.name.to_s.start_with?("Scout_") }
    cx = muli.sum { |e| e.x } / [muli.length, 1].max
    cy = muli.sum { |e| e.y } / [muli.length, 1].max
    muli.each do |e|
      oriz = (e.x < cx) ? PBMoveRoute::LEFT : PBMoveRoute::RIGHT
      vert = (e.y < cy) ? PBMoveRoute::UP : PBMoveRoute::DOWN
      passi_fuga = Array.new(8) { rand(3) == 0 ? vert : oriz }
      pbMoveRoute(e, [PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 5] + passi_fuga + [PBMoveRoute::OPACITY, 0])
    end
    pbSEPlay("Player jump") rescue nil
    aspetta(muli)
  end

  #-----------------------------------------------------------------------------
  # Un scout trovà
  #-----------------------------------------------------------------------------
  def self.scout_lota(id)
    d = SCOUT.find { |s| s[0] == id }
    return if !d || scout_batù?(d)
    _id, _m, _x, _y, _dir, tipo, nome, squadra, _indizio, prima, dopo = d
    evento_scout = ev(id)
    pbNoticePlayer(evento_scout) if evento_scout
    dì(nome.upcase, _INTL(prima))
    alenador = NPCTrainer.new(nome, tipo)
    # un fià più deboli dei alenadori de strada: i xe fioi, e i xe in tanti
    squadra.each do |sp|
      alenador.party.push(fa_pokemon(sp, livel_max - 2 - rand(4), alenador))
    end
    alenador.lose_text = _INTL(dopo)
    # sempre un contro un, anca se vizin ghe xe un altro che te varda
    return if TrainerBattle.start_core(alenador) != 1
    trovai = scout_trovai + 1
    if trovai < SCOUT.length
      pbMessage(_INTL("{1} torna a casa a far merenda. Scout trovai: {2} su {3}!", nome, trovai, SCOUT.length))
    else
      pbMessage(_INTL("{1} iera l'ultimo! Scout trovai: {2} su {3}! Va' de Ucra e Josef al Ricreatorio!", nome, trovai, SCOUT.length))
    end
    pbFadeOutIn do
      $game_self_switches[[$game_map.map_id, id, "A"]] = true
      $game_map.need_refresh = true
    end
  end

  #-----------------------------------------------------------------------------
  # Ucra e Josef intanto che se zoga
  #-----------------------------------------------------------------------------
  def self.scout_conto(chi)
    nome = nome_scout(chi)
    trovai = scout_trovai
    scout_premi(nome, trovai)
    if trovai >= SCOUT.length
      scout_finale(chi)
      return
    end
    dì(nome, _INTL("Te ghe ne ga trovà {1} su {2}.", trovai, SCOUT.length))
    manca = SCOUT.reject { |d| scout_batù?(d) }
    manca.reject! { |d| d[1] == MAPA_COLINA } if medaje < 2 && manca.length > 1
    dì(nome, _INTL("Una drita, ma no sta dirghe che son stà mi. {1}", _INTL(manca.sample[8])))
  end

  def self.scout_premi(nome, trovai)
    dai = scene
    PREMI_SCOUT.each do |quanti, (ogeto, numero)|
      next if quanti == SCOUT.length || trovai < quanti || dai["scout_#{quanti}"]
      dì(nome, _INTL("{1} trovai! Te son un segugio! Ciapa, te lo ga guadagnà.", quanti))
      dai["scout_#{quanti}"] = true if pbReceiveItem(ogeto, numero)
    end
  end

  def self.scout_finale(chi)
    nome = nome_scout(chi)
    dì(nome, _INTL("TUTI?! Te li ga trovai TUTI?! No xe mai successo. L'ultimo che ga provà xe ancora in Carso che zerca."))
    dì("JOSEF", _INTL("Alora manca solo noi do."))
    dì("UCRA", _INTL("Regola numero un dei scout: el capo no scampa mai. El capo te speta in mezo al campo!"))
    return if !pbConfirmMessage(_INTL("Te sfidi Ucra e Josef?"))
    max = livel_max
    ucra  = NPCTrainer.new("Ucra", :POKEMONRANGER_F)
    josef = NPCTrainer.new("Josef", :HIKER)
    [[:LEAFEON, 0], [:VIGOROTH, 1], [:TOGETIC, 1]].each { |sp, l| ucra.party.push(fa_pokemon(sp, max + l, ucra)) }
    [[:URSARING, 1], [:SUDOWOODO, 0], [:GRAVELER, 1]].each { |sp, l| josef.party.push(fa_pokemon(sp, max + l, josef)) }
    ucra.lose_text  = _INTL("Che bela lota! Go anche perso la vose!")
    josef.lose_text = _INTL("Ailo! Questa la conto al prossimo campo!")
    vinto = if $player.able_pokemon_count >= 2
              TrainerBattle.start_core(ucra, josef) == 1
            else
              TrainerBattle.start_core(ucra) == 1 && TrainerBattle.start_core(josef) == 1
            end
    return if !vinto
    dì("UCRA", _INTL("De ogi te son scout onorario de Muia. E no conta de dove che te vien: conta che te ga zogà fin in fondo."))
    dì("JOSEF", _INTL("El nostro Chansey ga fato 'sto ovo. Chi che lo porta impara più svelto. Trattilo ben!"))
    pbReceiveItem(*PREMI_SCOUT[SCOUT.length])
    pbFadeOutIn do
      $game_switches[SW_SCOUT] = false
      $game_switches[SW_SCOUT_FINE] = true
      aggiorna
    end
    pbMessage(_INTL("I scout xe tornai tuti in cercio. Qualchedun ga ancora la merenda in man."))
  end

  def self.scout_fin(chi)
    if chi == :ucra
      dì("UCRA", _INTL("Ciao, scout onorario! I muli parla ancora de quela volta che te li ga trovai tuti."))
    else
      dì("JOSEF", _INTL("Ailo ciao bel! Sentite con noi, che femo una canta. Ti te fa el coro."))
    end
  end
end
