#===============================================================================
# Muia - Bara de caricamento anca drento el zogo (solo browser)
#
# Prima, finì el caricamento dela pagina, ghe podeva esser schermo nero (avvio
# del zogo, Nuova partida prima del professor, Continua, cambio de mapa) senza
# saver se el zogo lavorava o se iera blocà. Desso el zogo ghe dixi ala pagina
# quando el taca a caricar e quando el xe de novo "fluido": la pagina mostra la
# bara col Wingull che la segue (come nel caricamento dela pagina), solo se
# el caricamento dura più de un atimo.
#
# "Fluido" = 45 fotogrami de fila svelti (circa 3/4 de secondo): cussì la bara
# resta anca se el zogo se blocca subito dopo (per esempio la prima musica).
#
# Protocolo coi file (come Muia Web, vedi web/gioca/ponte.ts):
#   muia_carica_<sigla>_<n>.bin  zogo -> pagina : "1\n<fase>" taca, "0" finì
#   fasi: avvio, nova, continua, mapa, menu (1.83)
#===============================================================================
module MuiaCaricamento
  FINE = "MUIA".b
  FOTOGRAMI_FLUIDI = 45
  FOTOGRAMA_SVELTO = 0.1   # secondi

  module_function

  def web?
    return MuiaWeb.web? if defined?(MuiaWeb)
    return false
  rescue StandardError
    false
  end

  def scrivi(testo)
    return unless web?
    @sigla ||= (Time.now.to_f * 1000).to_i.to_s(36) + rand(36 * 36).to_s(36)
    @n = (@n || 0) + 1
    File.binwrite(File.join(System.data_directory,
                            "muia_carica_#{@sigla}_#{'%08d' % @n}.bin"), testo.b + FINE)
  rescue StandardError
    nil
  end

  def taca(fase)
    return unless web?
    scrivi("1\n#{fase}")
    @in_corso = true
    @fluidi = 0
    @ultimo = nil
  end

  # A ogni fotograma: quando el zogo torna fluido, se ghe dixi ala pagina
  def fotograma
    return unless @in_corso
    adesso = System.uptime
    if @ultimo && adesso - @ultimo < FOTOGRAMA_SVELTO
      @fluidi += 1
    else
      @fluidi = 0
    end
    @ultimo = adesso
    return if @fluidi < FOTOGRAMI_FLUIDI
    @in_corso = false
    scrivi("0")
  rescue StandardError
    @in_corso = false
  end
end

# Avvio del zogo: i plugin parti prima de caricar i dati (schermo nero)
MuiaCaricamento.taca("avvio")

module Game
  class << self
    alias muia_car_start_new start_new unless method_defined?(:muia_car_start_new)
    alias muia_car_load load unless method_defined?(:muia_car_load)

    def start_new(*args)
      MuiaCaricamento.taca("nova")
      muia_car_start_new(*args)
    end

    def load(*args)
      MuiaCaricamento.taca("continua")
      muia_car_load(*args)
    end
  end
end

class Scene_Map
  alias muia_car_transfer_player transfer_player unless method_defined?(:muia_car_transfer_player)

  def transfer_player(*args)
    MuiaCaricamento.taca("mapa")
    muia_car_transfer_player(*args)
  end
end

module Graphics
  class << self
    alias muia_car_update update unless method_defined?(:muia_car_update)

    def update(*args)
      muia_car_update(*args)
      MuiaCaricamento.fotograma
    end
  end
end

# Partida rifata dal riassunto de un file (Muia File): anca questa carica
if defined?(MuiaFile) && MuiaFile.respond_to?(:avvia_da_riassunto)
  module MuiaFile
    class << self
      alias muia_car_avvia_da_riassunto avvia_da_riassunto unless method_defined?(:muia_car_avvia_da_riassunto)

      def avvia_da_riassunto(*args)
        MuiaCaricamento.taca("continua")
        muia_car_avvia_da_riassunto(*args)
      end
    end
  end
end

#===============================================================================
# 1.83: dopo el titolo, niente più schermo nero
#
# Quando el zogador fraca spazio sul titolo, prima el titolo sfumava al nero
# (con un secondo de pausa) e po' el zogo caricava el menu: se el video iera
# sta saltà, el caricamento podeva durar e se restava sul nero senza capir.
# Desso:
#   - sparissi solo la scrita "Daghe, fraca spazio!", el disegno del titolo
#     (Pokémon Muia Caput Mundi) RESTA fin che el menu xe pronto;
#   - sul browser vien fora la bara col Wingull ("Preparo el menu…");
#   - la pausa de un secondo dopo el verso del Pokémon no ghe xe più.
#===============================================================================
module MuiaCaricamento
  module_function

  # Mostra (e tien) l'imagine del titolo sora tuto, fin che no se la toe
  def copri_titolo(nome)
    scopri_titolo
    return if nome.nil? || nome.to_s.empty?
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99_997
    sp = Sprite.new(vp)
    sp.bitmap = Bitmap.new(nome)
    @copertura = [vp, sp]
  rescue StandardError
    @copertura = nil
  end

  def scopri_titolo
    return if !@copertura
    vp, sp = @copertura
    @copertura = nil
    sp.bitmap&.dispose if sp && !sp.disposed?
    sp.dispose if sp && !sp.disposed?
    vp.dispose if vp && !vp.disposed?
  rescue StandardError
    nil
  end
end

class IntroEventScene
  def fade_out_title_screen(scene)
    onUpdate.clear
    onCTrigger.clear
    # El verso de un Pokémon a caso, come prima
    begin
      species_data = GameData::Species.get(GameData::Species.keys.sample)
      Pokemon.play_cry(species_data.species, species_data.form)
    rescue StandardError
      nil
    end
    # Sparissi solo la scrita "Daghe, fraca spazio!"
    @pic2.clearProcesses
    @pic2.moveOpacity(0, FADE_TICKS, 0)
    pictureWait
    pbBGMStop(1.0)
    MuiaCaricamento.copri_titolo(@pic.name)
    MuiaCaricamento.taca("menu")
    scene.dispose
  end
end

class PokemonLoad_Scene
  alias muia_car_pbStartScene2 pbStartScene2 unless method_defined?(:muia_car_pbStartScene2)
  alias muia_car_pbStartDeleteScene pbStartDeleteScene unless method_defined?(:muia_car_pbStartDeleteScene)

  def pbStartScene2
    MuiaCaricamento.scopri_titolo
    muia_car_pbStartScene2
  end

  def pbStartDeleteScene
    MuiaCaricamento.scopri_titolo
    muia_car_pbStartDeleteScene
  end
end

# Se se riparti dal riassunto de un file o da una partida nova, el titolo va via
module Game
  class << self
    alias muia_cop_start_new start_new unless method_defined?(:muia_cop_start_new)
    alias muia_cop_load load unless method_defined?(:muia_cop_load)

    def start_new(*args)
      MuiaCaricamento.scopri_titolo
      muia_cop_start_new(*args)
    end

    def load(*args)
      MuiaCaricamento.scopri_titolo
      muia_cop_load(*args)
    end
  end
end

if defined?(MuiaFile) && MuiaFile.respond_to?(:avvia_da_riassunto)
  module MuiaFile
    class << self
      alias muia_cop_avvia_da_riassunto avvia_da_riassunto unless method_defined?(:muia_cop_avvia_da_riassunto)

      def avvia_da_riassunto(*args)
        MuiaCaricamento.scopri_titolo
        muia_cop_avvia_da_riassunto(*args)
      end
    end
  end
end
