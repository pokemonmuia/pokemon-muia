#===============================================================================
# Muia - Anticheat (versione 3): el Sindaco Pochibori te telefona
#
# Apena el zogador xe in mapa dopo Continua (e libero: gnente messagi, menu o
# eventi in corso), el zogo varda se i Pokémon, la saccoccia e el tempo de zogo
# ga senso. Se i conti no torna, el Sindaco te ciama sul Pokégear e te lo disi.
#
# Tuto resta in memoria: NO se scrivi file, NO se tocca la letura o la scritura
# dei salvataggi, NO se rimeti indrio gnente. La telefonata riva una volta par
# partìa caricada (finché el salvataggio resta sospeto).
#
# Xe un deterente, no una seradura: el codice xe pubblico.
#===============================================================================
module MuiaAnticheat
  # Punti: roba impossibile = 3, livel massa alto par i bolli = 2,
  # livel massa alto par el tempo de zogo = 2, più de una Master Ball = 1.
  # Se el total riva a PUNTI_MASSIMI el salvataggio xe segnalà.
  PUNTI_MASSIMI = 3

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

  module_function

  #-----------------------------------------------------------------------------
  # Controlo dei dati: torna [punti, motivi]
  #-----------------------------------------------------------------------------
  def valuta(player, storage, bag, stats)
    punti = 0
    motivi = []
    bolli = 0
    bolli = player.badge_count if player.respond_to?(:badge_count)
    minuti = 0.0
    minuti = stats.instance_variable_get(:@play_time).to_f / 60.0 if stats
    massimo_bolli = LIVEL_BASE + LIVEL_PAR_BOLLO * bolli
    massimo_tempo = LIVEL_PAR_TEMPO_BASE + (minuti * LIVEL_AL_MINUTO)
    pokemon = []
    pokemon.concat(player.party) if player && player.party.is_a?(Array)
    if storage
      storage.maxBoxes.times do |b|
        storage.maxPokemon(b).times do |i|
          pk = storage[b, i]
          pokemon.push(pk) if pk
        end
      end
    end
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
      m.push("esperiensa #{pk.exp}") if pk.exp < gr.minimum_exp_for_level(pk.level)
      m.push("esperiensa #{pk.exp}") if pk.level < max && pk.exp >= gr.minimum_exp_for_level(pk.level + 1)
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
    punti, motivi = valuta($player, $PokemonStorage, $bag, $stats)
    return [punti >= PUNTI_MASSIMI, motivi]
  rescue StandardError, SystemStackError
    return [false, []]
  end

  #-----------------------------------------------------------------------------
  # Ciamà a ogni frame de mapa
  #-----------------------------------------------------------------------------
  def tick
    return if !$scene.is_a?(Scene_Map) || !$player || !$game_temp || !$game_system || !$stats
    if @player_id != $player.object_id      # partìa nova o appena caricà
      @player_id = $player.object_id
      @frame = 0
      @fatto = false
    end
    return if @fatto
    @frame += 1
    return if @frame < FRAME_ATESA
    return if !libero?
    @fatto = true
    sospeto, motivi = sospeto_ora?
    return if !sospeto
    echoln("Muia Anticheat: segnalato #{motivi.inspect}")
    telefonata
  rescue StandardError, SystemStackError
    @fatto = true
  end

  def libero?
    return false if $game_temp.in_menu || $game_temp.message_window_showing
    return false if pbMapInterpreterRunning? || $game_player.moving?
    return false if $game_temp.player_transferring || $game_temp.transition_processing
    return true
  end

  # Telefonata del Sindaco
  def telefonata
    nome = $player.name
    pbSEPlay("Exclaim") rescue nil
    pbMessage(_INTL("Te sona el Pokégear..."))
    pbMessage(_INTL("Drin... drin...\\wtnp[20]"))
    pbMessage(_INTL("Sindaco Pochibori: Pronto, {1}? So el Sindaco. Sentì ben.", nome) + "\1")
    pbMessage(_INTL("Go l'impression che i tui Pokémon sia diventà forti massa in svelto. Sercando in giro, go capìo che qualchedun ga messo le man dove no se dovea.") + "\1")
    pbMessage(_INTL("Par stavolta lasso star, ma tegno d'ocio. I Pokémon cresse con la fadiga, no con le scorciatoie, {1}!", nome))
    pbMessage(_INTL("Clic."))
  end
end

EventHandlers.add(:on_frame_update, :muia_anticheat,
  proc { MuiaAnticheat.tick }
)
