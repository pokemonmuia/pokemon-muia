#===============================================================================
# Muia - Storia: l'isoloto al largo del Molo dei Bersaglieri
#
#   Co l'aqua xe alta (039_Marea.rb), in fondo a sinistra dela mapa 22 spunta un
#   isoloto. Là Cinghio e Henry tien su le do pietre dela Copa:
#     1. :isoloto     ti e el tuo capo contro l'altro capo e el suo luogotenente,
#                     po' el risveglio (040_Risveglio.rb) e la Master Ball
#     2. leggendario  el resta sul isoloto fin che no te lo ciapi
#     3. pase         el mar cala, el capo te dà la sua pietra, bar unico
#   scene["leggendario"] = true co xe finì tuto.
# I tochi de tera vien dala mapa 163; sul disco la mapa 22 no cambia mai.
# Eventi 2240-2249, interutor 128.
#===============================================================================
module MuiaStoria
  ISOLOTO = { mapa: 163, x: 9, y: 7, w: 11, h: 13, in_x: 8, in_y: 2 }
  RIVO_ISOLOTO = [13, 12]          # dove che te lassa el canoto
  RIVO_MOLO    = [60, 11]          # dove che te te trovi co el mar cala
  EV_LEGGENDARIO = 2245
  LIVEL_LEGGENDARIO = 60

  SCENE[:isoloto] = {
    sw: 128, mapa: MAPA_MOLO, bolli: 0, sindaco: true, zona: [13, 9, 3],
    se: proc { MuiaStoria.marea_alta? },
    gente: [[2240, 11, 6, "trainer_CINGHIO", 6], [2241, 15, 6, "trainer_HENRY", 4], [2242, 0, 0, "", 2]]
  }

  def self.leggendario?
    return scene["leggendario"] == true
  end

  #-----------------------------------------------------------------------------
  # La tera del isoloto
  #-----------------------------------------------------------------------------
  def self.isoloto_su?(map_id)
    return map_id == MAPA_MOLO && marea_alta?
  end

  def self.dati_isoloto
    return @dati_isoloto ||= load_data(sprintf("Data/Map%03d.rxdata", ISOLOTO[:mapa]))
  end

  # Xe tera del isoloto? (le casele de mar atorno resta mar)
  def self.isoloto?(map_id, x, y)
    return false if !isoloto_su?(map_id)
    d = ISOLOTO
    i = x - d[:in_x]
    j = y - d[:in_y]
    return false if i < 0 || j < 0 || i >= d[:w] || j >= d[:h]
    mapa = dati_isoloto
    tag = $data_tilesets[mapa.tileset_id].terrain_tags
    return [2, 1, 0].none? do |z|
      id = mapa.data[d[:x] + i, d[:y] + j, z]
      id != 0 && GameData::TerrainTag.try_get(tag[id])&.can_surf
    end
  end

  def self.meti_isoloto(map_id, mapa)
    return if !isoloto_su?(map_id)
    d = ISOLOTO
    d[:w].times do |i|
      d[:h].times do |j|
        next if !isoloto?(map_id, d[:in_x] + i, d[:in_y] + j)
        3.times { |z| mapa.data[d[:in_x] + i, d[:in_y] + j, z] = dati_isoloto.data[d[:x] + i, d[:y] + j, z] }
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Eventi
  #-----------------------------------------------------------------------------
  def self.zonta_isoloto(map_id, map)
    return if !isoloto_su?(map_id)
    metti(map, evento(2243, 16, 11, [{ gfx: "trainer_FISHERMAN", dir: 4, cmd: "MuiaStoria.canoto_indrio" }], "Pescador col canoto"))
    return if !scena_fata?(:isoloto) || leggendario?
    grafica_l = "Muia #{mia[:leggendario].to_s.capitalize}"
    metti(map, evento(EV_LEGGENDARIO, 13, 6, [{ gfx: grafica_l, dir: 2, step: true, cmd: "MuiaStoria.leggendario" }], "Leggendario"))
    capi = squadra == "cinghio" ? [2246, 2247] : [2247, 2246]
    metti(map, evento(capi[0], 10, 8, [{ gfx: mia[:grafica], dir: 6, cmd: "MuiaStoria.capo_isoloto(true)" }], mia[:capo]))
    metti(map, evento(capi[1], 16, 8, [{ gfx: altra[:grafica], dir: 4, cmd: "MuiaStoria.capo_isoloto(false)" }], altra[:capo]))
  end

  def self.canoto_indrio
    gira_verso_zogador(ev(2243))
    dì("PESCADOR", _INTL("Go sentì un poco de casin. Go fato finta de gnente. Te porto indrio al molo?"))
    return if !pbConfirmMessage(_INTL("Te torni al Molo dei Bersaglieri?"))
    pbFadeOutIn do
      $game_player.moveto(*RIVO_MOLO)
      $game_player.center(*RIVO_MOLO)
      $game_player.turn_down
      $game_map.update
    end
  end

  def self.capo_isoloto(mio)
    d = mio ? mia : altra
    gira_verso_zogador(pbMapInterpreter&.get_self)
    if mio
      nome = GameData::Species.get(d[:leggendario]).name
      dì(d[:capo], _INTL("{1} xe tuto tuo. Mi lo go sveià, la parte difizile la go fata mi.", nome))
      dì(d[:capo], _INTL("Se el te manda a dormir i Pokémon, va' a curarli e torna. Lu no scampa. No el sa dove andar."))
    else
      dì(d[:capo], _INTL("El mio xe tornà a dormir. El me ga vardà, el ga sbadilià e el xe andà soto. Come mia moglie."))
    end
  end

  #-----------------------------------------------------------------------------
  # 1. I do capi
  #-----------------------------------------------------------------------------
  def self.scena_isoloto
    cinghio, henry, = gente(:isoloto)
    capo, perso = squadra == "cinghio" ? [cinghio, henry] : [henry, cinghio]
    d = mia
    a = altra
    if !scene["isoloto_visto"]
      ciacole([
        [cinghio, "CINGHIO", "Molila! Xe la MIA piova!"],
        [henry,   "HENRY",   "Molila ti! Xe el MIO sol! Me go za messo la crema!"],
        [nil, nil, "I do tien in man le pietre dela Copa. Una lusi blu, una lusi rossa. In mezo xe un ombrelon, verto per metà."],
        [cinghio, "CINGHIO", "Eco {NOME}! Diseghe ti chi che ga ragion!"],
        [henry,   "HENRY",   "No, dighe ti che el ga torto!"]
      ])
      scene["isoloto_visto"] = true
    end
    ciacole([
      [perso, a[:capo], "Qua se decidi tuto. Quatromila novezento e dodese pari, e una vitoria. Ogi xe la bona!"],
      [capo,  d[:capo], "{NOME}, vien qua de fianco. Do contro do. #{d[:moto]}"]
    ])
    return false if !pbConfirmMessage(_INTL("Te loti insieme a {1}?", d[:capo].capitalize))
    vinto = lota_squadre(
      [[a[:capo].capitalize, a[:tipo], a[:capo_pokemon], "...Pari?"],
       ["Luogotenente", a[:tipo_mulo], [[a[:pokemon][4], 0], [a[:pokemon][2], 1], [:CAMERUPT, 1]], "Mi iero qua solo per tignir l'ombrelon!"]],
      [d[:capo].capitalize, d[:tipo], d[:capo_pokemon]]
    )
    return false if !vinto
    ciacole([
      [perso, a[:capo], "Va ben. Te ga vinto. Ma la mia pietra la sveio istesso! SVEITE!"],
      [capo,  d[:capo], "Ah sì? E alora anca la mia! SVEITE PRIMA TI!"],
      [nil, nil, "Le pietre trema. El mar tasi. Anca i cocai tasi, e no iera mai sucesso."]
    ])
    risveglio
    $player.heal_party
    ciacole([
      [perso, a[:capo], "Go leto le istruzioni solo fin a 'svegliarlo'."],
      [capo,  d[:capo], "Mi gnanca quele."],
      [nil, nil, "#{nome_leggendario(altra)} sbadilia, el varda Trieste, el varda Muia, e el torna a dormir soto el mar."],
      [nil, nil, "#{nome_leggendario(mia)} inveze resta. El varda propio ti."],
      [capo,  d[:capo], "Orpo. El te ga scelto. Se no te lo ciapi, 'sta marea no va zo più, e mi go el bar in cantina."],
      [capo,  d[:capo], "Speta! Ciol questa. La gavevo in scarsela de quindese ani, per una ocasion bona. La go doprada solo come fermaporta."]
    ])
    if !scene["master"]
      scene["master"] = true if pbReceiveItem(:MASTERBALL)
    end
    ciacole([[nil, nil, "I tui Pokémon xe tuti in forma: la piova dela marea fa miracoli."]])
    return true
  end

  def self.nome_leggendario(d)
    return GameData::Species.get(d[:leggendario]).name
  end

  # La scena granda. Se in te un computer no la parti, la storia va avanti istesso.
  def self.risveglio
    pbBGMFade(1.0) rescue nil
    pbBGSStop rescue nil
    prima = Graphics.brightness
    begin
      MuiaRisveglio.new.cori
    ensure
      Graphics.brightness = prima
      $game_map.autoplay rescue nil
    end
  end

  # Co la scena xe finida el leggendario xe là davanti
  class << self
    alias muia_isoloto_aggiorna_fin scena unless method_defined?(:muia_isoloto_aggiorna_fin)
    def scena(ciave)
      prima = scena_fata?(ciave)
      muia_isoloto_aggiorna_fin(ciave)
      return if ciave != :isoloto || prima || !scena_fata?(:isoloto)
      pbFadeOutIn { ricarica_isoloto }
    end
  end

  # I eventi dela mapa xe zontai col suo setup: qua li taca al volo
  def self.ricarica_isoloto
    prima = $game_map.events.keys
    dati = $game_map.instance_variable_get(:@map)
    zonta_isoloto(MAPA_MOLO, dati)
    MuiaPersonagi.sposta(MAPA_MOLO, dati, dati.events.keys - prima)
    [EV_LEGGENDARIO, 2246, 2247].each do |id|
      next if prima.include?(id) || !dati.events[id]
      $game_map.events[id] = Game_Event.new($game_map.map_id, dati.events[id], $game_map)
    end
    $scene.disposeSpritesets
    $scene.createSpritesets
  end

  #-----------------------------------------------------------------------------
  # 2. La catura
  #-----------------------------------------------------------------------------
  def self.leggendario
    specie = mia[:leggendario]
    nome = nome_leggendario(mia)
    GameData::Species.play_cry(specie) rescue nil
    pbMessage(_INTL("{1} te varda. Soto de lu l'aqua {2}.", nome, specie == :KYOGRE ? _INTL("se alza e se sbassa, come che el respira") : _INTL("boi, pian pian")))
    return if !pbConfirmMessage(_INTL("Te lo sfidi?"))
    setBattleRule("single")
    setBattleRule("canLose")
    livel = [LIVEL_LEGGENDARIO, livel_max - 2].max
    WildBattle.start(specie, [livel, Settings::MAXIMUM_LEVEL].min)
    case $game_variables[1]
    when 4
      fin_dela_marea
    when 1
      pbMessage(_INTL("{1} se buta in aqua... e dopo un momento el torna su, più riposà de prima.", nome))
      dì(mia[:capo], _INTL("El fa sempre cussì! Te ga de ciaparlo, no de coparlo!"))
    when 2, 5
      $player.heal_party
      dì(mia[:capo], _INTL("Gnente, gnente. Ciol un spritz ai tui Pokémon. Eco, i xe come novi. Prova de novo!"))
    end
  end

  #-----------------------------------------------------------------------------
  # 3. El mar cala, la pietra e la pase
  #-----------------------------------------------------------------------------
  def self.fin_dela_marea
    scene["leggendario"] = true
    d = mia
    a = altra
    capo_ev, altro_ev = squadra == "cinghio" ? [ev(2246), ev(2247)] : [ev(2247), ev(2246)]
    pbFadeOutIn do
      ev(EV_LEGGENDARIO)&.erase
      ev(2243)&.erase
      $PokemonGlobal.surfing = false
      $game_player.moveto(*RIVO_MOLO)
      $game_player.center(*RIVO_MOLO)
      $game_player.turn_up
      capo_ev&.moveto(RIVO_MOLO[0] - 1, RIVO_MOLO[1])
      altro_ev&.moveto(RIVO_MOLO[0] + 1, RIVO_MOLO[1])
      [capo_ev, altro_ev].compact.each { |e| passi(e, PBMoveRoute::TURN_UP) }
      $game_map.update
    end
    pbMessage(_INTL("De novo sul molo. El ziel se rimargina come un taio, e el mar..."))
    $muia_marea_moto = :cala
    fin = System.uptime + 12
    speta_mapa(0.2) while System.uptime < fin && MuiaMarea.di(MAPA_MOLO) && MuiaMarea.di(MAPA_MOLO).livel >= 0
    speta_mapa(0.6)
    scene["marea"] = nil
    $muia_marea_moto = nil
    speta_mapa(0.2)
    ciacole([
      [nil, nil, "...el mar torna zo, pian. Lassa sul molo tre branzini, una scarpa e una multa de Tubo del 2009."],
      [altro_ev, a[:capo], "Se ga distudà tuto."],
      [capo_ev,  d[:capo], "E noi semo ancora qua. Fradici de una parte e brusai de l'altra."],
      [altro_ev, a[:capo], "Scolta... ma se piovi, la gente vien drento. E se xe sol, la gente sta fora."],
      [capo_ev,  d[:capo], "...Se gavessimo un bar solo, metà drento e metà fora..."],
      [altro_ev, a[:capo], "...ghe vendessimo spritz SEMPRE."],
      [nil, nil, "Quindese ani de barufe, e bastava far un conto."],
      [capo_ev,  d[:capo], "{NOME}, ciol. La pietra xe tua. Mi la usavo za per tignir ferme le ricevute."]
    ])
    pbReceiveItem(d[:gema]) if GameData::Item.exists?(d[:gema])
    ciacole([
      [capo_ev,  d[:capo], "Daghela a #{nome_leggendario(d)}. Con quela adosso, in lota, el torna come una volta. Più grando. E più rabià."],
      [altro_ev, a[:capo], "Alora se verzi! \"Da Henry e Cinghio\"!"],
      [capo_ev,  d[:capo], "\"Da Cinghio e Henry\"!"],
      [altro_ev, a[:capo], "HENRY E CINGHIO!"],
      [capo_ev,  d[:capo], "CINGHIO E HENRY!"]
    ])
    pbSEPlay("Exclaim") rescue nil
    ciacole([
      [nil, nil, "???: FERMI TUTI! Polizia Locale!"],
      [nil, nil, "TUBO: El nome xe \"Seràdo per ferie\". Ve go controlà la licenza."],
      [nil, nil, "TUBO: E ti, {NOME}... el Delfin Verde xe de novo in moto. Co te son pronto, parla col controlor. Mi... mi go de far una valisa. Cussì, per gnente."]
    ])
    pbFadeOutIn do
      capo_ev&.erase
      altro_ev&.erase
      aggiorna
    end
    $game_map.autoplay rescue nil
  end
end
