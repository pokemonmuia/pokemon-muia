#===============================================================================
# Muia Componenti - Megaevoluzioni
#
# - In Piazza Marconi (mapa 42) el Profesor Gasparo te dà el Megacerchio e la
#   megapietra del to starter (var 7: 1 Froakie, 2 Torchic, 3 Chikorita).
# - Le altre megapietre xe sconte in Poké Ball in giro par Muja (MEGA_BALE).
#   I eventi vien zontai quando la mapa se carica, come quei de Muia Mondo:
#   i file Map*.rxdata no vien tocai. ID novi: 975 (Gasparo), 976-1018 (bale).
#   Blazikenite e Greninjite le dà solo Gasparo (Meganiumite xe anca sconta:
#   Chikorita se ciapa nel'erba).
# - L'animazion xe sempre quela del Deluxe Battle Kit (pbShowMegaEvolution),
#   anca se nele opzioni le animazioni de lota xe studade.
# - Mega Sol (abilità de MegaMeganium, Leggende Z-A): le mosse de 'sto
#   Pokémon va come col sol forte, anca senza sol.
#===============================================================================
module MuiaMega
  GASPARO = [975, 42, 31, 10, "trainer_SCIENTIST", 4]
  NOME    = "PROF. GASPARO"

  # Megapietra del starter (var 7)
  PIETRA_STARTER = { 1 => :GRENINJITE, 2 => :BLAZIKENITE, 3 => :MEGANIUMITE }
  # Se la var 7 no xe giusta, se varda chi che ga in squadra
  FAMEJE = {
    :GRENINJITE  => [:FROAKIE, :FROGADIER, :GRENINJA],
    :BLAZIKENITE => [:TORCHIC, :COMBUSKEN, :BLAZIKEN],
    :MEGANIUMITE => [:CHIKORITA, :BAYLEEF, :MEGANIUM]
  }

  # Poké Ball con megapietre: [ID, mapa, x, y, pietra]
  # Solo pietre de Pokémon che se pol ciapar o comprar nel zogo (erba, acqua,
  # ami, bar, scambi; Gengar, Steelix e Scizor salta fora za evolui nel'erba
  # ai livei alti). Tolte (ID 983, 992, 996, 997, 999, 1014 no se dopra più):
  # Alakazam (solo scambio), Charizard, Blaziken e Greninja (solo starter),
  # Glalie (Snorunt no se trova).
  MEGA_BALE = [
    [976,  22, 33,  9, :GYARADOSITE],     # Molo dei Bersaglieri
    [977,  76, 35, 13, :SWAMPERTITE],     # Mandracchio
    [978,  77, 32,  6, :BLASTOISINITE],   # Circolo della Vela
    [979,  78, 55,  4, :SHARPEDONITE],    # Punta Molo C. Colombo
    [980,  81, 29,  2, :AMPHAROSITE],     # Caliterna
    [981,  83,  4, 12, :MANECTITE],       # Vecchio Squero
    [982,  85, 30, 26, :KANGASKHANITE],   # Piazza dela Repubblica
    [984,  88,  7,  4, :PIDGEOTITE],      # Coppa Rotatoria
    [985,  91, 10, 13, :GENGARITE],       # Calle Puccini (Alta)
    [986,  92, 11,  2, :GALLADITE],       # Via Roma_2
    [987,  93, 18,  4, :AGGRONITE],       # Salita dele Mura
    [988,  94, 10,  8, :LUCARIONITE],     # Ricreatorio
    [989,  95,  8, 18, :LOPUNNITE],       # Via Mazzini / Parco giochi
    [990,  96,  9, 14, :VENUSAURITE],     # Giardinetti D'Europa
    [991,  97, 19, 24, :HERACRONITE],     # Via D'Annunzio
    [993,  99,  6,  4, :METAGROSSITE],    # Via S. Giovanni_2
    [994, 100, 14,  4, :SCIZORITE],       # Via Singolo
    [995, 101, 10,  2, :STEELIXITE],      # Via S. Giovanni_3
    [998, 104,  5, 17, :HOUNDOOMINITE],   # Via Mazzarei
    [1000, 106,  3,  8, :MEGANIUMITE],    # Viale XXV Aprile
    [1001, 107,  6,  8, :ALTARIANITE],    # Via S. Giovanni_4
    [1002, 108, 22,  6, :ABSOLITE],       # Via Bembo
    [1003, 109,  3, 28, :GARDEVOIRITE],   # Via Borgolauro
    [1004, 110, 19, 43, :CAMERUPTITE],    # Via D'Annunzio (sora)
    [1005, 132,  4,  1, :MEDICHAMITE],    # Piazza S. Lucia (in cima ala strada de sora)
    [1006, 131,  8,  9, :TYRANITARITE],   # Castello di Muggia (prati soto i muri)
    [1007, 131, 39, 21, :SALAMENCITE],    # Castello di Muggia (in fondo a destra)
    [1008, 128,  4, 26, :SLOWBRONITE],    # Lungomare Venezia
    [1009, 128, 38, 14, :BEEDRILLITE],    # Lungomare Venezia
    [1010,  76,  9,  8, :MAWILITE],       # Mandracchio
    [1011,  97,  3, 27, :PINSIRITE],      # Via D'Annunzio
    [1012, 104, 18, 11, :SABLENITE],      # Via Mazzarei
    [1013, 109, 12, 24, :BANETTITE],      # Via Borgolauro
    [1015, 106, 10, 25, :ABOMASITE],      # Viale XXV Aprile
    [1016,  81, 45,  9, :SCEPTILITE],     # Caliterna
    [1017,  96,  7, 19, :GARCHOMPITE],    # Giardinetti D'Europa
    [1018,  22, 41, 13, :AERODACTYLITE]   # Molo dei Bersaglieri
  ]

  module_function

  def dati
    return {} if !$PokemonGlobal
    $PokemonGlobal.instance_variable_set(:@muia_mega, {}) if !$PokemonGlobal.instance_variable_get(:@muia_mega)
    return $PokemonGlobal.instance_variable_get(:@muia_mega)
  end

  def tuti_pokemon
    ret = $player ? $player.party.compact : []
    if $PokemonStorage
      $PokemonStorage.maxBoxes.times do |b|
        $PokemonStorage.maxPokemon(b).times { |i| p = $PokemonStorage[b, i]; ret << p if p }
      end
    end
    return ret
  end

  def pietra_starter
    pietra = PIETRA_STARTER[$game_variables[MuiaStoria::VAR_STARTER]] rescue nil
    return pietra if pietra
    tuti_pokemon.each do |pkmn|
      FAMEJE.each { |p, fam| return p if fam.include?(pkmn.species) }
    end
    return nil
  end

  def nome_starter(pietra)
    fam = FAMEJE[pietra]
    return "" if !fam
    return GameData::Species.get(fam.last).name
  end

  #-----------------------------------------------------------------------------
  # Profesor Gasparo
  #-----------------------------------------------------------------------------
  def gasparo
    evento = pbMapInterpreter&.get_self
    evento.turn_toward_player if evento
    d = dati
    if d[:pietra_starter]
      pbMessage(_INTL("{1}: Le megapietre xe sconte in Poké Ball per tuta Muia: dai moli fin al Castel. Varda ben nei cantoni!", NOME))
      pbMessage(_INTL("{1}: Ricordite: in lota una megaevoluzion sola, e el Pokémon deve tignir in man la sua pietra.", NOME))
      return
    end
    if !d[:cerchio]
      pbMessage(_INTL("{1}: Ehi, ti! Sì, proprio ti, col zaino. Te go visto rivar coi tui Pokémon.", NOME))
      pbMessage(_INTL("{1}: Son el profesor Gasparo, studio la megaevoluzion. Ve' qua che te fazo veder una roba.", NOME))
      pbMessage(_INTL("{1}: Questo xe el Megacerchio, el megabracial. Con questo al polso, el tuo Pokémon pol megaevolverse in lota.", NOME))
      return if !pbReceiveItem(:MEGARING)
      d[:cerchio] = true
    end
    pietra = pietra_starter
    if !pietra
      pbMessage(_INTL("{1}: Per la megapietra del tuo primo Pokémon torna quando te ga un compagno de viagio.", NOME))
      return
    end
    pbMessage(_INTL("{1}: E questa xe per el tuo primo compagno: quando el diventa {2}, el pol megaevolverse!", NOME, nome_starter(pietra)))
    return if !pbReceiveItem(pietra)
    d[:pietra_starter] = true
    pbMessage(_INTL("{1}: Dàghela de tignir al Pokémon, e in lota struca el boton MEGA prima de sceglier la mossa.", NOME))
    pbMessage(_INTL("{1}: Altre megapietre xe sconte in Poké Ball in giro per Muia, e qualcheduna su le isolete in mezo al mar. Se te le trovi, ocio a chi che te le dà de tignir!", NOME))
  end

  #-----------------------------------------------------------------------------
  # Poké Ball con le megapietre
  #-----------------------------------------------------------------------------
  def balon(id)
    dati_bala = MEGA_BALE.find { |b| b[0] == id }
    return if !dati_bala
    pietra = dati_bala[4]
    return if !GameData::Item.exists?(pietra)
    if pbItemBall(pietra)
      $game_self_switches[[$game_map.map_id, id, "A"]] = true
      $game_map.need_refresh = true
    end
  end

  def zonta(map_id, map)
    if map_id == GASPARO[1]
      id, _m, x, y, grafica, dir = GASPARO
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y,
        [{ gfx: grafica, dir: dir, cmd: "MuiaMega.gasparo" }], "Muia Mega #{id}"))
    end
    MEGA_BALE.each do |id, m, x, y, _pietra|
      next if m != map_id
      MuiaStoria.metti(map, MuiaStoria.evento(id, x, y,
        [{ gfx: "Object ball", cmd: "MuiaMega.balon(#{id})", fix: true },
         { self: "A", through: true }], "Muia Mega #{id}"))
    end
  end
end

EventHandlers.add(:on_game_map_setup, :muia_mega,
  proc { |map_id, map, _tileset|
    begin
      MuiaMega.zonta(map_id, map)
    rescue StandardError
    end
  }
)

#-------------------------------------------------------------------------------
# Animazion: sempre quela del Deluxe Battle Kit
#-------------------------------------------------------------------------------
class Battle
  def pbAnimateMegaEvolution(battler)
    @scene.pbShowMegaEvolution(battler.index)
    battler.pokemon.makeMega
    battler.form_update(true)
  end
end

#-------------------------------------------------------------------------------
# Mega Sol: le mosse del Pokémon va come col sol forte
#-------------------------------------------------------------------------------
class Battle::Battler
  alias muia_megasol_effectiveWeather effectiveWeather
  def effectiveWeather
    ret = muia_megasol_effectiveWeather
    if [:None, :Rain, :Sandstorm, :Hail, :Snow].include?(ret) && @battle && !@battle.pbCheckGlobalAbility(:AIRLOCK) &&
       !@battle.pbCheckGlobalAbility(:CLOUDNINE) && hasActiveAbility?(:MEGASOL)
      return :Sun
    end
    return ret
  end
end

#-------------------------------------------------------------------------------
# Animazion mega: se la salta con A (do volte, cussì no se la salta par
# sbaglio co l'ultimo messagio) o col tasto Funzion come prima.
# El boton in basso (skip_button.png) desso disi "SALTA" col tasto A.
#-------------------------------------------------------------------------------
class Battle::Scene
  MUIA_A_PAR_SALTAR = 2

  def pbShowMegaEvolution(idxBattler)
    megaAnim = Animation::BattlerMegaEvolve.new(@sprites, @viewport, idxBattler, @battle)
    premude = 0
    loop do
      premude += 1 if Input.trigger?(Input::USE)
      if Input.press?(Input::ACTION) || premude >= MUIA_A_PAR_SALTAR
        pbPlayCancelSE
        break
      end
      megaAnim.update
      pbUpdate
      break if megaAnim.animDone?
    end
    megaAnim.dispose
  end
end
