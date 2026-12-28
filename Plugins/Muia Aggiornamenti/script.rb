#===============================================================================
# Muia - Versione del zogo e salvataggi che passa da una versione a l'altra
#
# 1. La versione la xe scrita SOLO in version.txt (in cima al repo), tipo 1.01.
#    Ogni push su main la cressi de 0.01 (vedi CLAUDE.md). Qua se la lezi a
#    l'avvio e la diventa Settings::GAME_VERSION, che Essentials scrivi in
#    ogni salvataggio.
# 2. Quando se verzi un salvataggio fato con una versione diversa, prima de
#    tocarlo se ghe fa una copia: Game.rxdata.v<versione vecia>.bak
# 3. Se un salvataggio vecio ga bisogno de esser sistemà (mapa rifata, ID
#    cambiai...), se zonta una "conversione" in fondo a sto file. Essentials
#    la fa partir da solo, una volta sola, sui salvataggi più veci de quela
#    versione. Esempio in fondo.
#
# I numeri va sempre con do cifre dopo el punto (1.01, 1.02 ... 1.09, 1.10):
# Essentials confronta le versioni cifra per cifra.
#===============================================================================
module MuiaAggiornamenti
  FILE_VERSIONE = "version.txt"
  # Se version.txt no se trova, se resta su questa (quela dei primi salvataggi)
  VERSIONE_DE_RISERVA = "1.0.0"

  def self.lezi_versione
    testo = nil
    begin
      testo = File.read(FILE_VERSIONE) if FileTest.exist?(FILE_VERSIONE)
    rescue StandardError
      testo = nil
    end
    if testo.nil?
      # Versione web e zoghi impachetai: el file xe dentro l'archivio
      begin
        testo = load_data(FILE_VERSIONE, true)
      rescue StandardError, RGSSError, MKXPError
        testo = nil
      end
    end
    versione = testo.to_s.strip.sub(/\Av/i, "")
    return versione if versione[/\A\d+\.\d\d\z/]
    echoln("Muia Aggiornamenti: #{FILE_VERSIONE} no trovà o sbaglià, uso #{VERSIONE_DE_RISERVA}") rescue nil
    return VERSIONE_DE_RISERVA
  end

  def self.versione
    return Settings::GAME_VERSION
  end

  # Copia del salvataggio prima che una versione diversa lo cambi
  def self.copia_de_sicurezza(file)
    return if !File.file?(file)
    dati = SaveData.get_data_from_file(file)
    vecia = dati.is_a?(Hash) ? dati[:game_version] : nil
    return if vecia.nil? || vecia == versione
    copia = "#{file}.v#{vecia}.bak"
    return if File.file?(copia)
    File.binwrite(copia, File.binread(file))
    echoln("Muia Aggiornamenti: salvataggio v#{vecia} copià in #{copia}") rescue nil
  rescue StandardError
    # la copia xe solo una sicurezza in più: se no la riessi, se va avanti
  end
end

# La versione de version.txt diventa quela del zogo
module Settings
  remove_const(:GAME_VERSION) if const_defined?(:GAME_VERSION, false)
  GAME_VERSION = MuiaAggiornamenti.lezi_versione
end

module SaveData
  class << self
    unless method_defined?(:muia_read_from_file)
      alias_method :muia_read_from_file, :read_from_file
      def read_from_file(file_path)
        MuiaAggiornamenti.copia_de_sicurezza(file_path)
        return muia_read_from_file(file_path)
      end
    end
  end
end

# Versione picia in basso a destra nella schermata del titolo
class IntroEventScene
  [:open_title_screen, :open_title_after_movie].each do |metodo|
    originale = :"muia_versione_#{metodo}"
    next if method_defined?(originale) || !method_defined?(metodo)
    alias_method originale, metodo
    define_method(metodo) do |*args|
      send(originale, *args)
      muia_mostra_versione
    end
  end

  def muia_mostra_versione
    return if @muia_versione
    @muia_versione = Sprite.new(@viewport)
    @muia_versione.bitmap = Bitmap.new(Graphics.width, 24)
    @muia_versione.y = Graphics.height - 24
    @muia_versione.z = 99_999
    pbSetSmallFont(@muia_versione.bitmap)
    pbDrawTextPositions(@muia_versione.bitmap,
                        [["v#{MuiaAggiornamenti.versione}", Graphics.width - 6, 4, :right,
                          Color.new(248, 248, 248), Color.new(40, 40, 40)]])
    addUserSprite(@muia_versione)
  rescue StandardError
    # se qualcosa no va, el titolo resta come prima
  end
end

#===============================================================================
# CONVERSIONI DEI SALVATAGGI
# Una per ogni versione che cambia qualcosa che xe za nei salvataggi.
# "game_version" = la versione che porta la modifica: la conversione la parti
# solo sui salvataggi fati PRIMA de quela.
#
# Esempio (no ativo):
#
# SaveData.register_conversion(:muia_1_05_mapa_12_rifata) do
#   game_version "1.05"
#   display_title "1.05: mapa 12 rifata"
#   to_value :game_player do |player|
#     # ...
#   end
#   to_all do |save_data|
#     # save_data[:variables], save_data[:switches], save_data[:player] ...
#   end
# end
#
# Per adesso nissuna: i salvataggi de la 1.0.0 va ben cussì come i xe.
#===============================================================================

# 1.29: storia nova (folla in piazza, Libreto, posto de bloco de Tubo).
# Chi che ga za parlà con Fulvio (ex Dejan) salta el novo prologo, cussì no
# el resta bloccà de là dele transenne de Via Roma.
SaveData.register_conversion(:muia_1_29_storia_nova) do
  game_version "1.29"
  display_title "1.29: storia nova"
  to_all do |save_data|
    variabili = save_data[:variables]
    if variabili && variabili[27].is_a?(Integer) && variabili[27] >= 4
      variabili[27] = 7
    end
  end
end

# 1.29: tolte le mape dela demo de Essentials (e l'Autista che ghe portava) e
# le copie vece dele palestre. Chi gaveva salvà là, riparti dal Molo dei
# Bersaglieri.
module MuiaAggiornamenti
  MAPE_TOLTE_1_29 = [2] + (5..21).to_a + (23..31).to_a + [33] + (34..41).to_a +
                    (44..47).to_a + (49..75).to_a + (112..112).to_a + (116..122).to_a
end

SaveData.register_conversion(:muia_1_29_mape_tolte) do
  game_version "1.29"
  display_title "1.29: mape dela demo tolte"
  to_all do |save_data|
    begin
      mf = save_data[:map_factory]
      id = mf&.map&.map_id
      if id && MuiaAggiornamenti::MAPE_TOLTE_1_29.include?(id)
        # Mapa vuota: el zogo la prepara al caricamento (safesave)
        gm = Game_Map.new
        gm.map_id = 22
        mf.instance_variable_set(:@maps, [gm])
        mf.instance_variable_set(:@mapIndex, 0)
        save_data[:global_metadata].safesave = true if save_data[:global_metadata]
        pl = save_data[:game_player]
        if pl
          pl.instance_variable_set(:@x, 59)
          pl.instance_variable_set(:@y, 12)
          pl.instance_variable_set(:@real_x, 59 * Game_Map::REAL_RES_X)
          pl.instance_variable_set(:@real_y, 12 * Game_Map::REAL_RES_Y)
        end
      end
      glob = save_data[:global_metadata]
      if glob && MuiaAggiornamenti::MAPE_TOLTE_1_29.include?(glob.pokecenterMapId)
        glob.pokecenterMapId = -1   # se torna a casa, come al inizio
      end
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 1.54: la mama no dà più la MAPA DE MUIA, e la vose "Mapa" nel menu de pausa
# lassa el posto a "Salva File". Chi la gaveva za, no la ga più nela saccoccia.
SaveData.register_conversion(:muia_1_54_via_la_mapa) do
  game_version "1.54"
  display_title "1.54: via la mapa de Muia"
  to_all do |save_data|
    begin
      bag = save_data[:bag]
      bag.remove_all(:TOWNMAP) if bag && GameData::Item.exists?(:TOWNMAP) && bag.has?(:TOWNMAP)
    rescue StandardError
      # se no riessi, la mapa resta: no fa mal a nissun
    end
  end
end

# 1.71: stile lota "Fisso" de base (vedi Muia Storia/015_Stile_Lota.rb). Una
# volta sola, sui salvataggi veci: chi vol "Scambia" la torna a meter in Opzioni.
SaveData.register_conversion(:muia_1_71_stile_fisso) do
  game_version "1.71"
  display_title "1.71: stile lota Fisso"
  to_value :pokemon_system do |opzioni|
    begin
      opzioni.battlestyle = 1
    rescue StandardError
      # se no riessi, resta come che el iera
    end
  end
end

# 1.97: el starter ga IV mai soto el minimo (vedi Muia Storia/025_Starter.rb).
# Nei salvataggi veci se alza solo i IV del starter che xe massa bassi.
SaveData.register_conversion(:muia_1_97_iv_starter) do
  game_version "1.97"
  display_title "1.97: IV del starter"
  to_all do |save_data|
    begin
      player = save_data[:player]
      pokemon = []
      pokemon.concat(player.party.compact) if player && player.party
      box = save_data[:storage_system]
      if box
        box.maxBoxes.times do |b|
          box.maxPokemon(b).times { |i| pokemon.push(box[b, i]) if box[b, i] }
        end
      end
      starter = pokemon.find { |pk| MuiaStoria.starter_del_zogador?(pk, player) }
      MuiaStoria.sistema_iv_starter(starter) if starter
    rescue StandardError
      # se no riessi, el starter resta come che el iera
    end
  end
end

# 2.21: le scale vecie del Castel (mape 43 e 79) xe diventade muro e se va su dala
# mapa 131. Chi che gaveva salvà su una de quele casele vien spostà rente, e la
# mapa salvada vien rifata (se no in Castel resta l'uscida vecia, che riva nel muro)
SaveData.register_conversion(:muia_2_21_scale_castel) do
  game_version "2.21"
  display_title "2.21: scale nove del Castel"
  to_all do |save_data|
    begin
      mf = save_data[:map_factory]
      id = mf&.map&.map_id
      if mf && mf.maps.any? { |m| [43, 79, 114].include?(m.map_id) }
        save_data[:global_metadata].safesave = true
        pl = save_data[:game_player]
        novo = nil
        novo = [40, 9] if id == 43 && pl.x >= 42 && pl.y <= 6
        novo = [3, 7]  if id == 79 && pl.x <= 31 && pl.y <= 6
        if novo
          { :@x => novo[0], :@y => novo[1], :@real_x => novo[0] * Game_Map::REAL_RES_X,
            :@real_y => novo[1] * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
        end
      end
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.23: Castel de Muia (mapa 114) no ghe xe più: tuto sta sul Castello di Muggia
# (131), che se riva a pie. Chi gaveva salvà su una dele do mape riparti soto la
# scalinada; lote vinte e megapietre ciapade là resta valide.
SaveData.register_conversion(:muia_2_23_castel_novo) do
  game_version "2.23"
  display_title "2.23: el Castel sula mapa nova"
  to_all do |save_data|
    begin
      ss = save_data[:self_switches]
      dati = ss&.instance_variable_get(:@data)
      if dati.is_a?(Hash)
        dati.keys.each { |k| dati[[131, k[1], k[2]]] = dati[k] if k.is_a?(Array) && k[0] == 114 }
      end
      porta = save_data[:variables] && save_data[:variables][30]
      save_data[:variables][30] = [131, 28, 2, porta[3]] if porta.is_a?(Array) && porta[0] == 114
      mf = save_data[:map_factory]
      id = mf&.map&.map_id
      if id == 114
        gm = Game_Map.new
        gm.map_id = 131
        mf.instance_variable_set(:@maps, [gm])
        mf.instance_variable_set(:@mapIndex, 0)
      end
      if id == 114 || id == 131
        pl = save_data[:game_player]
        { :@x => 21, :@y => 10, :@real_x => 21 * Game_Map::REAL_RES_X,
          :@real_y => 10 * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      # le mape salvade vien rifate, cussì no resta in giro robe vece
      save_data[:global_metadata].safesave = true if save_data[:global_metadata]
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.25: Piazza Santa Lucia: bar, case, muli e megapietra passa dala vecia mapa 113
# ala nova 132. Chi gaveva salvà su una dele do riparti in mezo ala piazza (cussì
# nissun resta serà drio i muli del rion).
SaveData.register_conversion(:muia_2_25_santa_lucia) do
  game_version "2.25"
  display_title "2.25: Piazza Santa Lucia sula mapa nova"
  to_all do |save_data|
    begin
      dati = save_data[:self_switches]&.instance_variable_get(:@data)
      if dati.is_a?(Hash)
        dati.keys.each { |k| dati[[132, k[1], k[2]]] = dati[k] if k.is_a?(Array) && k[0] == 113 }
      end
      porta = save_data[:variables] && save_data[:variables][30]
      if porta.is_a?(Array) && porta[0] == 113
        x, y = { bar_slucia: [6, 14], slucia_capo_casa: [1, 14], slucia_vecia_gati: [11, 14],
                 slucia_studioso: [9, 35], slucia_ragazzo: [4, 35] }[porta[3]] || [6, 14]
        save_data[:variables][30] = [132, x, y, porta[3]]
      end
      mf = save_data[:map_factory]
      id = mf&.map&.map_id
      if id == 113
        gm = Game_Map.new
        gm.map_id = 132
        mf.instance_variable_set(:@maps, [gm])
        mf.instance_variable_set(:@mapIndex, 0)
      end
      if id == 113 || id == 132
        pl = save_data[:game_player]
        { :@x => 8, :@y => 16, :@real_x => 8 * Game_Map::REAL_RES_X,
          :@real_y => 16 * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      save_data[:global_metadata].safesave = true if save_data[:global_metadata]
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.26: grafica giusta dei pokemon in Piazza Santa Lucia: la mapa salvada vien
# rifata, senò chi gaveva salvà in piazza vedi ancora quela vecia.
SaveData.register_conversion(:muia_2_26_grafica_pokemon) do
  game_version "2.26"
  display_title "2.26: pokemon de Piazza Santa Lucia"
  to_value :global_metadata do |global|
    global.safesave = true
  end
end

# 2.27: Castel, duomo, municipio e tavolini novi. Chi gaveva salvà dove che desso
# ghe xe un muro (o un tavolin) vien spostà in un posto libero dela stessa mapa, e
# la mapa salvada vien rifata, senò se vedi ancora quela vecia.
# mapa => [x sicura, y sicura, { y => [x murade] }]
MUIA_MURI_2_27 = {
  42  => [16, 12, { 3 => [5, 6, 7, 21, 22, 29, 30],
                    4 => [5, 6, 7, 8, 9, 10, 11, 12, 13, 18, 19, 20, 21, 22, 26, 27, 28, 29, 30],
                    5 => [18, 19, 26, 27], 6 => [35, 37, 38], 7 => [3, 4, 5], 12 => [32], 13 => [32],
                    14 => [3, 4, 5, 6, 19, 32], 15 => [3, 4, 5, 6, 7], 16 => [3, 4, 5, 6] }],
  131 => [21, 10, { 0 => [13, 14], 1 => [20, 21, 22] }],
  132 => [8, 16, { 14 => [18, 19, 20, 21, 22], 15 => [18, 19, 20, 21, 22], 16 => [18, 19, 20, 21, 22],
                   17 => [18, 19, 20, 21, 22], 18 => [18], 19 => [18], 20 => [17, 18], 24 => [18, 20, 21, 22],
                   25 => [18], 35 => [13, 14], 36 => [13, 14] }]
}
(26..34).each { |y| MUIA_MURI_2_27[132][2][y] = [13, 14, 18, 21, 22] }

SaveData.register_conversion(:muia_2_27_edifici_novi) do
  game_version "2.27"
  display_title "2.27: Castel, duomo e municipio novi"
  to_all do |save_data|
    begin
      id = save_data[:map_factory]&.map&.map_id
      x, y, muri = MUIA_MURI_2_27[id]
      pl = save_data[:game_player]
      if muri && pl && (muri[pl.y] || []).include?(pl.x)
        { :@x => x, :@y => y, :@real_x => x * Game_Map::REAL_RES_X,
          :@real_y => y * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      save_data[:global_metadata].safesave = true if save_data[:global_metadata]
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.32: i capipalestra (de Nives in poi) xe andai su le isole. Chi gaveva salvà nela
# Palestra Pacco, o dove che i iera in giro, li gavessi visti ancora là: la mapa
# salvada vien rifata.
SaveData.register_conversion(:muia_2_32_isole_palestre) do
  game_version "2.32"
  display_title "2.32: isole dele palestre"
  to_value :global_metadata do |global|
    global.safesave = true
  end
end

# 2.36: le isole xe tacade a Muia per mar (mape 163-181): le mape salvade va rifate,
# senò intorno ale isole restassi el nero.
SaveData.register_conversion(:muia_2_36_mar) do
  game_version "2.36"
  display_title "2.36: mar tra le isole"
  to_value :global_metadata do |global|
    global.safesave = true
  end
end

# 2.37: isolete nove in mezo al mar, anca le mape 163-181 va rifate.
SaveData.register_conversion(:muia_2_37_isolete) do
  game_version "2.37"
  display_title "2.37: isolete nel mar"
  to_value :global_metadata do |global|
    global.safesave = true
  end
end

# 2.38: le squadre de Cinghio e Henry, mape de fora e interni sistemai: le mape
# salvade va rifate.
SaveData.register_conversion(:muia_2_38_squadre) do
  game_version "2.38"
  display_title "2.38: le do squadre"
  to_value :global_metadata do |global|
    global.safesave = true
  end
end

# 2.52: Lungomare Venezia (mapa 128, ex Porto San Rocco) xe tuto novo e do porte
# del Circolo dela Vela ga cambià posto. Chi gaveva salvà là vien messo su la
# strada (o in mar, se el stava nodando); chi iera drento una dele case spostade
# vien fora dala porta nova; le mape salvade va rifate.
MUIA_PORTE_2_52 = { [128, 8, 20] => [9, 20], [128, 28, 20] => [19, 14], [79, 28, 18] => [37, 18] }

SaveData.register_conversion(:muia_2_52_lungomare) do
  game_version "2.52"
  display_title "2.52: Lungomare Venezia novo"
  to_all do |save_data|
    begin
      porta = save_data[:variables] && save_data[:variables][30]
      nova = porta.is_a?(Array) ? MUIA_PORTE_2_52[porta[0, 3]] : nil
      save_data[:variables][30] = [porta[0], *nova, porta[3]] if nova
      pl = save_data[:game_player]
      global = save_data[:global_metadata]
      if pl && save_data[:map_factory]&.map&.map_id == 128
        x, y = global&.surfing ? [30, 30] : [pl.x.clamp(0, 38), 8]
        { :@x => x, :@y => y, :@real_x => x * Game_Map::REAL_RES_X,
          :@real_y => y * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      global.safesave = true if global
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.54: la piazeta in riva del Lungomare Venezia (mapa 128) se torna a rivarghe
# solo per mar, come che la ga disegnada Man. Chi gaveva salvà là soto a pie, o in
# una dele do case dela piazeta, vien messo su la strada: senza Surf el restaria
# serà dentro.
SaveData.register_conversion(:muia_2_54_piazeta) do
  game_version "2.54"
  display_title "2.54: la piazeta del Lungomare"
  to_all do |save_data|
    begin
      porta = save_data[:variables] && save_data[:variables][30]
      if porta.is_a?(Array) && porta[0] == 128 && porta[2] >= 14
        save_data[:variables][30] = [128, 8, 6, porta[3]]
      end
      pl = save_data[:game_player]
      global = save_data[:global_metadata]
      if pl && !global&.surfing && save_data[:map_factory]&.map&.map_id == 128 &&
         pl.y >= 14 && pl.x <= 22
        { :@x => 9, :@y => 8, :@real_x => 9 * Game_Map::REAL_RES_X,
          :@real_y => 8 * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      global.safesave = true if global
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

# 2.56: Muggia Vecia (mapa 129) no ghe xe più (Man): chi che stava là xe sparpaià
# tra Via D'Annunzio (110), el Castel (131) e Piazza S. Lucia (132). Chi gaveva
# salvà là su se trova in Via D'Annunzio, davanti ai New Jersey. Lote vinte, scout
# trovada e ogeti za ciapadi resta validi. Le mape salvade va rifate.
MUIA_VECIA_2_56 = { 971 => 110, 972 => 131, 1621 => 131, 1404 => 131, 1405 => 110 }

SaveData.register_conversion(:muia_2_56_muggia_vecia) do
  game_version "2.56"
  display_title "2.56: Muggia Vecia serada"
  to_all do |save_data|
    begin
      dati = save_data[:self_switches]&.instance_variable_get(:@data)
      if dati.is_a?(Hash)
        MUIA_VECIA_2_56.each { |id, m| dati[[m, id, "A"]] = true if dati[[129, id, "A"]] }
      end
      mf = save_data[:map_factory]
      if mf&.map&.map_id == 129
        gm = Game_Map.new
        gm.map_id = 110
        mf.instance_variable_set(:@maps, [gm])
        mf.instance_variable_set(:@mapIndex, 0)
        pl = save_data[:game_player]
        { :@x => 11, :@y => 10, :@real_x => 11 * Game_Map::REAL_RES_X,
          :@real_y => 10 * Game_Map::REAL_RES_Y }.each { |k, v| pl.instance_variable_set(k, v) }
      end
      save_data[:global_metadata].safesave = true if save_data[:global_metadata]
    rescue StandardError
      # se no riessi, el salvataggio resta come che el iera
    end
  end
end

#===============================================================================
# 1.74: la versione nel menu de pausa (dala 1.76 in alto a sinistra)
#===============================================================================
class PokemonPauseMenu_Scene
  alias muia_ver_pbShowCommands pbShowCommands unless method_defined?(:muia_ver_pbShowCommands)
  alias muia_ver_pbShowMenu pbShowMenu unless method_defined?(:muia_ver_pbShowMenu)
  alias muia_ver_pbHideMenu pbHideMenu unless method_defined?(:muia_ver_pbHideMenu)

  def muia_mostra_versione(commands)
    return if !@sprites || !@viewport
    testo = _INTL("Versione {1}", MuiaAggiornamenti.versione)
    if !@sprites["muia_versione"]
      @sprites["muia_versione"] = Window_UnformattedTextPokemon.newWithSize("", 0, 0, 32, 32, @viewport)
    end
    win = @sprites["muia_versione"]
    win.resizeToFit(testo, Graphics.width)
    win.text = testo
    cmd = @sprites["cmdwindow"]
    cmd.commands = commands
    cmd.resizeToFit(commands)
    win.x = 0   # in alto a sinistra (el menu xe a destra)
    win.y = 0
    win.visible = true
  rescue StandardError
    # se no riessi, el menu resta come prima
  end

  def pbShowCommands(commands)
    muia_mostra_versione(commands)
    return muia_ver_pbShowCommands(commands)
  end

  def pbShowMenu
    muia_ver_pbShowMenu
    @sprites["muia_versione"].visible = true if @sprites && @sprites["muia_versione"]
  end

  def pbHideMenu
    muia_ver_pbHideMenu
    @sprites["muia_versione"].visible = false if @sprites && @sprites["muia_versione"]
  end
end
