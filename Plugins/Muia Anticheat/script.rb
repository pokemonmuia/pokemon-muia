#===============================================================================
# Muia - Anticheat: el zogo se incorze se el salvataggio xe sta mulà
#
# Cossa fa:
#   1. Quando el zogo verzi el salvataggio (Continua, o dopo "Carica salvataggio")
#      el varda se i Pokémon, la saccoccia e el tempo de zogo ga senso.
#   2. Se el salvataggio xe a posto, ghe fa una copia: Game.rxdata.buono.bak
#      (se rinova a ogni Continua e a ogni Salva, ma solo se el salvataggio xe bon).
#   3. Se invese i conti no torna, el zogo mete al posto el salvataggio bon de
#      prima (.buono.bak) e el Sindaco Pochibori te lo disi a boca. El salvataggio
#      sospeto resta in Game.rxdata.sospeto.bak.
#   4. Nel file de "Salva File" va anca una firma, e el file con la firma sbaliada
#      no vien caricà.
#
# Atension: xe un deterente, no una seradura. El codice xe pubblico, quindi chi
# lo lezi pol tirar via la firma o ricalcolarla. I conti sui Pokémon invese i
# funsiona anca senza firma. Se un zogador onesto vien segnalà par sbalio, se
# alza PUNTI_MASSIMI o i limiti qua soto.
#
# Tuto xe dentro dei "rescue": se qualcosa nel controlo va storto, el zogo va
# vanti come prima e no se perde mai un salvataggio.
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

  CHIAVE = "muia-pochibori-1".freeze

  @allarme = nil   # [ripristinato, motivi] fin che el Sindaco no ga parlà

  module_function

  def file_bon
    return SaveData::FILE_PATH + ".buono.bak"
  end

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
            motivi.push("#{item}: quantità #{qta}")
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
    m.push("più de 4 mosse") if pk.moves.length > Pokemon::MAX_MOVES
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

  # Torna [sospeto?, motivi]
  def sospeto?(dati)
    return [false, []] if !dati.is_a?(Hash) || dati.empty?
    punti, motivi = valuta(dati[:player], dati[:storage_system], dati[:bag], dati[:stats])
    echoln("Muia Anticheat: #{punti} punti #{motivi.inspect}") if punti > 0
    return [punti >= PUNTI_MASSIMI, motivi]
  rescue StandardError, SystemStackError
    return [false, []]
  end

  #-----------------------------------------------------------------------------
  # Copia bona e ripristino
  #-----------------------------------------------------------------------------
  def salva_copia_bona
    return if !File.file?(SaveData::FILE_PATH)
    File.binwrite(file_bon, File.binread(SaveData::FILE_PATH))
  rescue StandardError
    nil
  end

  # Ciamà dopo che el zogo ga leto el salvataggio de Continua.
  # "leggi" xe una proc che leze un file de salvataggio.
  # Torna i dati da doprar (quei letti, o quei de la copia bona).
  def dopo_lettura(dati, leggi)
    sospeto, motivi = sospeto?(dati)
    if !sospeto
      salva_copia_bona if dati.is_a?(Hash) && !dati.empty?
      return dati
    end
    ripristinato = false
    begin
      vecio = File.file?(file_bon) ? leggi.call(file_bon) : nil
      if vecio.is_a?(Hash) && !vecio.empty? && !sospeto?(vecio)[0]
        File.binwrite(SaveData::FILE_PATH + ".sospeto.bak", File.binread(SaveData::FILE_PATH))
        File.binwrite(SaveData::FILE_PATH, File.binread(file_bon))
        dati = vecio
        ripristinato = true
      end
    rescue StandardError, SystemStackError
      ripristinato = false
    end
    @allarme = [ripristinato, motivi]
    return dati
  end

  # Ciamà a ogni frame: apena el zogador xe in mapa e libero, parla el Sindaco
  def avisa_se_serve
    return if @allarme.nil?
    return if !$scene.is_a?(Scene_Map) || !$game_player || !$player
    return if $game_temp.in_menu || $game_temp.message_window_showing
    return if pbMapInterpreterRunning? || $game_player.moving?
    ripristinato, motivi = @allarme
    @allarme = nil
    echoln("Muia Anticheat: segnalà #{motivi.inspect}, ripristinato=#{ripristinato}")
    nome = $player.name
    pbMessage(_INTL("Sindaco Pochibori: Ehi, {1}! Fermite un atimo.", nome) + "\1")
    pbMessage(_INTL("Go l'impression che i tui Pokémon sia diventà forti massa in svelto. Sercando in giro, go capìo che qualchedun ga messo le man dove no se dovea.") + "\1")
    if ripristinato
      pbMessage(_INTL("Go tirà fora el to ultimo salvataggio onesto: te son tornà indrio de un poco.") + "\1")
    else
      pbMessage(_INTL("No go trovà un salvataggio vecio da tirar fora, par stavolta lasso star.") + "\1")
    end
    pbMessage(_INTL("Ricordite, {1}: i Pokémon cresse con la fadiga, no con le scorciatoie!", nome))
  rescue StandardError, SystemStackError
    @allarme = nil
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

# Dopo che el zogo leze el salvataggio vero (no quel de prova de "Carica salvataggio")
module SaveData
  class << self
    unless method_defined?(:muia_ac_read_from_file)
      alias_method :muia_ac_read_from_file, :read_from_file
      def read_from_file(file_path)
        dati = muia_ac_read_from_file(file_path)   # i erori de lettura passa come prima
        return dati if file_path != SaveData::FILE_PATH
        begin
          leggi = proc { |percorso| muia_ac_read_from_file(percorso) }
          return MuiaAnticheat.dopo_lettura(dati, leggi)
        rescue StandardError, SystemStackError
          return dati
        end
      end
    end

    unless method_defined?(:muia_ac_save_to_file)
      alias_method :muia_ac_save_to_file, :save_to_file
      def save_to_file(file_path)
        muia_ac_save_to_file(file_path)
        begin
          if file_path == SaveData::FILE_PATH
            punti = MuiaAnticheat.valuta($player, $PokemonStorage, $bag, $stats)[0]
            MuiaAnticheat.salva_copia_bona if punti < MuiaAnticheat::PUNTI_MASSIMI
          end
        rescue StandardError, SystemStackError
          nil
        end
      end
    end
  end
end

EventHandlers.add(:on_frame_update, :muia_anticheat,
  proc { MuiaAnticheat.avisa_se_serve }
)
