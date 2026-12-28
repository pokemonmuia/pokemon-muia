#===============================================================================
# Muia - Storia: le frazioni
#   - Lungomare Venezia (mapa 128): dopo el Circolo dela Vela, lungo la strada
#     per Lazzareto (serada per frana). Vedi 004_Barriere.rb.
#   - Muggia Vecia (mapa 129) no ghe xe più dala 2.56 (Man): la strada in cima a
#     Via D'Annunzio xe serada coi New Jersey e chi che stava là xe sparpaià
#     tra Via D'Annunzio, el Castel e Piazza S. Lucia. Numero de no riusar.
#===============================================================================
module MuiaStoria
  # (interutor 89 no se dopra più: iera la strada per Muggia Vecia)
  MAPA_COLINA = 129   # mapa tolta: el numero resta solo come ciave dela campanela za ciapada

  def self.sacrestan
    dì("SACRESTAN", _INTL("Son el sacrestan de Muggia Vecia. La strada xe serada, cussì speto qua. Su in colina ghe iera la Muia vecia, prima che i la distrudi nel Medioevo."))
    dì("SACRESTAN", _INTL("De tuto el paese xe restada solo la basilica de Santa Maria Assunta. La ga più de mile ani, mulo."))
    dì("SACRESTAN", _INTL("I muiesani xe andai zo al mar e i ga fato la Muia de desso. Ma el cuor, i disi, el xe restà là su."))
    if !$game_self_switches[[MAPA_COLINA, 1402, "A"]] && GameData::Item.exists?(:SOOTHEBELL)
      dì("SACRESTAN", _INTL("Ciol, xe una campanela vecia dela basilica. I pokemon che la porta se vol più ben."))
      $game_self_switches[[MAPA_COLINA, 1402, "A"]] = true if pbReceiveItem(:SOOTHEBELL)
    end
  end

  def self.panorama
    pbMessage(_INTL("PUNTO PANORAMICO: de qua se vedi tuto el golfo. Muia soto, el Delfin Verde... e in fondo Trieste, picia picia."))
  end

  def self.ogeto(id, item)
    if pbItemBall(item)
      $game_self_switches[[$game_map.map_id, id, "A"]] = true
      $game_map.need_refresh = true
    end
  end

  def self.zonta_frazioni(map_id, map)
    # fora dela Palestra Pacco, o su l'isola co te vien fora dela palestra
    if (map_id == MAPA_PACCO_FORA || MuiaIsole.isola(map_id)) && telefonada_da_far?
      metti(map, evento(1420, 0, 0, [{ trig: 3, through: true, cmd: "MuiaStoria.telefonada" }], "Telefonada"))
    end
    # chi che stava a Muggia Vecia
    case map_id
    when 132
      metti(map, evento(1401, 13, 17, [{ gfx: "NPC 17", dir: 2, cmd: "MuiaStoria.sacrestan" }], "Sacrestan"))
    when 131
      metti(map, evento(1403, 24, 16, [{ cmd: "MuiaStoria.panorama" }], "Panorama"))
      metti(map, evento(1404, 5, 21, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(1404, :RARECANDY)" },
                                      { self: "A" }]))
    when 110
      metti(map, evento(1405, 19, 11, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(1405, :ULTRABALL)" },
                                       { self: "A" }]))
    end
  end
end

#===============================================================================
# Muia - Storia: dopo ogni bollo, apena te esci dala palestra del Pacco,
# te ciama el sindaco Pochibori (o qualchedun altro) per comentar.
#===============================================================================
module MuiaStoria
  VAR_BOLLI_VISTI = 32
  MAPA_PACCO_FORA = 110

  # Qua solo i complimenti: dove andar lo disi la seconda ciamada (031_Copa.rb)
  TELEFONADE = [
    nil,
    [["SINDACO POCHIBORI", "Pronto? Xe el sindaco. Go savù che te ga batù Bepi dela Bora. Fortuna, sicuro."],
     ["SINDACO POCHIBORI", "Col primo bollo el Delfin Verde te porta su le isole. A le isole, no a Trieste! Ma prima scolta chi che te ciama desso, che qua xe un casin."]],
    [["SINDACO POCHIBORI", "Do bolli? Ciò, no xe che te me diventi simpatico, eh."],
     ["SINDACO POCHIBORI", "Volevo verzer la strada per Muggia Vecia, ma xe vignù zo mezo monte: go messo i New Jersey. E go sentì che Tubo xe in giro col bloco dele multe..."]],
    [["DEI IAN", "Pronto, xe Dei ian! Tre bolli! In piazza no se parla d'altro. La siora del tabachin ga anca scomesso su de ti."],
     ["DEI IAN", "E al molo C. Colombo i pescadori desso te lassa passar."]],
    [["SINDACO POCHIBORI", "Quatro bolli. Metà strada. A metà strada, de solito, i foresti torna indrio. Ti?"],
     ["SINDACO POCHIBORI", "...Lo savevo. Bon, la corda sule scale del Castel i la ga tolta."]],
    [["SIORA ORNELLA", "Xe la Ornella del Comun. Go dovù zontar una pagina al tuo Libreto: i timbri no ghe stava più!"]],
    [["SINDACO POCHIBORI", "Sie bolli... Go fato rifar la serada dela porta del Comun. Cussì, per sicureza."]],
    [["DEI IAN", "Sete bolli! Mulo, te son una leggenda. Al bar i ga za fato el panin col tuo nome: el 'Foresto', con persuto e cren."]],
    [["SINDACO POCHIBORI", "...Oto bolli. Va ben. Te speto al CASTEL. I Super 4 xe pronti. Anca Tubo, che el se ga stirà la divisa."],
     ["SINDACO POCHIBORI", "E se te me bati... l'ordinanza la firmi ti. Ma no te me baterà. Credo. Spero."]]
  ]

  def self.telefonada_da_far?
    visti = $game_variables[VAR_BOLLI_VISTI].is_a?(Integer) ? $game_variables[VAR_BOLLI_VISTI] : 0
    return medaje > visti && medaje <= 8 && TELEFONADE[medaje]
  end

  def self.telefonada
    evento = ev(1420)
    if telefonada_da_far?
      pbWait(0.3)
      pbSEPlay("Battle recall") rescue nil
      pbMessage(_INTL("Drin drin! Drin drin! Te sona el telefonin..."))
      TELEFONADE[medaje].each { |chi, testo| dì(chi, _INTL(testo)) }
      pbMessage(_INTL("Clic."))
      $game_variables[VAR_BOLLI_VISTI] = medaje
    end
    evento&.erase
  end
end
