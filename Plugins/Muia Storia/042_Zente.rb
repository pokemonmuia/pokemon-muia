#===============================================================================
# Muia - Storia: zente e Pokémon in giro per le vie
#
# Gente che conta la sua e Pokémon de vardar (i fa el verso e basta: no parti
# mai la lota). Co la marea xe alta i xe tuti a casa.
# Eventi 2260-2349. Per spostar qualchedun basta cambiar x e y.
#===============================================================================
module MuiaStoria
  # [ID, mapa, x, y, grafica, specie (nil = persona), testo]
  ZENTE_VIE = [
    [2260, 22, 86, 2, "trainer_FISHERMAN", nil, "PESCADOR: Son qua de stamatina. Go ciapà un raffredor."],
    [2261, 22, 76, 11, "trainer_YOUNGCOUPLE_2", nil, "MULA: Lu me ga dito 'te porto in crociera'. Semo qua che vardemo el Delfin Verde de do ore."],
    [2262, 22, 54, 10, "Muia Wingull", :WINGULL, "El Wingull te varda el panin. El te varda ti. El torna a vardar el panin."],
    [2263, 42, 17, 23, "Muia Taillow", :TAILLOW, "Un Taillow svola basso sora la piaza. Doman piovi, o forsi el ga solo fame."],
    [2264, 42, 11, 15, "NPC 18", nil, "NONO: Go visto dodese sindaci. El palazo xe sempre quel. Le buse anca."],
    [2265, 43, 9, 12, "NPC 21", nil, "NONO: Una volta qua se passava apena. Desso anca, ma go messo su un fià de panza."],
    [2266, 43, 35, 17, "trainer_TWINS", nil, "PICIA: Zoghemo a scondiscondi. Ti te ga visto dove che xe la mia sorela? No? Gnanca mi. De ieri."],
    [2267, 43, 40, 7, "Muia Meowth", :MEOWTH, "El Meowth dorme su la soia. Xe casa sua. Quei de drento xe in afito."],
    [2268, 48, 15, 2, "trainer_ESCURSIONISTA", nil, "ESCURSIONISTA: Go la mapa, la bussola e tre panini. Me go perso istesso, ma contento."],
    [2269, 48, 10, 74, "Muia Zigzagoon", :ZIGZAGOON, "Un Zigzagoon cori de qua e de là. El ga trovà un scontrin e el xe felice."],
    [2270, 76, 47, 4, "NPC 10", nil, "NONO: El Mandracchio xe el salotto de Muia. Solo che qua el divan se movi con la marea."],
    [2271, 77, 37, 9, "trainer_SAILOR", nil, "MARINAIO: 'Sta barca xe del mio paron. El la usa do volte al ano: una per lavarla e una per mostrarla."],
    [2272, 77, 12, 10, "NPC 13", nil, "SIOR: Mi vegno a vardar le barche. Costa meno che gaverle."],
    [2273, 77, 24, 10, "Muia Psyduck", :PSYDUCK, "El Psyduck se tien la testa. Anca lu ga visto quanto costa un posto barca."],
    [2274, 77, 36, 2, "Muia Wingull", :WINGULL, "Un Wingull su la bitta. El fa la guardia. Per chi, no se sa."],
    [2275, 78, 9, 4, "NPC 28", nil, "SIORA: Vegno a caminar sul molo per dimagrir. In fondo ghe xe el bar."],
    [2276, 78, 29, 4, "Muia Staryu", :STARYU, "Un Staryu ciapa el sol sul molo. El ga cinque brazi e nissuna voia de lavorar."],
    [2277, 79, 22, 32, "trainer_BEAUTY", nil, "MULA: Ciapo el sole de marzo a otobre. De novembre ciapo la bora."],
    [2278, 79, 39, 57, "trainer_TUBER_M", nil, "MULETO: Mama ga dito che no posso far el bagno fin le quatro. Che ore xe? E desso?"],
    [2279, 79, 40, 10, "Muia Marill", :MARILL, "Un Marill rodola fin l'aqua e el torna indrio. Xe el suo sport."],
    [2280, 79, 5, 12, "NPC 06", nil, "SIOR: Go portà ombrelon, carega, frigo e radio. Me son dismentigà el costume."],
    [2281, 81, 76, 17, "Muia Pidgey", :PIDGEY, "Un Pidgey speta che te magni qualcossa. El ga tuto el giorno."],
    [2282, 81, 55, 2, "NPC 25", nil, "SIOR: In Caliterna se trova sempre posto. Basta vignir ale zinque de matina, o in autobus."],
    [2283, 82, 6, 5, "NPC 07", nil, "MULO: Le bacche dei cespugli xe de chi le ciol. Lo go leto in Comun. Lo go scrito mi, ma lo go anca leto."],
    [2284, 82, 21, 22, "Muia Buneary", :BUNEARY, "Un Buneary salta tra i cespugli. Una recia la scolta ti, quel'altra la scolta le ciacole."],
    [2285, 85, 46, 2, "NPC 27", nil, "SIOR: Go parchegià qua nel novantaoto. Se me movo, dopo no trovo più."],
    [2286, 85, 40, 14, "trainer_LASS", nil, "MULA: Speto l'autobus. El orario disi 'circa'."],
    [2287, 85, 31, 4, "Muia Growlithe", :GROWLITHE, "El Growlithe speta el paron fora del bar. El speta de ieri, ma el xe un bon can."],
    [2288, 86, 23, 5, "NPC 03", nil, "SIORA: Via Roma, via Dante, via Verdi... a Muia ghe xe più vie che gente."],
    [2289, 88, 18, 12, "trainer_GENTLEMAN", nil, "SIOR: La rotatoria xe semplice: chi xe drento ga precedenza, chi xe fora ga pressa."],
    [2290, 88, 8, 15, "Muia Bidoof", :BIDOOF, "Un Bidoof rosiga un cartel stradal. Dove el rosiga, no se pol più parchegiar."],
    [2291, 89, 7, 2, "NPC 19", nil, "SIORA: Ocio ala testa, foresto: qua i vasi de fiori xe tacai ai muri con la speranza."],
    [2292, 90, 2, 4, "Muia Skitty", :SKITTY, "La Skitty cori drio ala sua coda. La xe in vantagio de poco."],
    [2293, 91, 2, 6, "NPC 22", nil, "SIORA: Distiro in cale perché ghe xe corente. E perché cussì so chi passa."],
    [2294, 91, 12, 7, "Muia Hoothoot", :HOOTHOOT, "Un Hoothoot dormi su una gamba sola. De note el lavora, no sta disturbarlo."],
    [2295, 92, 51, 2, "NPC 23", nil, "SIORA: Go verto la finestra per l'aria e xe entrada la musica dele compagnie. De febraro. La xe ancora drento."],
    [2296, 92, 43, 2, "Muia Eevee", :EEVEE, "Un Eevee te varda. El no ga ancora deciso cossa far de grande. Lo capissi."],
    [2297, 95, 17, 11, "trainer_COOLTRAINER_F", nil, "MULA: Vado de corsa ogni matina. Fin al bar."],
    [2298, 95, 9, 9, "Muia Shroomish", :SHROOMISH, "Un Shroomish soto l'albero. No sta strucarlo, che el sbrufa."],
    [2299, 96, 17, 27, "Muia Bellossom", :BELLOSSOM, "Un Bellossom bala in mezo ale aiuole. El giardinier ghe bati le man."],
    [2300, 96, 15, 9, "NPC 08", nil, "MULA: Ai Giardinetti se sta ben. L'erba xe verde, le banche xe rosse e mio fio xe nela fontana."],
    [2301, 97, 10, 10, "trainer_CORRIDOR", nil, "CORRIDOR: No me posso fermar! Se me fermo me vien in mente che go cinquantadue ani!"],
    [2302, 97, 26, 16, "NPC 21", nil, "NONO: Una volta qua iera tuta campagna. Bon, una volta iera tuto tuta campagna."],
    [2303, 97, 28, 29, "Muia Pichu", :PICHU, "Un Pichu salta e el fa le scintile. Xe picio, ma el ga za la bola dela luce de pagar."],
    [2304, 98, 34, 3, "Muia Aipom", :AIPOM, "Un Aipom te ga za frugà in scarsela. El te ga lassà el scontrin."],
    [2305, 98, 6, 2, "trainer_YOUNGSTER", nil, "MULO: La scola xe là in fondo. Mi stago qua in zima. Xe una scelta."],
    [2306, 99, 12, 19, "NPC 05", nil, "MULO: Son vignù a comprar el pan. Mia mare me ga dà bori per el pan. Desso go un Magikarp. No sta dirghe gnente."],
    [2307, 99, 2, 17, "Muia Slakoth", :SLAKOTH, "El Slakoth se ga mosso! ...No, iera el vento."],
    [2308, 100, 8, 2, "NPC 04", nil, "SIORA: In Magazin Grande te trovi tuto. Mi inveze go perso mio marì, tra i detersivi."],
    [2309, 102, 16, 5, "NPC 01", nil, "AUTISTA: La corriera parti ale diese. Se xe le diese e un quarto, la xe za partida o no la xe ancora rivada."],
    [2310, 102, 2, 11, "NPC 02", nil, "MULETO: De grande farò l'autista. Cussì rivo in ritardo e nissun me disi gnente."],
    [2311, 102, 22, 12, "Muia Murkrow", :MURKROW, "Un Murkrow te varda de sora in zo. El ga el stesso ocio dela maestra."],
    [2312, 103, 2, 9, "NPC 17", nil, "SIOR: Piazal Curiel, mulo. Se te cerchi qualcossa, no xe qua."],
    [2313, 103, 29, 10, "Muia Pachirisu", :PACHIRISU, "Un Pachirisu scondi le ghiande nele rode dele machine. D'autuno le trova el mecanico."],
    [2314, 104, 9, 29, "trainer_POKEMONBREEDER", nil, "SIORA: Go sie Pokémon, tre fioi e un marì. El più educà xe el Snorlax."],
    [2315, 104, 14, 19, "NPC 18", nil, "NONO: Via Mazzarei xe tuta in salita. Anca quando te va in zo."],
    [2316, 104, 19, 26, "Muia Oddish", :ODDISH, "Un Oddish piantà in aiuola. El giardinier lo bagna ogni sera. Nissun ga coragio de dirghe."],
    [2317, 104, 18, 18, "Muia Ledyba", :LEDYBA, "Un Ledyba su un fior. Se el svola via, porta ben. Se el resta, anca."],
    [2318, 105, 15, 13, "NPC 26", nil, "MULA: Le bacche de quel orto xe del condominio. El condominio no lo sa."],
    [2319, 106, 13, 49, "NPC 28", nil, "SIORA: Vegno al Viale per el fresco. De istà ghe xe l'ombra, de inverno ghe xe la bora. Gratis."],
    [2320, 106, 15, 23, "Muia Starly", :STARLY, "Un Starly canta sul albero. Sempre la stessa. Come mio cugin ale noze."],
    [2321, 107, 16, 26, "trainer_CRUSHGIRL", nil, "MULA: Go fato oto volte el giro del isolato. El isolato xe stufo."],
    [2322, 107, 11, 17, "Muia Machop", :MACHOP, "Un Machop alza una machina. El proprietario xe drento che ghe disi 'più a destra'."],
    [2323, 108, 29, 9, "NPC 27", nil, "SIOR: Via Bembo xe longa cussì. Mi la go fata tuta una volta, nel setantado."],
    [2324, 108, 21, 12, "Muia Mareep", :MAREEP, "Un Mareep in giardin. El taia l'erba e el fa la luce. El xe più bravo de mio zenero."],
    [2325, 109, 2, 21, "trainer_AROMALADY", nil, "SIORA: Go rose, geranei e tre foresti che me domanda la strada. I foresti cressi de più."],
    [2326, 109, 23, 37, "Muia Sunflora", :SUNFLORA, "Un Sunflora segue el sol. Co ghe xe nuvolo, el segue ti."],
    [2327, 110, 9, 8, "NPC 13", nil, "SIOR: De qua se andava su a Muggia Vecia. I ga serà la strada. Meio: iera tuta salita."],
    [2328, 110, 23, 20, "Muia Butterfree", :BUTTERFREE, "Un Butterfree svola via coi ricordi de qualchedun. Bon, i mii no iera gran che."],
    [2329, 128, 12, 25, "trainer_GENTLEMAN", nil, "SIOR: El mio yacht xe quel là. No, quel più picio. No, quel drio. Quel che bagna l'aqua."],
    [2330, 128, 26, 12, "NPC 16", nil, "CAMERIERA: Un cafè in marina costa do euro. Con la vista, quatro. Se te sieri i oci, do."],
    [2331, 128, 7, 26, "Muia Marill", :MARILL, "Un Marill lustra una barca coi busi dele recie. El paron ghe dà un euro al ora."],
    [2332, 110, 10, 8, "Muia Mareep", :MAREEP, "Un Mareep varda i New Jersey. El voleva tornar su in colina a magnar erba."],
    [2333, 131, 21, 14, "trainer_PAINTER", nil, "PITOR: Sto piturando la vista. Per 'desso go piturà el cavaleto."],
    [2334, 130, 12, 25, "NPC 10", nil, "NONO: Soto 'sto monumento ghe xe la storia de Muia. E soto la storia, la condota del gas."],
    [2335, 130, 26, 2, "Muia Taillow", :TAILLOW, "Tre Taillow se conta le novità sul fil. Uno xe za svolà via a contarle in giro."],
    [2336, 131, 13, 2, "trainer_YOUNGCOUPLE", nil, "MULO: Lu el paron del Castel xe un scultor. El ga el Castel, e mi no go gnanca el garage."],
    [2337, 131, 35, 14, "Muia Misdreavus", :MISDREAVUS, "Un Misdreavus del Castel. El fa i spaventi, ma solo in orario de visita."],
    [2338, 133, 4, 12, "Muia Ditto", :DITTO, "Un Ditto fa finta de esser un vaso de fiori. El xe el più bel de tuta la cale."]
  ]

  def self.zente(id)
    dati = ZENTE_VIE.find { |z| z[0] == id }
    return if !dati
    specie, testo = dati[5], dati[6]
    return lota_bestia(id, specie, testo) if specie
    evento = ev(id)
    gira_verso_zogador(evento) if evento
    nome, frase = testo.split(": ", 2)
    dì(nome, _INTL(frase))
  end

  def self.zonta_zente(map_id, map)
    return if marea_alta?
    ZENTE_VIE.each do |id, m, x, y, gfx, specie, _testo|
      next if m != map_id
      nome = (specie) ? specie.to_s.capitalize : "Zente"
      metti(map, evento(id, x, y, [{ gfx: gfx, cmd: "MuiaStoria.zente(#{id})", step: !specie.nil? }], nome))
    end
  end

  class << self
    alias muia_zente_zonta zonta unless method_defined?(:muia_zente_zonta)
    def zonta(map_id, map)
      muia_zente_zonta(map_id, map)
      zonta_zente(map_id, map)
    end
  end
end
