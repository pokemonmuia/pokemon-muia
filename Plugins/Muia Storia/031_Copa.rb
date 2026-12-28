#===============================================================================
# Muia - Storia: "Chi ga ciolto la Copa?"
#
# La storia tra una palestra e l'altra: un capitolo dopo ogni bollo.
#   1 bollo   Piazza Marconi: la Copa del Carneval xe sparida dal Comun, e con
#             ela una pagina del'Anagrafe. Le compagnie se barufa. Sospetà: ti.
#   2 bolli   Mandracchio: i pescadori tira su el baseto dela Copa.
#   3 bolli   Largo Caduti: soto una piera xe sepelida una foto del 1954.
#   4 bolli   Molo dei Bersaglieri: in te l'elica del Delfin Verde xe incastrà
#             el capel de Tubo.
#   5 bolli   Piazza Marconi: la pagina che manca iera de Tubo. El xe nato a
#             Trieste: anca lu xe un foresto. El sindaco lo sospendi.
#             Po' in fondo a Punta Molo: Tubo conta la verità.
#   6 bolli   Piazza dela Repubblica: lota in copia con Tubo contro le do bande.
#   7 bolli   Piazza S. Lucia: la Copa la ga Nona Gigia.
#   8 bolli   Piazza Marconi: le oto compagnie a una tavola sola.
# Prima del primo bollo no cambia niente. Dei ian te disi sempre dove andar.
#===============================================================================
module MuiaStoria
  SW_SOSPESO = 93   # Tubo sospeso (tra el quinto e el setimo capitolo)

  COMPAGNIE = [["NIVES", "trainer_LEADER_BELLEZZE"], ["MARIETA", "trainer_LEADER_LAMPO"],
               ["NANE", "trainer_LEADER_BRIVIDO"], ["GIGI", "trainer_LEADER_MANDRIOI"],
               ["TONI", "trainer_LEADER_ONGIA"], ["LICIA", "trainer_LEADER_TROTTOLA"],
               ["PINA", "trainer_LEADER_BULLI"]]

  SCENE[:copa_sparida] = {
    sw: 94, mapa: MAPA_PIAZZA, bolli: 1, zona: [21, 9, 4],
    gente: [[1640, 19, 8, "NPC 24", 6],                      # Ornella
            [1641, 18, 9, COMPAGNIE[0][1], 6], [1642, 18, 11, COMPAGNIE[1][1], 6],
            [1643, 19, 12, COMPAGNIE[2][1], 8], [1644, 21, 12, COMPAGNIE[3][1], 8],
            [1645, 23, 12, COMPAGNIE[4][1], 8], [1646, 24, 11, COMPAGNIE[5][1], 4],
            [1647, 24, 9, COMPAGNIE[6][1], 4], [1648, 22, 8, "trainer_POLIDORI", 2],
            [1649, 24, 7, "", 2]],                           # Tubo (el riva dopo)
    indizio: "In PIAZZA MARCONI xe un remitur che no te digo: xe tuti davanti al Comun che ziga. Va' a veder!"
  }
  SCENE[:baseto] = {
    sw: 95, mapa: 76, bolli: 2, dopo: :copa_sparida, zona: [15, 8, 4],
    gente: [[1660, 15, 7, "trainer_FISHERMAN", 2], [1661, 13, 7, "NPC 17", 6],
            [1662, 14, 8, "NPC 11", 6], [1663, 17, 7, "NPC 13", 4], [1664, 18, 8, "NPC 26", 4]],
    indizio: "Al MANDRACCHIO i pescadori ga tirà su qualcossa de strano. No xe un pesse. Va' a dar un'ociada."
  }
  SCENE[:foto] = {
    sw: 96, mapa: 130, bolli: 3, dopo: :baseto, zona: [11, 17, 4],
    gente: [[1670, 11, 15, "trainer_MANOVAL", 2], [1671, 9, 16, "NPC 07", 6],
            [1672, 13, 16, "NPC 22", 4], [1673, 9, 18, "NPC 03", 6], [1674, 13, 18, "NPC 19", 4]],
    indizio: "In LARGO CADUTI de note qualchedun ga scavà soto el monumento. Desso xe pien de gente che varda el buso."
  }
  SCENE[:elica] = {
    sw: 97, mapa: MAPA_MOLO, bolli: 4, dopo: :foto, zona: [65, 11, 5],
    gente: [[1680, 66, 12, "trainer_SAILOR", 8], [1681, 62, 11, "NPC 09", 6], [1682, 64, 10, "NPC 13", 2],
            [1683, 68, 11, "NPC 28", 4], [1684, 69, 12, "NPC 04", 4]],
    indizio: "El Delfin Verde no parti! Al MOLO DEI BERSAGLIERI xe la fila, e i disi che soto la barca xe una bestia."
  }
  SCENE[:verita] = {
    sw: 98, mapa: MAPA_PIAZZA, bolli: 5, dopo: :elica, zona: [21, 9, 4],
    gente: [[1690, 19, 8, "NPC 24", 6], [1691, 22, 8, "trainer_POLIDORI", 2], [1692, 21, 9, TUBO_GRAFICA, 8],
            [1693, 18, 10, "NPC 11", 6], [1694, 18, 12, "NPC 26", 6], [1695, 20, 12, "NPC 13", 8],
            [1696, 22, 12, "NPC 22", 8], [1697, 24, 11, "NPC 07", 4], [1698, 24, 9, "NPC 03", 4],
            [1699, 20, 9, "Muia Growlithe", 6]],                # Argo
    indizio: "La Ornella ga trovà la pagina che mancava. El sindaco ga ciamà tuti in PIAZZA MARCONI... anca Tubo. Tira una bruta aria."
  }
  SCENE[:punta_molo] = {
    sw: 99, mapa: 78, bolli: 5, dopo: :verita, zona: [50, 3, 3],
    gente: [[1710, 50, 3, TUBO_GRAFICA, 6]],
    indizio: "Tubo no torna a casa de ieri. Un pescador lo ga visto sentà in fondo a PUNTA MOLO, el molo C. Colombo, solo. Mi andassi a veder."
  }
  # Fin che Argo xe perso Tubo speta là; col can indrio el te dà la MN del Volo
  SCENE[:speta_argo] = { sw: 115, mapa: 78, bolli: 5, dopo: :punta_molo, se: proc { !MuiaStoria.scena_fata?(:argo) },
                         gente: [[1711, 50, 3, TUBO_GRAFICA, 6]] }
  SCENE[:argo] = {
    sw: 116, mapa: 96, bolli: 5, dopo: :punta_molo,
    gente: [[1712, 20, 2, "Muia Growlithe", 2]],
    indizio: "Go visto el can de Tubo ai GIARDINETTI, in te l'erba alta. El pianzeva, povera bestia. Portighelo indrio, dai."
  }
  SCENE[:volo] = {
    sw: 117, mapa: 78, bolli: 5, dopo: :argo,
    gente: [[1713, 50, 3, TUBO_GRAFICA, 6], [1714, 49, 3, "", 6]],
    indizio: "Te ga trovà Argo? Alora cori in fondo a PUNTA MOLO, el molo C. Colombo, che Tubo xe ancora là che speta."
  }
  SCENE[:bande] = {
    sw: 100, mapa: 85, bolli: 6, dopo: :volo, zona: [16, 5, 4],
    se: proc { MuiaStoria.lote_tubo >= 5 },
    gente: [[1715, 14, 5, "trainer_TEAM_CINGHIO_M", 6], [1716, 18, 5, "trainer_TEAM_HENRY_M", 4],
            [1717, 16, 7, "", 8],                            # Tubo (el riva dopo)
            [1718, 13, 4, "trainer_TEAM_CINGHIO_F", 6], [1719, 19, 4, "trainer_TEAM_HENRY_F", 4]],
    indizio: "In PIAZZA DELA REPUBBLICA le bande de Cinghio e de Henry sta barufando per un baul. Un baul che spuza de canfora."
  }
  SCENE[:basilica] = {
    sw: 110, mapa: 132, bolli: 7, dopo: :bande, zona: [9, 25, 4],
    gente: [[1725, 9, 24, "trainer_ELITEFOUR_Agatha", 8], [1726, 7, 25, "", 6]],
    indizio: "In PIAZZA SANTA LUCIA, de note, xe una candela impizada. El baul de canfora xe andà là. Va' a veder."
  }
  SCENE[:tavolada] = {
    sw: 111, mapa: MAPA_PIAZZA, bolli: 8, dopo: :basilica, zona: [21, 9, 4],
    gente: [[1730, 21, 8, "trainer_ELITEFOUR_Agatha", 2], [1731, 19, 8, TUBO_GRAFICA, 6],
            [1732, 18, 9, COMPAGNIE[0][1], 6], [1733, 18, 11, COMPAGNIE[1][1], 6],
            [1734, 19, 12, COMPAGNIE[2][1], 8], [1735, 21, 12, COMPAGNIE[3][1], 8],
            [1736, 23, 12, COMPAGNIE[4][1], 8], [1737, 24, 11, COMPAGNIE[5][1], 4],
            [1738, 24, 9, COMPAGNIE[6][1], 4], [1739, 22, 8, "trainer_POLIDORI", 2],
            [1740, 17, 10, "trainer_LEADER_BORA", 6]],
    indizio: "In PIAZZA MARCONI i ga messo zo una tavola longa longa. Le oto compagnie xe tute là, e i speta solo ti."
  }

  # La sagoma che se vedi de lontan e sparissi: odor de canfora
  SCENE[:sagoma_1] = { svelta: true, sw: 112, mapa: 92, bolli: 1, dopo: :copa_sparida, zona: [20, 8, 5],
                       gente: [[1750, 20, 8, "trainer_ELITEFOUR_Agatha", 8]] }
  SCENE[:sagoma_2] = { svelta: true, sw: 113, mapa: 96, bolli: 2, dopo: :baseto, zona: [4, 11, 5],
                       gente: [[1751, 4, 11, "trainer_ELITEFOUR_Agatha", 8]] }
  SCENE[:sagoma_3] = { svelta: true, sw: 114, mapa: 106, bolli: 4, dopo: :foto, zona: [10, 37, 5],
                       gente: [[1752, 10, 37, "trainer_ELITEFOUR_Agatha", 8]] }

  #-----------------------------------------------------------------------------
  # Primo bollo: la Copa no xe più
  #-----------------------------------------------------------------------------
  def self.scena_copa_sparida
    ornella, nives, marieta, nane, gigi, toni, licia, pina, sindaco, tubo = gente(:copa_sparida)
    pbExclaim(pina) if pina
    ciacole([
      [pina,    "PINA",    "La Copa iera nostra! NOSTRA! I Bulli e Pupe ga vinto, e la Copa stava in Comun, in vetrina!"],
      [toni,    "TONI",    "E desso la vetrina xe svoda. Che combinazion, propio co no gavemo vinto noi del'Ongia..."],
      [pina,    "PINA",    "Cossa te vol dir con 'sta roba?!"],
      [licia,   "LICIA",   "Le carte lo diseva. Una roba che lusi, una man vecia, una note de bora."],
      [marieta, "MARIETA", "Le carte, le carte! Quela note xe saltada la corente, e tuti a dir che son stada mi dela Lampo!"],
      [gigi,    "GIGI",    "E co sparissi qualcossa de note xe sempre colpa dei Mandrioi. Uuuh, che originai."],
      [ornella, "SIORA ORNELLA", "Zito un momento! No manca solo la Copa. Qualchedun ga strazà anca una pagina del registro del'Anagrafe."],
      [nil, nil, "Tuti tasi. Se senti solo una carega che la bora ga butà per tera."],
      [nane,    "NANE",    "Una pagina? E chi ghe servi una pagina del'Anagrafe?"],
      [nives,   "NIVES",   "Mi so solo una roba: fin a ieri no spariva niente. Po' xe rivà LU."],
      [nil, nil, "Tuta la piazza se gira verso de ti."]
    ])
    pbSEPlay("Exclaim") rescue nil
    if tubo
      riva(tubo, TUBO_GRAFICA, 31, 7, 24, 7)
    end
    ciacole([
      [tubo, "TUBO", "Largo! Polizia Locale! Go savù tuto. Cioè, no go savù niente, ma go za un sospeto."],
      [tubo, "TUBO", "El foresto. Prima note a Muia, e sparissi la Copa. Mi fazo do più do."]
    ])
    risposta = pbMessage(_INTL("Tuti te varda. Cossa te ghe disi?"),
                         [_INTL("No son stà mi!"), _INTL("La trovo mi, la Copa."), _INTL("E ti dove te ieri, Tubo?")], 0)
    case risposta
    when 1
      ciacole([[sindaco, "SINDACO POCHIBORI", "Ah sì? Bravo. Alora trovila, che mi go za abastanza rogne col bilancio."]])
    when 2
      ciacole([[tubo, "TUBO", "M-mi?! Mi iero... de servizio. In giro. No xe afari tui!"],
               [ornella, "SIORA ORNELLA", "(Strano. Quela note de servizio no iera nissun: lo go scrito mi el turno.)"]])
      scene["dubio"] = true
    else
      ciacole([[tubo, "TUBO", "Tuti quei che go ciapà ga dito cussì. ...Va ben, no go mai ciapà nissun. Ma se diseria cussì."]])
    end
    ciacole([
      [sindaco, "SINDACO POCHIBORI", "Basta! Fin che no salta fora la Copa, ogni compagnia sta per conto suo e no voio sentir baruffe in piazza."],
      [pina,    "PINA",    "Benissimo. Mi con questi no me sento più gnanca a bever un'aqua."],
      [toni,    "TONI",    "E mi gnanca un spritz. ...Va ben, un spritz sì. Ma de solo."],
      [ornella, "SIORA ORNELLA", "Setantado ani de Carneval, e no li go mai visti cussì. Scolta, {NOME}: ti te giri per tute le compagnie, coi bolli."],
      [ornella, "SIORA ORNELLA", "Tien le orece verte. Quel che ga ciolto la Copa e quel che ga ciolto la pagina... mi no son sicura che sia el stesso."]
    ])
    if squadra
      ciacole([
        [nil, nil, "In fondo ala piazza do omini se varda storti. Un ga l'ombrela verta, l'altro i ociai de sol. Xe nuvolo."],
        [nil, nil, "CINGHIO: Xe stà Henry! El ga la cantina piena de robe dei altri!"],
        [nil, nil, "HENRY: Xe stà Cinghio! De mi in cantina xe solo spritz!"],
        [nil, nil, "I te varda tuti e do, i se varda, e i scampa un per parte. Pensierosi. No xe un bon segno."]
      ])
    end
    return true
  end

  #-----------------------------------------------------------------------------
  # Do bolli: el baseto dela Copa
  #-----------------------------------------------------------------------------
  def self.scena_baseto
    pescador, vecio, siora, mula, zovine = gente(:baseto)
    ciacole([
      [pescador, "PESCADOR", "Tira! TIRA! El pesa come un'ancuzine!"],
      [vecio,    "VECIO",    "Xe un branzin de diese chili!"],
      [siora,    "SIORA",    "Xe una bici. Al Mandracchio xe sempre una bici."],
      [nil, nil, "Splash! Vien su un toco de legno scuro, tondo, con una targheta de oton."],
      [mula,     "MULA",     "Ma questo... questo xe el baseto dela Copa!"],
      [pescador, "PESCADOR", "Alora la Copa xe in mar! Adio Copa!"],
      [vecio,    "VECIO",    "No, varda ben: el xe stà svidà. Con calma, coi atrezi giusti. Chi che buta via el baseto vol che la Copa staghi in poco posto."]
    ])
    pbMessage(_INTL("Te neti la targheta col dedo. Soto i nomi dei vincitori xe una scrita vecia, quasi sparida:"))
    pbMessage(_INTL("\"1954 - DE TUTI. PER TUTI.\""))
    ciacole([
      [zovine,   "GIOVINE",   "De tuti? Ma la Copa la vinzi una compagnia sola!"],
      [vecio,    "VECIO",    "Desso sì. Nel '54... boh. Mi gavevo do ani e magnavo sabia."],
      [siora,    "SIORA",    "E senti che odor che ga 'sto legno. Canfora! Come i armadi dela nona."],
      [mula,     "MULA",     "E varda qua soto: do busi, tondi. Un xe dipinto de blu e un de rosso. Come se iera tacade do pietre."],
      [pescador, "PESCADOR", "Tientilo ti, foresto. Se lo trova Tubo a casa mia, el me sequestra anca la barca."]
    ])
    pbMEPlay("Key item get") rescue nil
    pbMessage(_INTL("{1} se ga segnà el primo indizio: el BASETO DELA COPA, che sa de canfora.", $player.name))
    return true
  end

  #-----------------------------------------------------------------------------
  # Tre bolli: la foto soto la piera (e la mission del Spacaroccia)
  #-----------------------------------------------------------------------------
  def self.scena_foto
    capo, siora, mula, mulo, vecio = gente(:foto)
    ciacole([
      [siora, "SIORA", "De note! I ga scavà de NOTE! Go sentì tuto dala finestra: tac, tac, tac."],
      [mulo,  "MULO",  "Xe un tesoro. Oro de Napoleon!"],
      [capo,  "CAPO CANTIER", "Macché tesoro. Qualchedun ga sepelì una scatola e ghe ga butà sora 'sta piera. Pesa quatro quintai."],
      [capo,  "CAPO CANTIER", "E i miei Machop xe in siopero: i disi che de domenica no se rompi piere. E ogi no xe gnanca domenica!"],
      [capo,  "CAPO CANTIER", "Fazemo cussì: se ti te ghe fa veder ai miei Machop come che se lota, forsi ghe torna la voia."]
    ])
    return false if !pbConfirmMessage(_INTL("Te sfidi i Machop del cantier?"))
    alenador = NPCTrainer.new(_INTL("Drago"), :CUEBALL)
    [[:MACHOP, -1], [:TIMBURR, 0], [:MACHOP, 1]].each { |sp, l| alenador.party.push(fa_pokemon(sp, livel_max + l, alenador)) }
    alenador.lose_text = _INTL("Orpo! Varda che facia che i ga fato i Machop!")
    return false if !TrainerBattle.start(alenador)
    pbSEPlay("Rock Smash") rescue nil
    ciacole([
      [capo,  "CAPO CANTIER", "Eco! Desso i ga voia! Via che se rompi!"],
      [nil, nil, "CRAC! La piera se verzi in do. Soto xe una scatola de lata, de quele dei biscoti."],
      [mula,  "MULA",  "Verzi, verzi!"],
      [nil, nil, "Dentro xe una foto vecia. Piazza Marconi, 1954: tuta Muia in costume, una compagnia sola, grandissima."],
      [vecio, "VECIO", "Quela xe la prima sfilata! No ghe iera le compagnie. Se iera tuti insieme!"],
      [vecio, "VECIO", "E varda la Copa: do pietre, una blu e una rossa. Mia nona diseva che una ciama la piova e una ciama el sol. E che xe meio no doprarle."],
      [nil, nil, "In mezo ala foto una muleta de diese ani tien su la Copa. La facia xe stada piegada tante volte che no se la vedi più."],
      [mula,  "MULA",  "Drio xe scrito: 'Me go promesso che no li lassavo barufar.' E basta. Niente nome."],
      [siora, "SIORA", "E chi sepelissi una foto? Chi che no vol che i la trovi... o chi che no ga cuor de butarla via."],
      [capo,  "CAPO CANTIER", "Mi so solo che go vinto un'ora de paga. Ciapa, foresto: questa te la ga guadagnada."]
    ])
    dai_ogeto(:TM98, 3)
    dì("CAPO CANTIER", _INTL("Xe Spacaroccia, tre copie, che le se consuma. Co te trovi un sasso crepà in mezo ala strada, un pugno e via. Ma no sta provar col Castel!"))
    pbMessage(_INTL("{1} se ga segnà el secondo indizio: la FOTO DEL 1954.", $player.name))
    return true
  end

  #-----------------------------------------------------------------------------
  # Quatro bolli: la bestia soto el Delfin Verde (mission del Surf)
  #-----------------------------------------------------------------------------
  def self.scena_elica
    marinaio, siora, mula, mama, sior = gente(:elica)
    ciacole([
      [sior,  "SIOR",  "Mi go el dentista a Trieste ale diese! ALE DIESE!"],
      [siora, "SIORA", "E mi mia fia che partorissi!"],
      [mula,  "MULA",  "E mi un spritz in Cavana. Cadun ga le so urgenze."],
      [marinaio, "MARINAIO", "No se pol! El motor gira ma l'elica xe blocada. Xe una bestia tacada soto, con tanti brazi, e la xe rabiada nera."],
      [marinaio, "MARINAIO", "Mi go moglie e fioi, soto no vado. Ti te ga quatro bolli... te ghe dassi un'ociada?"]
    ])
    return false if !pbConfirmMessage(_INTL("Te ghe dà una man al Delfin Verde?"))
    pbMessage(_INTL("L'aqua boi. Un tentacolo, do, diese... e do oci rossi grandi come piati!"))
    GameData::Species.play_cry(:TENTACRUEL) rescue nil
    setBattleRule("cannotRun")
    setBattleRule("single")
    return false if !WildBattle.start(:TENTACRUEL, livel_max + 1)
    ciacole([
      [marinaio, "MARINAIO", "El xe andà! L'elica gira! BRAVO, foresto!"],
      [nil, nil, "Tuto el molo bati le man. Per la prima volta qualchedun te ciama per nome: \"Viva {NOME}!\""],
      [mama,  "SIORA COL FIOL", "Speta, xe un'altra roba incastrada in te l'elica. Un... capel?"],
      [nil, nil, "Xe un capel dela Polizia Locale. Drento, ricamà col filo rosso: \"T.\""],
      [siora, "SIORA", "A Muia de pulotti col T ghe ne xe un solo."],
      [marinaio, "MARINAIO", "Desso che me ricordo... la note che xe sparida la Copa go visto do ombre sul molo. Una alta, che coreva. E una picia picia, col bastòn."],
      [marinaio, "MARINAIO", "Quela alta ga butà qualcossa in mar. Mi pensavo le scovaze."],
      [marinaio, "MARINAIO", "Tien, {NOME}. Me la gaveva dada mio nono, capitan. Con questa el mar no xe più un muro, xe una strada."]
    ])
    dai_ogeto(:HM03)
    dì("MARINAIO", _INTL("El Surf, mulo. Un Pokémon de aqua che lo sa e te va dove che te vol. Però fin a Trieste no, eh: l'ordinanza vali anca in mar."))
    pbMessage(_INTL("{1} se ga segnà el terzo indizio: el CAPEL DE TUBO.", $player.name))
    return true
  end

  #-----------------------------------------------------------------------------
  # Cinque bolli: la verità su Tubo
  #-----------------------------------------------------------------------------
  def self.scena_verita
    ornella, sindaco, tubo, vecio, siora, mula, mulo, sior, zovine, argo = gente(:verita)
    pbBGMFade(1.0) rescue nil
    ciacole([
      [sindaco, "SINDACO POCHIBORI", "Semo tuti? Bon. Ornella, lezi."],
      [ornella, "SIORA ORNELLA", "...Devo propio?"],
      [sindaco, "SINDACO POCHIBORI", "Lezi."],
      [ornella, "SIORA ORNELLA", "La pagina che mancava del registro. La go trovada in te l'armadieto dela Polizia Locale. Drento un calzin."],
      [ornella, "SIORA ORNELLA", "\"Tubo. Nato el 3 de febraro, ale quatro de matina, a...\""],
      [ornella, "SIORA ORNELLA", "\"...a TRIESTE.\""]
    ])
    pbSEPlay("Exclaim") rescue nil
    [vecio, siora, mula, mulo, sior, zovine].compact.each { |e| pbTurnTowardEvent(e, tubo) if tubo }
    ciacole([
      [vecio,  "VECIO",  "A Trieste?!"],
      [siora,  "SIORA",  "El Tubo xe un FORESTO?!"],
      [mulo,   "MULO",   "Ma se el me ga fato la multa perché go dito 'ciò' con acento de Barcola!"],
      [tubo,   "TUBO",   "...Mia mama iera in visita de mia zia. Mi go vù pressa. Tre ore a Trieste son stà. TRE ORE. In tuta la vita."],
      [sindaco, "SINDACO POCHIBORI", "L'ordinanza xe ciara: i foresti ga de far oto bolli. E un foresto senza bolli no pol portar la divisa."],
      [sior,   "SIOR",   "E el capel in mar? El iera là la note dela Copa! El xe stà lu!"],
      [zovine, "GIOVINE", "Ladro!"]
    ])
    risposta = pbMessage(_INTL("Tubo no disi niente. El varda per tera. Cossa te fa?"),
                         [_INTL("Lo difendo"), _INTL("Taso"), _INTL("\"Foresto!\"")], 1)
    case risposta
    when 0
      scene["difeso"] = true
      ciacole([
        [nil, nil, "\"Un che ruba la Copa no la fa sparir col so capel in testa. E esser nati de l'altra parte del golfo no xe un delito.\""],
        [ornella, "SIORA ORNELLA", "El ga ragion. Nissun ga visto Tubo cola Copa in man."],
        [tubo,   "TUBO",   "...Perché te me difendi? Ti. Propio ti."]
      ])
    when 2
      ciacole([
        [nil, nil, "La piazza ridi. Tubo no."],
        [tubo,   "TUBO",   "Me lo son meritado, vero?"]
      ])
    else
      ciacole([[nil, nil, "Nissun parla più. Xe pezo che se i zigassi."]])
    end
    ciacole([
      [sindaco, "SINDACO POCHIBORI", "Tubo, la divisa. Fin che no se ciarissi 'sta storia te son sospeso."],
      [tubo,   "TUBO",   "Vintido ani che fazo la guardia a 'sta zità. Per tegnir fora quei come mi."]
    ])
    if tubo
      pbMessage(_INTL("Tubo poza el fis'cio sula tavola, pian. Dopo el se gira e el va via. Argo, el suo can, resta un momento a vardar la gente... e scampa de un'altra parte."))
      passi(tubo, PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 3, *([PBMoveRoute::RIGHT] * 10), PBMoveRoute::OPACITY, 0)
      aspetta(tubo)
    end
    if argo
      GameData::Species.play_cry(:GROWLITHE) rescue nil
      passi(argo, PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 5, *([PBMoveRoute::DOWN] * 9), PBMoveRoute::OPACITY, 0)
      aspetta(argo)
    end
    ciacole([[ornella, "SIORA ORNELLA", "No xe andada come che dovessi. La pagina la ga ciolta lu, sì. Ma la Copa... no me quadra. Quela ombra picia col bastòn, chi iera?"]])
    $game_switches[SW_SOSPESO] = true
    $game_map.autoplay rescue nil
    return true
  end

  def self.scena_punta_molo
    tubo, = gente(:punta_molo)
    ciacole([
      [tubo, "TUBO", "Te son vignù a rider? Fa' pur. Gavevo preparà la multa per chi ridi, ma no go più el bloco."],
      [nil, nil, "In fondo al golfo se vedi le luci de Trieste. Tubo le varda."]
    ])
    if scene["difeso"]
      ciacole([[tubo, "TUBO", "Ti te me ga difeso, davanti a tuti. No me capita spesso. Anzi, mai."]])
    else
      ciacole([[tubo, "TUBO", "Te ga fato ben a no difenderme. Mi al tuo posto te gavessi fato la multa."]])
    end
    if scene["dubio"]
      ciacole([[tubo, "TUBO", "El primo giorno te me gavevi domandà: 'E ti dove te ieri?' Go dormì mal una setimana."]])
    end
    ciacole([
      [tubo, "TUBO", "La pagina, sì, la go strazada mi. Co go visto che ti te vignivi in Comun e che la Ornella tirava fora i registri, go ciapà paura."],
      [tubo, "TUBO", "Quela note son andà in Comun cola torcia. E là go sentì dei passi. Toc. Toc. Toc. Un bastòn."],
      [tubo, "TUBO", "La vetrina iera za verta. Una siora picia, tuta in nero, meteva la Copa in te una borsa dela spesa. La me ga vardà e la ga dito: 'Ti no te me ga visto, e mi no go visto ti.'"],
      [tubo, "TUBO", "E mi, el gran pulotto, son scampà. Go perso el capel in mar e la dignità in Comun."],
      [tubo, "TUBO", "La conosso quela vose. La conosso ben. Ma no me vien in mente..."],
      [tubo, "TUBO", "E desso go perso anca Argo. El mio can. In piazza el se ga spaventà ed el xe corso via. El ga de esser ai Giardinetti: ghe piasi l'erba alta."],
      [tubo, "TUBO", "Mi là no posso andar, la gente me varda. Te... te me lo zerchi ti? Per piazer."],
      [nil, nil, "Xe la prima volta che Tubo disi 'per piazer'."]
    ])
    return true
  end

  def self.scena_speta_argo
    dì("TUBO", _INTL("Argo xe ai Giardinetti, de sicuro: de picio el ghe andava drio ai Caterpie. Ciamilo pian, che el ga paura."))
    return false
  end

  def self.scena_argo
    can, = gente(:argo)
    GameData::Species.play_cry(:GROWLITHE) rescue nil
    pbMessage(_INTL("Un Growlithe tremante, sconto in te l'erba. Sul colar xe scrito: \"ARGO - Polizia Locale - Se perso, xe colpa mia. T.\""))
    pbMessage(_INTL("El te ringa contro, ma pian. El ga più paura che rabia. El vol veder se de ti se pol fidar."))
    return false if !pbConfirmMessage(_INTL("Te ghe fa veder che te son un bon alenador?"))
    setBattleRule("cannotRun")
    setBattleRule("disablePokeBalls")
    setBattleRule("single")
    return false if !WildBattle.start(:GROWLITHE, livel_max)
    pbExclaim(can) if can
    pbMessage(_INTL("Argo te nasa la man, el sofia, e el te metti la zata sula scarpa. Desso el te vien drio."))
    pbMessage(_INTL("Portilo a Tubo, in fondo a Punta Molo C. Colombo!"))
    return true
  end

  def self.scena_volo
    tubo, can = gente(:volo)
    if can
      can.moveto($game_player.x, $game_player.y)
      grafica(can, "Muia Growlithe", 6)
      # el va de l'altra parte de Tubo, no in te i tui pie
      camina(can, $game_player.x == 51 ? 49 : 51, 3, corri: true)
    end
    GameData::Species.play_cry(:GROWLITHE) rescue nil
    ciacole([
      [tubo, "TUBO", "ARGO! Bruta bestia! Vien qua! Vien qua de mi!"],
      [nil, nil, "Argo ghe salta adosso. Tubo casca per tera e el ridi. No te lo gavevi mai visto rider sul serio."],
      [tubo, "TUBO", "...No te ga visto niente. Me xe andada la sabia in te i oci. Sì, la sabia. Sul molo."],
      [tubo, "TUBO", "Scolta, {NOME}. Mi trovo quela siora col bastòn e te porto la Copa. No per la divisa. Per mi."],
      [tubo, "TUBO", "E questa iera del corpo dela Polizia, per i controli de l'alto. Mi go le vertigini, no la go mai doprada."]
    ])
    return false if !dai_ogeto(:HM02)
    dì("TUBO", _INTL("El Volo. Cussì co te servi una man te rivi svelto. Cioè, co ME servi una man."))
    return true
  end

  #-----------------------------------------------------------------------------
  # Sie bolli: le bande e el baul. Lota do contro do con Tubo de parte tua.
  #-----------------------------------------------------------------------------
  def self.scena_bande
    cinghio, henry, tubo, mula_c, mula_h = gente(:bande)
    # rivali: la squadra che no te ga scelto; i nostri varda
    rm, rf, nm, nf = squadra == "henry" ? [cinghio, mula_c, henry, mula_h] : [henry, mula_h, cinghio, mula_c]
    a = altra
    d = mia
    ciacole([
      [cinghio, "MULO DE CINGHIO", "Mola el baul! La siora ne ga pagà NOI per portarlo su!"],
      [henry,   "MULO DE HENRY",   "Busiaro! La ne ga pagà NOI! In bori vecii, de carta, ma pagà!"],
      [cinghio, "MULO DE CINGHIO", "E cossa te vol che sia drento, che lusi cussì de una sfessa?"],
      [rm, a[:mulo], "Ocio, el foresto! El xe del'altra squadra! Do contro un, dai!"]
    ])
    pbSEPlay("Exclaim") rescue nil
    pbMessage(_INTL("???: Fermi tuti! Poliz... cioè. Fermi e basta!"))
    riva(tubo, TUBO_GRAFICA, 16, 12, 16, 7) if tubo
    ciacole([
      [tubo, "TUBO", "No go più la divisa, ma go ancora un can. E un amigo. Cioè, un conossente. Un foresto come mi, insoma."],
      [tubo, "TUBO", "Do contro do, {NOME}. Ti a sinistra, mi a destra. E no sta dirghe a nissun che te go dà una man!"],
      [nm, d[:mulo], "Noi te fazemo el tifo! No podemo lotar: gavemo el certificato medico."],
      [nf, d[:mula], "Dai {NOME}! ...Intanto noi demo un'ociada al baul. Cussì, per sicureza."]
    ])
    return false if !pbConfirmMessage(_INTL("Te loti insieme a Tubo?"))
    return false if !lota_con_tubo
    ciacole([
      [rm,  a[:mulo], "Basta, basta! Tignìve el baul! Cioè... dove xe el baul?"],
      [nil, nil, "Intanto che lotavi, el baul xe sparì. Per tera resta una striscia de naftalina bianca, che va su verso Santa Lucia."],
      [nf,  d[:mula], "Mi no go visto niente. E no go un caciavide in scarsela."],
      [rf,  a[:mula], "Gnanca mi! ...Cossa te vardi? Xe la mia scarsela che lusi. Go el telefonin."],
      [cinghio, "MULO DE CINGHIO", "La siora ga dito 'portèmelo a Santa Lucia, prima dele oto'. Picia, col bastòn. La ne ga dado anca una caramela al rabarbaro."],
      [tubo, "TUBO", "Rabarbaro. ...Orpo. ORPO. Mi so chi xe."],
      [tubo, "TUBO", "No te lo digo. Se me sbaglio fazo una figura de... de foresto. Prima fa' el setimo bollo, dopo se vedemo in PIAZZA SANTA LUCIA."],
      [nm,  d[:mulo], "E noi scampemo, che el capo ne speta. Ciapa questa, dai, e no sta contar dele scarsele."]
    ])
    dai_ogeto(:HM04)
    dì("TUBO", _INTL("Forza. Bona per spostar i massi. O i bauli, a saverlo prima."))
    return true
  end

  # Tubo come compagno de lota: torna true se se vinci
  def self.lota_con_tubo
    max = livel_max
    amigo = NPCTrainer.new(TUBO_NOME, TUBO_TIPO)
    st = (TUBO_STARTER[$game_variables[VAR_STARTER]] || TUBO_STARTER[2])[2]
    [[:ARCANINE, 0], [:MAGNEZONE, -1], [st, 0]].each { |sp, l| amigo.party.push(fa_pokemon(sp, max + l, amigo)) }
    # do rivali: tuti e do dela squadra che no te ga scelto
    un  = NPCTrainer.new(_INTL(in_lota(altra[:mulo])), altra[:tipo_mulo])
    do_ = NPCTrainer.new(_INTL(in_lota(altra[:mula])), altra[:tipo_mulo])
    [[:PILOSWINE, 0], [:TAUROS, 1], [:GRUMPIG, 1]].each { |sp, l| un.party.push(fa_pokemon(sp, max + l, un)) }
    [[:SCRAFTY, 0], [:EXPLOUD, 1], [:TOXICROAK, 1]].each { |sp, l| do_.party.push(fa_pokemon(sp, max + l, do_)) }
    un.lose_text  = _INTL("El capo me copa...")
    do_.lose_text = _INTL("Mi vardavo el baul, no la lota!")
    prima = $PokemonGlobal.partner
    $PokemonGlobal.partner = [TUBO_TIPO, TUBO_NOME, amigo.id, amigo.party]
    begin
      setBattleRule("double")
      return TrainerBattle.start_core(un, do_) == 1
    ensure
      $PokemonGlobal.partner = prima
    end
  end

  #-----------------------------------------------------------------------------
  # Sete bolli: in Piazza S. Lucia (fin ala 2.55 iera ala basilica de Muggia Vecia)
  #-----------------------------------------------------------------------------
  def self.scena_basilica
    nona, tubo = gente(:basilica)
    pbMessage(_INTL("In mezo ala cale xe un baul verto, una candela e una siora picia, col bastòn. In man la ga la Copa."))
    ciacole([
      [nona, "NONA GIGIA", "Toc, toc, toc. Te go sentì rivar del Lungomare Venezia, mulo. Te cori come un caval."],
      [nona, "NONA GIGIA", "Sì, son stada mi. No sta far quela facia. Prima però fame veder se te meriti de saver perché."]
    ])
    return false if !pbConfirmMessage(_INTL("Te sfidi Nona Gigia?"))
    alenador = NPCTrainer.new(_INTL("Nona Gigia"), :ELITEFOUR_Agatha)
    [[:MISMAGIUS, 0], [:DUSCLOPS, 0], [:GENGAR, 1]].each { |sp, l| alenador.party.push(fa_pokemon(sp, livel_max + l, alenador)) }
    alenador.lose_text = _INTL("Ah, i giovini... E no gavemo gnanca impizà le luci del Castel!")
    return false if !TrainerBattle.start(alenador)
    riva(tubo, TUBO_GRAFICA, 4, 25, 7, 25) if tubo
    ciacole([
      [tubo, "TUBO", "Nona! Lo savevo! El rabarbaro!"],
      [nona, "NONA GIGIA", "Ciao, picio mio. Te son dimagrì."],
      [nil, nil, "Nona Gigia xe la NONA de Tubo."],
      [nona, "NONA GIGIA", "Nel '54 la Copa la gavemo comprada tuti insieme, un franco a testa. Iera de tuti. Mi gavevo diese ani e la tignivo su in mezo ala piazza."],
      [nona, "NONA GIGIA", "Po' xe nate le compagnie, e xe stà bel. Ma 'sto ano i se ga barufà per mezo punto. Mezo punto! E go pensà: se la Copa no xe più de tuti, che no la sia de nissun."],
      [nona, "NONA GIGIA", "La foto la go sepelida mi. Me fazeva mal vardarla."],
      [tubo, "TUBO", "E mi, nona? Perché no te me ga mai dito che lo savevi? De Trieste?"],
      [nona, "NONA GIGIA", "Savevo? Ghe iero, mona! Te son nato in ambulanza davanti al Burlo, e la prima roba che te ga visto xe el mio muso."],
      [nona, "NONA GIGIA", "E sa cossa? Mia mama iera de Capodistria. E el pare de Pochibori de Servola. A Muia semo tuti foresti, picio: qualchedun xe solo rivà prima."],
      [nil, nil, "Tubo no disi niente. El se sofia el naso cola maniga. \"Xe la bora\", el disi. No tira un fil de vento."],
      [tubo, "TUBO", "Speta. Ma le pietre dela Copa xe... una balina de vetro e un tapo de Campari?"],
      [nona, "NONA GIGIA", "Cossa?! Orpo! In te la piazza, co le do bande se barufava per el baul! I me le ga gratade soto el naso!"],
      [nona, "NONA GIGIA", "Speremo che i le dopri come fermacarte. Mia nona diseva che quele do, messe vizin al mar, sveia chi che dormi."],
      [nona, "NONA GIGIA", "La Copa la torna in piazza el giorno che le oto compagnie se senta a una tavola sola. {NOME}, ti te le ga conossude tute: portimele."],
      [tubo, "TUBO", "Ghe penso mi ale careghe. Ti pensa al otavo bollo."]
    ])
    $game_switches[SW_SOSPESO] = false
    if dai_ogeto(:SPELLTAG)
      dì("NONA GIGIA", _INTL("E questa xe per ti. I Super 4 speta al Castel... e una de quei quatro son mi. No te farò sconti!"))
    end
    return true
  end

  #-----------------------------------------------------------------------------
  # Oto bolli: la tavolada
  #-----------------------------------------------------------------------------
  def self.scena_tavolada
    nona, tubo, nives, marieta, nane, gigi, toni, licia, pina, sindaco, bepi = gente(:tavolada)
    ciacole([
      [bepi,    "BEPI",    "Eco el nostro! Dai, che la jota se sfreda!"],
      [nane,    "NANE",    "A mi la me piasi freda."],
      [marieta, "MARIETA", "Go tirà mi le luci. Se salta la corente, stavolta xe veramente colpa mia."],
      [toni,    "TONI",    "Pina, senti... per quel mezo punto. El caro vostro iera più bel. Eco, lo go dito. Desso dame el spritz."],
      [pina,    "PINA",    "...E la musica vostra iera meio dela nostra. Ma se te lo conti in giro te fazo far zento flessioni."],
      [gigi,    "GIGI",    "Uuuh, che comozion. I mandrioi pianzi."],
      [nives,   "NIVES",   "Mi te gavevo dà la colpa, {NOME}. El primo giorno, davanti a tuti. Scusime. Te go portà un fior."],
      [licia,   "LICIA",   "Le carte diseva 'un foresto li meterà insieme'. No go dito niente per no rovinar la sorpresa."],
      [nil, nil, "Nona Gigia se alza in pie sula carega e la poza la Copa in mezo ala tavola. Tuta la piazza tasi, e po' tuta la piazza canta."],
      [nona,    "NONA GIGIA", "De tuti. Per tuti. E el primo che disi 'mezo punto' lo bato col bastòn."],
      [sindaco, "SINDACO POCHIBORI", "Tubo... go fato stirar la divisa. L'ordinanza però xe lege, e mi una lege no la posso far finta che no la sia."],
      [sindaco, "SINDACO POCHIBORI", "La pol cavar solo un sindaco novo. E mi no go nissuna voia de perder, savè?"],
      [tubo,    "TUBO",    "Go fato anca mi i miei oto bolli, de scondon. Son foresto regolamentar! E i me ga ciolto in te i Super 4."],
      [tubo,    "TUBO",    "Al Castel no te farò la multa, {NOME}. Te farò veder chi che xe el meio foresto de Muia."],
      [nil, nil, "In fondo ala tavola CINGHIO e HENRY se dà la man. \"Pase! Niente più pietre!\" Drio la schena i tien tuti e do i dedi incrosai."],
      [nil, nil, "Una goza de piova casca su metà tavola. Su l'altra metà, sol. Nissun ghe bada: a Muia el tempo xe sempre stà cussì."],
      [nona,    "NONA GIGIA", "Magna, prima. Al Castel no se va cola panza svoda."]
    ])
    pbMEPlay("Pkmn healing") rescue nil
    $player.heal_party
    pbMessage(_INTL("Te magni jota, luganighe e do palacinche. I tui Pokémon anca. Tuti xe in piena forma!"))
    return true
  end

  #-----------------------------------------------------------------------------
  # La sagoma
  #-----------------------------------------------------------------------------
  def self.sagoma(ciave, righe)
    ombra, = gente(ciave)
    return true if !ombra
    pbExclaim(ombra)
    pbMessage(_INTL("Toc. Toc. Toc."))
    gira_zogador_verso(ombra)
    lontan = ($game_player.x <= ombra.x) ? PBMoveRoute::RIGHT : PBMoveRoute::LEFT
    passi(ombra, PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 4, lontan, lontan, PBMoveRoute::OPACITY, 160,
          lontan, lontan, PBMoveRoute::OPACITY, 80, lontan, PBMoveRoute::OPACITY, 0)
    aspetta(ombra)
    righe.each { |r| pbMessage(_INTL(r)) }
    return true
  end

  def self.scena_sagoma_1
    return sagoma(:sagoma_1, ["Una figura picia, tuta in nero, xe girada drio el canton. Co te rivi, no xe più nissun.",
                              "In aria resta un odor... de armadio vecio."])
  end

  def self.scena_sagoma_2
    return sagoma(:sagoma_2, ["Ancora ela! Vestida de nero, col bastòn. La te ga vardà. E la ga ridesto.",
                              "Per tera la ga lassà cascar una caramela al rabarbaro e un bilieto: \"Bravo. Camina, camina.\""])
  end

  def self.scena_sagoma_3
    return sagoma(:sagoma_3, ["La figura in nero stavolta ga soto el brazo una borsa dela spesa. Drento, qualcossa lusi come oro.",
                              "Te cori, ma la xe za sparida. Come fa una col bastòn a esser cussì svelta?!"])
  end

  #-----------------------------------------------------------------------------
  # Dei ian te manda dal prossimo capitolo
  #-----------------------------------------------------------------------------
  class << self
    alias muia_copa_fulvio fulvio unless method_defined?(:muia_copa_fulvio)
    def fulvio
      indizio = indizio_storia
      dì("DEI IAN", _INTL(indizio)) if indizio
      if !indizio && medaje >= 6 && scena_fata?(:volo) && !scena_fata?(:bande)
        dì("DEI IAN", _INTL("I me ga dito che Tubo gira in Via Roma col capuz, pien de Poké Ball. Fa' un giro là, che me par che el te zerca."))
      end
      if !indizio && medaje >= 1 && !$bag.has?(:HM01) && !sindaco_batù?
        dì("DEI IAN", _INTL("Ah, e nono Bortolo in Calle Bernardis zerca qualchedun che ghe trovi el falzeto. El xe disperà."))
      end
      muia_copa_fulvio
    end

    # Via Roma, 6 bolli: se Tubo xe sospeso no'l pol più far controli stradai
    alias muia_copa_imboscada_da_far imboscada_da_far unless method_defined?(:muia_copa_imboscada_da_far)
    def imboscada_da_far(map_id)
      dati = muia_copa_imboscada_da_far(map_id)
      return dati if !dati || dati[2] != 4 || !scena_fata?(:verita)
      return dati[0, 3] + [
        ["{NOME}! Speta! No go la divisa, no xe un controlo. Xe... xe una roba mia.",
         "Se son foresto, me toca far i bolli come ti. Go scominzià. De scondon, col capuz.",
         "E l'unico che posso doprar per alenarme sul serio te son ti. Daghe drento!"].map { |t| t.gsub("{NOME}", $player.name) },
        ["Te son forte, foresto. ...Mi gaverio de zercarme un'altra parola, me sa.",
         "Varda che in Piazza dela Repubblica xe un remitur. Mi vado avanti. No sta farme spetar!"]
      ]
    end
  end

  # Un colpo de telefono in più dopo ogni bollo: dove che xe el casin.
  # [bolli] => [capitolo che ga de esser za fato, chi, frase]
  TELEFONADE_COPA = {
    1 => [nil, "SIORA ORNELLA", "Xe la Ornella! Prima de tuto vien in PIAZZA MARCONI, subito. In Comun xe sucesso un disastro. No, no xe Pochibori. Pezo."],
    2 => [:copa_sparida, "PESCADOR", "Pronto? Me ga dà el numero la Ornella. Al MANDRACCHIO gavemo tirà su una roba. Vien a veder, e no sta dirghe a Tubo."],
    3 => [:baseto, "CAPO CANTIER", "Son el capo cantier de LARGO CADUTI. Qua xe un buso, una piera e do Machop in siopero. Te servi lavor?"],
    4 => [:foto, "MARINAIO", "Mulo, el Delfin Verde xe piantà al MOLO DEI BERSAGLIERI. Qualcossa lo tien soto. Qualcossa de grando."],
    5 => [:elica, "SIORA ORNELLA", "Go trovà la pagina del'Anagrafe. Vien in PIAZZA MARCONI. ...No xe quel che pensavo. Xe pezo."],
    6 => [:volo, "SIORA ORNELLA", "Tubo gira col capuz in VIA ROMA, i disi. E in PIAZZA DELA REPUBBLICA le bande se barufa per un baul."],
    7 => [:bande, "TUBO", "Son Tubo. Vien in PIAZZA SANTA LUCIA. Mi no go cuor de andar solo. Se te lo conti in giro nego tuto."],
    8 => [:basilica, "TUBO", "Prima del Castel passa in PIAZZA MARCONI. Go messo zo quarantaoto careghe. A MAN."]
  }

  class << self
    alias muia_copa_telefonada telefonada unless method_defined?(:muia_copa_telefonada)
    def telefonada
      nova = telefonada_da_far?
      muia_copa_telefonada
      prima, chi, frase = TELEFONADE_COPA[medaje]
      return if !nova || !frase || (prima && !scena_fata?(prima))
      pbWait(0.5)
      pbSEPlay("Battle recall") rescue nil
      pbMessage(_INTL("Drin drin! Ancora el telefonin!"))
      dì(chi, _INTL(frase))
      pbMessage(_INTL("Clic."))
      return if medaje != 7 || !squadra
      pbWait(0.5)
      pbSEPlay("Battle recall") rescue nil
      pbMessage(_INTL("Drin drin! E tre!"))
      dì(mia[:capo], _INTL("Pronto? Son mi. Tuto a posto! Cussì, volevo dirte che xe tuto a posto."))
      dì(mia[:capo], _INTL("NO STA VARDAR EL MAR! ...Ciao!"))
      pbMessage(_INTL("Clic."))
    end
  end
end
