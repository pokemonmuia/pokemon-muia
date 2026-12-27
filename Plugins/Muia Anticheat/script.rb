#===============================================================================
# Muia - Anticheat (versione 4): el Sindaco Pochibori te telefona, la mama te
# dà un consiglio, e ala terza el Sindaco te convoca in Comun
#
# Apena el zogador xe in mapa dopo Continua (e libero: gnente messagi, menu o
# eventi in corso), el zogo varda se la SQUADRA e la saccoccia ga senso
# (el PC no se controla: i Pokémon massa forti se pol lassar là).
#
#   1a volta: telefonata del Sindaco, e subito dopo la mama: "meti i Pokémon
#             massa forti nel PC fin che i altri no ghe riva".
#   2a volta: el Sindaco xe rabià: "xe l'ultima volta".
#   3a volta: el Sindaco te convoca in Comun, te ciol tuti i Pokémon, el zogo
#             salva e torna al titolo. Da quel momento quel salvataggio no se
#             pol più doprar: resta solo Nova partida.
# Se un controlo va ben (te ga ascoltà la mama) el conto torna a zero.
#
# El conto sta drento el salvataggio ($PokemonGlobal), come el resto dela
# partìa: NO se scrivi file a parte, NO se toca la letura dei salvataggi.
# L'unico salvataggio che se fa xe ala terza volta, con Game.save (el stesso
# che dopra el scambio online).
#
# Xe un deterente, no una seradura: el codice xe pubblico.
#===============================================================================
module MuiaAnticheat
  # Punti: roba impossibile = 3, livel massa alto par i bolli = 2,
  # livel massa alto par el tempo de zogo = 2, più de una Master Ball = 1.
  # Se el total riva a PUNTI_MASSIMI el salvataggio xe segnalà.
  PUNTI_MASSIMI = 3
  # Ala telefonata numero CIAMADE_MASSIME el Sindaco te convoca in Comun
  CIAMADE_MASSIME = 3

  # Livel massimo credibile = LIVEL_BASE + LIVEL_PAR_BOLLO * bolli
  LIVEL_BASE      = 25
  LIVEL_PAR_BOLLO = 8
  # Livel massimo credibile = LIVEL_PAR_TEMPO_BASE + minuti de zogo * LIVEL_AL_MINUTO
  LIVEL_PAR_TEMPO_BASE = 14
  LIVEL_AL_MINUTO      = 1.0

  # Frame de mapa da spetar dopo Continua prima de controlar
  FRAME_ATESA = 180

  @player_id = nil   # el zogador de la partìa za controlada
  @frame     = 0
  @fatto     = false
  @convoca   = false   # 3a volta: spetemo de esser in Comun davanti al Sindaco

  # Dove che te porta la convocazion: Comun de Muja (dentro), davanti al Sindaco
  COMUN_MAPA = 4
  COMUN_X    = 6
  COMUN_Y    = 4

  module_function

  #-----------------------------------------------------------------------------
  # Livei massimi credibili par i bolli e par el tempo de zogo
  #-----------------------------------------------------------------------------
  def massimi(player, stats)
    bolli = 0
    bolli = player.badge_count if player.respond_to?(:badge_count)
    minuti = 0.0
    minuti = stats.instance_variable_get(:@play_time).to_f / 60.0 if stats
    return [LIVEL_BASE + LIVEL_PAR_BOLLO * bolli,
            LIVEL_PAR_TEMPO_BASE + (minuti * LIVEL_AL_MINUTO), bolli, minuti]
  end

  # El livel fin al qual la squadra no se fa notar (quel che disi la mama)
  def livel_permesso(player, stats)
    mb, mt, _b, _m = massimi(player, stats)
    return [mb, mt].max.floor
  end

  #-----------------------------------------------------------------------------
  # Controlo dei dati: torna [punti, motivi]. Se varda solo la squadra.
  #-----------------------------------------------------------------------------
  def valuta(player, bag, stats)
    punti = 0
    motivi = []
    massimo_bolli, massimo_tempo, bolli, minuti = massimi(player, stats)
    pokemon = []
    pokemon.concat(player.party) if player && player.party.is_a?(Array)
    if player && player.party.is_a?(Array) && player.party.length > Settings::MAX_PARTY_SIZE
      punti += 3
      motivi.push("squadra massa granda")
    end
    piu_forte = 0
    pokemon.each do |pk|
      next if !pk || pk.egg?
      motivi_pk = pokemon_impossibile(pk)
      if !motivi_pk.empty?
        punti += 3
        motivi.push("#{pk.species}: #{motivi_pk.join(', ')}")
      end
      piu_forte = pk.level if pk.level > piu_forte
    end
    if piu_forte > massimo_bolli
      punti += 2
      motivi.push("livel #{piu_forte} con #{bolli} bolli")
    end
    if piu_forte > massimo_tempo
      punti += 2
      motivi.push("livel #{piu_forte} in #{minuti.round} minuti")
    end
    if bag
      masterball = 0
      bag.pockets.each do |tasca|
        (tasca || []).each do |item, qta|
          if !qta.is_a?(Integer) || qta < 0 || qta > Settings::BAG_MAX_PER_SLOT
            punti += 3
            motivi.push("#{item}: quantita #{qta}")
          end
          masterball += qta.to_i if item.to_s == "MASTERBALL"
        end
      end
      if masterball > 1
        punti += 1
        motivi.push("#{masterball} Master Ball")
      end
    end
    return [punti, motivi]
  end

  # Roba che un Pokémon no pol aver (lista de motivi, vuota se xe a posto)
  def pokemon_impossibile(pk)
    m = []
    max = Settings::MAXIMUM_LEVEL
    m.push("livel #{pk.level}") if pk.level < 1 || pk.level > max
    gr = pk.growth_rate
    if pk.level >= 1 && pk.level <= max
      m.push("esperienza #{pk.exp}") if pk.exp < gr.minimum_exp_for_level(pk.level)
      m.push("esperienza #{pk.exp}") if pk.level < max && pk.exp >= gr.minimum_exp_for_level(pk.level + 1)
    end
    m.push("PS #{pk.hp}/#{pk.totalhp}") if pk.hp > pk.totalhp || pk.hp < 0
    m.push("piu de 4 mosse") if pk.moves.length > Pokemon::MAX_MOVES
    ev_tot = 0
    GameData::Stat.each_main do |s|
      iv = pk.iv[s.id].to_i
      ev = pk.ev[s.id].to_i
      m.push("IV #{s.id} #{iv}") if iv < 0 || iv > Pokemon::IV_STAT_LIMIT
      m.push("EV #{s.id} #{ev}") if ev < 0 || ev > Pokemon::EV_STAT_LIMIT
      ev_tot += ev
    end
    m.push("EV totali #{ev_tot}") if ev_tot > Pokemon::EV_LIMIT
    return m
  rescue StandardError
    return []
  end

  # Torna [sospeto?, motivi] par i dati che ghe xe in memoria (partìa in corso)
  def sospeto_ora?
    punti, motivi = valuta($player, $bag, $stats)
    return [punti >= PUNTI_MASSIMI, motivi]
  rescue StandardError, SystemStackError
    return [false, []]
  end

  #-----------------------------------------------------------------------------
  # Ciamà a ogni frame de mapa
  #-----------------------------------------------------------------------------
  def tick
    return if !$scene.is_a?(Scene_Map) || !$player || !$game_temp || !$game_system || !$stats
    return if !$PokemonGlobal
    if @player_id != $player.object_id      # partìa nova o appena caricà
      @player_id = $player.object_id
      @frame = 0
      @fatto = false
      @convoca = false
    end
    if @convoca
      return if $game_map.map_id != COMUN_MAPA || !libero?
      @convoca = false
      in_comun
      return
    end
    return if @fatto
    @frame += 1
    return if @frame < FRAME_ATESA
    return if !libero?
    @fatto = true
    if $PokemonGlobal.muia_anticheat_bandio
      salvataggio_bandio
      return
    end
    sospeto, motivi = sospeto_ora?
    if !sospeto
      $PokemonGlobal.muia_anticheat_ciamade = 0
      return
    end
    $PokemonGlobal.muia_anticheat_ciamade += 1
    n = $PokemonGlobal.muia_anticheat_ciamade
    echoln("Muia Anticheat: segnalato (#{n}) #{motivi.inspect}")
    if n >= CIAMADE_MASSIME
      convocazion
    elsif n == CIAMADE_MASSIME - 1
      telefonata_ultima
    else
      telefonata
      telefonata_mama
    end
  rescue StandardError, SystemStackError
    @fatto = true
  end

  def libero?
    return false if $game_temp.in_menu || $game_temp.message_window_showing
    return false if pbMapInterpreterRunning? || $game_player.moving?
    return false if $game_temp.player_transferring || $game_temp.transition_processing
    return true
  end

  #-----------------------------------------------------------------------------
  # Telefonade
  #-----------------------------------------------------------------------------
  def drin
    pbSEPlay("Exclaim") rescue nil
    pbMessage(_INTL("Te sona el Pokégear..."))
    pbMessage(_INTL("Drin... drin...\\wtnp[20]"))
  end

  # 1a volta: el Sindaco
  def telefonata
    nome = $player.name
    drin
    pbMessage(_INTL("Sindaco Pochibori: Pronto, {1}? Son el Sindaco. Scolta ben.", nome) + "\1")
    pbMessage(_INTL("Go l'impression che i tui Pokémon sia diventai forti tropo in svelto. Zercando in giro, go capì che qualchedun ga messo le man dove che no se doveva.") + "\1")
    pbMessage(_INTL("Per stavolta lasso star, ma tegno d'ocio. I Pokémon cressi con la fadiga, no con le scorciatoie, {1}!", nome))
    pbMessage(_INTL("Clic."))
  end

  # 1a volta, subito dopo: la mama
  def telefonata_mama
    livel = livel_permesso($player, $stats)
    drin
    pbMessage(_INTL("MAMA: Picio! Go sentì tuto, el Sindaco ciacola forte, se lo sentiva fin in cusina!") + "\1")
    pbMessage(_INTL("MAMA: Scoltime ben: va in un Centro Pokémon e meti nel PC i Pokémon massa forti, e anca quei un fià strani.") + "\1")
    pbMessage(_INTL("MAMA: Se no i xe in squadra, el Sindaco no se acorzi. Lassili là e no sta doprarli.") + "\1")
    pbMessage(_INTL("MAMA: Per desso tien in squadra solo Pokémon fin al livel {1}. Più medaie che te ciapi e più che te zoghi, più alto el diventa.", livel) + "\1")
    pbMessage(_INTL("MAMA: Quando i altri ghe riva, te li pol ripiar. Ma se el Sindaco te ciama de novo, xe guai. Ciao Picio!"))
    pbMessage(_INTL("Clic."))
  end

  # 2a volta: el Sindaco xe rabià
  def telefonata_ultima
    nome = $player.name
    drin
    pbMessage(_INTL("Sindaco Pochibori: {1}! Ancora? Te gavevo dito che tegnivo d'ocio!", nome) + "\1")
    pbMessage(_INTL("I tui Pokémon xe ancora massa forti per quel che te ga fato. No xe roba onesta.") + "\1")
    pbMessage(_INTL("Questa xe l'ULTIMA volta che te lo digo. Se te ciapo de novo, te convoco in Comun e te ciolo tuto.") + "\1")
    pbMessage(_INTL("Scolta tua mama, {1}: PC, e zogar onesto.", nome))
    pbMessage(_INTL("Clic."))
  end

  # 3a volta: convocazion in Comun, via i Pokémon, salva e torna al titolo
  def convocazion
    nome = $player.name
    drin
    pbMessage(_INTL("Sindaco Pochibori: {1}. Te convoco in Comun. SUBITO.", nome))
    pbMessage(_INTL("Clic."))
    # Se va in Comun (con la dissolvenza); el resto lo fa in_comun, apena se riva
    @convoca = true
    pbSEPlay("Door exit") rescue nil
    $game_temp.player_transferring  = true
    $game_temp.player_new_map_id    = COMUN_MAPA
    $game_temp.player_new_x         = COMUN_X
    $game_temp.player_new_y         = COMUN_Y
    $game_temp.player_new_direction = 8
    Graphics.freeze
    $game_temp.transition_processing = true
    $game_temp.transition_name       = ""
  end

  # 3a volta, in Comun davanti al Sindaco: via i Pokémon, salva e torna al titolo
  def in_comun
    nome = $player.name
    $game_player.turn_up rescue nil
    pbMessage(_INTL("Comun de Muia. Ufficio del Sindaco.") + "\1")
    pbMessage(_INTL("Sindaco Pochibori: Tre volte, {1}. Tre volte te go avisà.", nome) + "\1")
    pbMessage(_INTL("Per ordinanza del Sindaco, tuti i tui Pokémon resta qua in Comun. Quei in squadra e quei nel PC.") + "\1")
    ciol_tuto
    pbMessage(_INTL("{1} ga consegnà tuti i Pokémon al Comun.", nome) + "\1")
    pbMessage(_INTL("Sindaco Pochibori: Spero per ti che te gabi fato una copia del zogo prima de meterghe le man.") + "\1")
    pbMessage(_INTL("Questo salvataggio xe serà. Se te vol zogar a Muia, te tocarà ripartir da capo, col Delfin Verde. Ciao!"))
    $PokemonGlobal.muia_anticheat_bandio = true
    salvo = false
    begin
      salvo = Game.save
    rescue StandardError
      salvo = false
    end
    echoln("Muia Anticheat: salvataggio bandio (salvà: #{salvo})")
    torna_al_titolo
  end

  # Continua su un salvataggio za serà
  def salvataggio_bandio
    pbMessage(_INTL("Comun de Muia: questo salvataggio xe stado serà per ordinanza del Sindaco.") + "\1")
    pbMessage(_INTL("Te ga provà massa volte a zogar con un salvataggio cambià. No se pol più continuar.") + "\1")
    pbMessage(_INTL("L'unica xe ripartir de zero: scegli Nova partida."))
    torna_al_titolo
  end

  def ciol_tuto
    $player.party.clear if $player.party.is_a?(Array)
    st = $PokemonStorage
    return if !st
    st.maxBoxes.times do |b|
      st.maxPokemon(b).times { |i| st[b, i] = nil }
    end
  rescue StandardError
  end

  def torna_al_titolo
    @player_id = nil
    pbBGMFade(1.0) rescue nil
    $scene = pbCallTitle
  end
end

class PokemonGlobalMetadata
  attr_accessor :muia_anticheat_bandio
  attr_writer   :muia_anticheat_ciamade

  def muia_anticheat_ciamade
    @muia_anticheat_ciamade = 0 if !@muia_anticheat_ciamade.is_a?(Integer)
    return @muia_anticheat_ciamade
  end
end

EventHandlers.add(:on_frame_update, :muia_anticheat,
  proc { MuiaAnticheat.tick }
)
