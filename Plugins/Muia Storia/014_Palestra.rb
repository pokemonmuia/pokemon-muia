#===============================================================================
# Muia - Storia: alenadori dentro la Palestra Pacco (1.58)
#
# Come nei zoghi veri, prima del capopalestra ghe xe do alenadori dela stessa
# compagnia del Carneval. I cambia con el capopalestra (variabile 28 = bolli,
# interruttori 66-72 = capopalestra tornà in palestra). I te vedi da lontan
# (nome "Trainer(9)") e i vien a sfidarte. Batui, i resta batui.
#
# Posti (mapa 115): A in (2,10) che varda a destra, B in (10,8) che varda a
# sinistra: le righe 10 e 8 se ga de passarle per forza per rivar al capo.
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
       "Ti xe quel che ga calpestà le aiuole dei Giardinetti?",
       "Almeno te ga le scarpe nete."],
      [:AROMALADY, "Gina", [[:HOPPIP, 14], [:BUDEW, 15], [:ODDISH, 15]],
       "Senti che profumo! Xe l'ultima roba che te sentirà prima de perder.",
       "Profumo de sconfita... la mia."]
    ],
    2 => [   # Marieta, Lampo (eletrico)
      [:ENGINEER, "Dario", [[:VOLTORB, 19], [:MAGNEMITE, 20]],
       "Go tirà su la corente de mezo Muia per sta lota!",
       "Salta el salvavita... e anca mi."],
      [:SCIENTIST, "Fulvia", [[:ELEKID, 19], [:SHINX, 20], [:MAREEP, 20]],
       "Ti xe carico? Mi son a trecento volt!",
       "Scarica. Completamente scarica."]
    ],
    3 => [   # Nane, Brivido (giaccio)
      [:SWIMMER_M, "Bruno", [[:SEEL, 24], [:SNORUNT, 25]],
       "Mi fazo el bagno a Porto San Rocco anca a genaio!",
       "Brrr... desso go fredo anca mi."],
      [:SWIMMER_F, "Neve", [[:SPHEAL, 24], [:SWINUB, 25], [:SNOVER, 25]],
       "Qua dentro xe più fredo che in Val Rosandra de inverno!",
       "Me se ga giazà i pensieri."]
    ],
    4 => [   # Gigi, Mandrioi (spetri)
      [:CHANNELER, "Siora Rosa", [[:GASTLY, 29], [:SHUPPET, 30]],
       "I mandrioi me disi che ti perderà... e lori no sbaglia mai.",
       "I mandrioi gaveva bevù un goto de massa."],
      [:PSYCHIC_F, "Morgana", [[:DUSKULL, 29], [:HAUNTER, 30], [:MISDREAVUS, 30]],
       "Uuuuh! Te go fato paura? No? Alora lotemo.",
       "Adesso son mi che go paura."]
    ],
    5 => [   # Toni, Ongia (fogo)
      [:BIKER, "Max", [[:GROWLITHE, 34], [:PONYTA, 35]],
       "Go la moto in folle e i pokemon in fiama!",
       "Me son bruscà le man."],
      [:BURGLAR, "Gelindo", [[:SLUGMA, 34], [:NUMEL, 35], [:MAGBY, 35]],
       "Ocio che qua se scota! Come la pignata dela nona.",
       "Spento come un fero da stiro."]
    ],
    6 => [   # Licia, Trottola (psichici)
      [:PSYCHIC_M, "Ezio", [[:KADABRA, 39], [:DROWZEE, 40]],
       "Go za previsto come che finirà sta lota.",
       "Ah. No la gavevo prevista cussì."],
      [:PSYCHIC_F, "Sibilla", [[:KIRLIA, 39], [:GIRAFARIG, 40], [:SLOWPOKE, 40]],
       "La Trottola gira, gira... e te fa girar la testa!",
       "Me gira la testa a mi, desso."]
    ],
    7 => [   # Pina, Bulli e Pupe (lota)
      [:BLACKBELT, "Bortolo", [[:MACHOKE, 44], [:HITMONTOP, 45]],
       "Mi go fato el servizio militar a Opicina! Vien qua!",
       "Riposo! Riposo..."],
      [:CRUSHGIRL, "Tina", [[:MAKUHITA, 44], [:MEDITITE, 45], [:PRIMEAPE, 45]],
       "Pina me ga dito de no lassarte passar. E mi la scolto sempre.",
       "Pina me copa. Va, va avanti."]
    ]
  }

  def self.palestra_id(bolli, quale)
    return 1500 + bolli * 2 + quale
  end

  def self.zonta_palestra(map_id, map)
    return if map_id != MAPA_PALESTRA
    PALESTRA_ALENADORI.each do |bolli, coppia|
      coppia.each_with_index do |dati, quale|
        x, y, dir = PALESTRA_POSTI[quale]
        id = palestra_id(bolli, quale)
        gfx = "trainer_#{dati[0]}"
        cond = { var: [VAR_MEDAJE_PAL, bolli] }
        cond[:sw] = 65 + bolli if bolli > 0   # el capopalestra xe in palestra
        metti(map, evento(id, x, y, [
          {},
          cond.merge(gfx: gfx, dir: dir, trig: 2, cmd: "MuiaStoria.palestra_lota(#{bolli}, #{quale})"),
          cond.merge(gfx: gfx, dir: dir, self: "A", cmd: "MuiaStoria.palestra_lota(#{bolli}, #{quale})"),
          { var: [VAR_MEDAJE_PAL, bolli + 1] }          # capo batù: i va via con lu
        ], "Trainer(9)"))
      end
    end
  end

  # Variabile dei bolli usada dala palestra (la stessa dei capipalestra in mapa)
  VAR_MEDAJE_PAL = 28

  def self.palestra_lota(bolli, quale)
    tipo, nome, squadra, prima, dopo = PALESTRA_ALENADORI[bolli][quale]
    id = palestra_id(bolli, quale)
    evento = ev(id)
    if $game_self_switches[[MAPA_PALESTRA, id, "A"]]
      gira_verso_zogador(evento) if evento
      dì(nome.upcase, _INTL(dopo))
      return
    end
    pbNoticePlayer(evento) if evento && $game_player
    dì(nome.upcase, _INTL(prima))
    alenador = NPCTrainer.new(nome, tipo)
    squadra.each { |specie, livel| alenador.party.push(fa_pokemon(specie, livel, alenador)) }
    # 1.63: stesso limite dei alenadori de strada (vedi Muia Pokegear)
    if defined?(MuiaPokegear)
      MuiaPokegear.sposta_squadra(alenador.party, livel_max - MuiaPokegear::LIVEL_SOTO, livel_max + MuiaPokegear::LIVEL_SORA)
    end
    alenador.lose_text = _INTL(dopo)
    if TrainerBattle.start(alenador)
      $game_self_switches[[MAPA_PALESTRA, id, "A"]] = true
      $game_map.need_refresh = true
    end
  end
end
