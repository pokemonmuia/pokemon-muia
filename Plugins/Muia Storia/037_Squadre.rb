#===============================================================================
# Muia - Storia: le do squadre (Cinghio = aqua e Kyogre, Henry = fogo e Groudon)
#
#   dopo la piazza   Mandracchio: i do capi lota, "Pari!", e te sceglie con chi
#                    star. La scelta xe per sempre.
#   2 bolli          Molo dei Bersaglieri: do rivali vol el baseto dela Copa
#   3 bolli          Isola Brivido, soto la palestra: lota in copia col compagno
#   5 bolli          Isola Ongia, soto el vulcan: el Camerupt sveià mal
#   6 bolli          Piazza dela Repubblica: el baul (in 031_Copa.rb, :bande)
#   dopo el sindaco  041_Isoloto.rb
# I rivali xe sempre quei dela squadra che NO te ga scelto.
# La squadra sta in scene["squadra"]: "cinghio" o "henry".
# Eventi 2201-2299, interutori 123-128.
#===============================================================================
module MuiaStoria
  SQUADRE = {
    "cinghio" => {
      capo: "CINGHIO", tipo: :CINGHIO, grafica: "trainer_CINGHIO", nome: "squadra Cinghio",
      mulo: "MULO DE CINGHIO", mula: "MULA DE CINGHIO", tipo_mulo: :BIKER,
      gm: "trainer_TEAM_CINGHIO_M", gf: "trainer_TEAM_CINGHIO_F",
      moto: "Se piovi, se bevi!", del_bar: "del Bar da Jimmy", leggendario: :KYOGRE, gema: :BLUEORB,
      pokemon: [:MARILL, :LOTAD, :CARVANHA, :WAILMER, :CORPHISH, :MANTYKE],
      capo_pokemon: [[:SWAMPERT, 0], [:LUDICOLO, 0], [:SHARPEDO, 1], [:WAILORD, 1]]
    },
    "henry" => {
      capo: "HENRY", tipo: :HENRY, grafica: "trainer_HENRY", nome: "squadra Henry",
      mulo: "MULO DE HENRY", mula: "MULA DE HENRY", tipo_mulo: :ROCKER,
      gm: "trainer_TEAM_HENRY_M", gf: "trainer_TEAM_HENRY_F",
      moto: "Più sol, più spritz!", del_bar: "dela Tendarossa", leggendario: :GROUDON, gema: :REDORB,
      pokemon: [:NUMEL, :HOUNDOUR, :SLUGMA, :GEODUDE, :VULPIX, :TRAPINCH],
      capo_pokemon: [[:CAMERUPT, 0], [:HOUNDOOM, 0], [:FLYGON, 1], [:TORKOAL, 1]]
    }
  }

  def self.squadra; return scene["squadra"]; end
  def self.mia;     return SQUADRE[squadra] || SQUADRE["cinghio"]; end
  def self.altra;   return SQUADRE[squadra == "cinghio" ? "henry" : "cinghio"]; end

  # Mete in ordine de storia le scene: Dei ian e el menu disi la prima che manca
  def self.ordina_scene(*prima)
    ordine = prima.map { |k| [k, SCENE[k]] if SCENE[k] }.compact
    ordine += SCENE.reject { |k, _d| prima.include?(k) }.to_a
    SCENE.clear
    ordine.each { |k, d| SCENE[k] = d }
  end

  #-----------------------------------------------------------------------------
  # Le scene dele squadre
  #   trama: trama minima (se no xe 7)   sindaco: true = solo dopo batù el
  #   sindaco, :sempre = prima e dopo    nota: come indizio, ma no blocca el
  #   Delfin Verde (la scena xe su l'isola nova)
  #-----------------------------------------------------------------------------
  SCENE[:squadre] = {
    sw: 123, mapa: 76, bolli: 0, trama: 5, sindaco: :sempre, zona: [18, 4, 3], tuta_mapa: true,
    se: proc { MuiaStoria.squadra.nil? },
    gente: [[2201, 16, 5, "trainer_CINGHIO", 6], [2202, 20, 5, "trainer_HENRY", 4],
            [2203, 17, 5, "Muia Marill", 6], [2204, 19, 5, "Muia Numel", 4],
            [2205, 14, 4, "trainer_TEAM_CINGHIO_M", 6], [2206, 14, 6, "trainer_TEAM_CINGHIO_F", 6],
            [2207, 22, 4, "trainer_TEAM_HENRY_M", 4], [2208, 22, 6, "trainer_TEAM_HENRY_F", 4]],
    indizio: "Va' al MANDRACCHIO, soto Piazza Marconi. Ghe xe Cinghio e Henry che i se dà bote per saver chi che xe el più bravo. I lo fa de quindese ani."
  }
  SCENE[:rivali_molo] = {
    sw: 124, mapa: 22, bolli: 2, dopo: :baseto, zona: [82, 11, 3],
    se: proc { MuiaStoria.squadra && MuiaStoria.medaje == 2 },
    gente: [[2212, 80, 10, "", 6], [2213, 80, 12, "", 6]],
    indizio: "Per l'ISOLA LAMPO se parti dal MOLO DEI BERSAGLIERI. Ma ocio: go visto do mati dele bande che gira là in zerca de qualchedun. De ti, me sa."
  }
  SCENE[:rivali_giazo] = {
    sw: 125, mapa: 137, bolli: 3, dopo: :foto, zona: [35, 43, 2],
    se: proc { MuiaStoria.squadra && MuiaStoria.medaje == 3 },
    gente: [[2214, 35, 41, "", 2], [2215, 36, 41, "", 2], [2216, 34, 46, "", 8]],
    nota: "El prossimo capopalestra xe Nane, su l'ISOLA BRIVIDO. El Delfin Verde parti dal MOLO DEI BERSAGLIERI. E go sentì che le bande scava in tel giazo..."
  }
  SCENE[:rivali_vulcan] = {
    sw: 126, mapa: 139, bolli: 5, dopo: :volo, zona: [35, 16, 2],
    se: proc { MuiaStoria.squadra && MuiaStoria.medaje == 5 },
    gente: [[2217, 34, 15, "", 2], [2218, 36, 15, "", 2], [2219, 35, 15, "", 2]],
    nota: "El prossimo capopalestra xe Toni, su l'ISOLA ONGIA. El Delfin Verde parti dal MOLO DEI BERSAGLIERI. I disi che el vulcan fa rumori strani..."
  }
  ordina_scene(:squadre, :copa_sparida, :baseto, :rivali_molo, :foto, :rivali_giazo, :elica, :verita,
               :punta_molo, :argo, :volo, :rivali_vulcan, :bande, :basilica, :tavolada)

  class << self
    # Le scene nove ga regole sue: trama più bassa, o dopo el sindaco
    alias muia_squadre_da_far? scena_da_far? unless method_defined?(:muia_squadre_da_far?)
    def scena_da_far?(ciave)
      d = SCENE[ciave]
      return muia_squadre_da_far?(ciave) if !d || (!d[:trama] && !d[:sindaco])
      return false if trama < (d[:trama] || 7) || medaje < d[:bolli] || scena_fata?(ciave)
      return false if d[:dopo] && !scena_fata?(d[:dopo])
      return false if d[:sindaco] != :sempre && sindaco_batù? != (d[:sindaco] ? true : false)
      return d[:se] ? d[:se].call : true
    end
  end

  # I rivali e i compagni ga la grafica dela squadra giusta, che se sa solo in
  # zogo: [scena, posto in gente, :mia/:altra, :gm/:gf, x e y de partenza]
  VESTITI = {
    2212 => [:altra, :gm], 2213 => [:altra, :gf], 2214 => [:altra, :gm], 2215 => [:altra, :gf],
    2216 => [:mia, :gf], 2217 => [:altra, :gm], 2218 => [:altra, :gf]
  }

  def self.vestito(id)
    chi, qual = VESTITI[id]
    return nil if !chi || !squadra
    return (chi == :mia ? mia : altra)[qual]
  end

  class << self
    alias muia_squadre_zonta_scene zonta_scene unless method_defined?(:muia_squadre_zonta_scene)
    def zonta_scene(map_id, map)
      muia_squadre_zonta_scene(map_id, map)
      VESTITI.each_key do |id|
        ev = map.events[id]
        gfx = vestito(id)
        next if !ev || !gfx || !ev.pages[1]
        ev.pages[1].graphic.character_name = gfx
        ev.pages[1].through = false
      end
      zonta_capi(map_id, map)
      zonta_ciamada(map_id, map)
      zonta_amici(map_id, map)
    end
  end

  #-----------------------------------------------------------------------------
  # Lote contro i rivali
  #   rivali: [[nome, tipo, [[specie, livel in più], ...], frase co'l perdi], ...]
  #   compagno: [nome, tipo, [[specie, livel in più], ...]] o nil
  #-----------------------------------------------------------------------------
  def self.lota_squadre(rivali, compagno = nil)
    max = livel_max
    fa = proc do |nome, tipo, pokemon, perso|
      a = NPCTrainer.new(_INTL(nome), tipo)
      pokemon.each { |sp, l| a.party.push(fa_pokemon(sp, max + l, a)) }
      a.lose_text = _INTL(perso) if perso
      a
    end
    alenadori = rivali.map { |r| fa.call(*r) }
    prima = $PokemonGlobal.partner
    if compagno
      a = fa.call(*compagno)
      $PokemonGlobal.partner = [compagno[1], a.name, a.id, a.party]
    end
    begin
      setBattleRule(alenadori.length > 1 || compagno ? "double" : "single")
      return TrainerBattle.start_core(*alenadori) == 1
    ensure
      $PokemonGlobal.partner = prima
    end
  end

  # Nome de bataja: "Mulo de Cinghio" (in lota no va tuto maiuscolo)
  def self.in_lota(nome); return nome.split.map(&:capitalize).join(" ").gsub(" De ", " de "); end

  #-----------------------------------------------------------------------------
  # 1. Mandracchio: Cinghio contro Henry
  #-----------------------------------------------------------------------------
  # De qualunque parte te rivi al Mandracchio, te va de solo soto Cinghio e Henry:
  # de là i se vedi ben, e el riquadro dei dialoghi no li coverzi.
  POSTI_SOTO = [[18, 7], [19, 7], [17, 7]]

  def self.va_soto_ai_do
    qua = [$game_player.x, $game_player.y]
    if !POSTI_SOTO.include?(qua)
      x, y = POSTI_SOTO.find { |c| !ocupada?(*c) } || POSTI_SOTO[0]
      aqua = []
      $game_map.width.times do |i|
        $game_map.height.times { |j| aqua.push([i, j]) if $game_map.terrain_tag(i, j).can_surf }
      end
      # Mai pasar in mezo ala lota (a meno che no te sii za là)
      lota = (14..22).to_a.product((4..6).to_a)
      cmd = strada(*qua, x, y, 2000, schiva: aqua + lota) || strada(*qua, x, y, 2000, schiva: aqua)
      if cmd
        pbMoveRoute($game_player, [PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, cmd.length > 10 ? 5 : 4] +
                                  cmd + [PBMoveRoute::CHANGE_SPEED, 3, PBMoveRoute::THROUGH_OFF])
        aspetta($game_player)
      end
      if [$game_player.x, $game_player.y] != [x, y]
        pbFadeOutIn { $game_player.moveto(x, y) }
      end
    end
    $game_player.turn_up
    pbWait(0.3)
  end

  def self.scena_squadre
    va_soto_ai_do
    cinghio, henry, marill, numel, cm, cf, hm, hf = gente(:squadre)
    if !scene["capi_visti"]
      GameData::Species.play_cry(:NUMEL) rescue nil
      pbExclaim(numel) if numel
      ciacole([
        [nil, nil, "In mezo ala strada do Pokémon se varda storti. Uno sbuffa, l'altro sbadilia."],
        [cinghio, "CINGHIO", "Dai, che el xe cotto! Pistola ad aqua, pistola ad AQUA!"],
        [henry,   "HENRY",   "Ma quala aqua! Braze! BRAZE!"]
      ])
      [marill, numel].compact.each { |e| passi(e, PBMoveRoute::JUMP, 0, 0, PBMoveRoute::WAIT, 4, PBMoveRoute::JUMP, 0, 0) }
      aspetta(marill, numel)
      pbSEPlay("Battle damage normal") rescue nil
      ciacole([
        [nil, nil, "I do Pokémon se dà una testada, pianissimo, e i se senta per tera. Tuti e do."],
        [henry,   "HENRY",   "Pari!"],
        [cinghio, "CINGHIO", "Pari un corno! Iero drio vinzer!"],
        [henry,   "HENRY",   "Te ieri drio vinzer anca ieri. E l'ano passà. E nel duemilaundici."],
        [cm,      "MULO DE CINGHIO", "Quatromila novezento e dodese pari, capo. Go la lista."],
        [henry,   "HENRY",   "Ti! Foresto! Te ga visto tuto. Con chi te sta?"]
      ])
      scene["capi_visti"] = true
    else
      ciacole([[henry, "HENRY", "Eco el foresto! Alora, te ga pensà? Con chi te sta?"]])
    end
    # Chi xe chi
    loop do
      ciacole([
        [cinghio, "CINGHIO", "Mi son Cinghio, del Bar da Jimmy. Noi volemo la piova. Se piovi, tuti coremo drento a bever. Xe economia."],
        [henry,   "HENRY",   "E mi son Henry, dela Tendarossa. Noi volemo el sol. Più sol, più sede. Più sede, più spritz. Xe matematica."],
        [cinghio, "CINGHIO", "Pensighe ben. De mi el primo spritz xe gratis."],
        [henry,   "HENRY",   "De mi xe gratis el secondo. Cussì te ghe ne bevi do."]
      ])
      scelta = pbMessage(_INTL("Con chi te sta? (La scelta xe per sempre.)"),
                         [_INTL("Con Cinghio: aqua, piova e Kyogre"), _INTL("Con Henry: fogo, sol e Groudon"),
                          _INTL("No lo so, conteme de novo")], 3)
      next if scelta == 2 || scelta < 0
      nome = ["cinghio", "henry"][scelta]
      d = SQUADRE[nome]
      next if !pbConfirmMessage(_INTL("Sicuro sicuro? Te entri in te la {1}, e no se pol più cambiar.", d[:nome]))
      scene["squadra"] = nome
      break
    end
    d = mia
    capo, perso = squadra == "cinghio" ? [cinghio, henry] : [henry, cinghio]
    mulo, mula  = squadra == "cinghio" ? [hm, cf] : [cm, hf]
    ciacole([
      [capo,  d[:capo], "LO SAVEVO! Bravo mulo! Desso semo in quatro. Contando el Pokémon."],
      [perso, altra[:capo], "Cossa?! E alora fame veder cossa che te val. MULO! Daghe una lezion!"],
      [mulo,  altra[:mulo], "Mi? Ma mi son qua solo per el spritz... Va ben, dai. #{altra[:moto]}"]
    ])
    # Prima lota: se te la perdi se va avanti istesso, no xe colpa tua
    setBattleRule("canLose")
    if lota_squadre([[in_lota(altra[:mulo]), altra[:tipo_mulo], [[altra[:pokemon][0], medaje == 0 ? -2 : 0]], "No conta! Gavevo el sol in te i oci!"]])
      ciacole([
        [mulo,  altra[:mulo], "Capo, el xe bon. Posso tornar a sentarme?"],
        [capo,  d[:capo], "VISTO?! Quatromila novezento e dodese pari e UNA VITORIA!"]
      ])
    else
      $player.heal_party
      ciacole([[capo, d[:capo], "Fa gnente, fa gnente. Diremo che iera pari. Semo abituai."]])
    end
    ciacole([
      [capo,  d[:capo], "Ciol, xe la tessera #{d[:del_bar]}. Diese timbri, un cafè gratis. E te son dei nostri."]
    ])
    pbMEPlay("Key item get") rescue nil
    pbMessage(_INTL("{1} xe entrà in te la {2}!", $player.name, d[:nome]))
    ciacole([
      [mula,  d[:mula], "In giro per Muia te troverà i nostri. Se te ghe parli, i te cura i Pokémon o i te dà qualcossa de bon. Ma i xe sempre de pressa."],
      [perso, altra[:capo], "Godite 'sta giornada, foresto. Un giorno sveierò Quel Che Dormi, e alora vederemo chi che ga ragion."],
      [capo,  d[:capo], "Lo sveio prima mi! ...Cioè. No go dito niente. Che bel tempo, ah?"]
    ])
    if sindaco_batù?
      ciacole([[capo, d[:capo], "E desso scusime, siòr sindaco, ma go una roba de far. Una roba grossa. Moia."]])
    elsif trama < 6
      ciacole([[capo, d[:capo], "E desso va' in BAR DE ZUPPO, in PIAZZA MARCONI: la Ornella ga el Libreto. Senza Libreto no te va de nissuna parte. Dopo torna de mi, che el cafè lo fazo mi."]])
    else
      ciacole([[capo, d[:capo], "Bon, va' avanti coi tui bolli. Se te servi una man, i nostri xe in giro."]])
    end
    prepara_amici
    return true
  end

  #-----------------------------------------------------------------------------
  # 2. Molo dei Bersaglieri: el baseto
  #-----------------------------------------------------------------------------
  def self.scena_rivali_molo
    mulo, mula = gente(:rivali_molo)
    a = altra
    pbExclaim(mulo) if mulo
    ciacole([
      [mulo, a[:mulo], "Alt! De qua no se passa! Xe... xe un controlo. Del molo."],
      [mula, a[:mula], "Dighe la verità, dai. Volemo el baseto dela Copa."],
      [mulo, a[:mulo], "Te lo gavevimo dito de no dirghelo!"],
      [mula, a[:mula], "El ga do busi, uno blu e uno rosso. El capo disi che là drento iera tacade do pietre. E el capo quele pietre le vol."],
      [mulo, a[:mulo], "No so perché. El ga leto un libro. El primo dela sua vita, e el xe diventà cussì."]
    ])
    return false if !pbConfirmMessage(_INTL("Te difendi el baseto dela Copa?"))
    return false if !lota_squadre([[in_lota(a[:mulo]), a[:tipo_mulo], [[a[:pokemon][1], -1], [a[:pokemon][2], 0], [a[:pokemon][0], 0]], "El baseto xe tuo, el baseto xe tuo!"]])
    ciacole([
      [mula, a[:mula], "Te gavevo dito de alenarte, inveze de vardar i cocai."],
      [mulo, a[:mulo], "I cocai xe più forti de noi. Scampemo. E no sta dirghe al capo che gavemo contà dele pietre!"],
      [nil, nil, "Do pietre, una blu e una rossa. El baseto pesa in saccoccia più de prima."],
      [nil, nil, "El controlor del Delfin Verde te fa segno de lontan: la barca per l'ISOLA LAMPO xe pronta, a metà del molo."]
    ])
    return true
  end

  #-----------------------------------------------------------------------------
  # 3. Isola Brivido: la mapa in tel giazo (in copia)
  #-----------------------------------------------------------------------------
  def self.scena_rivali_giazo
    mulo, mula, amica = gente(:rivali_giazo)
    a = altra
    d = mia
    ciacole([
      [mulo, a[:mulo], "Scava, scava! El capo ga dito che soto el giazo xe la mapa dei do bestioni che dormi."],
      [mula, a[:mula], "Son do ore che scavo. Go trovà un guanto. Destro."],
      [mulo, a[:mulo], "...Orpo! El foresto!"]
    ])
    pbExclaim(amica) if amica
    camina(amica, 36, 45, corri: true) if amica
    ciacole([
      [amica, d[:mula], "Fermi tuti! #{d[:moto]} ...Qua se ingiaza anca el moto."],
      [amica, d[:mula], "{NOME}, son dela tua squadra. Me ga mandà el capo. Go i pìe che no li sento più, fazemo presto: do contro do!"]
    ])
    return false if !pbConfirmMessage(_INTL("Te loti insieme ala tua compagna?"))
    return false if !lota_squadre([[in_lota(a[:mulo]), a[:tipo_mulo], [[a[:pokemon][3], 0], [a[:pokemon][0], 0]], "Go fredo anca ai Pokémon..."],
                                   [in_lota(a[:mula]), a[:tipo_mulo], [[a[:pokemon][2], 0], [a[:pokemon][1], 0]], "Tigno el guanto!"]],
                                  [in_lota(d[:mula]), d[:tipo_mulo], [[d[:pokemon][3], 0], [d[:pokemon][2], 0]]])
    ciacole([
      [mula, a[:mula], "Tignive la mapa! Tanto xe disegnada mal!"],
      [nil, nil, "Dal giazo vien fora un toco de carta. Do mostri: uno in tel mar, uno soto tera. In mezo, una copa con do pietre."],
      [amica, d[:mula], "Kyogre e Groudon. Quel dela piova e quel del sol. E le pietre dela Copa li sveia. ...Al capo ghe dirò tuto."],
      [amica, d[:mula], "No xe un segreto, eh. Lo sa tuti in bar. Va' da Nane, va', che la palestra xe là in cima!"]
    ])
    return true
  end

  #-----------------------------------------------------------------------------
  # 4. Isola Ongia: el vulcan se sveia, ma storto
  #-----------------------------------------------------------------------------
  def self.scena_rivali_vulcan
    mulo, luogo, camerupt = gente(:rivali_vulcan)
    a = altra
    ciacole([
      [luogo, "LUOGOTENENTE", "Tuti pronti? Al tre zighemo tuti insieme: SVEITE! Un... do..."],
      [mulo, a[:mulo], "Ma no servi le pietre?"],
      [luogo, "LUOGOTENENTE", "Le pietre, le pietre! Con la vose giusta se sveia tuto. Mia mama me sveiava cussì."]
    ])
    pbSEPlay("Anim/Earth3") rescue nil
    $game_screen.start_shake(5, 9, 20)
    pbWait(1.0)
    grafica(camerupt, "Muia Camerupt", 2) if camerupt
    GameData::Species.play_cry(:CAMERUPT) rescue nil
    ciacole([
      [nil, nil, "Dal vulcan vien fora un Camerupt. El dormiva. Desso no più. El xe rabià nero."],
      [luogo, "LUOGOTENENTE", "...Questo no xe quel giusto."],
      [mulo, a[:mulo], "El foresto! Dighe che xe stà lu!"],
      [luogo, "LUOGOTENENTE", "Ti! Te ga sveià el mio Camerupt! Cioè, el xe mio de diese secondi. Ma el xe za in squadra!"]
    ])
    return false if !pbConfirmMessage(_INTL("Te sfidi el luogotenente dei rivali?"))
    return false if !lota_squadre([["Luogotenente", a[:tipo_mulo], [[a[:pokemon][4], 0], [a[:pokemon][2], 1], [a[:pokemon][3], 1], [:CAMERUPT, 1]], "El Camerupt no me scolta! Nissun me scolta!"]])
    ciacole([
      [nil, nil, "El Camerupt sbadilia, el ve varda tuti come se varda i vizini che fa casin, e el torna a dormir in tel vulcan."],
      [luogo, "LUOGOTENENTE", "Va ben, xe provà: senza le pietre dela Copa no se fa gnente. Trovemo la Copa!"],
      [mulo, a[:mulo], "Lo disevo mi. Lo go dito prima. Nissun me scolta."],
      [nil, nil, "I scampa via. La palestra de Toni xe qua davanti, e el vulcan xe tornà quieto. Quasi."]
    ])
    return true
  end

  #-----------------------------------------------------------------------------
  # I capi al Mandracchio (i xe i eventi 4 e 5 dela mapa, coi testi novi)
  #-----------------------------------------------------------------------------
  CAPI_FERMI = { "cinghio" => [4, 48, 14, 2], "henry" => [5, 5, 18, 6] }

  def self.zonta_capi(map_id, map)
    return if map_id != 76
    CAPI_FERMI.each do |chi, (id, _x, _y, dir)|
      vero = map.events[id]
      next if !vero                 # cancelà col editor
      x, y = vero.x, vero.y         # el posto xe quel dela mapa
      # fin che i do lota in strada (interutor dela scena), o i xe in mezo al
      # mar, qua no ghe xe nissun
      pagine = [{ gfx: SQUADRE[chi][:grafica], dir: dir, cmd: "MuiaStoria.capo(\"#{chi}\")" }, { sw: SCENE[:squadre][:sw], through: true }]
      pagine = [{ through: true }] if !capi_in_bar?
      map.events[id] = evento(id, x, y, pagine, SQUADRE[chi][:capo])
    end
  end

  def self.capi_in_bar?
    return trama >= 5 && !marea?
  end

  def self.capo(chi)
    d = SQUADRE[chi]
    gira_verso_zogador(pbMapInterpreter&.get_self)
    if squadra.nil?
      dì(d[:capo], _INTL("Ogi son ocupà. Go de vinzer una lota. La lota, no una lota qualunque."))
    elsif leggendario?
      altro = SQUADRE[chi == "cinghio" ? "henry" : "cinghio"][:capo].capitalize
      dì(d[:capo], chi == "cinghio" ? _INTL("El bar novo xe metà drento e metà fora. La metà drento xe mia. Se piovi, vien de mi.") :
                                      _INTL("El bar novo xe metà drento e metà fora. La metà fora xe mia. Se xe sol, vien de mi."))
      dì(d[:capo], _INTL("Con {1} no me barufo più. Solo de matina. E un poco dopozena.", altro))
    elsif squadra != chi
      dì(d[:capo], _INTL("Te gavevi de star con mi. Desso xe tardi. Un spritz te lo vendo istesso, ma a prezo pien."))
    elsif medaje >= 6
      dì(d[:capo], _INTL("Le pietre? Che pietre? No go nissuna pietra in scarsela. No sta vardar la scarsela."))
    else
      dì(d[:capo], _INTL("Eco el mio campion! {1}", _INTL(d[:moto])))
      dì(d[:capo], _INTL("Se te trovi una pietra che lusi, portimela a mi. Per... per tignir ferme le ricevute."))
    end
  end

  # Davanti al Mandracchio (eventi 12 e 13 dela mapa)
  def self.mula_del_bar
    gira_verso_zogador(pbMapInterpreter&.get_self)
    if squadra == "cinghio"
      dì("MULA DE CINGHIO", _INTL("Oh, te son dei nostri! Speta, che te remeto a posto i Pokémon. Ofri la casa."))
      pbMEPlay("Pkmn healing") rescue nil
      $player.heal_party
    elsif squadra == "henry"
      dì("MULA DE CINGHIO", _INTL("Te sta con Henry? Alora no te conosso. ...Bel capel, però."))
    else
      dì("MULA DE CINGHIO", _INTL("Se te vol esser dei nostri, sta' atento a chi che te disi de sì. Dopo no se cambia più."))
    end
  end

  def self.mulo_dele_scarpe
    gira_verso_zogador(pbMapInterpreter&.get_self)
    if $player.has_running_shoes
      dì("MULO", _INTL("Bele, quele scarpe da corsa! Mi son drio venderne un per compagno. Solo le sinistre, però."))
    else
      dì("MULO", _INTL("Vendo scarpe da corsa. Ma tua mama me ga dito che le te compra ela. Al marcà, coi sconti."))
    end
  end

  #-----------------------------------------------------------------------------
  # Chi che ga za scominzià a zogar: i do capi ciama, uno sora l'altro
  #-----------------------------------------------------------------------------
  def self.capi_de_ciamar?
    return trama >= 7 && squadra.nil? && !scene["capi_ciamà"]
  end

  def self.zonta_ciamada(map_id, map)
    return if !capi_de_ciamar? || !GameData::MapMetadata.try_get(map_id)&.outdoor_map
    metti(map, evento(2209, 0, 0, [{ trig: 3, through: true, cmd: "MuiaStoria.capi_ciama" }], "Telefonada dei capi"))
  end

  def self.capi_ciama
    if capi_de_ciamar?
      pbWait(0.5)
      pbSEPlay("Battle recall") rescue nil
      pbMessage(_INTL("Drin drin! Drin drin! Te sona el telefonin..."))
      [["CINGHIO", "Pronto? Son Cinghio, del Bar da Jimmy! Go bisogno de un mulo in gamba..."],
       ["HENRY", "No! Son Henry! Molighe el telefono, che go ciamà prima mi!"],
       ["CINGHIO", "Semo ala stessa cabina, mona! ...Scolta, foresto: vien al MANDRACCHIO. Te ga de dirne chi che xe el più bravo."],
       ["HENRY", "E porta dei Pokémon. E dei bori per la cabina, che sta finind..."]].each { |chi, t| dì(chi, _INTL(t)) }
      pbMessage(_INTL("Clic."))
      scene["capi_ciamà"] = true
    end
    ev(2209)&.erase
  end
end

#===============================================================================
# I diese compagni in giro per Muia
#
# Dopo la scelta, diese dela tua squadra gira per le mape de fora. Ognidun, co te
# ghe parli, te cura o te dà un strumento raro, e po' el va via: el torna fora in
# un'altra mapa, in un posto a caso (mai davanti ale porte). Massimo tre al giorno.
#===============================================================================
module MuiaStoria
  MAPE_AMICI = [42, 76, 81, 85, 86, 92, 93, 95, 96, 97, 98, 99, 101, 103, 104, 106, 107, 109, 110, 130, 131, 132, 133]
  AMICI_AL_GIORNO = 3
  # [nome, maschio?, frase, scusa per scampar]
  AMICI = [
    ["UCIO",   true,  "Ciò, te son dei nostri! Speta che te dago una man.", "Mi no te go visto. Scampo, che go l'auto in dopia fila."],
    ["MARISA", false, "Te ga i Pokémon con la facia de luni matina. Lassa far de mi.", "Vado, che go la jota sul fogo de ieri."],
    ["PEPI",   true,  "Sst! Son in mission segreta. No sta vardarme el giubin.", "Se i domanda, mi iero in bagno."],
    ["ALMA",   false, "El capo disi de darte una man. Mi digo che te servi una vacanza.", "Scusime, me ciama mia suocera. Meio che scampo prima."],
    ["NEREO",  true,  "Oh, el foresto! Cioè, el colega! Cossa te servi?", "Scampo, che el Tubo xe drio multarme el motorin."],
    ["LUISA",  false, "Go do minuti de pausa. Uno lo go za finì.", "Pausa finida! No me gavevi mai visto."],
    ["RINO",   true,  "Go scomesso cinque bori su de ti. No sta farme far figure.", "Vado a scometer altri cinque."],
    ["WALLY",  false, "Psst! Qua drio. No, qua. No... va ben, qua.", "Desso conto fin a tre e sparisso. Un, do..."],
    ["DUILIO", true,  "Mi gavevo de star in cesa. Ma el parroco xe dela squadra anca lu.", "Torno in cesa. Se i sona le campane, son mi."],
    ["FIORELA", false, "Te son più bel che in foto. In quela del ricercà, digo.", "Vado, che go lassà el can al volante."]
  ]
  REGALI_AMICI = [[:RARECANDY, 1], [:PPMAX, 1], [:MAXREVIVE, 1], [:MOONSTONE, 1], [:SUNSTONE, 1],
                  [:LEFTOVERS, 1], [:LUCKYEGG, 1], [:ULTRABALL, 5]]

  def self.amici
    scene["amici"] = {} if !scene["amici"].is_a?(Hash)
    return scene["amici"]
  end

  # Mete i diese ognidun in te la sua mapa (i posti xe scelti co te rivi là)
  def self.prepara_amici
    libere = MAPE_AMICI.shuffle
    amici.delete_if { |_i, a| !MAPE_AMICI.include?(a[0]) }   # chi iera su una mapa tolta
    AMICI.each_index { |i| amici[i] ||= [libere[i % libere.length], nil, nil] }
  end

  def self.zonta_amici(map_id, map)
    return if squadra.nil? || marea?
    prepara_amici if amici.length < AMICI.length || amici.values.any? { |a| !MAPE_AMICI.include?(a[0]) }
    AMICI.each_with_index do |(nome, maschio, *_r), i|
      m, x, y = amici[i]
      next if m != map_id
      if x.nil? || map.events.values.any? { |e| (e.x - x).abs + (e.y - y).abs < 2 }
        x, y = posto_libero(map)
        next if !x
        amici[i] = [m, x, y]
      end
      metti(map, evento(2221 + i, x, y, [{ gfx: mia[maschio ? :gm : :gf], dir: 2, cmd: "MuiaStoria.amico(#{i})" }], "Compagno #{nome}"))
    end
  end

  # Un posto a caso in te la mapa: in tera, largo, lontan dei altri eventi (e
  # donca dale porte) e dei bordi, e colegà col resto dela mapa.
  def self.posto_libero(map)
    ts = $data_tilesets[map.tileset_id]
    w = map.width
    h = map.height
    libera = Array.new(w * h) { |i| casela_libera?(map, ts, i % w, i / w) }
    # el toco de mapa più grando
    grupo = Array.new(w * h)
    grandi = Hash.new(0)
    (0...w * h).each do |s|
      next if !libera[s] || grupo[s]
      coda = [s]
      grupo[s] = s
      while (c = coda.pop)
        grandi[s] += 1
        x = c % w
        [[c - 1, x > 0], [c + 1, x < w - 1], [c - w, c >= w], [c + w, c < w * (h - 1)]].each do |n, ok|
          next if !ok || !libera[n] || grupo[n]
          grupo[n] = s
          coda.push(n)
        end
      end
    end
    return nil if grandi.empty?
    meio = grandi.max_by { |_k, v| v }[0]
    eventi = map.events.values.map { |e| [e.x, e.y] }
    boni = (0...w * h).select do |i|
      x = i % w
      y = i / w
      next false if grupo[i] != meio || x < 2 || y < 2 || x > w - 3 || y > h - 3
      next false if eventi.any? { |a, b| (a - x).abs + (b - y).abs < 3 }
      # spazio intorno: in una cale streta el blocassi la strada
      (-1..1).all? { |a| (-1..1).all? { |b| libera[i + a + (b * w)] } }
    end
    i = boni.sample
    return i ? [i % w, i / w] : nil
  end

  def self.casela_libera?(map, ts, x, y)
    [2, 1, 0].each do |z|
      id = map.data[x, y, z]
      next if !id || id == 0
      tag = GameData::TerrainTag.try_get(ts.terrain_tags[id])
      return false if tag && (tag.can_surf || tag.ledge || tag.shows_grass_rustle)
      return false if ts.passages[id] & 0x0f != 0
      return true if ts.priorities[id] == 0
    end
    return false
  end

  def self.amici_ogi
    scene["amici_giorno"] = [ogi, 0] if !scene["amici_giorno"].is_a?(Array) || scene["amici_giorno"][0] != ogi
    return scene["amici_giorno"]
  end

  def self.amico(i)
    evento_amico = ev(2221 + i)
    gira_verso_zogador(evento_amico)
    nome, _m, frase, scusa = AMICI[i]
    if amici_ogi[1] >= AMICI_AL_GIORNO
      dì(nome, _INTL("Ogi go za dà. Va' in farmacia. Doman, dai."))
      return
    end
    dì(nome, _INTL(frase))
    strachi = $player.party.any? { |pk| !pk.egg? && (pk.hp < pk.totalhp || pk.status != :NONE) }
    if rand(100) < (strachi ? 60 : 25)
      pbMEPlay("Pkmn healing") rescue nil
      $player.heal_party
      pbWait(1.2)
      dì(nome, _INTL("Eco, i tui Pokémon xe come novi. No sta domandar cossa che go messo drento."))
    else
      ogeto, quanti = REGALI_AMICI.select { |o, _q| GameData::Item.exists?(o) }.sample
      dì(nome, _INTL("Ciol, questo iera de mio cugin. Lu no lo dopra."))
      return if !pbReceiveItem(ogeto, quanti)
    end
    dì(nome, _INTL(scusa))
    amici_ogi[1] += 1
    amici[i] = [(MAPE_AMICI - [$game_map.map_id] - amici.values.map { |a| a[0] }).sample || MAPE_AMICI.sample, nil, nil]
    pbFadeOutIn { evento_amico&.erase }
  end
end

#===============================================================================
# Dove andar: Dei ian, el menu de pausa e la fin dei capitoli
#===============================================================================
module MuiaStoria
  # Fin de ogni capitolo: chi che te disi dove xe el prossimo bollo
  PROSSIMA = {
    copa_sparida: ["SIORA ORNELLA", "Per el secondo bollo va' al MOLO DEI BERSAGLIERI e fate portar su l'ISOLA BELLEZZE NATURALI. Là xe Nives. Qua intanto ghe penso mi."],
    baseto:       ["PESCADOR", "Te servi el terzo bollo? Alora va' al MOLO DEI BERSAGLIERI e fate portar su l'ISOLA LAMPO. Là xe Marieta. No sta tocar gnente cole man bagnade."],
    foto:         ["CAPO CANTIER", "Per el quarto bollo te toca Nane, su l'ISOLA BRIVIDO. Se parti dal MOLO DEI BERSAGLIERI. Mi me metessi la maia de lana."],
    elica:        ["MARINAIO", "Desso che l'elica gira, te porto dove che te vol: el quinto bollo xe su l'ISOLA MANDRIOI, de Gigi. Parla col controlor, qua sul molo."],
    verita:       ["SIORA ORNELLA", "Tubo xe andà verso el mar. Prova in fondo a PUNTA MOLO, el molo C. Colombo. Quando el xe triste el va sempre là."],
    volo:         ["TUBO", "E no sta star qua per mi. El sesto bollo xe su l'ISOLA ONGIA, de Toni. Se parti dal MOLO DEI BERSAGLIERI."],
    bande:        ["TUBO", "El setimo bollo xe su l'ISOLA TROTTOLA, de Licia. MOLO DEI BERSAGLIERI, come sempre. Mi intanto seguo la naftalina."],
    basilica:     ["NONA GIGIA", "Te manca un bollo solo: ISOLA BULLI E PUPE, de Pina. MOLO DEI BERSAGLIERI. E magna prima, che quela picia."],
    tavolada:     ["DEI IAN", "Oto bolli e la panza piena! Desso va' su al CASTEL DE MUIA: soto el muro te speta i Super 4 e el sindaco."]
  }

  class << self
    alias muia_squadre_scena scena unless method_defined?(:muia_squadre_scena)
    def scena(ciave)
      prima = scena_fata?(ciave)
      muia_squadre_scena(ciave)
      return if prima || !scena_fata?(ciave) || !PROSSIMA[ciave]
      chi, testo = PROSSIMA[ciave]
      dì(chi, _INTL(testo))
    end
  end

  # La tapa de desso, in una frase. Le mape xe scrite GRANDE.
  def self.dove_andar
    return "Va' in COMUN, in Piazza Marconi: el sindaco te speta." if trama < 3
    return "Va' in PIAZZA MARCONI, fora dal Comun: te speta Dei ian." if trama < 5
    ind = indizio_storia
    return ind if ind
    if trama == 5
      return "Va' in BAR DE ZUPPO, in PIAZZA MARCONI: la Siora Ornella te darà el Libreto del Carneval." if $player.party.length >= 2
      return "Ciapa un secondo Pokémon in te l'erba (le Poké Ball le vendi el tabachin in PIAZZA MARCONI), e po' va' dala Siora Ornella in BAR DE ZUPPO."
    end
    return "Col Libreto in scarsela va' al posto de bloco de Tubo, in cima a CALLE PUCCINI, soto la Salita dele Mure." if trama < 7
    return dove_dopo_sindaco if sindaco_batù?
    nota = SCENE.find { |k, d| d[:nota] && scena_da_far?(k) }
    return nota[1][:nota] if nota
    return "Va' ala PALESTRA PACCO, in VIA D'ANNUNZIO, su in alto. Là xe Bepi dela Bora col primo bollo." if medaje == 0
    if medaje == 6 && scena_fata?(:volo) && !scena_fata?(:bande)
      return "Tubo gira in VIA ROMA col capuz, pien de Poké Ball. Fa' un giro là, che el te zerca."
    end
    if medaje < 8
      isola = MuiaIsole::ISOLE[medaje - 1][0].upcase.sub("ISOLA", "l'ISOLA")
      return "El prossimo capopalestra te speta su #{isola}. El Delfin Verde parti dal MOLO DEI BERSAGLIERI."
    end
    return "Va' su al CASTEL DE MUIA: soto el muro te speta i Super 4 e el sindaco Pochibori."
  end

  def self.dove_dopo_sindaco
    return "Te son sindaco! Va' in COMUN, in PIAZZA MARCONI: la carega xe calda." if scena_da_far?(:sindaco_giorno)
    if marea?
      return "El mar xe vignù su! Va' al MOLO DEI BERSAGLIERI con un Pokémon che sa SURF: Cinghio e Henry xe su un isoloto, in fondo a sinistra. Se nissun dei tui noda, al MANDRACCHIO un pescador te impresta el canoto."
    end
    return "Va' al MOLO DEI BERSAGLIERI e parla col controlor: el Delfin Verde xe pronto per Trieste." if !$game_switches[SW_FINAL]
    return "La storia xe finida, Muia xe tuta tua! Gira per le isole, fa' el Pokédex, trova i compagni. O magna qualcossa in PIAZZA MARCONI."
  end

  class << self
    # Dei ian: prima la tapa, po' le ciacole de sempre
    alias muia_squadre_fulvio fulvio unless method_defined?(:muia_squadre_fulvio)
    def fulvio
      return muia_squadre_fulvio if trama < 5
      dì("DEI IAN", _INTL("Bolli ciapai: {1} su oto.", medaje)) if trama >= 7 && !sindaco_batù?
      dì("DEI IAN", _INTL(dove_andar))
      if medaje >= 1 && !$bag.has?(:HM01) && !sindaco_batù?
        dì("DEI IAN", _INTL("Ah, e nono Bortolo in Calle Bernardis zerca qualchedun che ghe trovi el falzeto. El xe disperà."))
      end
      return if trama < 7 || $game_self_switches[[MAPA_PIAZZA, EV_DEI_IAN, "B"]]
      dì("DEI IAN", _INTL("Ah, e un'altra roba: no sta dirme che anche ti te va fin in Piazza Unità con l'auto?"))
      if pbMessage(_INTL("Alora?"), [_INTL("Ma cossa te scherzi?"), _INTL("Ovvio ah")], 0) == 0
        dì("DEI IAN", _INTL("Bravo. Te parchegi in Piazzale Cagni, te ciapi la 9 e in diese minuti te son in Piazza Unità."))
      else
        dì("DEI IAN", _INTL("Mama mia. Un vero triestin. Va' pur, va', che te trovi parcheggio in Sacheta per Pasqua."))
      end
      $game_self_switches[[MAPA_PIAZZA, EV_DEI_IAN, "B"]] = true
    end

    # Prima se va al Mandracchio, po' la Ornella te dà el Libreto
    alias muia_squadre_ornella ornella unless method_defined?(:muia_squadre_ornella)
    def ornella
      return muia_squadre_ornella if trama != 5 || squadra
      dì("SIORA ORNELLA", _INTL("Un momento, caro, che finisso la merenda. Te senti 'sti zighi? Xe Cinghio e Henry, qua soto al MANDRACCHIO."))
      dì("SIORA ORNELLA", _INTL("Va' a darghe un'ociada, prima che i se fazi mal. O prima che i fazi mal al mio mal de testa. El Libreto te lo dago dopo."))
    end
  end
end

MenuHandlers.add(:pause_menu, :muia_dove, {
  "name"      => _INTL("Dove andar"),
  "order"     => 12,
  "condition" => proc { next $player && $game_variables && MuiaStoria.trama >= 1 },
  "effect"    => proc { |menu|
    menu.pbHideMenu
    pbMessage(_INTL("{1}", _INTL(MuiaStoria.dove_andar)))
    menu.pbShowMenu
    next false
  }
})
