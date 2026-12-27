#===============================================================================
# Muia - Storia: le scene
#   - folla in Piazza Marconi apena te esci dal Comun, Dei ian e prima lota con Tubo
#   - la Siora Ornella in Bar de Zuppo (el Libreto del Carneval)
#   - el posto de bloco de Tubo in cima a Calle Puccini
#   - el Delfin Verde (finale)
#   - la mama che te dà la mapa dopo el primo KO
#===============================================================================
module MuiaStoria
  EV_DEI_IAN = 2   # evento de Dei ian in Piazza Marconi (fato in RPG Maker)

  # Folla davanti al Comun: [ID, x, y, grafica, direzion]
  FOLLA = [
    [1002, 24,  9, "NPC 11", 6], [1003, 25,  8, "NPC 07", 2],
    [1004, 27,  8, "NPC 26", 2], [1005, 28,  9, "NPC 13", 4],
    [1006, 24, 11, "NPC 03", 6], [1007, 28, 11, "NPC 19", 4],
    [1008, 23, 10, "NPC 22", 6], [1009, 29, 10, "NPC 09", 4]
  ]
  # Color azzurrin per i bisbigli (base 40,128,216 e ombra 176,208,240, in RGB15)
  BISBIGLIO = "\\[6E057B56]"
  BISBIGLI = [
    ["SIORA", "Te ga visto? Xe quel novo!"],
    ["VECIO", "El foresto! El vien de Trieste, se vedi dale scarpe."],
    ["MULA", "I disi che el ga parlà col sindaco Pochibori in persona..."],
    ["SIORA", "Ocio ai portafoi, che quei de Trieste..."],
    ["MULO", "Ma el parla muiesan o triestin?"],
    ["VECIO", "Ai mii tempi i foresti i restava in Piazza Unità!"],
    ["MULA", "El xe rivà col Delfin Verde. El ga ancora el muso verde anca lu!"],
    ["SIORA", "Speremo che no el resti a dormir..."]
  ]

  #-----------------------------------------------------------------------------
  # Scena in piazza (var 27 = 3)
  #-----------------------------------------------------------------------------
  def self.scena_piazza
    return if trama != 3
    folla = FOLLA.map { |f| ev(f[0]) }.compact
    fulvio = ev(EV_DEI_IAN)
    pbWait(0.4)
    folla.each { |e| gira_verso_zogador(e) }
    pbExclaim(folla[0]) if folla[0]
    BISBIGLI.each_with_index do |(chi, testo), i|
      e = folla[i % [folla.length, 1].max]
      gira_zogador_verso(e) if e
      pbMessage(BISBIGLIO + _INTL("{1} (bisbiglia): {2}", chi, testo))
    end
    pbMessage(BISBIGLIO + _INTL("Bzz bzz... foresto... bzz... Trieste... bzz bzz..."))
    # Riva Dei ian
    if fulvio
      fulvio.moveto(19, 8)
      passi(fulvio, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT,
            PBMoveRoute::RIGHT, PBMoveRoute::RIGHT, PBMoveRoute::DOWN,
            PBMoveRoute::DOWN, PBMoveRoute::RIGHT, PBMoveRoute::TURN_RIGHT)
    end
    dì("DEI IAN", _INTL("Oh! OH! Cossa xe 'sto mercà?!"))
    aspetta(fulvio)
    gira_zogador_verso(fulvio)
    dì("DEI IAN", _INTL("Lassè respirar el mulo, che el xe pena sbarcà! Fora, fora, a casa vostra!"))
    # La folla se slontana
    FOLLA.each do |id, x, _y, _g, _d|
      e = ev(id)
      next if !e
      verso = (x < 26) ? PBMoveRoute::LEFT : PBMoveRoute::RIGHT
      passi(e, verso, verso, verso, verso, verso, verso)
    end
    aspetta(folla)
    FOLLA.each { |f| ev(f[0])&.erase }
    pbWait(0.3)
    dì("DEI IAN", _INTL("Scusili, a Muia no xe che rivi tanti foresti. Mi son Dei ian, piacer."))
    dì("DEI IAN", _INTL("Te son quel che el sindaco ga ciamà in Comun, vero? Lassa che te spiego come che funziona qua."))
    dì("DEI IAN", _INTL("Te vol tornar a Trieste? Eh, no xe cussì facile, mulon. El sindaco Pochibori ga firmà un'ordinanza."))
    dì("DEI IAN", _INTL("Nissun foresto ciapa el Delfin Verde fin che no el ga i OTO BOLLI dele compagnie del Carneval."))
    dì("DEI IAN", _INTL("Ogni compagnia ga el suo capopalestra: te lo bati, e lu te timbra el bollo sul Libreto del Carneval."))
    dì("DEI IAN", _INTL("Dopo i oto bolli te toca i Super 4, su al Castel. E alla fine... el sindaco in persona."))
    dì("DEI IAN", _INTL("Se te li bati tuti, l'ordinanza la firmi ti. E el Delfin Verde te riporta a casa."))
    dì("DEI IAN", _INTL("Robe pratiche: se i tui pokemon xe strachi, ghe xe le VECIE de Muia che te li cura gratis. Una la xe qua in piazza."))
    dì("DEI IAN", _INTL("Per Poké Ball e pozioni ghe xe el TABACHIN, qua de fronte al Comun. I bori te li ciapi lotando: anca i pokemon selvadeghi te molla qualche moneda."))
    dì("DEI IAN", _INTL("La palestra xe al Pacco, in Via D'Annunzio, su in alto. Ma ocio: per la sfilata del Carneval Via Roma xe tuta transennada."))
    dì("DEI IAN", _INTL("Se passa solo dal posto de bloco in cima a Calle Puccini, e là ghe xe..."))
    $game_variables[VAR_TRAMA] = 4
    # Riva Tubo
    tubo = ev(1010)
    if tubo
      tubo.moveto(34, 9)
      grafica(tubo, TUBO_GRAFICA, 4)
    end
    pbSEPlay("Exclaim") rescue nil
    pbMessage(_INTL("???: FERMI TUTI! Polizia Locale!"))
    if tubo
      # Riga 9 fin a x=28, po' zo: cussì no el pesta el Banditor in (29,10)
      passi(tubo, PBMoveRoute::LEFT, PBMoveRoute::LEFT, PBMoveRoute::LEFT,
            PBMoveRoute::LEFT, PBMoveRoute::LEFT, PBMoveRoute::LEFT, PBMoveRoute::DOWN)
      aspetta(tubo)
      gira_verso_zogador(tubo)
      gira_zogador_verso(tubo)
    end
    dì("DEI IAN", _INTL("...ghe xe lu. Tubo."))
    dì("TUBO", _INTL("Documenti! Fame veder... Ah, ma ti te son el foresto. De TRIESTE."))
    dì("TUBO", _INTL("Mi son Tubo, Polizia Locale de Muia. Qua comando mi. Dopo el sindaco. E dopo mia mama."))
    dì("TUBO", _INTL("Te go za visto: te gavevi la facia de un che no paga el bigliet del Delfin Verde."))
    dì("TUBO", _INTL("Vedemo se te sa almeno tignir un pokemon in man. El mio xe alenà in caserma: nissun lo ga mai batù!"))
    vinto = lota_tubo(0, true)
    gira_verso_zogador(tubo)
    if vinto
      $game_switches[SW_CAMPARI] = true
      dì("TUBO", _INTL("C-cossa?! Nissun... NISSUN ga mai batù el mio pokemon dela caserma!"))
      dì("DEI IAN", _INTL("Mulo... ti te ga fato la storia. In piazza i ne parlerà per ani. Va' in bar a contarlo!"))
      dì("TUBO", _INTL("Fortuna del principiante! Ma no te monta la testa."))
    else
      dì("TUBO", _INTL("Ahahah! Lo savevo! Torna a Trieste... ah no, no te pol. Ahahah!"))
      $player.heal_party
    end
    dì("TUBO", _INTL("Senza el LIBRETO DEL CARNEVAL timbrà dal Comun, al mio posto de bloco no te passi. Gnanca morto."))
    if tubo
      passi(tubo, PBMoveRoute::UP, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT,
            PBMoveRoute::RIGHT, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT, PBMoveRoute::RIGHT)
      aspetta(tubo)
      tubo.erase
    end
    gira_zogador_verso(fulvio)
    dì("DEI IAN", _INTL("Lassilo perder, Tubo xe fato cussì: el ga studià a Trieste e no el lo ga mai digerì."))
    dì("DEI IAN", _INTL("El Libreto te lo dà la Siora Ornella del Comun. Ma a 'st'ora la xe sicuro in BAR DE ZUPPO, qua in piazza, a far merenda."))
    dì("DEI IAN", _INTL("Mi resto qua in piazza. Se te ga dubi, vien a ciacolar!"))
    mama_scarpe
    $game_variables[VAR_TRAMA] = 5
    aggiorna
  end

  #-----------------------------------------------------------------------------
  # La mama riva in piazza coi scarponcini da corsa (dopo el giro con Dei ian)
  #-----------------------------------------------------------------------------
  MAMA_INGRESSO = [31, 0]   # cima dela piazza, verso Calle Puccini e Cul de Nave

  def self.mama_scarpe
    mama = ev(1011)
    pbMessage(_INTL("???: Ciao Picio! Speta, speta!"))
    if mama
      mama.moveto(*MAMA_INGRESSO)
      grafica(mama, "NPC 28", 2)
      # La se ferma sora el zogador (la riva da su); se no se pol, vizin
      x, y = $game_player.x, $game_player.y - 1
      x, y = casela_vizin if !$game_map.passable?(x, y, 0) || ocupada?(x, y)
      camina(mama, x, y, corri: true)   # la riva de corsa: la ga pressa de darte le scarpe
      gira_verso_zogador(mama)
      gira_zogador_verso(mama)
      pbExclaim(mama)
    end
    dì("MAMA", _INTL("Fio mio, ieri al marcà iera i sconti! Varda cossa che te go ciapà: SCARPE DA CORSA!"))
    dì("MAMA", _INTL("Metitele subito, che con quele pantofole no te va de nissuna parte. E no sta corer in cesa!"))
    pbMEPlay("Item get") rescue nil
    pbMessage(_INTL("{1} se ga messo le SCARPE DA CORSA!", $player.name))
    $player.has_running_shoes = true
    pbMessage(_INTL("Tien premù el tasto B (o X sula tastiera) mentre te camini per corer."))
    dì("MAMA", _INTL("Bon, mi torno a casa in Cul de Nave. Se va su de qua, per Calle Puccini: varda dove che vado, cussì te impari la strada!"))
    dì("MAMA", _INTL("Se te servi qualcossa, la porta xe sempre verta. Ciao Picio!"))
    if mama
      camina(mama, *MAMA_INGRESSO, corri: true)   # e la scampa via de corsa
      mama.erase
    end
  end

  #-----------------------------------------------------------------------------
  # Dei ian in piazza (ex Dejan): consigli in base a dove te son
  #-----------------------------------------------------------------------------
  def self.fulvio
    t = trama
    if t < 3
      dì("DEI IAN", _INTL("Ciò, el sindaco te speta in Comun. No sta farlo spetar, che el se rabia."))
      return
    end
    if t < 6
      dì("DEI IAN", _INTL("Va' in Bar de Zuppo, qua in piazza: la Siora Ornella te darà el Libreto del Carneval."))
      dì("DEI IAN", _INTL("Ah, e la xe pignola: la vol che te gabi almeno DO pokemon. Le Poké Ball le vendi el tabachin.")) if $player.party.length < 2
    elsif t < 7
      dì("DEI IAN", _INTL("Col Libreto in scarsela va' al posto de bloco de Tubo, in cima a Calle Puccini. Soto la Salita dele Mure."))
    elsif medaje < 8
      if medaje == 0
        dì("DEI IAN", _INTL("Te ga ancora de ciapar el primo bollo. La palestra xe al Pacco, in Via D'Annunzio: là xe Bepi dela Bora."))
      else
        dì("DEI IAN", _INTL("Bolli ciapai: {1} su oto. El prossimo capopalestra te speta su {2}.", medaje, _INTL(MuiaIsole::ISOLE[medaje - 1][0].sub("Isola", "l'Isola"))))
        dì("DEI IAN", _INTL("Te ghe va col Delfin Verde, dal Molo dei Bersaglieri. E el Banditor in piazza sa sempre tuto."))
      end
    elsif !sindaco_batù?
      dì("DEI IAN", _INTL("Oto bolli! Desso va' su al Castel: i Super 4 e el sindaco te speta. Mi fazo el tifo per ti!"))
    else
      dì("DEI IAN", _INTL("Sindaco! Ciò, ma te va via sul serio? El Delfin Verde xe in Molo dei Bersaglieri..."))
      return
    end
    return if $game_switches[SW_FINAL]
    if t >= 7 && !$game_self_switches[[MAPA_PIAZZA, EV_DEI_IAN, "B"]]
      dì("DEI IAN", _INTL("Ah, e un'altra roba: no sta dirme che anche ti te va fin in Piazza Unità con l'auto?"))
      sc = pbMessage(_INTL("Alora?"), [_INTL("Ma cossa te scherzi?"), _INTL("Ovvio ah")], 0)
      if sc == 0
        dì("DEI IAN", _INTL("Bravo. Te parchegi in Piazzale Cagni, te ciapi la 9 e in diese minuti te son in Piazza Unità."))
      else
        dì("DEI IAN", _INTL("Mama mia. Un vero triestin. Va' pur, va', che te trovi parcheggio in Sacheta per Pasqua."))
      end
      $game_self_switches[[MAPA_PIAZZA, EV_DEI_IAN, "B"]] = true
    end
  end

  #-----------------------------------------------------------------------------
  # Siora Ornella in Bar de Zuppo: el Libreto del Carneval
  #-----------------------------------------------------------------------------
  def self.ornella
    t = trama
    if t < 4
      dì("SIORA ORNELLA", _INTL("Son in pausa, caro. Torna dopo. Molto dopo."))
      return
    end
    if t >= 6
      dì("SIORA ORNELLA", _INTL("El Libreto te lo go za dà. Te ga {1} bolli su oto. Avanti cussì, mulo!", medaje))
      return
    end
    dì("SIORA ORNELLA", _INTL("Mh? Un foresto in Bar de Zuppo? Ah, te son quel del sindaco."))
    dì("SIORA ORNELLA", _INTL("El Libreto del Carneval? Eh, caro, l'ufficio verzi lunedì, mercoledì e venerdì dale 9 ale 9 e un quarto."))
    dì("SIORA ORNELLA", _INTL("...Ma va ben, go el timbro in borseta. Però el regolamento disi che un alenador ga de gaver ALMENO DO POKEMON."))
    if $player.party.length < 2
      dì("SIORA ORNELLA", _INTL("Ti te ghe ne ga uno solo. Va' a ciaparghene un altro nell'erba e torna. Mi intanto fazo merenda."))
      dì("SIORA ORNELLA", _INTL("Le Poké Ball le vendi el tabachin de fronte al Comun.")) if !$bag.has?(:POKEBALL)
      return
    end
    dì("SIORA ORNELLA", _INTL("Bon, do pokemon. Regolare. Timbro... firma... e controfirma."))
    pbMEPlay("Key item get") rescue nil
    pbMessage(_INTL("{1} ga ricevù el LIBRETO DEL CARNEVAL!", $player.name))
    dì("SIORA ORNELLA", _INTL("Qua dentro i capipalestra te timbra i bolli. Oto bolli, e el Delfin Verde te riporta a Trieste."))
    dì("SIORA ORNELLA", _INTL("Desso va' da Tubo in cima a Calle Puccini e mostrighe el Libreto. E salutimelo... anzi no."))
    $game_variables[VAR_TRAMA] = 6
    aggiorna
  end

  #-----------------------------------------------------------------------------
  # Posto de bloco de Tubo in cima a Calle Puccini (fin che var 27 < 7)
  #-----------------------------------------------------------------------------
  def self.posto_de_bloco
    tubo = ev(1080)
    gira_verso_zogador(tubo)
    if trama < 6
      dì("TUBO", _INTL("Indrio! Senza el Libreto del Carneval de qua no se passa."))
      dì("TUBO", _INTL("E no sta provar a passar per Via Roma: xe tuto transennà per la sfilata. Ahahah!"))
      return
    end
    dì("TUBO", _INTL("Ah, el Libreto. Fame veder..."))
    dì("TUBO", _INTL("Mmm... el timbro xe storto. E la firma de la Ornella xe tremolante. Sospeto, molto sospeto."))
    dì("TUBO", _INTL("Te fazo una proposta: se te me bati, te lasso passar. Se te perdi, te fazo la multa per... per... per foresteria!"))
    return if !pbConfirmMessage(_INTL("Te lo sfidi?"))
    if lota_tubo(1)
      dì("TUBO", _INTL("Va ben, va ben! Passa. Tanto la sfilata xe finida e i ga tolto le transenne."))
      dì("TUBO", _INTL("Ma te tegno d'ocio, foresto. Dove che te va ti, salto fora mi."))
      $game_variables[VAR_TRAMA] = 7
      pbFadeOutIn do
        tubo&.erase
        ev(1081)&.erase
        aggiorna
      end
      pbMessage(_INTL("La sfilata xe finida: Via Roma xe de novo verta!"))
    else
      aggiorna
    end
  end

  #-----------------------------------------------------------------------------
  # Delfin Verde: el controlor al Molo dei Bersaglieri
  #-----------------------------------------------------------------------------
  # Fin che no te son sindaco no el te porta a Trieste, ma dopo el primo bollo el
  # te porta su le isole dele palestre (028_Isole.rb)
  def self.controlor
    if medaje >= 1
      dì("CONTROLOR", _INTL("Biglieti, prego! ...Ah, te son ti, mulo. Libreto ala man, te viagi gratis."))
      if !$game_self_switches[[MuiaIsole::PRIMA_ISOLA, 1801, "A"]] && medaje == 1
        dì("CONTROLOR", _INTL("A Trieste no te porto: ordinanza del sindaco Pochibori. Ma le isole dele compagnie xe roba de Muia, e là se pol!"))
        dì("CONTROLOR", _INTL("Ogni bollo che te ciapi, el Delfin riva un'isola più lontan. E mi te speto sul molo per tornar indrio."))
      end
      if sindaco_batù?
        dove = pbMessage(_INTL("CONTROLOR: Dove andemo?"),
                         [_INTL("Su le isole"), _INTL("A Trieste"), _INTL("Resto qua")], 3)
        return if dove == 2
        if dove == 0
          MuiaIsole.scegli_isola
          return
        end
      else
        MuiaIsole.scegli_isola
        return
      end
    end
    if !sindaco_batù?
      dì("CONTROLOR", _INTL("Biglieti, prego! ...Ah, un foresto. Gnente da far, mulo."))
      dì("CONTROLOR", _INTL("Ordinanza del sindaco Pochibori: el Delfin Verde no ciol foresti senza i oto bolli del Carneval e senza aver batù i Super 4 e el sindaco."))
      dì("CONTROLOR", _INTL("Te ga {1} bolli su oto. Torna quando te ga finì, che el Delfin no scampa.", medaje)) if trama >= 6
      return
    end
    if $game_switches[SW_FINAL]
      dì("CONTROLOR", _INTL("Siòr sindaco! Ancora qua? El Delfin Verde parti quando el vol Lei."))
      if pbConfirmMessage(_INTL("Te vol rivedar el viagio de ritorno?"))
        finale
      end
      return
    end
    dì("CONTROLOR", _INTL("Siòr... sindaco?! Ma Lei xe el foresto! Cioè, l'ex foresto!"))
    dì("CONTROLOR", _INTL("L'ordinanza la ga firmada Lei: el Delfin Verde xe pronto. Trieste ve speta!"))
    return if !pbConfirmMessage(_INTL("Te monti sul Delfin Verde per tornar a Trieste?"))
    finale
  end

  def self.finale
    pbBGMFade(1.0) rescue nil
    pbMessage(_INTL("Su la passerela, una vose conossuda..."))
    dì("DEI IAN", _INTL("Speta! SPETA! Te va via cussì, senza saludar?"))
    dì("DEI IAN", _INTL("Te son rivà foresto e te va via sindaco. A Muia no se la dismentigherà più nissun."))
    dì("TUBO", _INTL("...E mi go perso con un triestin. Ma solo perché el mio can gaveva fame."))
    dì("TUBO", _INTL("Ciò... bon viagio, foresto. Cioè... sindaco. Va ben, foresto."))
    dì("SINDACO POCHIBORI", _INTL("Ricordite: el Delfin Verde va e vien. E a Muia un caffè per ti se trova sempre."))
    dì("SINDACO POCHIBORI", _INTL("...Ma paghilo, eh."))
    pbFadeOutIn do
      pbMessage(_INTL("El Delfin Verde se stacca dal molo. Muia se fa picia picia, col Castel in alto e el Duomo in piazza."))
      pbMessage(_INTL("Dopo mezora de onde, el Molo Audace, Piazza Unità, i Topolini..."))
      pbMessage(_INTL("Te son a casa. Ma qualcossa te disi che a Muia te tornerà presto."))
      pbMessage(_INTL("POKÉMON MUIA\nFIN"))
      pbMessage(_INTL("Grazie de gaver zogà! Muia te speta ancora: el Delfin Verde te riporta indrio."))
    end
    $game_switches[SW_FINAL] = true
    aggiorna
  end

  # 1.54: tolta la scena de la mama che dava la MAPA DE MUIA dopo el primo KO
  # (no serviva e la ocupava un posto nel menu de pausa)
  def self.mapa_da_dar?
    return false
  end

  def self.mama_mapa
    ev(1095)&.erase
  end

  #-----------------------------------------------------------------------------
  # Guardian dela palestra: no se fa sfide prima del Libreto
  #-----------------------------------------------------------------------------
  def self.palestra_serada?
    return trama < 7
  end
end
