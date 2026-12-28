#===============================================================================
# Muia - Storia: alenadori dentro le palestre
#
# Come nei zoghi veri, prima del capopalestra ghe xe i alenadori dela stessa
# compagnia del Carneval: do nela Palestra Pacco (Bepi), po' sempre de più su le
# isole, fin ai nove de Pina. I te vedi da lontan (nome "Trainer(9)") e i vien a
# sfidarte. Batui, i resta batui.
#
# Posti nela Palestra Pacco (mapa 115): A in (2,10) che varda a destra, B in
# (10,8) che varda a sinistra: le righe 10 e 8 se ga de passarle per forza.
#===============================================================================
module MuiaStoria
  MAPA_PALESTRA = 115
  PALESTRA_POSTI = [[2, 10, 6], [10, 8, 4]]   # x, y, direzion

  # bolli => [[tipo, nome, squadra, frase prima, frase dopo], ...] (A, B)
  PALESTRA_ALENADORI = {
    0 => [   # Bepi, La Bora (volanti)
      [:BIRDKEEPER, "Nino", [[:PIDGEY, 9], [:SPEAROW, 10]],
       "Ferma là! Prima de Bepi te ga de passar la mia bora!",
       "Me son fato portar via del vento..."],
      [:YOUNGSTER, "Stefi", [[:STARLY, 10], [:WINGULL, 11]],
       "In Molo la bora tira a 100 all'ora. I mii pokemon a 120!",
       "Va ben, va ben, Bepi te speta in fondo."]
    ],
    1 => [   # Nives, Bellezze Naturali (erba)
      [:PICNICKER, "Lalla", [[:BELLSPROUT, 14], [:SUNKERN, 15]],
       "Ti te son quel che ga calpestà le aiuole dei Giardinetti?",
       "Almeno te ga le scarpe nete."],
      [:AROMALADY, "Gina", [[:HOPPIP, 14], [:BUDEW, 15], [:ODDISH, 15]],
       "Senti che profumo! Xe l'ultima roba che te sentirà prima de perder.",
       "Profumo de sconfita... la mia."],
      [:BUGCATCHER, "Uccio", [[:PARAS, 15], [:SHROOMISH, 16]],
       "Son qua de tre ore e no trovo più l'uscida. Almeno lotemo!",
       "Se te trovi l'uscida, dighemelo."]
    ],
    2 => [   # Marieta, Lampo (eletrico)
      [:ENGINEER, "Dario", [[:VOLTORB, 19], [:MAGNEMITE, 20]],
       "Go tirà su la corente de mezo Muia per sta lota!",
       "Salta el salvavita... e anca mi."],
      [:SCIENTIST, "Fulvia", [[:ELEKID, 19], [:SHINX, 20], [:MAREEP, 20]],
       "Ti te son carico? Mi son a trecento volt!",
       "Scarica. Completamente scarica."],
      [:ROCKER, "Bruno Volt", [[:ELECTRIKE, 20], [:PACHIRISU, 20]],
       "Alzo el volume e salta tuta l'isola! Uno, do, tre...",
       "Go roto anca l'ultima corda."],
      [:SUPERNERD, "Livio", [[:MAGNEMITE, 20], [:VOLTORB, 20], [:PLUSLE, 21]],
       "Go calcolà che te ga el tre per zento de probabilità de vinzer.",
       "Go sbaglià la virgola."]
    ],
    3 => [   # Nane, Brivido (giaccio)
      [:SWIMMER_M, "Bruno", [[:SEEL, 24], [:SNORUNT, 25]],
       "Mi fazo el bagno sul Lungomare Venezia anca a genaio!",
       "Brrr... desso go fredo anca mi."],
      [:SWIMMER_F, "Neve", [[:SPHEAL, 24], [:SWINUB, 25], [:SNOVER, 25]],
       "Qua dentro xe più fredo che in Val Rosandra de inverno!",
       "Me se ga giazà anca i pensieri."],
      [:CAMPER, "Berto", [[:SNOVER, 25], [:SNEASEL, 26]],
       "Go dormì in tenda sul giazo. Son un toco de legno, ma loto!",
       "Portime una coverta."],
      [:LASS, "Neva", [[:SMOOCHUM, 25], [:SNORUNT, 26]],
       "Go imparà a patinar prima che a caminar!",
       "Son cascada. Ma con stil."],
      [:HIKER, "Drago", [[:SWINUB, 25], [:CUBCHOO, 26], [:SPHEAL, 26]],
       "De qua no se passa: prima el giazo, dopo mi, dopo Nane!",
       "Va ben, resta solo Nane."]
    ],
    4 => [   # Gigi, Mandrioi (spetri)
      [:CHANNELER, "Siora Rosa", [[:GASTLY, 29], [:SHUPPET, 30]],
       "I mandrioi me disi che ti perderà... e lori no sbaglia mai.",
       "I mandrioi gaveva bevù un goto de massa."],
      [:PSYCHIC_F, "Morgana", [[:DUSKULL, 29], [:HAUNTER, 30], [:MISDREAVUS, 30]],
       "Uuuuh! Te go fato paura? No? Alora lotemo.",
       "Adesso son mi che go paura."],
      [:POKEMANIAC, "Sandro", [[:DUSKULL, 30], [:SABLEYE, 31]],
       "Coleziono spetri. Me manca solo el tuo!",
       "Me ga scampà anca quei che gavevo."],
      [:GENTLEMAN, "Conte Ulisse", [[:SHUPPET, 30], [:MISDREAVUS, 31]],
       "Abito qua dal setezento. Un po' umido, ma tranquilo.",
       "Torno in cassa a riposar."],
      [:LADY, "Contessa Olga", [[:DRIFLOON, 31], [:HAUNTER, 31], [:DUSKULL, 31]],
       "Gigi no ricevi senza apuntamento. E mi son la segretaria.",
       "Va ben, te segno per subito."],
      [:RUINMANIAC, "Zvanì", [[:GOLETT, 31], [:YAMASK, 31], [:GASTLY, 32]],
       "Scavo buse. Una xe giusta dela tua misura!",
       "La busa la go fata per mi, a quanto par."]
    ],
    5 => [   # Toni, Ongia (fogo)
      [:BIKER, "Max", [[:GROWLITHE, 34], [:PONYTA, 35]],
       "Go la moto in folle e i pokemon in fiama!",
       "Me son brusà le man."],
      [:BURGLAR, "Gelindo", [[:SLUGMA, 34], [:NUMEL, 35], [:MAGBY, 35]],
       "Ocio che qua se scota! Come la pignata dela nona.",
       "Distudà come un fero da stiro."],
      [:CUEBALL, "Franz", [[:HOUNDOUR, 35], [:SLUGMA, 35], [:NUMEL, 36]],
       "Go la testa pelada perché i cavei me se ga brusà. Rideghe sora!",
       "No sta rider più, per piazer."],
      [:ROCKER, "Gigio", [[:MONFERNO, 35], [:MAGMAR, 36]],
       "Questa canzon se ciama \"Fogo de sera\"!",
       "E questa se ciama \"Go perso\"."],
      [:HIKER, "Mario", [[:NUMEL, 35], [:TORKOAL, 36], [:SLUGMA, 36]],
       "Se te casca una leva in testa, no xe colpa mia!",
       "Go sbaglià leva."],
      [:SCIENTIST, "Dotor Cener", [[:MAGBY, 35], [:PONYTA, 36], [:CHARMELEON, 36]],
       "La lava ga mile gradi. I miei Pokémon mile e un!",
       "Sperimento falì. Se torna in laboratorio."],
      [:TAMER, "Atilio", [[:GROWLITHE, 36], [:PYROAR, 37]],
       "Mi domo le bestie feroci. Le scovaze inveze le porta fora mia moglie.",
       "Le bestie feroci xe drio de mi che le ridi."]
    ],
    6 => [   # Licia, Trottola (psichici)
      [:PSYCHIC_M, "Ezio", [[:KADABRA, 39], [:DROWZEE, 40]],
       "Go za previsto come che finirà sta lota.",
       "Ah. No la gavevo prevista cussì."],
      [:PSYCHIC_F, "Sibilla", [[:KIRLIA, 39], [:GIRAFARIG, 40], [:SLOWPOKE, 40]],
       "La Trottola gira, gira... e te fa girar la testa!",
       "Me gira la testa a mi, desso."],
      [:JUGGLER, "Ciano", [[:MRMIME, 40], [:KADABRA, 40], [:SPOINK, 41]],
       "Tre bale in aria, do Pokémon in tera... no, el contrario!",
       "Me xe cascà tuto."],
      [:LADY, "Smeralda", [[:GOTHORITA, 40], [:KIRLIA, 41]],
       "Go vardà ne la sfera: ne la sfera ghe iera la tua facia. Triste.",
       "La sfera iera da spolverar."],
      [:SUPERNERD, "Enea", [[:BALTOY, 40], [:BRONZOR, 41], [:SOLOSIS, 41]],
       "La mia mente fa zento conti al secondo. Quasi tuti giusti!",
       "Iera el centesimo quel sbaglià."],
      [:CHANNELER, "Siora Ines", [[:NATU, 40], [:WOBBUFFET, 41], [:GRUMPIG, 41]],
       "Sento una presenza... Ah, te son ti.",
       "Sento un'assenza. La mia vitoria."],
      [:PSYCHIC_M, "Dorian", [[:LUNATONE, 41], [:SOLROCK, 41], [:HYPNO, 42]],
       "Varda ne la spirale... te gavarà voia de perder...",
       "Me son indormenzà de solo."],
      [:PSYCHIC_F, "Selene", [[:MEDICHAM, 42], [:GARDEVOIR, 42]],
       "De questa stanza se va da Licia. Se mi voio.",
       "Voio, voio. Va' pur."]
    ],
    7 => [   # Pina, Bulli e Pupe (lota)
      [:BLACKBELT, "Bortolo", [[:MACHOKE, 44], [:HITMONTOP, 45]],
       "Mi go fato el servizio militar a Opicina! Vien qua!",
       "Riposo! Riposo..."],
      [:CRUSHGIRL, "Tina", [[:MAKUHITA, 44], [:MEDITITE, 45], [:PRIMEAPE, 45]],
       "Pina me ga dito de no lassarte passar. E mi la scolto sempre.",
       "Pina me copa. Va, va avanti."],
      [:CUEBALL, "Ucio Pugno", [[:MANKEY, 45], [:MACHOKE, 46]],
       "Fazo a pugni con el saco ogni giorno. El saco ga paura de mi!",
       "Desso el saco me ridi drio."],
      [:CRUSHGIRL, "Loredana", [[:HAWLUCHA, 45], [:MEDITITE, 46], [:PRIMEAPE, 46]],
       "Prima un baseto, dopo una sberla. Oh, iera el contrario!",
       "Bela sberla. Rispeto."],
      [:BLACKBELT, "Dario Cintura", [[:HITMONLEE, 46], [:HITMONCHAN, 46]],
       "Un Pokémon dà i pugni, l'altro le piade. Ti cossa te dà?",
       "Te dà bote, go capì."],
      [:TAMER, "Rocco", [[:HARIYAMA, 46], [:POLIWRATH, 47]],
       "I pesi te li ga spostai? Bravo. Desso sposta mi!",
       "Me son spostà."],
      [:BLACKBELT, "Maestro Tano", [[:GALLADE, 46], [:TOXICROAK, 46], [:MACHOKE, 47]],
       "Quaranta ani de alenamento e mai un giorno de ferie.",
       "Me ciogo un giorno de ferie."],
      [:CRUSHGIRL, "Milena", [[:SCRAFTY, 46], [:BRELOOM, 47], [:MIENSHAO, 47]],
       "Son la seconda più forte del'isola. La prima la xe drio de mi.",
       "Desso son la terza."],
      [:BLACKBELT, "Aldo Muro", [[:CONKELDURR, 47], [:HITMONTOP, 47], [:HERACROSS, 48]],
       "Mi son l'ultimo muro prima de Pina. E i muri no se sposta!",
       "Un muro de carta velina."]
    ]
  }

  # La prima palestra (Bepi) xe in mapa 115. Dale altre in poi ogni compagnia
  # ga la sua palestra su la sua isola (mape 142-148, 028_Isole.rb) e i posti
  # dei alenadori xe in 033_Dati_Palestre.rb.
  def self.palestra_mapa(bolli)
    return bolli == 0 ? MAPA_PALESTRA : MuiaIsole::PRIMA_PALESTRA + bolli - 1
  end

  def self.palestra_id(bolli, quale)
    return bolli == 0 ? 1500 + quale : 1820 + quale
  end

  def self.zonta_palestra(map_id, map)
    bolli = PALESTRA_ALENADORI.keys.find { |b| palestra_mapa(b) == map_id }
    return if !bolli
    posti = bolli == 0 ? PALESTRA_POSTI : MuiaIsole::PALESTRE[map_id][:alenadori]
    PALESTRA_ALENADORI[bolli].each_with_index do |dati, quale|
      x, y, dir = posti[quale]
      gfx = "trainer_#{dati[0]}"
      cmd = "MuiaStoria.palestra_lota(#{bolli}, #{quale})"
      batui = { var: [VAR_MEDAJE_PAL, bolli + 1] }   # capo batù: Bepi el resta solo, su le isole i parla e basta
      batui.merge!(gfx: gfx, dir: dir, cmd: cmd) if bolli > 0
      metti(map, evento(palestra_id(bolli, quale), x, y, [
        {},
        { var: [VAR_MEDAJE_PAL, bolli], gfx: gfx, dir: dir, trig: 2, cmd: cmd },
        { var: [VAR_MEDAJE_PAL, bolli], gfx: gfx, dir: dir, self: "A", cmd: cmd },
        batui
      ], "Trainer(9)"))
    end
  end

  # Variabile dei bolli usada dala palestra (la stessa dei capipalestra in mapa)
  VAR_MEDAJE_PAL = 28

  def self.palestra_lota(bolli, quale)
    tipo, nome, squadra, prima, dopo = PALESTRA_ALENADORI[bolli][quale]
    id = palestra_id(bolli, quale)
    mapa = palestra_mapa(bolli)
    evento = ev(id)
    if $game_self_switches[[mapa, id, "A"]] || medaje > bolli
      gira_verso_zogador(evento) if evento
      dì(nome.upcase, _INTL(dopo))
      return
    end
    pbNoticePlayer(evento) if evento && $game_player
    dì(nome.upcase, _INTL(prima))
    alenador = NPCTrainer.new(nome, tipo)
    # 1.65: livei come i alenadori de strada (MuiaMondo.squadra_scalada: ogni
    # pokemon tra 4 soto e 2 sora el tuo più forte), no più fissi
    specie = squadra.map { |sp, _livel| sp }
    MuiaMondo.squadra_scalada(specie).each { |sp, livel| alenador.party.push(fa_pokemon(sp, livel, alenador)) }
    alenador.lose_text = _INTL(dopo)
    if TrainerBattle.start(alenador)
      $game_self_switches[[mapa, id, "A"]] = true
      $game_map.need_refresh = true
    end
  end
end

module MuiaStoria
  # Porta su la squadra de un alenador fin che el suo più forte xe almeno
  # quanti livei sora el tuo. In zo no la va mai.
  def self.alza_squadra(trainer, sora)
    return if !trainer || trainer.party.empty?
    zonta = livel_max + sora - trainer.party.map { |pk| pk.level }.max
    return if zonta <= 0
    trainer.party.each do |pk|
      pk.level = [pk.level + zonta, GameData::GrowthRate.max_level].min
      pk.calc_stats
      pk.heal
    end
  end
end

# I capipalestra no xe mai più deboli de ti: se te te ga alenà tanto, el suo
# Pokémon più forte xe almeno un livel sora el tuo.
EventHandlers.add(:on_trainer_load, :muia_capi_isole,
  proc { |trainer|
    next if !trainer || !trainer.trainer_type.to_s.start_with?("LEADER_") || !$game_map
    MuiaStoria.alza_squadra(trainer, 1)
  }
)
