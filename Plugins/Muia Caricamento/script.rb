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
#   fasi: avvio, nova, continua, mapa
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
