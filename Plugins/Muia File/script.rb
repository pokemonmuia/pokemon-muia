#===============================================================================
# Muia - "Salva File": el salvataggio anca su un file del zogador
#
# Nel menu de pausa:
#   - "Salva Online": el salvataggio de sempre (resta nel browser / su Game.exe)
#   - "Salva File":   salva come prima e in più el zogo fa un file
#                     (pokemon-muia-<nome>.json). Nel browser la pagina lo
#                     scrive dove el zogador ga scelto la prima volta (Chrome,
#                     Edge) o lo scarica (Firefox, Safari, iPhone). Su Game.exe
#                     el file va nela cartela dei salvataggi.
# Per ricaricarlo: nela pagina "Gioca", botón "Carica salvataggio", e dopo Gioca.
#
# El file ga drento:
#   1. el salvataggio intiero (Game.rxdata), che va ben finché el zogo riessi
#      a verzerlo (anca de versioni vece, con le conversioni de Muia Aggiornamenti)
#   2. un "riassunto" fato solo de numeri e testi (dove xe el zogador, i so
#      Pokémon, la saccoccia, i soldi, le medaie, switch e variabili). Se un
#      zorno el salvataggio intiero no se verzi più, el zogo riparti da questo:
#      el zogador torna dove el iera, coi so Pokémon.
#
# Protocolo coi file (come Muia Web, vedi web/gioca/ponte.ts). Finisse con "MUIA":
#   muia_file_<sigla>_1.bin       zogo -> pagina : chiave \n nome file \n JSON
#   muia_fileris_<sigla>_1.bin    pagina -> zogo : "ok", "scaricà", "anula",
#                                                  o "erore\n<messagio>"
#   muia_chiedifile_<sigla>_1.bin zogo -> pagina : "ghe xe un file da caricar?"
#   muia_ripris_<sigla>_1.bin     pagina -> zogo : "no" o "si\n" + dati (Marshal)
#===============================================================================
module MuiaFile
  FORMATO  = "pokemon-muia-file"
  VERSIONE = 1
  ATTESA_PAGINA = 4   # secondi par veder se la pagina ciol la domanda

  module_function

  def web?
    return defined?(MuiaWeb) && MuiaWeb.web?
  end

  def cartela
    return System.data_directory
  end

  def fine
    return "MUIA".b
  end

  #-----------------------------------------------------------------------------
  # Valori "semplici" (numeri, testi, liste): quei che se pol lezer in ogni
  # version del zogo, anca se le classi cambia
  #-----------------------------------------------------------------------------
  def semplice(v, prof = 0)
    return nil if prof > 6
    case v
    when Integer, Float, String, Symbol, TrueClass, FalseClass, NilClass then return v
    when Array then return v.map { |x| semplice(x, prof + 1) }
    when Hash
      h = {}
      v.each { |k, x| h[semplice(k, prof + 1)] = semplice(x, prof + 1) }
      return h
    end
    return nil
  end

  def prova
    return yield
  rescue StandardError
    return nil
  end

  #-----------------------------------------------------------------------------
  # Pokémon -> testi e numeri
  #-----------------------------------------------------------------------------
  def pokemon_in(p)
    return nil if !p
    h = {}
    h["specie"]   = p.species.to_s
    h["forma"]    = prova { p.form }
    h["esp"]      = prova { p.exp }
    h["livel"]    = prova { p.level }
    h["sesso"]    = prova { p.gender }
    h["shiny"]    = prova { p.shiny? }
    h["natura"]   = prova { p.nature.id.to_s }
    h["abilita"]  = prova { p.ability_index }
    h["iv"]       = prova { semplice(p.iv) }
    h["ev"]       = prova { semplice(p.ev) }
    h["mosse"]    = prova { p.moves.map { |m| [m.id.to_s, m.pp, m.ppup] } }
    h["ogeto"]    = prova { p.item_id&.to_s }
    h["nome"]     = prova { p.nicknamed? ? p.name : nil }
    h["ps"]       = prova { p.hp }
    h["stato"]    = prova { p.status.to_s }
    h["felicita"] = prova { p.happiness }
    h["ball"]     = prova { p.poke_ball.to_s }
    h["padron"]   = prova { [p.owner.id, p.owner.name, p.owner.gender, p.owner.language] }
    h["personal"] = prova { p.personalID }
    h["luogo"]    = prova { p.obtain_map }
    h["livel_ciolto"] = prova { p.obtain_level }
    h["ovo"]      = prova { p.egg? ? p.steps_to_hatch : nil }
    return h
  end

  def esisti?(tipo, id)
    return false if id.nil? || id.to_s.empty?
    return tipo.exists?(id.to_sym)
  rescue StandardError
    return false
  end

  def pokemon_fora(h)
    return nil if !h.is_a?(Hash) || !esisti?(GameData::Species, h["specie"])
    max = prova { GameData::GrowthRate.max_level } || 100
    livel = (h["livel"] || 5).to_i.clamp(1, max)
    p = Pokemon.new(h["specie"].to_sym, livel, $player, false)
    prova { p.owner = Pokemon::Owner.new(*h["padron"]) } if h["padron"].is_a?(Array)
    prova { p.personalID = h["personal"] } if h["personal"]
    prova { p.form_simple = h["forma"] } if h["forma"]
    prova { p.exp = h["esp"] } if h["esp"]
    prova { p.gender = h["sesso"] } if h["sesso"]
    prova { p.shiny = h["shiny"] } unless h["shiny"].nil?
    prova { p.nature = h["natura"].to_sym } if esisti?(GameData::Nature, h["natura"])
    prova { p.ability_index = h["abilita"] } if h["abilita"]
    [["iv", p.iv], ["ev", p.ev]].each do |chiave, tabela|
      next if !h[chiave].is_a?(Hash) || !tabela.is_a?(Hash)
      h[chiave].each do |stat, val|
        next if !esisti?(GameData::Stat, stat)
        tabela[stat.to_sym] = val.to_i
      end
    end
    p.moves = []
    (h["mosse"] || []).each do |id, pp, ppup|
      next if !esisti?(GameData::Move, id) || p.moves.length >= Pokemon::MAX_MOVES
      m = Pokemon::Move.new(id.to_sym)
      prova { m.ppup = ppup.to_i } if ppup
      prova { m.pp = pp.to_i } if pp
      p.moves.push(m)
    end
    p.reset_moves if p.moves.empty?
    prova { p.item = h["ogeto"].to_sym } if esisti?(GameData::Item, h["ogeto"])
    prova { p.name = h["nome"] } if h["nome"].is_a?(String) && !h["nome"].empty?
    prova { p.poke_ball = h["ball"].to_sym } if esisti?(GameData::Item, h["ball"])
    prova { p.happiness = h["felicita"].to_i } if h["felicita"]
    prova { p.obtain_map = h["luogo"] } if h["luogo"]
    prova { p.obtain_level = h["livel_ciolto"] } if h["livel_ciolto"]
    prova { p.steps_to_hatch = h["ovo"].to_i } if h["ovo"]
    p.calc_stats
    prova { p.hp = h["ps"].to_i.clamp(0, p.totalhp) } if h["ps"]
    prova { p.status = h["stato"].to_sym } if h["stato"] && esisti?(GameData::Status, h["stato"])
    return p
  rescue StandardError => e
    echoln("Muia File: Pokémon no recuperà (#{h['specie']}): #{e.message}") rescue nil
    return nil
  end

  #-----------------------------------------------------------------------------
  # El riassunto de la partìa
  #-----------------------------------------------------------------------------
  def riassunto
    r = {}
    r["versione"] = Settings::GAME_VERSION
    r["nome"]     = $player.name
    r["id"]       = $player.id
    r["personagio"] = prova { $player.character_ID }
    r["vestito"]  = prova { $player.outfit }
    r["soldi"]    = $player.money
    r["medaie"]   = semplice($player.badges)
    r["pokedex"]  = prova { $player.has_pokedex }
    r["scarpe"]   = prova { $player.has_running_shoes }
    r["mapa"]     = $game_map.map_id
    r["x"]        = $game_player.x
    r["y"]        = $game_player.y
    r["dir"]      = $game_player.direction
    r["rinassita"] = prova do
      [$PokemonGlobal.pokecenterMapId, $PokemonGlobal.pokecenterX,
       $PokemonGlobal.pokecenterY, $PokemonGlobal.pokecenterDirection]
    end
    r["squadra"]  = $player.party.map { |p| pokemon_in(p) }.compact
    scatole = []
    prova do
      $PokemonStorage.maxBoxes.times do |b|
        $PokemonStorage.maxPokemon(b).times do |i|
          p = $PokemonStorage[b, i]
          scatole.push([b, i, pokemon_in(p)]) if p
        end
      end
    end
    r["scatole"]  = scatole
    r["saccoccia"] = []
    prova do
      $bag.pockets.each do |tasca|
        (tasca || []).each { |item, qta| r["saccoccia"].push([item.to_s, qta]) }
      end
    end
    r["visti"]    = []
    r["cioldi"]   = []
    prova do
      GameData::Species.each_species do |sp|
        r["visti"].push(sp.id.to_s) if $player.pokedex.seen?(sp.id)
        r["cioldi"].push(sp.id.to_s) if $player.pokedex.owned?(sp.id)
      end
    end
    r["switch"]    = semplice($game_switches.instance_variable_get(:@data) || [])
    r["variabili"] = semplice($game_variables.instance_variable_get(:@data) || [])
    r["self"]      = []
    prova do
      ($game_self_switches.instance_variable_get(:@data) || {}).each do |k, v|
        r["self"].push(semplice(k) + [v]) if k.is_a?(Array)
      end
    end
    r["vitorie"]  = prova { semplice($PokemonGlobal.muia_vitorie) }
    r["sconfite"] = prova { semplice($PokemonGlobal.muia_sconfite) }
    r["tempo"]    = prova { $stats.play_time.to_i }
    return r
  end

  #-----------------------------------------------------------------------------
  # JSON fato a man (el motor no ga la libreria)
  #-----------------------------------------------------------------------------
  def json_testo(s)
    out = '"'
    s.to_s.each_char do |c|
      out << case c
             when '"' then '\\"'
             when "\\" then "\\\\"
             when "\n" then "\\n"
             when "\r" then "\\r"
             when "\t" then "\\t"
             else (c.ord < 0x20) ? format("\\u%04x", c.ord) : c
             end
    end
    return out + '"'
  end

  def nome_file
    nome = $player.name.to_s.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
    nome = "zogador" if nome.empty?
    return "pokemon-muia-#{nome}.json"
  end

  def contenuto_file
    dati = { "salvataggio" => File.binread(SaveData::FILE_PATH), "riassunto" => riassunto }
    b64 = [Marshal.dump(dati)].pack("m0")
    luogo = prova { pbGetMapNameFromId($game_map.map_id) } || ""
    campi = [
      ["formato", json_testo(FORMATO)],
      ["versione", VERSIONE.to_s],
      ["gioco", json_testo(Settings::GAME_VERSION)],
      ["nome", json_testo($player.name)],
      ["id", json_testo($player.id)],
      ["luogo", json_testo(luogo)],
      ["creato", json_testo(Time.now.strftime("%Y-%m-%dT%H:%M:%S"))],
      ["dati", json_testo(b64)]
    ]
    return "{" + campi.map { |k, v| "#{json_testo(k)}:#{v}" }.join(",") + "}"
  end

  #-----------------------------------------------------------------------------
  # Salva File
  #-----------------------------------------------------------------------------
  def nova_sigla
    return (Time.now.to_f * 1000).to_i.to_s(36) + rand(36 * 36).to_s(36)
  end

  def scrivi(tipo, sigla, dati)
    nome = "muia_#{tipo}_#{sigla}_00000001.bin"
    File.binwrite(File.join(cartela, nome), dati.b + fine)
    return nome
  end

  def leggi(nome)
    percorso = File.join(cartela, nome)
    return nil unless File.exist?(percorso)
    dati = File.binread(percorso)
    return nil unless dati.end_with?(fine)
    File.delete(percorso) rescue nil
    return dati[0...-fine.bytesize]
  rescue StandardError
    return nil
  end

  # Speta la risposta de la pagina. nil = la pagina no ga ciolto la domanda
  def speta_risposta(richiesta, risposta)
    t0 = Time.now
    frame = 0
    loop do
      Graphics.update
      Input.update
      frame += 1
      next unless frame % 4 == 0
      if File.exist?(File.join(cartela, richiesta))
        next if Time.now - t0 <= ATTESA_PAGINA
        File.delete(File.join(cartela, richiesta)) rescue nil
        return nil
      end
      testo = leggi(risposta)
      return testo.force_encoding("UTF-8") unless testo.nil?
    end
  end

  def salva_file
    json = contenuto_file
    if web?
      sigla = nova_sigla
      chiave = "#{$player.id}-#{$player.name}".gsub("\n", " ")
      richiesta = scrivi("file", sigla, "#{chiave}\n#{nome_file}\n#{json}")
      esito = speta_risposta(richiesta, "muia_fileris_#{sigla}_00000001.bin")
      Input.update
      if esito.nil?
        pbMessage(_INTL("La pagina no risponde: el file no xe stado fato. Ricarica la pagina del zogo e riprova."))
      elsif esito == "ok"
        pbMessage(_INTL("File de salvataggio aggiornà!"))
      elsif esito == "scaricà"
        pbMessage(_INTL("File de salvataggio scaricà! Tien sempre quel più novo."))
      elsif esito == "anula"
        pbMessage(_INTL("File no salvà. El zogo xe salvà lo stesso nel browser."))
      else
        pbMessage(_INTL("El file no xe stado salvà: {1}", esito.sub(/\Aerore\n?/, "")))
      end
      return
    end
    percorso = File.join(cartela, nome_file)
    File.binwrite(percorso, json)
    pbMessage(_INTL("File de salvataggio fato:\n{1}", percorso))
  rescue StandardError => e
    echoln("Muia File: #{e.class} #{e.message}") rescue nil
    pbMessage(_INTL("El file no xe stado salvà. El zogo xe salvà lo stesso."))
  end

  #-----------------------------------------------------------------------------
  # Carica: la pagina ga un file? (solo browser, prima del menu iniziale)
  #-----------------------------------------------------------------------------
  # Intanto che se speta la pagina: una Poké Ball che gira in mezo al schermo
  # e una frase che cambia ogni secondo e mezo (1.82; prima la rotolava)
  FRASI_ATESA = [
    _INTL("Varo se te ga un salvataggio…"),
    _INTL("Cerco el Libreto in scarsela…"),
    _INTL("Un atimo, che finisso el cafè…"),
    _INTL("Conto i Pokémon nela squadra…"),
    _INTL("Sveio el professor…"),
    _INTL("Quasi pronto…")
  ]
  FRASE_OGNI = 1.5            # secondi
  ATESA_MOSTRA = 0.3          # se xe più svelto, no se vedi gnente
  ATESA_MAX = 8               # dopo, se va avanti lo stesso (la pagina no risponde)

  def atesa_crea
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99_999
    fondo = Sprite.new(vp)
    fondo.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    # 1.83: soto ghe pol esser el titolo (Muia Caricamento): una fassa scura
    # in mezo, no più tuto nero
    fondo.bitmap.fill_rect(0, Graphics.height / 2 - 56, Graphics.width, 112, Color.new(0, 0, 0, 170))
    balla = Sprite.new(vp)
    balla.bitmap = Bitmap.new("Graphics/Items/POKEBALL") rescue Bitmap.new(32, 32)
    balla.ox = balla.bitmap.width / 2
    balla.oy = balla.bitmap.height / 2
    balla.x = Graphics.width / 2
    balla.y = Graphics.height / 2 - 16
    balla.zoom_x = balla.zoom_y = 1.5
    testo = Sprite.new(vp)
    testo.bitmap = Bitmap.new(Graphics.width, 40)
    pbSetSystemFont(testo.bitmap) rescue nil
    testo.y = Graphics.height / 2 + 24
    atesa = [vp, balla, testo, fondo]
    @atesa_frase = nil
    @atesa_ordine = FRASI_ATESA.each_index.to_a.shuffle
    return atesa
  rescue StandardError
    return nil
  end

  def atesa_aggiorna(atesa, t)
    return if !atesa
    balla = atesa[1]
    balla.angle = -(t * 360) % 360                       # un giro al secondo
    balla.y = Graphics.height / 2 - 16 - (Math.sin(t * 6).abs * 6).round   # un saltin
    n = (t / FRASE_OGNI).floor
    return if n == @atesa_frase
    @atesa_frase = n
    frase = FRASI_ATESA[@atesa_ordine[n % @atesa_ordine.length]]
    bmp = atesa[2].bitmap
    bmp.clear
    pbDrawTextPositions(bmp, [[frase, Graphics.width / 2, 8, :center,
                               Color.new(248, 248, 248), Color.new(64, 64, 64)]]) rescue nil
  end

  def atesa_chiudi(atesa)
    return if !atesa
    atesa[1].bitmap&.dispose
    atesa[2].bitmap&.dispose
    atesa[3].bitmap&.dispose
    atesa[1..].each(&:dispose)
    atesa[0].dispose
  rescue StandardError
    nil
  end

  # 1.82: la domanda "ghe xe un file da caricar?" parti subito al'avvio del
  # zogo (intanto che va i titoli e el video), no più dopo el titolo: quando
  # el zogador riva al menu la risposta xe za pronta e no se speta gnente.
  def chiedi_presto
    return unless web?
    sigla = nova_sigla
    @presto = [scrivi("chiedifile", sigla, "?"), "muia_ripris_#{sigla}_00000001.bin"]
  rescue StandardError
    @presto = nil
  end

  def chiedi_ripristino
    return nil unless web?
    if @presto
      richiesta, risposta = @presto
      @presto = nil
    else
      sigla = nova_sigla
      richiesta = scrivi("chiedifile", sigla, "?")
      risposta = "muia_ripris_#{sigla}_00000001.bin"
    end
    t0 = Time.now
    atesa = nil
    begin
      chiedi_ripristino_ciclo(richiesta, risposta, t0) do |t|
        atesa ||= atesa_crea if t > ATESA_MOSTRA
        atesa_aggiorna(atesa, t)
      end
    ensure
      atesa_chiudi(atesa)
    end
  end

  def chiedi_ripristino_ciclo(richiesta, risposta, t0)
    primo = true
    loop do
      # La risposta pol esser za rivada: se la xe là, gnanca un fotograma de atesa
      unless primo
        Graphics.update
        Input.update
        yield Time.now - t0
      end
      primo = false
      if File.exist?(File.join(cartela, richiesta))
        # la pagina no ga gnancora ciolto la domanda
        if Time.now - t0 > ATTESA_PAGINA
          File.delete(File.join(cartela, richiesta)) rescue nil
          return nil
        end
        next
      end
      dati = leggi(risposta)
      if dati.nil?
        # ciolta ma senza risposta: no se resta qua par sempre
        return nil if Time.now - t0 > ATESA_MAX
        next
      end
      return nil unless dati.start_with?("si\n".b)
      return Marshal.load(dati[3..])
    end
  rescue StandardError => e
    echoln("Muia File: file da caricar no leto: #{e.message}") rescue nil
    return nil
  end

  # Torna true se el salvataggio intiero se verzi
  def salvataggio_bon?(byte)
    prova_file = SaveData::FILE_PATH + ".muia_prova"
    File.binwrite(prova_file, byte)
    dati = SaveData.read_from_file(prova_file)
    return false if !SaveData.valid?(dati)
    mapa = dati[:map_factory]&.map&.map_id
    return false if !mapa || !pbRgssExists?(sprintf("Data/Map%03d.rxdata", mapa))
    return true   # in prova_file adesso ghe xe el salvataggio za convertì
  rescue StandardError, SystemStackError
    return false
  ensure
    # la copia de sicureza che Muia Aggiornamenti fa del file de prova no serve
    Dir.glob(SaveData::FILE_PATH + ".muia_prova.v*.bak").each { |f| File.delete(f) rescue nil }
  end

  # Ciama prima del menu iniziale (browser): se la pagina ga un file, lo dopra
  def ripristina
    @riassunto = nil
    dati = chiedi_ripristino
    return if !dati.is_a?(Hash)
    usa_dati(dati, _INTL("File caricà! Scegli Continua per zogar."))
  end

  # 2.44: Essentials lezi el tempo de zogo ($stats) e $game_system solo al'avvio,
  # dal salvataggio che ghe iera PRIMA del file, e "Continua" no li rilezi più:
  # su un dispositivo novo el tempo ripartiva de zero. Qua se li rilezi dal file.
  # Le opzioni ($PokemonSystem) resta quele del dispositivo.
  def carica_valori_avvio
    dati = SaveData.read_from_file(SaveData::FILE_PATH)
    musica = $game_system
    SaveData.instance_variable_get(:@values).each do |valor|
      valor.load(dati[valor.id]) if [:stats, :game_system].include?(valor.id) && dati[valor.id]
    end
    # la musica che sona adesso (titolo) la resta quela
    musica.instance_variables.each do |v|
      $game_system.instance_variable_set(v, musica.instance_variable_get(v)) if v[/bgm|bgs/]
    end
  rescue StandardError => e
    echoln("Muia File: valori de avvio: #{e.message}") rescue nil
  end

  # Mete i dati del file al posto del salvataggio. Se el salvataggio intiero no
  # va, tien el riassunto per dopo. Torna :caricà, :riassunto o nil.
  def usa_dati(dati, messagio_ok)
    r = dati["riassunto"].is_a?(Hash) ? dati["riassunto"] : {}
    nome = r["nome"] || "?"
    if SaveData.exists?
      return nil if !pbConfirmMessage(
        _INTL("Te ga caricà el file de {1}. Lo dopro al posto del salvataggio che ghe xe adesso?", nome)
      )
    end
    prova_file = SaveData::FILE_PATH + ".muia_prova"
    if dati["salvataggio"].is_a?(String) && salvataggio_bon?(dati["salvataggio"])
      if SaveData.exists?
        File.binwrite(SaveData::FILE_PATH + ".prima.bak", File.binread(SaveData::FILE_PATH))
      end
      File.binwrite(SaveData::FILE_PATH, File.binread(prova_file))
      File.delete(prova_file) rescue nil
      carica_valori_avvio
      pbMessage(messagio_ok)
      return :caricà
    end
    File.delete(prova_file) rescue nil
    if r["squadra"].is_a?(Array)
      pbMessage(_INTL("El salvataggio xe de una versione massa diversa del zogo.") + "\1")
      pbMessage(_INTL("Te riporto dove che te iera, coi tui Pokémon. Ricordite de salvar!"))
      @riassunto = r
      return :riassunto
    end
    pbMessage(_INTL("Sto file no se pol verzer."))
    return nil
  end

  #-----------------------------------------------------------------------------
  # "Carica File" nel menu iniziale (solo Game.exe): cerca i file de Salva File
  # nela cartela dei salvataggi, in quela del zogo e in Download/Desktop/Documenti
  #-----------------------------------------------------------------------------
  def cartele_file
    dirs = [cartela, "."]
    casa = ENV["USERPROFILE"] || ENV["HOME"]
    if casa
      ["Downloads", "Download", "Desktop", "Scrivania", "Documents", "Documenti"].each do |d|
        dirs.push(File.join(casa, d))
      end
    end
    return dirs.select { |d| File.directory?(d) rescue false }.uniq
  end

  def json_campo(testo, chiave)
    m = testo.match(/"#{Regexp.escape(chiave)}"\s*:\s*"((?:[^"\\]|\\.)*)"/m)
    return nil if !m
    return m[1].gsub(/\\(u[0-9a-fA-F]{4}|.)/m) do
      c = Regexp.last_match(1)
      case c
      when "n" then "\n"
      when "t" then "\t"
      when "r" then "\r"
      when "b", "f" then ""
      else c.start_with?("u") && c.length == 5 ? [c[1..].hex].pack("U") : c
      end
    end
  end

  # [percorso, nome, luogo, data] dei file trovai, el più novo per primo
  def file_trovai
    trovai = []
    cartele_file.each do |d|
      (Dir.glob(File.join(d, "pokemon-muia*.json")) rescue []).each do |f|
        next if File.size(f) > 200 * 1024 * 1024
        testa = File.open(f, "rb") { |io| io.read(4096) }.to_s.force_encoding("UTF-8")
        next unless testa.include?(FORMATO)
        trovai.push([f, json_campo(testa, "nome") || "?", json_campo(testa, "luogo") || "",
                     File.mtime(f)])
      end
    end
    return trovai.uniq { |t| File.expand_path(t[0]) }.sort_by { |t| -t[3].to_f }.first(12)
  rescue StandardError
    return []
  end

  def leggi_file(percorso)
    testo = File.binread(percorso).force_encoding("UTF-8")
    return nil if !testo.include?(FORMATO)
    b64 = json_campo(testo, "dati")
    return nil if b64.nil? || b64.empty?
    return Marshal.load(b64.unpack1("m"))
  rescue StandardError
    return nil
  end

  # Torna true se el menu iniziale va rifato (file caricà)
  def carica_file
    trovai = file_trovai
    if trovai.empty?
      pbMessage(_INTL("No go trovà nissun file de salvataggio (pokemon-muia-....json).") + "\1")
      pbMessage(_INTL("Meti el file in Download, sul Desktop, in Documenti o nela cartela del zogo e riprova."))
      return false
    end
    voci = trovai.map do |_f, nome, luogo, data|
      t = data.strftime("%d/%m %H:%M")
      luogo.empty? ? "#{nome} (#{t})" : "#{nome}, #{luogo} (#{t})"
    end
    voci.push(_INTL("Indrio"))
    scelta = pbMessage(_INTL("Che file te vol caricar?"), voci, voci.length)
    return false if scelta < 0 || scelta >= trovai.length
    dati = leggi_file(trovai[scelta][0])
    if !dati.is_a?(Hash)
      pbMessage(_INTL("Sto file no se pol verzer."))
      return false
    end
    return !usa_dati(dati, _INTL("File caricà!")).nil?
  end

  # "Carica salvataggio" nel menu iniziale del browser (1.60): la pagina verzi
  # una finestra per sceglier el file (anca de un altro telefono/computer)
  def carica_web
    sigla = nova_sigla
    richiesta = scrivi("sceglifile", sigla, "?")
    risposta = "muia_ripris_#{sigla}_00000001.bin"
    t0 = Time.now
    loop do
      Graphics.update
      Input.update
      if File.exist?(File.join(cartela, richiesta))
        next if Time.now - t0 <= ATTESA_PAGINA
        File.delete(File.join(cartela, richiesta)) rescue nil
        pbMessage(_INTL("La pagina no risponde. Ricarighela e riprova, o carica el file dala pagina iniziale."))
        return false
      end
      dati = leggi(risposta)
      next if dati.nil?
      return false unless dati.start_with?("si\n".b)
      h = (Marshal.load(dati[3..]) rescue nil)
      if !h.is_a?(Hash)
        pbMessage(_INTL("Sto file no se pol verzer."))
        return false
      end
      return !usa_dati(h, _INTL("File caricà! Scegli Continua per zogar.")).nil?
    end
  rescue StandardError => e
    echoln("Muia File: Carica salvataggio: #{e.message}") rescue nil
    pbMessage(_INTL("Sto file no se pol verzer."))
    return false
  end

  def riassunto_pendente
    return @riassunto
  end

  # Partìa nova costruida dal riassunto (al posto de Game.start_new)
  def avvia_da_riassunto(r)
    @riassunto = nil
    $game_temp.common_event_id = 0 if $game_temp
    pbMapInterpreter&.clear
    pbMapInterpreter&.setup(nil, 0, 0)
    SaveData.load_new_game_values
    $game_temp.begun_new_game = false
    # 2.44: el tempo de zogo continua (prima qua el ripartiva de zero)
    $stats.play_time = [r["tempo"].to_i, 0].max
    $game_temp.last_uptime_refreshed_play_time = System.uptime
    $stats.play_sessions += 1
    prova { pbChangePlayer(r["personagio"]) } if r["personagio"]
    prova { $player.outfit = r["vestito"] } if r["vestito"]
    $player.name  = r["nome"] if r["nome"].is_a?(String)
    $player.id    = r["id"] if r["id"].is_a?(Integer)
    prova { $player.money = r["soldi"].to_i }
    prova { $player.badges = r["medaie"].map { |b| !!b } } if r["medaie"].is_a?(Array)
    prova { $player.has_pokedex = r["pokedex"] } unless r["pokedex"].nil?
    prova { $player.has_running_shoes = r["scarpe"] } unless r["scarpe"].nil?
    (r["switch"] || []).each_with_index { |v, i| $game_switches[i] = v if [true, false].include?(v) && i > 0 }
    (r["variabili"] || []).each_with_index { |v, i| $game_variables[i] = v if i > 0 && !v.nil? }
    # I file fati prima dela 2.44 ga i nomi dele scene come testo: senza sto giro
    # el zogo se dismentigava dei capitoli za visti
    prova do
      viste = MuiaStoria.scene
      MuiaStoria::SCENE.each_key { |k| viste[k] = viste.delete(k.to_s) if viste.key?(k.to_s) }
    end
    (r["self"] || []).each do |m, e, l, v|
      prova { $game_self_switches[[m, e, l]] = v } if m && e && l
    end
    prova { r["vitorie"].each { |k, v| $PokemonGlobal.muia_vitorie[k] = v } } if r["vitorie"].is_a?(Hash)
    prova { r["sconfite"].each { |k, v| $PokemonGlobal.muia_sconfite[k] = v } } if r["sconfite"].is_a?(Hash)
    if r["rinassita"].is_a?(Array) && r["rinassita"][0]
      prova do
        $PokemonGlobal.pokecenterMapId, $PokemonGlobal.pokecenterX,
          $PokemonGlobal.pokecenterY, $PokemonGlobal.pokecenterDirection = r["rinassita"]
      end
    end
    (r["saccoccia"] || []).each do |item, qta|
      next if item.to_s == "TOWNMAP" || !esisti?(GameData::Item, item)
      prova { $bag.add(item.to_sym, qta.to_i) }
    end
    (r["squadra"] || []).each do |h|
      p = pokemon_fora(h)
      $player.party.push(p) if p && $player.party.length < Settings::MAX_PARTY_SIZE
    end
    (r["scatole"] || []).each do |b, i, h|
      p = pokemon_fora(h)
      next if !p
      if b.is_a?(Integer) && i.is_a?(Integer) && b < $PokemonStorage.maxBoxes &&
         i < $PokemonStorage.maxPokemon(b) && $PokemonStorage[b, i].nil?
        $PokemonStorage[b, i] = p
      else
        prova { $PokemonStorage.pbStoreCaught(p) }
      end
    end
    (r["visti"] || []).each { |sp| prova { $player.pokedex.set_seen(sp.to_sym, false) } if esisti?(GameData::Species, sp) }
    (r["cioldi"] || []).each { |sp| prova { $player.pokedex.set_owned(sp.to_sym, false) } if esisti?(GameData::Species, sp) }
    prova { $player.pokedex.refresh_accessible_dexes }
    mapa = r["mapa"].to_i
    x = r["x"].to_i
    y = r["y"].to_i
    if mapa <= 0 || !pbRgssExists?(sprintf("Data/Map%03d.rxdata", mapa))
      mapa = $data_system.start_map_id
      x = $data_system.start_x
      y = $data_system.start_y
    end
    $scene = Scene_Map.new
    $map_factory = PokemonMapFactory.new(mapa)
    $game_player.moveto(x, y)
    prova { $game_player.turn_generic(r["dir"].to_i) } if r["dir"]
    $game_player.refresh
    $PokemonEncounters = PokemonEncounters.new
    $PokemonEncounters.setup($game_map.map_id)
    $game_map.autoplay
    $game_map.update
  end
end

#-------------------------------------------------------------------------------
# Menu de pausa: "Salva Online" (quel de sempre) e "Salva File"
#-------------------------------------------------------------------------------
MenuHandlers.add(:pause_menu, :save, {
  "name"      => _INTL("Salva Online"),
  "order"     => 60,
  "condition" => proc {
    next $game_system && !$game_system.save_disabled && !pbInSafari? && !pbInBugContest?
  },
  "effect"    => proc { |menu|
    menu.pbHideMenu
    scene = PokemonSave_Scene.new
    screen = PokemonSaveScreen.new(scene)
    if screen.pbSaveScreen
      menu.pbEndScene
      next true
    end
    menu.pbRefresh
    menu.pbShowMenu
    next false
  }
})

MenuHandlers.add(:pause_menu, :muia_salva_file, {
  "name"      => _INTL("Salva File"),
  "order"     => 61,
  "condition" => proc {
    next $game_system && !$game_system.save_disabled && !pbInSafari? && !pbInBugContest?
  },
  "effect"    => proc { |menu|
    menu.pbHideMenu
    scene = PokemonSave_Scene.new
    screen = PokemonSaveScreen.new(scene)
    if screen.pbSaveScreen
      MuiaFile.salva_file
      menu.pbEndScene
      next true
    end
    menu.pbRefresh
    menu.pbShowMenu
    next false
  }
})

#-------------------------------------------------------------------------------
# Menu iniziale: prima se varda se la pagina ga un file da caricar
#-------------------------------------------------------------------------------
class PokemonLoadScreen
  alias muia_file_initialize initialize unless method_defined?(:muia_file_initialize)
  alias muia_file_pbStartLoadScreen pbStartLoadScreen unless method_defined?(:muia_file_pbStartLoadScreen)

  def initialize(scene)
    MuiaFile.ripristina rescue nil
    muia_file_initialize(scene)
  end

  def pbStartLoadScreen
    r = MuiaFile.riassunto_pendente
    return MuiaFile.avvia_da_riassunto(r) if r
    rifar = catch(:muia_file_caricà) do
      muia_file_pbStartLoadScreen
      false
    end
    return if !rifar
    # File caricà da "Carica File": se riverzi el menu col salvataggio novo
    # (o se riparti dal riassunto)
    @scene.pbEndScene rescue nil
    r = MuiaFile.riassunto_pendente
    return MuiaFile.avvia_da_riassunto(r) if r
    PokemonLoadScreen.new(PokemonLoad_Scene.new).pbStartLoadScreen
  end
end

# "Carica salvataggio" subito soto "Nuova partita" (Game.exe e browser)
class PokemonLoad_Scene
  alias muia_file_pbStartScene pbStartScene unless method_defined?(:muia_file_pbStartScene)
  alias muia_file_pbChoose pbChoose unless method_defined?(:muia_file_pbChoose)

  def pbStartScene(commands, *args)
    nova = commands.index(_INTL("New Game"))
    posto = nova ? nova + 1 : (commands.index(_INTL("Quit Game")) || commands.length)
    commands.insert(posto, _INTL("Carica salvataggio"))
    @muia_carica = posto
    return muia_file_pbStartScene(commands, *args)
  end

  def pbChoose(commands)
    loop do
      ret = muia_file_pbChoose(commands)
      return ret if @muia_carica.nil?
      return (ret > @muia_carica ? ret - 1 : ret) if ret != @muia_carica
      pbPlayDecisionSE rescue nil
      caricà = MuiaFile.web? ? MuiaFile.carica_web : MuiaFile.carica_file
      throw(:muia_file_caricà, true) if caricà
    end
  end
end

# Al'avvio (browser): se domanda subito ala pagina se la ga un file da caricar
MuiaFile.chiedi_presto
