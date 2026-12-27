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
# Nei file dele mape i scoi intorno ale isole NO ghe xe: li meti el zogo.
#===============================================================================
module MuiaMar
  SCOIO     = 335   # scoio in mezo al mar, no se passa gnanca con Surf
  DISTANZA  = 3     # quante casele de aqua resta tra la riva e i scoi
  FARO      = [169, 25, 25]

  # [ID, mapa, x, y, ogeto]
  OGETI = [
    [2015, 165, 15, 23, :DIVEBALL],
    [2016, 168, 20, 44, :NEVERMELTICE],
    [2017, 169, 35, 21, :RARECANDY],
    [2018, 169, 27, 22, :BIGPEARL],
    [2019, 170,  9, 36, :WATERSTONE],
    [2020, 174,  9, 42, :PPUP],
    [2021, 178, 23, 17, :MYSTICWATER],
    [2022, 180,  9, 56, :MAXREVIVE],
    [2023, 181, 25, 10, :STARPIECE]
  ]

  # Pokémon che se vedi in giro: te ghe parli e parti la lota (come in Piazza S. Lucia).
  # [ID, mapa, x, y, specie, bolli minimi]
  BESTIE = [
    [2024, 163, 12, 123, :MAGIKARP,  0],
    [2025, 163, 11,  50, :STARYU,    0],
    [2026, 165,  9,  31, :HORSEA,    0],
    [2027, 165, 23,  31, :WINGULL,   0],
    [2028, 166,  1,   0, :TENTACOOL, 0],
    [2029, 166, 10,  36, :MAGIKARP,  0],
    [2030, 164, 12,  11, :HORSEA,    0],
    [2031, 167, 31,   4, :TENTACOOL, 0],
    [2032, 168, 18,  16, :SEEL,      0],
    [2033, 168, 12,  12, :SPHEAL,    0],
    [2034, 168, 34,  81, :WAILMER,   0],
    [2035, 169, 29,  40, :SPHEAL,    0],
    [2036, 169, 38,  33, :MAGIKARP,  0],
    [2037, 169, 50,  13, :LAPRAS,    5],
    [2038, 170,  6,  45, :CHINCHOU,  0],
    [2039, 170, 13,   3, :MAGIKARP,  0],
    [2040, 171,  6,  39, :CHINCHOU,  0],
    [2041, 171, 18,  43, :HORSEA,    0],
    [2042, 172, 32,   6, :MANTYKE,   0],
    [2043, 173, 13,  24, :GOLDEEN,   0],
    [2044, 173, 18,  10, :WINGULL,   0],
    [2045, 174,  2,  79, :CARVANHA,  0],
    [2046, 174, 14,  15, :LUVDISC,   0],
    [2047, 174, 14,  37, :WAILMER,   0],
    [2048, 175,  2,  11, :CHINCHOU,  0],
    [2049, 176, 34,  10, :MAGIKARP,  0],
    [2050, 177,  1,   2, :BUIZEL,    0],
    [2051, 177, 34,  17, :REMORAID,  0],
    [2052, 178, 17,  37, :GOLDEEN,   0],
    [2053, 178,  6,  15, :WINGULL,   0],
    [2054, 179,  3,   4, :LUVDISC,   0],
    [2055, 180,  7,  23, :WINGULL,   0],
    [2056, 180,  5,  99, :CARVANHA,  0],
    [2057, 180,  9, 113, :WAILMER,   0],
    [2058, 181, 40,   8, :LUVDISC,   0],
    [2059, 181,  4,   2, :REMORAID,  0]
  ]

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

  def zonta(map_id, map)
    OGETI.each do |id, m, x, y, ogeto|
      next if m != map_id
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(#{id}, :#{ogeto})", fix: true },
                                                         { self: "A", through: true }]))
    end
    BESTIE.each do |id, m, x, y, specie, bolli|
      next if m != map_id || !MuiaStoria.bestia_in_giro?(id)
      MuiaStoria.metti(map, evento_bestia(id, x, y, specie, bolli))
    end
    return if map_id != FARO[0]
    MuiaStoria.metti(map, MuiaStoria.evento(2060, FARO[1], FARO[2], [{ gfx: "trainer_SAILOR", cmd: "MuiaMar.guardian_faro" }], "Guardian del faro"))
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
