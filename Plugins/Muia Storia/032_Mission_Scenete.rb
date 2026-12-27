#===============================================================================
# Muia - Storia: mission per le MN e scenete facoltative
#
# Le MN no le se compra più e nissun le regala: se le guadagna.
#   Tajo (1 bollo)          el falzeto de nono Bortolo   (qua)
#   Spacaroccia (3 bolli)   i Machop in siopero          (031_Copa, :foto)
#   Surf (4 bolli)          la bestia soto el Delfin     (031_Copa, :elica)
#   Volo (5 bolli)          Argo, el can de Tubo         (031_Copa, :argo/:volo)
#   Forza (6 bolli)         le bande e el baul           (031_Copa, :bande)
# Chi che ga za comprà una MN prima dela 2.30 se la tien.
#
# Scenete: gente in giro che no servi per andar avanti. Se ghe parla e basta.
#===============================================================================
module MuiaStoria
  SCENE[:falzeto] = {
    sw: 118, mapa: 96, bolli: 1, se: proc { MuiaStoria.scene["bortolo"] == "zerca" },
    gente: [[1755, 4, 17, "Muia Meowth", 2]]
  }
  SCENE[:parcheggio] = {
    sw: 119, mapa: 82, bolli: 1,
    gente: [[1760, 32, 12, "NPC 28", 6], [1761, 34, 12, "NPC 17", 4], [1762, 31, 11, "NPC 13", 6], [1763, 33, 13, "NPC 05", 8]]
  }
  SCENE[:cocal] = {
    sw: 120, mapa: 48, bolli: 2,
    gente: [[1770, 11, 40, "NPC 11", 2], [1771, 9, 41, "NPC 22", 6], [1772, 12, 41, "NPC 03", 4]]
  }
  SCENE[:clanfe] = {
    sw: 121, mapa: 81, bolli: 3,
    gente: [[1780, 25, 5, "trainer_SAILOR", 2], [1781, 23, 7, "trainer_SWIMMER_M", 6], [1782, 25, 7, "trainer_TUBER_M", 8],
            [1783, 27, 7, "trainer_SWIMMER_F", 4], [1784, 22, 5, "NPC 07", 6], [1785, 28, 5, "NPC 19", 4]]
  }
  SCENE[:osmiza] = {
    sw: 122, mapa: 98, bolli: 4,
    gente: [[1790, 13, 8, "trainer_GENTLEMAN", 2], [1791, 14, 7, "NPC 17", 2], [1792, 13, 6, "NPC 26", 2]]
  }

  def self.zonta_mission(_map_id, _map); end   # posto per robe che no xe scene

  #-----------------------------------------------------------------------------
  # El falzeto de nono Bortolo (Tajo)
  #-----------------------------------------------------------------------------
  class << self
    alias muia_mission_parla_casa parla_casa unless method_defined?(:muia_mission_parla_casa)
    def parla_casa(ciave, i)
      return muia_mission_parla_casa(ciave, i) if ciave != :cale_bortolo
      nono = pbMapInterpreter&.get_self
      gira_verso_zogador(nono) if nono
      bortolo
    end

    # Le MN no xe più in vendita nei bar
    alias muia_mission_nova_offerta_mt nova_offerta_mt unless method_defined?(:muia_mission_nova_offerta_mt)
    def nova_offerta_mt
      30.times do
        offerta = muia_mission_nova_offerta_mt
        return offerta if !offerta || !GameData::Item.get(offerta[0]).is_HM?
      end
      return nil
    end

    alias muia_mission_vendi_mt vendi_mt unless method_defined?(:muia_mission_vendi_mt)
    def vendi_mt(banco)
      vecia = dati_bar[banco]
      dati_bar[banco] = nil if vecia && GameData::Item.get(vecia[0]).is_HM?
      muia_mission_vendi_mt(banco)
    end
  end

  def self.bortolo
    if $bag.has?(:HM01)
      dì("NONO BORTOLO", _INTL("Taia, taia! Ma lassime star le rose, eh. Quele le go piantade co iera ancora la Jugoslavia."))
      return
    end
    dì("NONO BORTOLO", _INTL("Son el nono Bortolo, giardinier de Muia de co Tito iera ancora in fasse."))
    if medaje < 1
      dì("NONO BORTOLO", _INTL("Quei alberi che sbara le cali? Mi so come tirarli zo. Ma te lo insegno co te ga almeno un bollo."))
      return
    end
    case scene["bortolo"]
    when "trovà"
      dì("NONO BORTOLO", _INTL("El mio falzeto! E el xe anca neto! Quel bruto gataz lo doprava per farse le onge, vero?"))
      dì("NONO BORTOLO", _INTL("Te son un mulo de parola. Alora te insegno el mestier."))
      return if !dai_ogeto(:HM01)
      scene["bortolo"] = "fato"
      dì("NONO BORTOLO", _INTL("El Tajo. Un colpo seco, e l'albero vien zo. E no sta taiar quei del Comun, che Pochibori fa un'ordinanza."))
    when "zerca"
      dì("NONO BORTOLO", _INTL("Alora, 'sto falzeto? El Meowth xe scampà ai Giardinetti. El ghe piasi el campo de zogo, el se sconde là vizin."))
    else
      dì("NONO BORTOLO", _INTL("Ma ogi no te insegno niente a nissun! Un Meowth me ga fregà el falzeto. El falzeto de mio nono!"))
      dì("NONO BORTOLO", _INTL("El lusi, e quel gataz co vedi una roba che lusi perdi la testa. El xe corso via verso i Giardinetti."))
      return if !pbConfirmMessage(_INTL("Te ghe trovi el falzeto a nono Bortolo?"))
      scene["bortolo"] = "zerca"
      aggiorna
      dì("NONO BORTOLO", _INTL("Bravo! E ocio ale onge, che quel no scherza."))
    end
  end

  def self.scena_falzeto
    GameData::Species.play_cry(:MEOWTH) rescue nil
    pbMessage(_INTL("Un Meowth se specia in te un falzeto grando el dopio de lu. Co el te vedi, el lo strenzi forte e el sofia!"))
    setBattleRule("single")
    return false if !WildBattle.start(:MEOWTH, [livel_max - 1, 5].max)
    return false if $game_variables[1] == 3   # te son scampà
    pbMEPlay("Key item get") rescue nil
    pbMessage(_INTL("{1} ga trovà el FALZETO DE NONO BORTOLO!", $player.name))
    pbMessage(_INTL("Desso portighelo a casa, in Calle Bernardis."))
    scene["bortolo"] = "trovà"
    return true
  end

  #-----------------------------------------------------------------------------
  # El parchegio (piazal de Caliterna)
  #-----------------------------------------------------------------------------
  def self.scena_parcheggio
    siora, vecio, omo, mulo = gente(:parcheggio)
    ciacole([
      [omo,   "OMO",   "Ssst, foresto, varda che bel. Xe l'ultimo parchegio libero de Muia. I xe rivai insieme do ore fa."],
      [siora, "SIORA COL MACHINON", "Go messo la freccia PRIMA MI!"],
      [vecio, "VECIO COL'APE", "Mi parchegio qua del 1971! Xe el mio posto! Go anca piantà un geranio!"],
      [mulo,  "MULO",  "Go ciamà la pizza. Chi xe de fora che decidi ti, foresto: ti no te conossi nissun."]
    ])
    sc = pbMessage(_INTL("A chi ghe tocca el parchegio?"),
                   [_INTL("Ala siora"), _INTL("Al vecio"), _INTL("A nissun: ve bato tuti")], 0)
    nome, tipo, squadra, chi =
      case sc
      when 0 then ["Vecio col'Ape", :GAMBLER, [[:TORKOAL, 0], [:SLOWPOKE, 0]], vecio]
      when 1 then ["Siora col machinon", :LADY, [[:PERSIAN, 0], [:DELCATTY, 0]], siora]
      else        ["Siora col machinon", :LADY, [[:PERSIAN, 0], [:TORKOAL, 0]], siora]
      end
    ciacole([[chi, nome.upcase, "COSSA?! Ah no, mulo! Questa no la mando zo! Desso te fazo veder mi!"]])
    alenador = NPCTrainer.new(_INTL(nome), tipo)
    squadra.each { |sp, l| alenador.party.push(fa_pokemon(sp, livel_max + l - 1, alenador)) }
    alenador.lose_text = _INTL("Go perso. E intanto me xe scadù anca el disco orario!")
    return false if !TrainerBattle.start(alenador)
    ciacole([
      [nil, nil, "Intanto che lotavi xe rivada una machina con targa de Trieste. La ga parchegià. La siora drento ve saluda cola man."],
      [omo,   "OMO", "No... no ghe credo. Do ore! DO ORE!"],
      [vecio, "VECIO COL'APE", "Siora... ghe ofro un spritz?"],
      [siora, "SIORA COL MACHINON", "Ma sì, dai. Ma guido mi."],
      [mulo,  "MULO", "Meio de una telenovela. Tien, foresto, me iera restà in scarsela."]
    ])
    pbReceiveItem(:NUGGET)
    return true
  end

  #-----------------------------------------------------------------------------
  # El cocal ladro de panini (molo)
  #-----------------------------------------------------------------------------
  def self.scena_cocal
    siora, mula, vecio = gente(:cocal)
    ciacole([
      [siora, "SIORA", "El mio panin! Persuto coto in crosta e cren! Un cocal me lo ga ciolto de man!"],
      [mula,  "MULA",  "El primo iera el mio. Col calamaro frito. Go ancora la foto."],
      [vecio, "VECIO", "Xe sempre lui. Noi lo ciamemo 'el Finanzier', perché el ciol tuto e nol disi grazie."],
      [siora, "SIORA", "Eco che el torna! Foresto, fa' qualcossa! EL TE GA PUNTÀ LA SACOCIA!"]
    ])
    GameData::Species.play_cry(:PELIPPER) rescue nil
    setBattleRule("single")
    return false if !WildBattle.start(:PELIPPER, livel_max + 1)
    return false if $game_variables[1] == 3
    ciacole([
      [nil, nil, "Dal beco del Finanzier casca fora de tuto: tre panini, un ociale, una ciave de casa e un toco de presnitz."],
      [vecio, "VECIO", "El mio ociale! Xe del 1998!"],
      [siora, "SIORA", "Te son un santo. Ciapa, questi no xe rosigai. Quasi."]
    ])
    pbReceiveItem(:LEFTOVERS)
    return true
  end

  #-----------------------------------------------------------------------------
  # La gara de clanfe (Caliterna): te fa el giudice
  #-----------------------------------------------------------------------------
  def self.scena_clanfe
    capo, primo, picio, mula, siora, sior = gente(:clanfe)
    ciacole([
      [capo,  "CAPO DELA CLANFA", "Siori e siore! Gara de CLANFE! Se se buta in aqua piegai come un ganzo, e vinzi chi che fa più spruz!"],
      [sior,  "SIOR",  "Manca el giudice. Quel de prima el xe ancora bagnà e el xe andà casa ofeso."],
      [capo,  "CAPO DELA CLANFA", "El foresto! Lui no xe cugin de nissun! Senteve, giudice, in prima fila!"],
      [primo, "BRUNO", "Varda e impara. Clanfa classica!"]
    ])
    pbSEPlay("Player jump") rescue nil
    pbMessage(_INTL("SPLASH! Un spruz alto do metri. Una siora in ultima fila verzi l'ombrela."))
    ciacole([[mula, "ARIANNA", "Clanfa col giro. Ocio ale scarpe."]])
    pbSEPlay("Player jump") rescue nil
    pbMessage(_INTL("SPLAAASH! Un giro, do giri, e un spruz che riva fin al bar."))
    ciacole([[picio, "PICIO MAURO, 8 ANI", "Mi... mi no la go mai fata. Fazo quel che posso."]])
    pbSEPlay("Player jump") rescue nil
    pbMessage(_INTL("...Plic."))
    pbWait(0.8)
    pbMessage(_INTL("SPLAAAAAAASH!!! De soto el picio salta fora un Wailmer! Tuta Caliterna xe fradicia. Anca el Castel, un poco."))
    sc = pbMessage(_INTL("Giudice, chi ga vinto?"), [_INTL("Bruno"), _INTL("Arianna"), _INTL("El picio Mauro")], 2)
    if sc == 2
      ciacole([
        [picio, "PICIO MAURO, 8 ANI", "GO VINTO?! MAMA! MAMA! GO VINTO!"],
        [mula,  "ARIANNA", "Giusto cussì. Co un Wailmer no se barufa."],
        [capo,  "CAPO DELA CLANFA", "Bravo giudice, te ga cuor. Ciapa, xe el premio dela giuria."]
      ])
      pbReceiveItem(:MYSTICWATER)
    else
      ciacole([
        [siora, "SIORA", "Ma come?! E el picio?! E el WAILMER?!"],
        [capo,  "CAPO DELA CLANFA", "El giudice ga parlà. Mona, ma el ga parlà. Ciapa el premio e scampa, prima che i te buti in aqua."]
      ])
    end
    pbReceiveItem(:DIVEBALL, 5)
    return true
  end

  #-----------------------------------------------------------------------------
  # El quiz del'osmiza (San Giovanni): tre domande in triestin
  #-----------------------------------------------------------------------------
  QUIZ_OSMIZA = [
    ["Te entri in bar e te ordini un 'capo in b'. Cossa te porta?",
     ["Un macchiato in bicer", "Un capuzin grando", "Un capitan"], 0],
    ["Cossa xe un 'refolo'?",
     ["Un dolze de Pasqua", "Un colpo de bora", "Un pesse picio"], 1],
    ["Mia mama me disi che in cusina xe pien de 'strafanici'. Cossa go in cusina?",
     ["Pomi in strudel", "Parenti", "Robe vecie che no servi"], 2],
    ["Te vedi una frasca picada fora de una casa in Carso. Cossa vol dir?",
     ["Che l'osmiza xe verta", "Che xe cascà un albero", "Che xe Nadal"], 0],
    ["El spritz de 'na volta, quel vero de Trieste: cossa xe drento?",
     ["Vin bianco e aqua", "Bira e gasosa", "Late e menta"], 0],
    ["Un mulo te disi 'viva l'A. e po' bon'. Come el sta?",
     ["El xe rabià", "Ghe va ben tuto, no'l se fa problemi", "El ga perso la coriera"], 1]
  ]

  def self.scena_osmiza
    oste, vecio, siora = gente(:osmiza)
    ciacole([
      [vecio, "VECIO", "...e mi ghe go dito: 'Bortolo, quel no xe el tuo caval!' AHAHAH!"],
      [siora, "SIORA", "Xe la quinta volta che el la conta. Ogi."],
      [oste,  "OSTE",  "Un novo! Sentite! Chi che vien de fora fa la prova: tre domande. Se te le indovini tute, ofro mi."]
    ])
    return false if !pbConfirmMessage(_INTL("Te fa la prova del'osmiza?"))
    giuste = 0
    QUIZ_OSMIZA.sample(3).each_with_index do |(domanda, risposte, giusta), i|
      sc = pbMessage(_INTL("OSTE: Domanda {1}. {2}", i + 1, _INTL(domanda)), risposte.map { |t| _INTL(t) }, -1)
      if sc == giusta
        giuste += 1
        dì("VECIO", _INTL(["Orpo!", "El la sa!", "Giusto, mulo!"][i]))
      else
        dì("SIORA", _INTL("Eh no, cocolo. Iera \"{1}\".", _INTL(risposte[giusta])))
      end
    end
    if giuste < 3
      dì("OSTE", _INTL("{1} su tre. No xe mal per un foresto, ma no basta. Va' a far un giro, scolta la gente, e torna!", giuste))
      return false
    end
    dì("OSTE", _INTL("TRE SU TRE! Muli, un bicer per {1}! De ogi qua te ga el tuo posto fisso, quel soto el fico.", $player.name))
    pbReceiveItem(:RARECANDY, 2)
    dì("VECIO", _INTL("Sentite, sentite! Te la go za contada quela de Bortolo e del caval?"))
    return true
  end
end
