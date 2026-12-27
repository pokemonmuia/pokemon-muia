#===============================================================================
# Muia - Storia: el mar tra Muia e le isole (mape 163-181)
#
# Le isole dele palestre xe tacade a Muia per mar: co te ga Surf (4 bolli) te
# pol nodar fin là. Qua:
#   - scoi intorno ale isole ancora serade: i sparissi co l'isola se verzi, cola
#     stessa regola del controlor del Delfin Verde (MuiaIsole.vista?/fermo)
#   - Pokémon che noda, svola e salta fora de l'aqua, ogeti sui banchi de sabia
#   - el guardian del faro
# I nodadori che sfida xe in Muia Mondo (ALENADORI, 2001-2014).
# Le case (ricordamosse, osmiza...) xe in CASE de 005_Porte.rb.
# Nei file dele mape i scoi intorno ale isole NO ghe xe: li meti el zogo.
#===============================================================================
module MuiaMar
  SCOIO     = 335   # scoio in mezo al mar, no se passa gnanca con Surf
  DISTANZA  = 3     # quante casele de aqua resta tra la riva e i scoi

  # Zente sule isolete (posti in 036_Dati_Mar.rb):
  # chiave => [grafica, dir, [frasi], regalo o nil]   regalo: :OGETO o [:OGETO, quantità]
  TESTI = {
    molie_memo: ["NPC 24", 2, [
      "Mio marì Memo xe drento. El se ricorda tute le mosse de tuti i Pokémon del mondo.",
      "Dove che el ga lassà i ociai, inveze, mai."]],
    cartel_memo: ["", 2, ["MEMO EL RICORDAMOSSE. Sempre verto. Se no rispondo, me go dismentigà."]],
    bagnin: ["trainer_SWIMMER_M", 2, [
      "Son el bagnin. Regola numero uno: no se cori sula spiagia. Regola numero do: no se nega.",
      "Ciol 'sta fassa: chi che tien duro, no 'l va soto."], :FOCUSBAND],
    bagnante: ["trainer_SWIMMER_F", 2, [
      "Qua xe meio che ai Topolini: xe pien de sabia e no ghe xe nissun che te sburta."]],
    inventor: ["trainer_ENGINEER", 2, [
      "Go inventà una machina che fa corente col mar! Ogni tanto la fa anca el contrario.",
      "Ciol, xe un calamita. Me la go trovada tacada ala schena stamatina."], :MAGNET],
    osmizer: ["NPC 17", 2, [
      "Benvignù in osmiza! La sola osmiza del Golfo dove che se riva nodando.",
      "Persuto, ovi duri e un toco de pan: ecco, i tui Pokémon xe come novi!",
      "E ciol 'sta campanela. Co la soni, te torna la fame. E anca un poco de forza."], :SHELLBELL],
    vecio_briscola: ["NPC 11", 4, [
      "Zoghemo a briscola de quarantadò ani. Sempre la stessa partida.", "El bara. Ma bara mal, alora ghe lasso."]],
    vecio_briscola2: ["NPC 17", 6, [
      "Son partì de casa per comprar el pan nel 1984. No sta dirghe a mia molie dove che son."]],
    mulo_sabia: ["trainer_TUBER2_M", 2, [
      "Go fato el Castel de Muia! Con la corda, i Mandrioi e tuto. Manca solo el sindaco: el iera massa grosso."]],
    pescador_fora: ["trainer_FISHERMAN", 2, [
      "Sst! Go una boca de sete chili soto la zatera. Xe tre ani che la go."]],
    siora_mar: ["trainer_BEAUTY", 2, [
      "Dovevo star qua un'oreta a ciapar el sol. Xe agosto? No? Orpo.",
      "Ciol 'sta campanela, la me ga calmà tanto. Fin massa."], :SOOTHEBELL],
    naufrago: ["trainer_HIKER", 2, [
      "SON SALVO! ...Ah. No te ga una barca. Te son vignù nodando anca ti.",
      "Xe do setimane che son qua. A trezento metri de Caliterna. Ma la corente, te sa...",
      "Ciol, go trovà 'sta ongia in sabia. Per gratar la schena la xe un spetacolo."], :QUICKCLAW],
    vecio_tartaruga: ["NPC 17", 2, [
      "Una volta qua vigniva le tartarughe. Po' xe rivà el turismo. Desso vien solo i triestini.",
      "Le perle ghe xe ancora. Varda in tera."]],
    siora_erbe: ["trainer_AROMALADY", 2, [
      "No sta tocar i funghi rossi. No sta tocar gnanca quei viola. Insoma, no sta tocar.",
      "'Sta radise inveze la fa ben. La go provada su mio marì, e el camina ancora."], :BIGROOT],
    sienziato_neve: ["trainer_SCIENTIST", 2, [
      "Un toco de giazaio se ga stacà e xe rivà fin qua. Drento ghe xe una pietra che no go mai visto.",
      "I disi che la servi a un Glalie. Mi go fredo e basta. Ciol 'sta fassa, che no te svegni."], :FOCUSSASH],
    mulo_pupazi: ["trainer_TUBER2_M", 2, [
      "Go fato tre pupazi e ghe go dà un nome: Gigi, Toni e Pina. Pina xe quela che me fa paura."]],
    esplorator: ["trainer_CAMPER", 6, [
      "Semo in mission: trovar tute le isole del Golfo. Fin desso ne gavemo trovà una. Questa.",
      "Ciol, el xe un ovo che porta fortuna. Chi che lo tien impara prima."], :LUCKYEGG],
    esploratora: ["trainer_PICNICKER", 4, [
      "Go segnà sula carta dove che xe le do isole gemele: una a nord e una a sud, tute do piene de fiori.",
      "I disi che le protegi un fradel e una sorela che svola. Mi go visto solo cocai."]],
    medium: ["trainer_CHANNELER", 2, [
      "I spiriti me disi che te vignirà una persona bagnada. Ah, te son ti.",
      "Ciol 'sto bilieto. No sta lezerlo a vose alta. Dopo mezanote gnanca a vose bassa."], :SPELLTAG],
    contadin: ["NPC 17", 2, [
      "A Muia no ghe iera più posto per l'orto. Alora lo go fato qua. Cussì no me ruba più i pomodori.",
      "Ciol do frutini. Tre, va, che te son magro."], [:LUMBERRY, 3]],
    vulcanologo: ["trainer_SCIENTIST", 6, [
      "Tuto soto controlo! El vulcan xe distudà. Quel fumo xe... el mio pranzo.",
      "Ciol un toco de carbon. Per la grilia, se la va mal."], :CHARCOAL],
    maga: ["trainer_PSYCHIC_F", 2, [
      "Savevo che te vignivi. Savevo anca che te vignivi più tardi. Go sbalià.",
      "Ciol 'sto cuciar. Lo go piegà vardandolo. Mia mama iera furiosa."], :TWISTEDSPOON],
    dragonier: ["trainer_TAMER", 2, [
      "I disi che qua ghe dormissi un dragon. Mi lo speto de vinti ani. Per desso xe vignù un Magikarp.",
      "Ciol 'sto dente. Lo go trovà drento la mia scarpa. No domando altro."], :DRAGONFANG],
    eremita: ["trainer_BLACKBELT", 2, [
      "Vivo solo, in silenzio, lontan de tuto. ...Conta! Cossa xe de novo a Muia? Chi ga vinto la Copa?",
      "Ciol la mia zintura. A mi me la ga strenta massa i sardoni impanai."], :EXPERTBELT],
    fotografa: ["trainer_LADY", 2, [
      "Son qua per fotografar un Wailord. Fin desso go zento foto de aqua.",
      "Ciol 'sta lente. Mi ormai vedo meio senza."], :WIDELENS]
  }
  # Questi sta soto aqua e salta fora ogni tanto; i altri noda a gala
  SALTA = [:MAGIKARP, :GOLDEEN, :REMORAID, :LUVDISC, :HORSEA, :CARVANHA]

  FRASI = {
    MAGIKARP:  "Un Magikarp salta fora de l'aqua! El te ga sbrufà tuto.",
    GOLDEEN:   "Un Goldeen fa un salto de balerina! El vol i aplausi.",
    REMORAID:  "Un Remoraid ga ciapà la mira. Proprio su de ti!",
    LUVDISC:   "Un Luvdisc salta pien de amor. Ma el morsiga!",
    HORSEA:    "Un Horsea te spuda aqua in tel ocio!",
    CARVANHA:  "Un Carvanha salta coi denti de fora. El ga fame!",
    LAPRAS:    "Un Lapras! El canta una canzon vecia, de quei che no xe più tornai in porto...",
    MANTYKE:   "Un Mantyke scivola sul'aqua come un tovaiol col vento.",
    WAILMER:   "Un Wailmer te varda. Xe come una boa, ma rabiada.",
    TENTACOOL: "Un Tentacool! Ocio che el brusa!",
    SEEL:      "Un Seel bati le pinne. El sburta l'aqua verso de ti!",
    SPHEAL:    "Un Spheal gira su se stesso come una bala. El te vien indosso!",
    CHINCHOU:  "Un Chinchou impiza la luse. No el xe un fanal!",
    WINGULL:   "Un Wingull svola basso. El vol el tuo panin!",
    BUIZEL:    "Un Buizel fa le corse coi motoscafi. Desso el vol farle con ti!",
    STARYU:    "Un Staryu brila a pel de aqua. El bati come un cuor!"
  }

  module_function

  #-----------------------------------------------------------------------------
  # Scoi intorno ale isole serade
  #-----------------------------------------------------------------------------
  def verta?(n)
    return n < MuiaIsole.verte && (MuiaIsole.vista?(n) || !MuiaIsole.fermo)
  end

  # Casele (index in data) dove va i scoi: un anel a DISTANZA dala tera, e le
  # casele de aqua sul bordo dela mapa che xe ancora più vizine.
  def anel(map, tileset)
    w = map.width
    h = map.height
    mar = Array.new(w * h) { |i| casela_mar?(map, tileset, i % w, i / w) }
    dist = Array.new(w * h) { |i| mar[i] ? nil : 0 }
    giro = (0...w * h).reject { |i| mar[i] }
    until giro.empty?
      dopo = []
      giro.each do |i|
        vizine(i, w, h) do |j|
          next if dist[j]
          dist[j] = dist[i] + 1
          dopo.push(j)
        end
      end
      giro = dopo
    end
    bordo = (0...w * h).select { |i| i % w == 0 || i % w == w - 1 || i < w || i >= w * (h - 1) }
    # solo el mar de fora, no i laghi drento l'isola
    fora = {}
    giro = bordo.select { |i| mar[i] }
    giro.each { |i| fora[i] = true }
    while (i = giro.shift)
      vizine(i, w, h) do |j|
        next if fora[j] || !mar[j]
        fora[j] = true
        giro.push(j)
      end
    end
    orlo = {}
    bordo.each { |i| orlo[i] = true }
    return fora.keys.select { |i| dist[i] == DISTANZA || (orlo[i] && dist[i] && dist[i] < DISTANZA) }
  end

  def vizine(i, w, h)
    yield i - 1 if i % w > 0
    yield i + 1 if i % w < w - 1
    yield i - w if i >= w
    yield i + w if i < w * (h - 1)
  end

  # Aqua, anca se ghe xe sora un toco de giazo o una barca; un pontil inveze xe tera
  def casela_mar?(map, tileset, x, y)
    [2, 1, 0].each do |z|
      id = map.data[x, y, z]
      next if id == 0
      return true if GameData::TerrainTag.try_get(tileset.terrain_tags[id]).can_surf
      return false if tileset.passages[id] & 0x0f != 0x0f && tileset.priorities[id] == 0
    end
    return false
  end

  def sera(map_id, map, tileset)
    n = MuiaIsole.isola(map_id)
    return if !n || verta?(n)
    data = map.data.dup   # la mapa leta in anticipo no la va tocada
    veci = {}
    anel(map, tileset).each do |i|
      x = i % map.width
      y = i / map.width
      veci[[x, y]] = data[x, y, 0]
      data[x, y, 0] = SCOIO
    end
    map.data = data
    map.instance_variable_set(:@muia_scoi, veci)
  end

  # Co un'isola se verzi mentre la xe za caricada, i scoi va via subito
  def verzi_isole
    return if !$map_factory
    cambià = false
    $map_factory.maps.each do |gm|
      n = MuiaIsole.isola(gm.map_id)
      map = gm.instance_variable_get(:@map)
      veci = n && map&.instance_variable_get(:@muia_scoi)
      next if !veci || !verta?(n)
      veci.each { |(x, y), id| map.data[x, y, 0] = id }
      map.instance_variable_set(:@muia_scoi, nil)
      cambià = true
    end
    $scene.map_renderer&.refresh if cambià && $scene.is_a?(Scene_Map)
  end

  # Rivà su un'isola nodando: val come esserghe rivà col Delfin Verde
  def rivà(map_id)
    n = MuiaIsole.isola(map_id)
    return if !n || !verta?(n)
    $game_self_switches[[map_id, 1801, "A"]] = true
  end

  # Svolando no se ateri su un'isola ancora serada (Muia Volo)
  def serada?(map_id)
    n = MuiaIsole.isola(map_id)
    return !n.nil? && !verta?(n)
  end

  #-----------------------------------------------------------------------------
  # Pokémon, ogeti e faro
  #-----------------------------------------------------------------------------
  def bestia(id)
    dati = BESTIE.find { |b| b[0] == id }
    return if !dati
    MuiaStoria.lota_bestia(id, dati[4], FRASI[dati[4]], false)
  end

  # Ombra soto aqua, po' el salto (oto quadri: do righe del foglio), po' de novo soto
  def giro_salto(grafica, id)
    r = RPG::MoveRoute.new
    r.repeat = true
    r.skippable = true
    r.list = []
    quadro = proc { |dir, n, speta|
      r.list.push(RPG::MoveCommand.new(41, [grafica, 0, dir, n]))
      r.list.push(RPG::MoveCommand.new(15, [speta]))
    }
    (5 + (id % 4)).times { |i| quadro.call(2, i % 4, 10) }
    [4, 6].each { |dir| 4.times { |n| quadro.call(dir, n, 2) } }
    4.times { |n| quadro.call(8, n, 3) }
    r.list.push(RPG::MoveCommand.new(0))
    return r
  end

  def evento_bestia(id, x, y, specie, bolli)
    gfx = "Muia #{specie.to_s.capitalize}"
    pagina = { gfx: gfx, cmd: "MuiaMar.bestia(#{id})", move: 1, step: true }
    pagina[:var] = [MuiaStoria::VAR_MEDAJE, bolli] if bolli > 0
    ev = MuiaStoria.evento(id, x, y, [pagina], "#{specie.to_s.capitalize} selvadego")
    if SALTA.include?(specie)
      pg = ev.pages[0]
      pg.move_type = 3
      pg.move_route = giro_salto(gfx, id)
      pg.step_anime = false
      pg.walk_anime = false
      pg.direction_fix = true
    end
    return ev
  end

  def guardian_faro
    MuiaStoria.dì("GUARDIAN", _INTL("Orpo, una persona! Xe tre setimane che parlo solo col faro. E lu me rispondi a lampi."))
    MuiaStoria.dì("GUARDIAN", _INTL("De qua se vedi tute le isole. Quele coi scoi intorno xe ancora serade: vinci i bolli e i scoi va soto soli."))
    if pbConfirmMessage(_INTL("Te vol riposar un poco e meter a posto i tui Pokémon?"))
      pbMEPlay("Pkmn healing")
      $player.heal_party
      pbWait(1.5)
      MuiaStoria.dì("GUARDIAN", _INTL("Ecco, come novi. Go anca el cafè, ma xe de marti passà."))
    else
      MuiaStoria.dì("GUARDIAN", _INTL("Va ben. Se te cambi idea, son qua. Dove te vol che vado?"))
    end
  end

  def ciapai
    v = ($game_variables[MuiaStoria::VAR_BAR].is_a?(Hash) ? $game_variables[MuiaStoria::VAR_BAR] : ($game_variables[MuiaStoria::VAR_BAR] = {}))
    return v[:regali] ||= {}
  end

  # Zente sule isolete: i conta la sua e, la prima volta, qualchedun te dà qualcossa
  def conta(chiave)
    return pirata if chiave == :pirata
    _gfx, _dir, frasi, regalo = TESTI[chiave]
    evento = pbMapInterpreter&.get_self
    MuiaStoria.gira_verso_zogador(evento) if evento
    if chiave == :osmizer
      pbMessage(_INTL("{1}", _INTL(frasi[0])))
      pbMEPlay("Pkmn healing")
      $player.heal_party
      pbWait(1.5)
      pbMessage(_INTL("{1}", _INTL(frasi[1])))
      frasi = frasi[2..]
      return if ciapai[[:mar, chiave]]
    elsif regalo && ciapai[[:mar, chiave]]
      pbMessage(_INTL("{1}", _INTL(frasi[0])))
      return
    end
    frasi.each { |f| pbMessage(_INTL("{1}", _INTL(f))) }
    return if !regalo
    ogeto, quanti = regalo
    ciapai[[:mar, chiave]] = true if pbReceiveItem(ogeto, quanti || 1)
  end

  # El pirata te dà la ciave del baul se te sa cossa che xe un capo in b
  def pirata
    if ciapai[[:mar, :ciave]]
      MuiaStoria.dì("PIRATA", _INTL("La ciave te la ga, no? Alora verzi! Mi son in pension."))
      return
    end
    MuiaStoria.dì("PIRATA", _INTL("Alto là! Son l'ultimo pirata del Golfo. El baul xe mio. Cioè, el iera de un altro."))
    MuiaStoria.dì("PIRATA", _INTL("Te dago la ciave solo se te son de 'ste parti. Rispondi: cossa xe un CAPO IN B?"))
    risposte = [_INTL("El comandante dela barca"), _INTL("Un cafè macià in bicer"), _INTL("El secondo capo palestra")]
    if pbMessage(_INTL("PIRATA: Alora?"), risposte, -1) == 1
      MuiaStoria.dì("PIRATA", _INTL("Bravo! Te son dei nostri. Ciol la ciave, e se te torni portime un capo in b."))
      ciapai[[:mar, :ciave]] = true
    else
      MuiaStoria.dì("PIRATA", _INTL("Foresto! Va' in un bar, ordina un cafè e torna co te ga capì."))
    end
  end

  def baul(id)
    if !ciapai[[:mar, :ciave]]
      pbMessage(_INTL("El baul xe serà a ciave. Sora xe scrito: \"DOMANDIGHE AL PIRATA\"."))
      return
    end
    pbMessage(_INTL("Clac! El baul se verzi."))
    return if !pbReceiveItem(:AMULETCOIN)
    pbReceiveItem(:NUGGET, 3)
    $game_self_switches[[$game_map.map_id, id, "A"]] = true
    $game_map.need_refresh = true
  end

  # Memo el Ricordamosse: el ghe fa tornar in mente ai Pokémon le mosse desmentigade
  def ricordamosse
    MuiaStoria.dì("MEMO", _INTL("Son Memo, el Ricordamosse! Ghe fazo tornar in mente ai Pokémon le mosse che i ga dismentigà. No costa gnente: me basta la compagnia."))
    loop do
      break if !pbConfirmMessage(_INTL("MEMO: Te vol che un tuo Pokémon se ricordi una mossa?"))
      pbChoosePokemon(1, 3, proc { |p| p.can_relearn_move? }, true)
      quala = pbGet(1)
      break if quala < 0
      pkmn = $player.party[quala]
      if pkmn.egg?
        MuiaStoria.dì("MEMO", _INTL("Quel xe un ovo, mulo. Cossa te vol che el se ricordi?"))
      elsif !pkmn.can_relearn_move?
        MuiaStoria.dì("MEMO", _INTL("{1} se ricorda za tuto. Beato lu.", pkmn.name))
      elsif pbRelearnMoveScreen(pkmn)
        MuiaStoria.dì("MEMO", _INTL("Ecco! Visto? Bastava pensarghe un poco."))
      end
    end
    MuiaStoria.dì("MEMO", _INTL("Torna quando te vol. E se te vedi i mii ociai, dimelo."))
  end

  def zonta(map_id, map)
    (OGETI + MEGA).each do |id, m, x, y, ogeto|
      next if m != map_id
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(#{id}, :#{ogeto})", fix: true },
                                                         { self: "A", through: true }]))
    end
    BESTIE.each do |id, m, x, y, specie, bolli|
      next if m != map_id || !MuiaStoria.bestia_in_giro?(id)
      MuiaStoria.metti(map, evento_bestia(id, x, y, specie, bolli))
    end
    ZENTE.each do |id, m, x, y, chi|
      next if m != map_id
      gfx, dir = { guardian_faro: ["trainer_SAILOR", 2], pirata: ["trainer_BIKER", 2] }[chi] || TESTI[chi]
      cmd = chi == :guardian_faro ? "MuiaMar.guardian_faro" : "MuiaMar.conta(:#{chi})"
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y, [{ gfx: gfx, dir: dir, cmd: cmd }], "Zente del mar"))
    end
    PORTE.each do |id, m, x, y, chi|
      next if m != map_id
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y, [{ trig: 1, through: true, cmd: "MuiaStoria.entra(:#{chi}, #{m}, #{x}, #{y})" }], "Porta"))
    end
    BAULI.each do |id, m, x, y, _chi|
      next if m != map_id
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y, [{ gfx: "Muia Baul", fix: true, cmd: "MuiaMar.baul(#{id})" },
                                                         { self: "A", gfx: "Muia Baul", dir: 4, fix: true }], "Baul del pirata"))
    end
  end
end

EventHandlers.add(:on_game_map_setup, :muia_mar,
  proc { |map_id, map, tileset|
    MuiaMar.sera(map_id, map, tileset)
    MuiaMar.zonta(map_id, map)
  }
)

EventHandlers.add(:on_enter_map, :muia_mar,
  proc { |_vecia|
    MuiaMar.verzi_isole
    MuiaMar.rivà($game_map.map_id)
  }
)
