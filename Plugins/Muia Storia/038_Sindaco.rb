#===============================================================================
# Muia - Storia: sindaco per un giorno (dopo batù Pochibori al Castel)
#
#   1. In Comun: la carega, la prima firma (via l'ordinanza), la fila de gente,
#      le bolete, e la carica torna a Pochibori.
#   2. Te esci in Piazza Marconi: el ziel se spaca in do, e se cori al
#      Mandracchio a veder el mar che vien su (039_Marea.rb).
# Chi che ga za visto el final salta la giornada de sindaco: la marea parti
# dopo che el ga scelto la squadra al Mandracchio.
#===============================================================================
module MuiaStoria
  MAPA_COMUN = 4

  SCENE[:sindaco_giorno] = {
    sw: 127, mapa: MAPA_COMUN, bolli: 0, sindaco: true, zona: [6, 10, 3],
    se: proc { MuiaStoria.squadra && !$game_switches[MuiaStoria::SW_FINAL] },
    gente: [[2231, 4, 5, "NPC 24", 6], [2232, 6, 12, "", 8], [2233, 6, 12, "", 8], [2234, 6, 12, "", 8]]
  }

  def self.scena_sindaco_giorno
    ornella, uno, do_, tubo = gente(:sindaco_giorno)
    poch = ev(1)
    # se riva davanti ala carega
    camina($game_player, 6, 5) if $game_player.y > 5
    $game_player.turn_up
    ciacole([
      [poch, "POCHIBORI", "Oh, eco el novo sindaco! Vien, vien. Le ciavi. El timbro. El telefono, che no smeti mai de sonar. Tuto tuo."],
      [poch, "POCHIBORI", "Mi go el costume soto la camisa. Vado al mar. Ciao!"]
    ])
    if poch
      poch.instance_variable_set(:@through, true)
      camina(poch, 9, 5)   # più in basso el riquadro dei dialoghi lo coverzi
      pbTurnTowardEvent(poch, $game_player)
    end
    ciacole([
      [nil, nil, "El se ferma vizin ale bale e el fis'cia. Un poco tropo contento."],
      [ornella, "SIORA ORNELLA", "El sta là per veder quanto che te duri. Mi go scomesso mezora."]
    ])
    camina($game_player, 6, 3)
    $game_player.turn_down
    pbMEPlay("Key item get") rescue nil
    pbMessage(_INTL("{1} se ga sentà su la carega de sindaco de Muia!", $player.name))
    ciacole([
      [ornella, "SIORA ORNELLA", "Prima firma dela giornada, siòr sindaco: l'ordinanza sui foresti. Cossa femo?"]
    ])
    pbMessage(_INTL("Te ciol la pena..."), [_INTL("La cavo"), _INTL("La cavo due volte")], 0)
    ciacole([
      [nil, nil, "ORDINANZA CAVADA. In fondo al folio te scrivi: \"A Muia semo tuti foresti. Qualchedun xe solo rivà prima.\""],
      [ornella, "SIORA ORNELLA", "...Me xe andada la polvere in te i oci. In 'sto Comun no neta mai nissun."],
      [ornella, "SIORA ORNELLA", "Bon, el bel xe finì. Desso xe la fila. Avanti el primo!"]
    ])
    # La fila
    riva(uno, "NPC 17", 6, 11, 6, 5) if uno
    ciacole([[uno, "VECIO", "Siòr sindaco, la bora me ga portà via el capel nel '96. Chi me lo paga?"]])
    r = pbMessage(_INTL("Cossa te rispondi?"), [_INTL("El Comun"), _INTL("La bora"), _INTL("Trieste")], 0)
    ciacole([[uno, "VECIO", ["Bravo! Alora speto. Speto de trent'ani, do mesi più do mesi meno...",
                            "La bora? E dove la sta de casa?",
                            "TRIESTE! Finalmente un sindaco che capissi le robe!"][r] || "Eh?"]])
    via_de_la_fila(uno)
    riva(do_, "NPC 28", 6, 11, 6, 5) if do_
    ciacole([[do_, "SIORA", "Mi voio un parchegio soto casa. E anca mia sorela. E anca el can."]])
    r = pbMessage(_INTL("Cossa te rispondi?"), [_INTL("Sì"), _INTL("No"), _INTL("Ghe pensemo")], 0)
    ciacole([[do_, "SIORA", ["Sì?! I altri sindaci diseva sempre 'ghe pensemo'! ...No me fido. Torno doman.",
                             "NO?! E mi che go votà... no, no go votà. Ma gavessi votà un altro!",
                             "Eco. Un sindaco vero. Tuti compagni."][r] || "Mah."]])
    via_de_la_fila(do_)
    riva(tubo, TUBO_GRAFICA, 6, 11, 6, 5) if tubo
    ciacole([
      [tubo, "TUBO", "Siòr sindaco! Vintido ani de multe de controlar. Xe otomila. Le go messe in ordine de rabia."],
      [tubo, "TUBO", "La prima xe a mi stesso. Me go parchegià in terza fila nel 2009. No me son mai perdonà."]
    ])
    via_de_la_fila(tubo)
    ciacole([
      [ornella, "SIORA ORNELLA", "E desso le bolete. Questa xe la luce del Castel. Questa xe l'aqua."],
      [ornella, "SIORA ORNELLA", "E questa xe la luce del'aqua."],
      [ornella, "SIORA ORNELLA", "Questa inveze xe del Delfin Verde: ventiquatro ani de caramele al rabarbaro. La siora Gigia no paga mai."]
    ])
    ciacole([[nil, nil, "Sul tavolo xe un monte de carta. El telefono sona. Dopo sona anca quel altro. Fora dela porta la fila riva fin in Caliterna."]])
    ciacole([[poch, "POCHIBORI", "Alora? Bel far el sindaco, ah?"]])
    pbMessage(_INTL("Te vardi la carta. Te vardi Pochibori. Te vardi la carta."),
              [_INTL("Ciol indrio la carega"), _INTL("Te prego, ciol indrio la carega")], 0)
    camina($game_player, 6, 5)
    camina(poch, 6, 3) if poch
    passi(poch, PBMoveRoute::TURN_DOWN) if poch
    $game_player.turn_up
    ciacole([
      [poch, "POCHIBORI", "Eh... che sacrificio. Che croze. Va ben, va ben, me sacrifico mi."],
      [poch, "POCHIBORI", "Ma l'ordinanza resta cavada. Go visto anca mi la tavolada, no son de piera."],
      [ornella, "SIORA ORNELLA", "Vintinove minuti. Go vinto."]
    ])
    pbSEPlay("Anim/Thunder1", 90) rescue nil
    $game_screen.start_flash(Color.new(255, 255, 255, 200), 12)
    ciacole([
      [nil, nil, "Fora un ton che fa tremar i veri. Da una finestra vien dentro el sol. Da l'altra, la piova."],
      [ornella, "SIORA ORNELLA", "...Questo no xe normale. Gnanca per Muia. Va' in piazza a veder, cori!"]
    ])
    scene["marea"] = "ziel"
    return true
  end

  # Quel che disi Pochibori al Castel dopo che te lo ga batù
  def self.pochibori_al_castel
    return "Te speto in COMUN, in PIAZZA MARCONI. La carega no se senta sola." if scena_da_far?(:sindaco_giorno)
    return "Son vignù qua per star suto. El sindaco va sempre in alto, co xe un problema." if marea?
    return "Go ciolto indrio la carega, ma no l'ordinanza. Trieste xe là: se te vol andar, no te fermo più."
  end

  # Dei ian riva de corsa al Castel co te bati el sindaco, e dopo el va via
  def self.zonta_dei_ian_castel(map_id, map)
    return if map_id != MAPA_CASTEL
    metti(map, evento(2255, 30, 3, [{ through: true }], "Dei ian al Castel"))
  end

  def self.dei_ian_al_castel
    d = ev(2255)
    riva(d, "NPC 25", 30, 3, $game_player.x + 1, $game_player.y) if d
    gira_zogador_verso(d) if d
  end

  def self.dei_ian_va_via
    grafica(ev(2255), "", 2)
  end

  def self.via_de_la_fila(chi)
    return if !chi
    camina(chi, 6, 11)
    grafica(chi, "", 2)
  end

  #-----------------------------------------------------------------------------
  # Fora dal Comun: el ziel se spaca
  #-----------------------------------------------------------------------------
  def self.zonta_ziel(map_id, map)
    return if map_id != MAPA_PIAZZA || scene["marea"] != "ziel"
    metti(map, evento(2235, 0, 0, [{ trig: 3, through: true, cmd: "MuiaStoria.scena_ziel" }], "El ziel se spaca"))
  end

  def self.scena_ziel
    if scene["marea"] != "ziel"
      ev(2235)&.erase
      return
    end
    pbBGMFade(1.0) rescue nil
    pbWait(0.8)
    pbSEPlay("Anim/Thunder1") rescue nil
    pbWait(1.0)
    pbExclaim($game_player)
    pbWait(0.8)
    pbMessage(_INTL("El ziel sora la piazza xe spacà in do. De qua piovi. De là brusa el sol. In mezo xe un piccion che no sa cossa far."))
    pbSEPlay("Anim/PRSFX- Surf", 70, 70) rescue nil
    pbMessage(_INTL("Dal MANDRACCHIO vien su un rumor de aqua. Tanta aqua."))
    # intorno al Comun, no sora el teto: tuto a sinistra e po' zo
    passi($game_player, PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 5,
          [PBMoveRoute::LEFT] * 8, [PBMoveRoute::DOWN] * 4, PBMoveRoute::THROUGH_OFF)
    aspetta($game_player)
    va_ala_marea
  end

  # Porta del Comun: la domanda solo fin che no te ga el primo Pokémon, dopo se
  # entra e basta (i comandi xe quei dela mapa, dopo "Daghe!")
  PORTA_COMUN = 11

  def self.porta_comun(map_id, map)
    return if map_id != MAPA_PIAZZA
    porta = map.events[PORTA_COMUN]
    return if !porta || porta.pages.length != 1
    lista = porta.pages[0].list
    inizio = lista.index { |c| c.code == 402 && c.parameters[0] == 0 }
    return if !inizio
    drento = lista[(inizio + 1)..].take_while { |c| c.code != 402 && c.code != 404 }
    return if drento.none? { |c| c.code == 201 }
    pagina_nova = Marshal.load(Marshal.dump(porta.pages[0]))
    pagina_nova.condition.variable_valid = true
    pagina_nova.condition.variable_id    = VAR_STARTER
    pagina_nova.condition.variable_value = 1
    pagina_nova.list = drento.reject { |c| c.code == 0 }.map do |c|
      RPG::EventCommand.new(c.code, 0, c.parameters)
    end
    pagina_nova.list.push(RPG::EventCommand.new(0, 0, []))
    porta.pages.push(pagina_nova)
  end

  # Al Mandracchio, davanti al mar che vien su
  def self.va_ala_marea
    scene["marea"] = "sali"
    passi($game_player, PBMoveRoute::CHANGE_SPEED, 3)
    trasferisci(76, 27, 5, 2, false)
  end

  #-----------------------------------------------------------------------------
  # El Comun: vetrina dela Copa, sporteli, gente in fila
  #-----------------------------------------------------------------------------
  def self.zonta_comun(map_id, map)
    return if map_id != MAPA_COMUN
    metti(map, evento(2250, 2, 1, [{ cmd: "MuiaStoria.vetrina_copa" }], "Vetrina dela Copa"))
    metti(map, evento(2251, 10, 7, [{ gfx: "NPC 13", dir: 2, cmd: "MuiaStoria.uficio_multe" }], "Uficio multe"))
    metti(map, evento(2252, 2, 11, [{ gfx: "NPC 17", dir: 8, cmd: "MuiaStoria.fila_comun" }], "Vecio in fila"))
    metti(map, evento(2253, 10, 9, [{ cmd: "MuiaStoria.cartel_sportelo(0)" }], "Sportelo multe"))
    metti(map, evento(2254, 2, 9, [{ cmd: "MuiaStoria.cartel_sportelo(1)" }], "Sportelo Anagrafe"))
  end

  def self.vetrina_copa
    if trama < 7 || !scena_fata?(:copa_sparida) && medaje == 0
      pbMessage(_INTL("La COPA DEL CARNEVAL, in vetrina. Sula Copa xe incastonade do pietre: una blu e una rossa."))
      pbMessage(_INTL("Un cartel: \"NO TOCAR\". Soto, scrito in picio: \"Gnanca ti, Toni.\""))
    elsif !scena_fata?(:basilica) && medaje < 8
      pbMessage(_INTL("La vetrina dela Copa xe svoda. Resta solo un cercio de polvere e un bilieto: \"Torno subito\". No xe la firma."))
    else
      pbMessage(_INTL("La COPA DEL CARNEVAL xe tornada. Al posto dele pietre xe una balina de vetro e un tapo de Campari."))
      pbMessage(_INTL("Un cartel novo: \"DE TUTI. PER TUTI. MA NO TOCAR.\""))
    end
  end

  def self.uficio_multe
    gira_verso_zogador(ev(2251))
    dì("UFICIO MULTE", _INTL("Per pagar una multa se fa la fila de qua. Per contestarla, de là. Per pianzer, fora."))
  end

  def self.fila_comun
    gira_verso_zogador(ev(2252))
    dì("VECIO", _INTL("Go el numero 84. I xe al 12. Mio pare gaveva el 83."))
  end

  def self.cartel_sportelo(n)
    pbMessage(n == 0 ? _INTL("SPORTELO 2 - MULTE. \"Se pregassi de no morsigar l'impiegà.\"") : _INTL("SPORTELO 1 - ANAGRAFE. \"Verto dale 9 ale 9 e un quarto. El quarto xe facoltativo.\""))
  end

  class << self
    alias muia_sindaco_zonta_scene zonta_scene unless method_defined?(:muia_sindaco_zonta_scene)
    def zonta_scene(map_id, map)
      muia_sindaco_zonta_scene(map_id, map)
      zonta_ziel(map_id, map)
      zonta_comun(map_id, map)
      porta_comun(map_id, map)
      zonta_dei_ian_castel(map_id, map)
      zonta_marea(map_id, map)
      zonta_isoloto(map_id, map)
    end
  end
end
