#===============================================================================
# Muia Componenti: frasi in lota (Deluxe Battle Kit, "midbattle script")
#
# Durante la lota l'alenador torna sul schermo e disi la sua, in dialeto e
# fedel a quel che el ga dito prima dela lota:
# - Tubo: frasi diverse per ogni tapa (piazza, posto de bloco, Squero,
#   Castel, Via Roma, Super 4).
# - Super 4, Sindaco e capipalestra: quando i perdi el primo pokemon, quando
#   i manda l'ultimo e quando l'ultimo xe quasi KO. Tubo dei Super 4 e el
#   Sindaco in quel momento i se carica anca (+1 statistiche).
# - Alenadori de strada e dela palestra: o i torna con una frase quando i
#   manda l'ultimo pokemon, o i ciama un amigo che entra in lota (2 contro 1).
#
# Per cambiar una frase basta cambiar el testo qua soto. I triger del DBK:
#   "BattlerFainted_foe"   el primo pokemon del alenador va KO
#   "AfterLastSendOut_foe" el alenador manda l'ultimo pokemon
#   "LastTargetHPLow_foe"  l'ultimo pokemon xe soto 1/4 dei PS
#   "TargetHPHalf_foe"     un so pokemon xe soto la metà dei PS
#===============================================================================
module MuiaFrasi
  # ---------------------------------------------------------------------------
  # Tubo: [piazza, posto de bloco, Squero, Castel, Via Roma, Super 4]
  # ---------------------------------------------------------------------------
  TUBO = [
    { # 0 - piazza, el pokemon dela caserma
      "TargetHPHalf_foe" => ["Ciò! El mio pokemon dela caserma no se sgraffa mai!",
                             "...Quel xe un sgraffo de prima. Sicuro."],
      "LastTargetHPLow_foe" => "No sta montarte la testa, foresto! Xe solo fortuna del principiante!"
    },
    { # 1 - posto de bloco, Calle Puccini
      "BattlerFainted_foe" => "El timbro xe storto e anca la tua lota! Te fazo la multa doppia!",
      "AfterLastSendOut_foe" => "Senza Libreto no se passa! Gnanca morto. Gnanca vivo!",
      "LastTargetHPLow_foe" => "Speta, speta! Questo no xe regolamentar!"
    },
    { # 2 - Vecio Squero, el verbal
      "BattlerFainted_foe" => "Verbal! Te fazo el verbal anca per questo!",
      "AfterLastSendOut_foe" => "Marieta ga fato saltar la corente, ma ti no te fa saltar mi!",
      "LastTargetHPLow_foe" => "Chiamo i rinforzi! ...No, i xe tuti in ferie."
    },
    { # 3 - scale del Castel, el fantasma più tremendo
      "BattlerFainted_foe" => "Uuuh! Son el fantasma dela Polizia Locale! ...No te ga paura? Gnanca un fià?",
      "AfterLastSendOut_foe" => "Mia mama me ga dito: Tubo, no sta tornar casa coi pokemon sbregadi!",
      "LastTargetHPLow_foe" => "No xe finida qua, foresto! Documenti!"
    },
    { # 4 - Via Roma, controlo stradal
      "BattlerFainted_foe" => "Ecesso de velocità! Questo xe ecesso de velocità!",
      "AfterLastSendOut_foe" => "Te volevi passar sul mio corpo e su quel del mio can? Prima passa sul mio starter!",
      "LastTargetHPLow_foe" => "Ma come xe possibile?! Go fato anca el corso de agiornamento!"
    },
    { # 5 - Super 4, la setima lota
      "RoundStartCommand_1_foe" => "Setima lota, foresto. E la setima xe quela bona!",
      "BattlerFainted_foe" => "Ahia... Vara che mio cugin xe qua che varda!",
      "AfterLastSendOut_foe" => ["Sie volte te me ga batù...", "Ma qua, al Castel, comando mi! Dopo el sindaco. E dopo mia mama."],
      "LastTargetHPLow_foe" => {
        "speech" => "Polizia Locale de Muia: MAI arenderse! Daghe, {1}!",
        "battlerStats" => [:ATTACK, 1, :SPEED, 1]
      }
    }
  ]

  # ---------------------------------------------------------------------------
  # Super 4, Sindaco e capipalestra: chiave = nome del alenador
  # ---------------------------------------------------------------------------
  CAPI = {
    "Nerina dei Super 4" => {
      "BattlerFainted_foe" => "La marea va zo... ma la torna sempre su.",
      "AfterLastSendOut_foe" => "Senti l'odor del mar? Xe l'ultima onda, foresto!",
      "LastTargetHPLow_foe" => "El mar de Muja xe con mi! No el se ferma per un foresto!"
    },
    "Capitan Ugo dei Super 4" => {
      "BattlerFainted_foe" => "Un drago in meno... ma in mar ghe ne resta altri sete!",
      "AfterLastSendOut_foe" => "Tuti in coperta! Xe ora del'otavo drago!",
      "LastTargetHPLow_foe" => "Se se rompi l'albero, se navega a remi! Avanti tuta!"
    },
    "Nona Gigia dei Super 4" => {
      "BattlerFainted_foe" => "Ah, i fantasmi de oggi no xe più quei de una volta.",
      "AfterLastSendOut_foe" => "Go visto passar sete sindaci, mulo. Ti no te sarà l'otavo!",
      "LastTargetHPLow_foe" => "Ai mii tempi se perdeva con più dignità... ma mi no perdo!"
    },
    "el Sindaco Pochibori" => {
      "RoundStartCommand_1_foe" => "Muja la go fata mi: ogni cale, ogni cantier, ogni sagra!",
      "BattlerFainted_foe" => "Questo lo meto a bilancio come spesa straordinaria.",
      "AfterLastSendOut_foe" => "'Te pensi de esser meio de mi?' Desso vedemo!",
      "LastTargetHPLow_foe" => {
        "speech" => ["Un sindaco no se dimeti mai!", "Firmo un'ordinanza: el mio {1} no pol perder!"],
        "battlerStats" => [:SPECIAL_ATTACK, 1, :SPEED, 1]
      }
    },
    "Bepi" => {
      "BattlerFainted_foe" => "Bon, una rafica xe passada. Ma la bora vera deve ancora rivar!",
      "AfterLastSendOut_foe" => "Tegnite forte ale mure, foresto! Ultimo refolo!",
      "LastTargetHPLow_foe" => "Sie secoli de bora contro le mura... e mi no cedo per un foresto!"
    },
    "Nives" => {
      "BattlerFainted_foe" => "Le mie piantine! Le gavevo bagnade pena stamatina...",
      "AfterLastSendOut_foe" => "El fior più bel lo tegno sempre per ultimo.",
      "LastTargetHPLow_foe" => "Anca le rose ga le spine, mulo!"
    },
    "Marieta" => {
      "BattlerFainted_foe" => "Ostrega, xe saltà el salvavita!",
      "AfterLastSendOut_foe" => "Ultima carica! Trecento volt... anzi, quatrocento!",
      "LastTargetHPLow_foe" => "Speta che riarmo el contator!"
    },
    "Nane" => {
      "BattlerFainted_foe" => "Brr... se ga giazà anca el mio pokemon.",
      "AfterLastSendOut_foe" => "Desso te fazo sentir el brivido vero!",
      "LastTargetHPLow_foe" => "Fa più fredo qua che sul molo a genaio... ma no molo!"
    },
    "Gigi" => {
      "BattlerFainted_foe" => "Uno dei mii fantasmi xe tornà a dormir in Caliterna.",
      "AfterLastSendOut_foe" => "Tra i Mandrioi se ferma tuti... e desso te se fermi anca ti!",
      "LastTargetHPLow_foe" => "Sento la paura, foresto... la tua o la mia?"
    },
    "Toni" => {
      "BattlerFainted_foe" => "Ciò, me se ga studà la ciche!",
      "AfterLastSendOut_foe" => "Onge longhe e fogo drento! Ultimo spritz, foresto!",
      "LastTargetHPLow_foe" => "Qua se scota, mulo! Anca per mi..."
    },
    "Licia" => {
      "BattlerFainted_foe" => "Questo... lo gavevo previsto. Più o meno.",
      "AfterLastSendOut_foe" => "Zira, zira, come una trotola! Te gira za la testa?",
      "LastTargetHPLow_foe" => "Le carte diseva che vinzevo mi! ...Le gavevo lete al contrario?"
    },
    "Pina" => {
      "BattlerFainted_foe" => "Uno a zero per ti. Ma el Carneval dura tuta la note!",
      "AfterLastSendOut_foe" => "Bulli e Pupe ga vinto l'ultimo Carneval! No perdemo desso!",
      "LastTargetHPLow_foe" => "Pugni, calci e coriandoli! No te me buti zo cussì!"
    }
  }

  # ---------------------------------------------------------------------------
  # Alenadori de strada e dela palestra
  #   [:frase, testo]                          torna con una frase all'ultimo pokemon
  #   [:aiuto, ciamada, tipo, nome, [specie], frase de chi riva]
  #                                             ciama un amigo quando el so pokemon
  #                                             xe soto la metà dei PS (o all'ultimo)
  # Chiave: nome del alenador (quel dele liste in Muia Mondo, Muia Storia).
  # ---------------------------------------------------------------------------
  STRADA = {
    "Mulo Kevin" => [:aiuto, "FRADEEEL! Vien zo, che ghe xe el foresto!",
                     :YOUNGSTER, "Fradel de Kevin", [:POOCHYENA],
                     "Ciò, chi xe che rompi le scatole a mio fradel?"],
    "Mattia"     => [:frase, "Ultimo uccel in volo! Ocio ala testa, foresto!"],
    "Giulia"     => [:aiuto, "Sofia! Porta i tui uccei, che questo no se buta zo gnanca cola bora!",
                     :LASS, "Amica Sofia", [:STARLY],
                     "Rivo, rivo! Go perso el bus per colpa del vento."],
    "Nicolò"     => [:frase, "Speta che giro el sasso... gnente. Alora va' ti, ultima bestiola!"],
    "Elisa"      => [:aiuto, "DEBORAAA! El foresto no vol pagar el pedagio!",
                     :PICNICKER, "Cugina Debora", [:MEOWTH],
                     "Chi xe che no paga? Qua el pedagio se paga in lote, mulo!"],
    "Ivan"       => [:frase, "A Cul de Nave no se perdi mai in casa! ...Quasi mai."],
    "Luca"       => [:frase, "Duro come un sasso. Duro come la testa de Tubo!"],
    "Franco"     => [:aiuto, "Remigio! Lassa star el goto e vien a darme una man!",
                     :HIKER, "Compare Remigio", [:GRAVELER],
                     "Son qua, son qua! Ma dopo el goto me lo paghi ti."],
    "Stefano"    => [:frase, "Fià! Go ancora fià! ...Un fià meno de prima."],
    "Rico"       => [:aiuto, "PAPÀ! Porta el motorin grosso!",
                     :BIKER, "Rico Senior", [:KOFFING],
                     "Rombo rombo! Chi toca mio fio toca el mio motor!"],
    "Davide"     => [:frase, "Bon riscaldamento. Desso se fa sul serio!"],
    "Marinaio Dario" => [:aiuto, "Pierinooo! Molla el strazo e vien in coperta!",
                     :SAILOR, "Mozo Pierino", [:TENTACOOL],
                     "Agli ordini! ...Ma el yacht del paron chi lo lustra, desso?"],
    "Chiara"     => [:frase, "Ciapa questo, che scota più del sol de agosto sula colina!"],
    "Sara"       => [:frase, "Te go bagnà ben? Desso te concimo!"],
    "Tommaso"    => [:aiuto, "Loris! Porta el retin, che el foresto scampa!",
                     :BUGCATCHER, "Amigo Loris", [:BEEDRILL],
                     "Rivo! Go za el vaseto pronto per el foresto!"],
    "Escursionista Bruno" => [:frase, "Tre ore a piedi per perder? No, no e no!"],
    "Ornitologa Lia" => [:aiuto, "Lucio! Lassa el binocolo e vien qua!",
                     :BIRDKEEPER, "Ornitologo Lucio", [:HOOTHOOT],
                     "Ah, un esemplare raro de foresto! Lo segno sul quaderno."],
    "Bruno"      => [:frase, "Al Squero se riparava le barche... e mi desso riparo sta lota!"],
    "Pescador Gino" => [:aiuto, "BEPI! Porta la rete, che ga abocà uno grosso!",
                     :FISHERMAN, "Bepi Pescador", [:MAGIKARP],
                     "Gino, te me ga ciamà per un foresto? Go lassà la cana in acqua!"],
    "Ariana"     => [:frase, "Nodo fin a Trieste e torno! ...Dopo sta lota."],
    "Ondina"     => [:aiuto, "Spiriti del Castel, ve evoco! ...E anca ti, Ofelia.",
                     :CHANNELER, "Medium Ofelia", [:GASTLY],
                     "Uuuh... me ga ciamà i spiriti. E anca Ondina, col telefonin."],
    "Rico Senior" => [:frase, "Rombo rombo! Toni dela Ongia me ga dito de no molar!"],
    "Martina"    => [:frase, "Al Ricreatorio no se mola mai prima dela merenda!"],
    "Licia Jr."  => [:frase, "Le carte diseva 'mah'... e desso le disi 'ahia'!"],
    "Bepi Pescador" => [:aiuto, "GINO! Porta el secio, che qua se pesca grosso!",
                     :FISHERMAN, "Pescador Gino", [:HORSEA],
                     "Bepi, el gasolio dela barca dopo me lo paghi ti, eh!"],
    "Nino"       => [:frase, "Novantanove... cento! Flessioni finide: desso te bato!"],
    "BIRDKEEPER:Nino" => [:frase, "La bora gira! Ultimo refolo, foresto!"],
    "SWIMMER_M:Bruno" => [:frase, "Bagno a genaio, lota a dicembre: no go paura de gnente!"],
    "Capo del rion" => [:aiuto, "Muli del rion! Tuti qua!",
                     :ROCKER, "Mulo del rion", [:ZIGZAGOON],
                     "Semo qua, capo! Santa Lucia no se toca!"],
    # --- Palestra Pacco (do per compagnia) ---
    "Stefi"      => [:frase, "A centoventi all'ora! ...Va ben, novanta."],
    "Lalla"      => [:frase, "Ocio ale aiuole, che questo xe l'ultimo fior!"],
    "Gina"       => [:frase, "Ultimo profumo... respira fondo, foresto!"],
    "Fulvia"     => [:frase, "Trecento volt? Quatrocento! Tuto quel che go!"],
    "Neve"       => [:frase, "Me se giaza tuto, ma no la voia de bater un foresto!"],
    "Siora Rosa" => [:frase, "I mandrioi disi che... speta, che li scolto mejo."],
    "Morgana"    => [:frase, "Uuuuh! Ultimo spavento!"],
    "Max"        => [:frase, "Tuta maneta! Ultimo pokemon in fiama!"],
    "Gelindo"    => [:frase, "La pignata bogi! Ocio che scota!"],
    "Ezio"       => [:frase, "Go previsto anca questo... credo."],
    "Sibilla"    => [:frase, "Zira la trotola! Zira ancora!"],
    "Bortolo"    => [:frase, "Atenti! Ultimo assalto!"],
    "Tina"       => [:frase, "Pina me varda! No posso perder!"]
  }

  # Se do alenadori ga lo stesso nome (Nino, Bruno), "TIPO:Nome" vinci sul nome.

  #-----------------------------------------------------------------------------
  def self.script_per(battle)
    return nil if !battle.trainerBattle?
    return nil if battle.respond_to?(:muia_lota_online?) && battle.muia_lota_online?
    tr = battle.opponent&.first
    return nil if !tr
    if tr.respond_to?(:muia_tubo) && !tr.muia_tubo.nil?
      return TUBO[[tr.muia_tubo, TUBO.length - 1].min]
    end
    nome = tr.name.to_s
    return CAPI[nome] if CAPI[nome]
    dati = STRADA["#{tr.trainer_type}:#{nome}"] || STRADA[nome]
    return nil if !dati
    case dati[0]
    when :frase
      return { "AfterLastSendOut_foe" => dati[1] }
    when :aiuto
      # ciama quando el so pokemon xe soto la metà; se el va KO de colpo,
      # ciama quando el manda l'ultimo. Una volta sola per lota.
      aiuto = { "muiaAiuto" => dati[1..5] }
      return { "TargetHPHalf_foe" => aiuto, "AfterLastSendOut_foe" => aiuto }
    end
    return nil
  end

  # L'amigo che riva: un pokemon, 2 livei soto el più forte del zogador
  def self.fa_amigo(tipo, nome, specie)
    tipo = :YOUNGSTER if !GameData::TrainerType.exists?(tipo)
    amigo = NPCTrainer.new(nome, tipo)
    livel = [MuiaStoria.livel_max - 2, 2].max
    specie.each do |sp|
      next if !GameData::Species.exists?(sp)
      amigo.party.push(MuiaStoria.fa_pokemon(sp, livel, amigo))
    end
    amigo.lose_text = "..."
    return amigo
  end
end

#===============================================================================
# Tubo: el numero dela lota resta scrito sul alenador
#===============================================================================
class NPCTrainer
  attr_accessor :muia_tubo
end

module MuiaStoria
  class << self
    alias muia_frasi_alenador_tubo alenador_tubo unless method_defined?(:muia_frasi_alenador_tubo)
    def alenador_tubo(n)
      tr = muia_frasi_alenador_tubo(n)
      tr.muia_tubo = n if tr.respond_to?(:muia_tubo=)
      return tr
    end
  end
end

#===============================================================================
# Ogni lota con alenador: se no ghe xe za un midbattle script, ghe meto el nostro
#===============================================================================
module BattleCreationHelperMethods
  module_function

  BattleCreationHelperMethods.singleton_class.alias_method :muia_frasi_prepare_battle, :prepare_battle
  def prepare_battle(battle)
    BattleCreationHelperMethods.muia_frasi_prepare_battle(battle)
    begin
      if battle.midbattleScript.nil?
        script = MuiaFrasi.script_per(battle)
        battle.midbattleScript = script.clone if script
      end
    rescue StandardError
      # una frase che no va no deve mai bloccar la lota
    end
  end
end

#===============================================================================
# "muiaAiuto": l'alenador ciama un amigo che entra in lota
# (come pbAddNewTrainer del plugin SOS, ma con un alenador fato al volo)
#===============================================================================
class Battle
  def muia_zonta_alenador(trainer)
    return nil if !trainerBattle? || !trainer || trainer.party.empty?
    idxTrainer = -1
    3.times do |i|
      sideCounts = pbAbleTeamCounts(1)[i]
      next if sideCounts && sideCounts > 0
      idxTrainer = i
      break
    end
    return nil if idxTrainer < 0
    caller = @battlers[1] || @battlers[3] || @battlers[5]
    idxBattler = pbFindNewBattlerIndex(caller, [])
    return nil if idxBattler < 0
    @items[idxTrainer] = trainer.items if @items
    pokemon = trainer.party[0]
    fullUpdate = @battlers[idxBattler].nil?
    pbInitializeNewBattler([idxBattler, pokemon], [idxTrainer, trainer], fullUpdate)
    @scene.pbTrainerJoin([[idxBattler, pokemon]], idxTrainer)
    pbCalculatePriority(true)
    pbOnBattlerEnteringBattle([idxBattler])
    @battlers[idxBattler].pbCheckForm
    pbSetSeen(@battlers[idxBattler])
    return idxBattler
  end
end

MidbattleHandlers.add(:midbattle_triggers, "muiaAiuto",
  proc { |battle, idxBattler, idxTarget, params|
    next if battle.decision > 0
    next if battle.instance_variable_get(:@muia_aiuto_fatto)
    ciamada, tipo, nome, specie, frase = params
    battler = battle.battlers[idxBattler]
    next if !battler || battler.fainted?
    battle.instance_variable_set(:@muia_aiuto_fatto, true)
    MidbattleHandlers.trigger(:midbattle_triggers, "speech", battle, idxBattler, idxTarget, ciamada)
    battle.scene.pbForceEndSpeech
    amigo = MuiaFrasi.fa_amigo(tipo, nome, specie)
    idx = battle.muia_zonta_alenador(amigo)
    if idx.nil?
      PBDebug.log("     'muiaAiuto': nissun posto per #{nome}")
      next
    end
    PBDebug.log("     'muiaAiuto': #{nome} entra in lota (#{idx})")
    # Man 7 dic: coi alenadori la lota deve esser giusta, 2 contro 2
    begin
      mio = battle.muia_zonta_mio
      PBDebug.log("     'muiaAiuto': anca el zogador manda fora el secondo (#{mio})") if mio
    rescue StandardError => e
      PBDebug.log("     'muiaAiuto': secondo pokemon del zogador no: #{e.message}")
    end
    if frase
      MidbattleHandlers.trigger(:midbattle_triggers, "speech", battle, idx, idxTarget, frase)
      battle.scene.pbForceEndSpeech
    end
  }
)

#===============================================================================
# Quando riva l'amigo del alenador, anca el zogador manda fora el so secondo
# Pokémon (se el ga un altro in forma): la lota deventa 2 contro 2.
# Coi selvadeghi (SOS) resta 1 contro 2 o 3, come prima.
#===============================================================================
class Battle
  def muia_zonta_mio
    return nil if !trainerBattle? || pbSideSize(0) != 1
    return nil if !@player || @player.length != 1
    party = pbParty(0)
    idxParty = nil
    party.each_with_index do |pkmn, i|
      next if !pkmn || !pkmn.able? || pkmn.egg?
      next if pbFindBattler(i, 0)
      idxParty = i
      break
    end
    return nil if idxParty.nil?
    pkmn = party[idxParty]
    @sideSizes[0] = 2
    pbCreateBattler(2, pkmn, idxParty)
    @battleAI.create_new_ai_battler(2) if @battleAI.respond_to?(:create_new_ai_battler)
    @battlers[2].lastRoundMoved = @turnCount
    @scene.muia_zonta_mio(2) if @scene.respond_to?(:muia_zonta_mio)
    pbSendOut([[2, pkmn]])
    pbCalculatePriority(true)
    pbOnBattlerEnteringBattle([2])
    @battlers[2].pbCheckForm
    return 2
  end
end

class Battle::Scene
  def muia_zonta_mio(idx)
    pbPrepNewBattler(idx)
    @battle.allSameSideBattlers(idx).each do |b|
      next if b.index == idx
      @sprites["pokemon_#{b.index}"]&.pbSetPosition
      @sprites["shadow_#{b.index}"]&.pbSetPosition
      @sprites["dataBox_#{b.index}"].visible = true if @sprites["dataBox_#{b.index}"] && !b.fainted?
    end
  end
end
