#===============================================================================
# Muia - Storia: classifica dei tempi (speedrun)
#
# El tempo xe quel de Essentials ($stats.play_time, sta nel salvataggio). Se
# ferma ala fine dela festa sul molo, la prima volta che se vedi el final. Po'
# el zogo domanda se te vol comparir in classifica sul sito, e con che nome.
#
# Nel browser el tempo lo manda la pagina (web/gioca/ponte.ts):
#   muia_tempo_<sigla>_1.bin    zogo -> pagina : JSON
#   muia_tempores_<sigla>_1.bin pagina -> zogo : "ok\n<posto>" o "erore"
# Su Game.exe lo manda el zogo diretamente. La tabela xe in docs/SUPABASE.md.
#
# scene["partita"]       codice a caso dela partita (una riga per partita)
# scene["tempo_final"]   secondi co la storia xe finida
# scene["tempo_mandado"] true co el tempo xe sul sito
#===============================================================================
module MuiaClassifica
  URL    = "https://ellahsesuazpqfjcwqyr.supabase.co/rest/v1/rpc/manda_tempo"
  # Chiave publica, la stessa de docs/_data/guestbook.yml
  CHIAVE = "sb_publishable_BHeU64bQJB5X8jXLKALP7g_1elUDjR5"
  ATTESA = 20   # secondi massimi per la risposta dela pagina

  module_function

  def scene; return MuiaStoria.scene; end

  # Un codice per partita, fato presto cussì el resta uguale anca ricaricando
  def prepara
    return if !$game_variables || scene["partita"]
    scene["partita"] = Array.new(24) { rand(36).to_s(36) }.join
  end

  def ferma_tempo
    return if $game_switches[MuiaStoria::SW_FINAL] || scene["tempo_final"]
    prepara
    scene["tempo_final"] = $stats.play_time.to_i
  end

  def da_mandar?
    return scene["tempo_final"] && !scene["tempo_mandado"] && !$DEBUG
  end

  def tempo_scrito(secondi)
    return _INTL("{1} ore, {2} minuti e {3} secondi", secondi / 3600, (secondi / 60) % 60, secondi % 60)
  end

  def domanda
    return if !da_mandar?
    pbMessage(_INTL("Te ga finì la storia in {1}!", tempo_scrito(scene["tempo_final"])))
    return if !pbConfirmMessage(_INTL("Te vol comparir nela classifica dei tempi sul sito? El nome che te scrivi lo vederà tuti."))
    nome = pbEnterText(_INTL("Nome per la classifica?"), 1, 12, $player.name).to_s.strip
    return if nome == ""
    posto = manda(nome)
    if posto
      scene["tempo_mandado"] = true
      pbMEPlay("Key item get") rescue nil
      pbMessage(_INTL("Fato! Desso te son al posto numero {1} dela classifica. La xe sul sito, soto \"Classifica\".", posto))
    else
      pbMessage(_INTL("El sito no rispondi. El to tempo resta segnà: salva, e prova de novo col controlor del Delfin Verde, scegliendo TRIESTE."))
    end
  end

  def corpo(nome)
    versione = Settings::GAME_VERSION.to_s
    dati = { "p_partita" => scene["partita"], "p_nome" => nome, "p_secondi" => scene["tempo_final"],
             "p_squadra" => MuiaStoria.squadra.to_s, "p_versione" => versione }
    righe = dati.map { |k, v| "#{testo_json(k)}:#{v.is_a?(Integer) ? v : testo_json(v)}" }
    return "{#{righe.join(',')}}"
  end

  def testo_json(testo)
    sicuro = testo.to_s.gsub(/["\\]/) { |c| "\\#{c}" }.gsub(/[\u0000-\u001f]/, " ")
    return "\"#{sicuro}\""
  end

  # Torna el posto in classifica, o nil se no xe andada
  def manda(nome)
    return MuiaWeb.web? ? manda_pagina(corpo(nome)) : manda_direto(corpo(nome))
  rescue StandardError
    return nil
  end

  def manda_direto(testo)
    risposta = HTTPLite.post_body(URL, testo, "application/json", { "apikey" => CHIAVE })
    return nil if !risposta.is_a?(Hash) || risposta[:status] != 200
    return posto_de(risposta[:body])
  end

  def manda_pagina(testo)
    sigla = MuiaWeb.nova_sigla
    richiesta = File.join(MuiaWeb.cartela, MuiaWeb.scrivi("tempo", sigla, testo))
    nome = "muia_tempores_#{sigla}_00000001.bin"
    fin = System.uptime + ATTESA
    while System.uptime < fin
      pbWait(0.2)
      risposta = MuiaWeb.leggi(nome)
      next if !risposta
      File.delete(File.join(MuiaWeb.cartela, nome)) rescue nil
      return risposta.start_with?("ok\n") ? posto_de(risposta[3..]) : nil
    end
    File.delete(richiesta) rescue nil
    return nil
  end

  def posto_de(testo)
    posto = testo.to_s.strip.to_i
    return posto > 0 ? posto : nil
  end
end

EventHandlers.add(:on_enter_map, :muia_classifica, proc { |_vecia| MuiaClassifica.prepara })
