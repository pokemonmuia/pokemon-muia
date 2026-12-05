#===============================================================================
# Muia - Erori che se vedi
#
# Quando el zogo se rompi, prima el se fermava e basta (nel browser schermo
# fermo, nissun messagio). Desso:
#   - Erori dei eventi o dei script che Essentials ciapa (el zogo va avanti):
#     oltre al messagio de sempre, la pagina mostra la finestra "Qualcossa
#     no va" col motivo e cossa far.
#   - Erori che fermaria el zogo: prima de fermarse el zogo ghe passa el
#     motivo ala pagina, che lo mostra (nel browser), e su Game.exe el mostra
#     un messagio con cossa far prima de quel de mkxp-z.
#
# Protocolo coi file (come Muia Web, vedi web/gioca/ponte.ts):
#   muia_eror_<sigla>_1.bin  zogo -> pagina : grave(0/1) \n tipo \n versione \n
#                                             mapa \n messagio (resto)
# La pagina toe el file apena la lo lexe.
#===============================================================================
module MuiaErori
  FINE = "MUIA".b

  module_function

  def web?
    return MuiaWeb.web? if defined?(MuiaWeb)
    return false
  rescue StandardError
    false
  end

  def versione
    return File.read("version.txt").strip
  rescue StandardError
    return "?"
  end

  def mapa
    return "-" unless $game_map
    nome = ($game_map.name rescue nil)
    return "#{$game_map.map_id}#{nome ? " (#{nome})" : ''}"
  rescue StandardError
    "-"
  end

  def messagio(e)
    testo = (pbGetExceptionMessage(e) rescue e.message.to_s).to_s.dup
    testo.force_encoding(Encoding::UTF_8)
    testo = testo.scrub("?")
    unless e.is_a?(EventScriptError)
      righe = (e.backtrace || [])[0, 6].map { |r| r.to_s.sub(/^.*?Plugins\//, "Plugins/") }
      righe.map! { |r| r.gsub(/Section(\d+)/) { ($RGSS_SCRIPTS[$1.to_i][1] rescue $&) } }
      testo += "\n" + righe.join("\n") unless righe.empty?
    end
    return testo[0, 1500]
  end

  def scrivi(e, grave)
    return false unless web?
    sigla = (Time.now.to_f * 1000).to_i.to_s(36) + rand(36 * 36).to_s(36)
    nome = "muia_eror_#{sigla}_00000001.bin"
    corpo = [grave ? "1" : "0", e.class.name, versione, mapa, messagio(e)].join("\n")
    percorso = File.join(System.data_directory, nome)
    File.binwrite(percorso, corpo.b + FINE)
    return percorso
  rescue StandardError
    return false
  end

  # Se speta (al massimo qualche secondo) che la pagina lo gabi leto
  def speta_pagina(percorso)
    return unless percorso
    t0 = System.uptime
    while File.exist?(percorso) && System.uptime - t0 < 3
      Graphics.update rescue break
    end
  rescue StandardError, Hangup
    nil
  end

  # Spiegazion per Game.exe (nel browser la mostra la pagina)
  def avviso_exe(e)
    print("Pokémon Muia se ga fermà per un eror (versione #{versione}).\r\n\r\n" \
          "Fa una foto a sto messagio e a quel che vien dopo e mandila a chi fa el zogo.\r\n" \
          "Dopo riverzi el zogo: el ultimo salvataggio xe a posto.")
  rescue StandardError
    nil
  end

  def segnala_grave(e)
    if web?
      speta_pagina(scrivi(e, true))
    else
      avviso_exe(e)
    end
  end
end

#-------------------------------------------------------------------------------
# Erori che Essentials ciapa e mostra (el zogo va avanti)
#-------------------------------------------------------------------------------
unless defined?(muia_erori_pbPrintException)
  alias muia_erori_pbPrintException pbPrintException
end

def pbPrintException(e)
  MuiaErori.scrivi(e, e.is_a?(Hangup)) rescue nil
  muia_erori_pbPrintException(e)
end

#-------------------------------------------------------------------------------
# Erori che fermaria el zogo: tute le scene gira drento questa, cussì prima
# de fermarse se pol dir el motivo. (pbCallTitle xe ciamà in Main dopo i
# plugin, a ogni avvio e dopo F12.)
#-------------------------------------------------------------------------------
class MuiaScenaSicura
  def initialize(scena)
    @scena = scena
  end

  def main
    $scene = @scena
    begin
      $scene.main until $scene.nil?
    rescue Reset, SystemExit
      raise
    rescue Hangup
      raise   # Essentials la mostra za con pbPrintException
    rescue Exception => e
      MuiaErori.segnala_grave(e)
      raise
    end
  end
end

unless defined?(muia_erori_pbCallTitle)
  alias muia_erori_pbCallTitle pbCallTitle
end

def pbCallTitle
  return MuiaScenaSicura.new(muia_erori_pbCallTitle)
end
