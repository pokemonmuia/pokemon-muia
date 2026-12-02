#===============================================================================
# Muia - Anticheat: el zogo se incorze se el salvataggio xe sta mulà
#
# Come funsiona (version 2):
#   - NO se toca la lettura o la scritura dei salvataggi de Essentials. Tuto
#     avien dentro el zogo, a mapa verta, dove i messagi funsiona zà.
#   1. Apena el zogador xe in mapa dopo Continua, el zogo varda se i Pokémon, la
#      saccoccia e el tempo de zogo ga senso.
#   2. Se xe a posto, copia el salvataggio in Game.rxdata.buono.bak. La copia se
#      rinova anca dopo ogni Salva, ma solo se i dati ga senso.
#   3. Se invese i conti no torna, el Sindaco Pochibori te lo disi a boca. Se
#      ghe xe una copia bona, el zogo la mete al posto del salvataggio (quel
#      sospeto resta in Game.rxdata.sospeto.bak) e te porta al titolo: con
#      Continua te riparti dal salvataggio onesto.
#   4. Nel file de "Salva File" va anca una firma: se el file vien tocà a man,
#      no vien caricà.
#
# Atension: xe un deterente, no una seradura. El codice xe pubblico, quindi chi
# lo lezi pol tirar via la firma o ricalcolarla. Se un zogador onesto vien
# segnalà par sbalio, se alza PUNTI_MASSIMI o i limiti qua soto.
#
# Freno de sicurezza: se el zogo se ciude mentre el controla, a la volta dopo
# el controlo salta. Se capita do volte de fila, l'anticheat se spenze da solo.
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

  # Quanti frame dopo el controlo el freno de sicurezza se considera superà
  FRAME_SICURI = 300

  CHIAVE = "muia-pochibori-1".freeze

  @player_id   = nil   # el zogador de la partìa che se sta controlando
  @fase        = nil   # nil, :ok (controlà), :spento (no se controla)
  @allarme     = nil   # [motivi] fin che el Sindaco no ga parlà
  @save_count  = nil
  @frame_ok    = 0

  module_function

  def cartela
    return File.dirname(SaveData::FILE_PATH)
  end

  def file_bon
    return SaveData::FILE_PATH + ".buono.bak"
  end

  def f_prova;      File.join(cartela, "muia_anticheat.prova");      end
  def f_fallimenti; File.join(cartela, "muia_anticheat.fallimenti"); end
  def f_spento;     File.join(cartela, "muia_anticheat.spento");     end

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

  # Torna [sospeto?, motivi] par un salvataggio leto da file (Hash)
  def sospeto_dati?(dati)
    return [false, []] if !dati.is_a?(Hash) || dati.empty?
    punti, motivi = valuta(dati[:player], dati[:storage_system], dati[:bag], dati[:stats])
    return [punti >= PUNTI_MASSIMI, motivi]
  rescue StandardError, SystemStackError
    return [false, []]
  end

  #-----------------------------------------------------------------------------
  # Copia bona
  #-----------------------------------------------------------------------------
  def salva_copia_bona
    return if !File.file?(SaveData::FILE_PATH)
    File.binwrite(file_bon, File.binread(SaveData::FILE_PATH))
  rescue StandardError
    nil
  end

  # Torna true se la copia bona esisti e no ga i difeti de un salvataggio mulà
  def copia_bona_valida?
    return false if !File.file?(file_bon)
    dati = SaveData.get_data_from_file(file_bon)
    dati = SaveData.to_hash_format(dati) if dati.is_a?(Array)
    return dati.is_a?(Hash) && !dati.empty? && !sospeto_dati?(dati)[0]
  rescue StandardError, SystemStackError
    return false
  end

  #-----------------------------------------------------------------------------
  # Freno de sicurezza
  #-----------------------------------------------------------------------------
  # Torna true se se pol controlar in sta sessione
  def freno_via_libera?
    return false if File.file?(f_spento)
    if File.file?(f_prova)          # l'ultima volta el zogo se ga ciuso a metà
      File.delete(f_prova) rescue nil
      n = (File.read(f_fallimenti).to_i rescue 0) + 1
      File.write(f_fallimenti, n.to_s)
      File.write(f_spento, "spento") if n >= 2
      return false
    end
    File.write(f_prova, "1")
    return true
  rescue StandardError
    return false
  end

  def freno_superato
    File.delete(f_prova) rescue nil
    File.delete(f_fallimenti) rescue nil
  end

  #-----------------------------------------------------------------------------
  # Ciamà a ogni frame de mapa
  #-----------------------------------------------------------------------------
  def tick
    return if !$scene.is_a?(Scene_Map) || !$player || !$game_temp || !$game_system || !$stats
    if @player_id != $player.object_id      # partìa nova o appena caricà
      @player_id = $player.object_id
      @allarme = nil
      @frame_ok = 0
      @save_count = $game_system.save_count
      @fase = freno_via_libera? ? :controllo : :spento
    end
    return if @fase == :spento
    if @fase == :controllo
      controlla_inizio
    elsif @fase == :ok
      if @frame_ok >= 0
        @frame_ok += 1
        if @frame_ok >= FRAME_SICURI
          freno_superato
          @frame_ok = -1
        end
      end
      if $game_system.save_count != @save_count    # el zogador ga salvà
        @save_count = $game_system.save_count
        salva_copia_bona if !sospeto_ora?[0]
      end
    end
    avisa_se_serve if @allarme
  rescue StandardError, SystemStackError
    @fase = :spento
    @allarme = nil
    File.delete(f_prova) rescue nil
  end

  def controlla_inizio
    sospeto, motivi = sospeto_ora?
    @fase = :ok
    if sospeto
      echoln("Muia Anticheat: segnalato #{motivi.inspect}")
      @allarme = motivi
    else
      salva_copia_bona
    end
  end

  # Apena el zogador xe in mapa e libero, parla el Sindaco
  def avisa_se_serve
    return if $game_temp.in_menu || $game_temp.message_window_showing
    return if pbMapInterpreterRunning? || $game_player.moving?
    @allarme = nil
    nome = $player.name
    pbMessage(_INTL("Sindaco Pochibori: Ehi, {1}! Fermite un atimo.", nome) + "\1")
    pbMessage(_INTL("Go l'impression che i tui Pokémon sia diventà forti massa in svelto. Sercando in giro, go capìo che qualchedun ga messo le man dove no se dovea.") + "\1")
    if copia_bona_valida?
      pbMessage(_INTL("Go tirà fora el to ultimo salvataggio onesto: te son tornà indrio de un poco.") + "\1")
      pbMessage(_INTL("Ricordite, {1}: i Pokémon cresse con la fadiga, no con le scorciatoie! Torna al titolo e sceglì Continua.", nome))
      ripristina
    else
      pbMessage(_INTL("No go trovà un salvataggio vecio da tirar fora, par stavolta lasso star.") + "\1")
      pbMessage(_INTL("Ma tegno d'ocio, {1}. I Pokémon cresse con la fadiga, no con le scorciatoie!", nome))
    end
  end

  # Mete la copia bona al posto del salvataggio e torna al titolo
  def ripristina
    File.binwrite(SaveData::FILE_PATH + ".sospeto.bak", File.binread(SaveData::FILE_PATH))
    File.binwrite(SaveData::FILE_PATH, File.binread(file_bon))
    freno_superato
    @fase = :spento
    $game_temp.title_screen_calling = true
  rescue StandardError
    nil
  end

  #-----------------------------------------------------------------------------
  # Firma del file de "Salva File"
  #-----------------------------------------------------------------------------
  def firma(salvataggio, r)
    r = {} if !r.is_a?(Hash)
    base = "#{r['id']}|#{r['nome']}|#{r['tempo']}|#{r['soldi']}".b
    dati = salvataggio.to_s.b
    a = Zlib.crc32(base + dati + CHIAVE.b)
    b = Zlib.crc32(CHIAVE.b.reverse + dati.bytesize.to_s.b + base)
    return format("%08x%08x", a, b)
  end

  # true se la firma xe giusta, o se no ghe xe (file fati prima de sta version)
  def firma_ok?(dati)
    return true if !dati.is_a?(Hash) || !dati["firma"].is_a?(String)
    return dati["firma"] == firma(dati["salvataggio"], dati["riassunto"])
  rescue StandardError, SystemStackError
    return true
  end
end

EventHandlers.add(:on_frame_update, :muia_anticheat,
  proc { MuiaAnticheat.tick }
)
