#===============================================================================
# Muia - Storia: pokemon selvadeghi dela 1a-4a generazion
#
# Nel'erba (e in acqua) oltre ai pokemon dele tabele de PBS/encounters.txt
# pol saltar fora qualunque pokemon dela 1a ala 4a generazion:
#   - PROB_RANDOM per cento dele volte la specie vien cambiada a caso
#     (i pokemon più dificili da ciapar xe anca più rari: se dopra el
#     "catch rate" dela specie come peso)
#   - 1 volta su 5000 salta fora un leggendario o un mitico
# I livei li decidi "Muia Livelli Selvatici" (vizin al to più forte); se el
# livel xe alto la specie vien za evoluda.
#===============================================================================
module MuiaStoria
  PROB_RANDOM      = 35     # per cento
  PROB_LEGGENDARIO = 5000   # 1 su ...

  # Tute le specie dela 1a ala 4a generazion (servi anca perché la version
  # web tegni la grafica de tute, comprese le evoluzioni)
  GEN1_4 = [
    :BULBASAUR, :IVYSAUR, :VENUSAUR, :CHARMANDER, :CHARMELEON, :CHARIZARD, :SQUIRTLE, :WARTORTLE,
    :BLASTOISE, :CATERPIE, :METAPOD, :BUTTERFREE, :WEEDLE, :KAKUNA, :BEEDRILL, :PIDGEY,
    :PIDGEOTTO, :PIDGEOT, :RATTATA, :RATICATE, :SPEAROW, :FEAROW, :EKANS, :ARBOK,
    :PIKACHU, :RAICHU, :SANDSHREW, :SANDSLASH, :NIDORANfE, :NIDORINA, :NIDOQUEEN, :NIDORANmA,
    :NIDORINO, :NIDOKING, :CLEFAIRY, :CLEFABLE, :VULPIX, :NINETALES, :JIGGLYPUFF, :WIGGLYTUFF,
    :ZUBAT, :GOLBAT, :ODDISH, :GLOOM, :VILEPLUME, :PARAS, :PARASECT, :VENONAT,
    :VENOMOTH, :DIGLETT, :DUGTRIO, :MEOWTH, :PERSIAN, :PSYDUCK, :GOLDUCK, :MANKEY,
    :PRIMEAPE, :GROWLITHE, :ARCANINE, :POLIWAG, :POLIWHIRL, :POLIWRATH, :ABRA, :KADABRA,
    :ALAKAZAM, :MACHOP, :MACHOKE, :MACHAMP, :BELLSPROUT, :WEEPINBELL, :VICTREEBEL, :TENTACOOL,
    :TENTACRUEL, :GEODUDE, :GRAVELER, :GOLEM, :PONYTA, :RAPIDASH, :SLOWPOKE, :SLOWBRO,
    :MAGNEMITE, :MAGNETON, :FARFETCHD, :DODUO, :DODRIO, :SEEL, :DEWGONG, :GRIMER,
    :MUK, :SHELLDER, :CLOYSTER, :GASTLY, :HAUNTER, :GENGAR, :ONIX, :DROWZEE,
    :HYPNO, :KRABBY, :KINGLER, :VOLTORB, :ELECTRODE, :EXEGGCUTE, :EXEGGUTOR, :CUBONE,
    :MAROWAK, :HITMONLEE, :HITMONCHAN, :LICKITUNG, :KOFFING, :WEEZING, :RHYHORN, :RHYDON,
    :CHANSEY, :TANGELA, :KANGASKHAN, :HORSEA, :SEADRA, :GOLDEEN, :SEAKING, :STARYU,
    :STARMIE, :MRMIME, :SCYTHER, :JYNX, :ELECTABUZZ, :MAGMAR, :PINSIR, :TAUROS,
    :MAGIKARP, :GYARADOS, :LAPRAS, :DITTO, :EEVEE, :VAPOREON, :JOLTEON, :FLAREON,
    :PORYGON, :OMANYTE, :OMASTAR, :KABUTO, :KABUTOPS, :AERODACTYL, :SNORLAX, :ARTICUNO,
    :ZAPDOS, :MOLTRES, :DRATINI, :DRAGONAIR, :DRAGONITE, :MEWTWO, :MEW, :CHIKORITA,
    :BAYLEEF, :MEGANIUM, :CYNDAQUIL, :QUILAVA, :TYPHLOSION, :TOTODILE, :CROCONAW, :FERALIGATR,
    :SENTRET, :FURRET, :HOOTHOOT, :NOCTOWL, :LEDYBA, :LEDIAN, :SPINARAK, :ARIADOS,
    :CROBAT, :CHINCHOU, :LANTURN, :PICHU, :CLEFFA, :IGGLYBUFF, :TOGEPI, :TOGETIC,
    :NATU, :XATU, :MAREEP, :FLAAFFY, :AMPHAROS, :BELLOSSOM, :MARILL, :AZUMARILL,
    :SUDOWOODO, :POLITOED, :HOPPIP, :SKIPLOOM, :JUMPLUFF, :AIPOM, :SUNKERN, :SUNFLORA,
    :YANMA, :WOOPER, :QUAGSIRE, :ESPEON, :UMBREON, :MURKROW, :SLOWKING, :MISDREAVUS,
    :UNOWN, :WOBBUFFET, :GIRAFARIG, :PINECO, :FORRETRESS, :DUNSPARCE, :GLIGAR, :STEELIX,
    :SNUBBULL, :GRANBULL, :QWILFISH, :SCIZOR, :SHUCKLE, :HERACROSS, :SNEASEL, :TEDDIURSA,
    :URSARING, :SLUGMA, :MAGCARGO, :SWINUB, :PILOSWINE, :CORSOLA, :REMORAID, :OCTILLERY,
    :DELIBIRD, :MANTINE, :SKARMORY, :HOUNDOUR, :HOUNDOOM, :KINGDRA, :PHANPY, :DONPHAN,
    :PORYGON2, :STANTLER, :SMEARGLE, :TYROGUE, :HITMONTOP, :SMOOCHUM, :ELEKID, :MAGBY,
    :MILTANK, :BLISSEY, :RAIKOU, :ENTEI, :SUICUNE, :LARVITAR, :PUPITAR, :TYRANITAR,
    :LUGIA, :HOOH, :CELEBI, :TREECKO, :GROVYLE, :SCEPTILE, :TORCHIC, :COMBUSKEN,
    :BLAZIKEN, :MUDKIP, :MARSHTOMP, :SWAMPERT, :POOCHYENA, :MIGHTYENA, :ZIGZAGOON, :LINOONE,
    :WURMPLE, :SILCOON, :BEAUTIFLY, :CASCOON, :DUSTOX, :LOTAD, :LOMBRE, :LUDICOLO,
    :SEEDOT, :NUZLEAF, :SHIFTRY, :TAILLOW, :SWELLOW, :WINGULL, :PELIPPER, :RALTS,
    :KIRLIA, :GARDEVOIR, :SURSKIT, :MASQUERAIN, :SHROOMISH, :BRELOOM, :SLAKOTH, :VIGOROTH,
    :SLAKING, :NINCADA, :NINJASK, :SHEDINJA, :WHISMUR, :LOUDRED, :EXPLOUD, :MAKUHITA,
    :HARIYAMA, :AZURILL, :NOSEPASS, :SKITTY, :DELCATTY, :SABLEYE, :MAWILE, :ARON,
    :LAIRON, :AGGRON, :MEDITITE, :MEDICHAM, :ELECTRIKE, :MANECTRIC, :PLUSLE, :MINUN,
    :VOLBEAT, :ILLUMISE, :ROSELIA, :GULPIN, :SWALOT, :CARVANHA, :SHARPEDO, :WAILMER,
    :WAILORD, :NUMEL, :CAMERUPT, :TORKOAL, :SPOINK, :GRUMPIG, :SPINDA, :TRAPINCH,
    :VIBRAVA, :FLYGON, :CACNEA, :CACTURNE, :SWABLU, :ALTARIA, :ZANGOOSE, :SEVIPER,
    :LUNATONE, :SOLROCK, :BARBOACH, :WHISCASH, :CORPHISH, :CRAWDAUNT, :BALTOY, :CLAYDOL,
    :LILEEP, :CRADILY, :ANORITH, :ARMALDO, :FEEBAS, :MILOTIC, :CASTFORM, :KECLEON,
    :SHUPPET, :BANETTE, :DUSKULL, :DUSCLOPS, :TROPIUS, :CHIMECHO, :ABSOL, :WYNAUT,
    :SNORUNT, :GLALIE, :SPHEAL, :SEALEO, :WALREIN, :CLAMPERL, :HUNTAIL, :GOREBYSS,
    :RELICANTH, :LUVDISC, :BAGON, :SHELGON, :SALAMENCE, :BELDUM, :METANG, :METAGROSS,
    :REGIROCK, :REGICE, :REGISTEEL, :LATIAS, :LATIOS, :KYOGRE, :GROUDON, :RAYQUAZA,
    :JIRACHI, :DEOXYS, :TURTWIG, :GROTLE, :TORTERRA, :CHIMCHAR, :MONFERNO, :INFERNAPE,
    :PIPLUP, :PRINPLUP, :EMPOLEON, :STARLY, :STARAVIA, :STARAPTOR, :BIDOOF, :BIBAREL,
    :KRICKETOT, :KRICKETUNE, :SHINX, :LUXIO, :LUXRAY, :BUDEW, :ROSERADE, :CRANIDOS,
    :RAMPARDOS, :SHIELDON, :BASTIODON, :BURMY, :WORMADAM, :MOTHIM, :COMBEE, :VESPIQUEN,
    :PACHIRISU, :BUIZEL, :FLOATZEL, :CHERUBI, :CHERRIM, :SHELLOS, :GASTRODON, :AMBIPOM,
    :DRIFLOON, :DRIFBLIM, :BUNEARY, :LOPUNNY, :MISMAGIUS, :HONCHKROW, :GLAMEOW, :PURUGLY,
    :CHINGLING, :STUNKY, :SKUNTANK, :BRONZOR, :BRONZONG, :BONSLY, :MIMEJR, :HAPPINY,
    :CHATOT, :SPIRITOMB, :GIBLE, :GABITE, :GARCHOMP, :MUNCHLAX, :RIOLU, :LUCARIO,
    :HIPPOPOTAS, :HIPPOWDON, :SKORUPI, :DRAPION, :CROAGUNK, :TOXICROAK, :CARNIVINE, :FINNEON,
    :LUMINEON, :MANTYKE, :SNOVER, :ABOMASNOW, :WEAVILE, :MAGNEZONE, :LICKILICKY, :RHYPERIOR,
    :TANGROWTH, :ELECTIVIRE, :MAGMORTAR, :TOGEKISS, :YANMEGA, :LEAFEON, :GLACEON, :GLISCOR,
    :MAMOSWINE, :PORYGONZ, :GALLADE, :PROBOPASS, :DUSKNOIR, :FROSLASS, :ROTOM, :UXIE,
    :MESPRIT, :AZELF, :DIALGA, :PALKIA, :HEATRAN, :REGIGIGAS, :GIRATINA, :CRESSELIA,
    :PHIONE, :MANAPHY, :DARKRAI, :SHAYMIN, :ARCEUS
  ]
  # Forme de base che pol saltar fora nel'erba (no acqua)
  SELVADEGHI_TERA = [
    :BULBASAUR, :CHARMANDER, :CATERPIE, :WEEDLE, :PIDGEY, :RATTATA, :SPEAROW, :EKANS,
    :SANDSHREW, :NIDORANfE, :NIDORANmA, :VULPIX, :ZUBAT, :ODDISH, :PARAS, :VENONAT,
    :DIGLETT, :MEOWTH, :MANKEY, :GROWLITHE, :ABRA, :MACHOP, :BELLSPROUT, :GEODUDE,
    :PONYTA, :MAGNEMITE, :FARFETCHD, :DODUO, :GRIMER, :GASTLY, :ONIX, :DROWZEE,
    :VOLTORB, :EXEGGCUTE, :CUBONE, :LICKITUNG, :KOFFING, :RHYHORN, :TANGELA, :KANGASKHAN,
    :SCYTHER, :PINSIR, :TAUROS, :DITTO, :EEVEE, :PORYGON, :AERODACTYL, :DRATINI,
    :CHIKORITA, :CYNDAQUIL, :SENTRET, :HOOTHOOT, :LEDYBA, :SPINARAK, :PICHU, :CLEFFA,
    :IGGLYBUFF, :TOGEPI, :NATU, :MAREEP, :HOPPIP, :AIPOM, :SUNKERN, :YANMA,
    :MURKROW, :MISDREAVUS, :UNOWN, :GIRAFARIG, :PINECO, :DUNSPARCE, :GLIGAR, :SNUBBULL,
    :SHUCKLE, :HERACROSS, :SNEASEL, :TEDDIURSA, :SLUGMA, :SWINUB, :DELIBIRD, :SKARMORY,
    :HOUNDOUR, :PHANPY, :STANTLER, :SMEARGLE, :TYROGUE, :SMOOCHUM, :ELEKID, :MAGBY,
    :MILTANK, :LARVITAR, :TREECKO, :TORCHIC, :POOCHYENA, :ZIGZAGOON, :WURMPLE, :SEEDOT,
    :TAILLOW, :RALTS, :SHROOMISH, :SLAKOTH, :NINCADA, :WHISMUR, :MAKUHITA, :AZURILL,
    :NOSEPASS, :SKITTY, :SABLEYE, :MAWILE, :ARON, :MEDITITE, :ELECTRIKE, :PLUSLE,
    :MINUN, :VOLBEAT, :ILLUMISE, :GULPIN, :NUMEL, :TORKOAL, :SPOINK, :SPINDA,
    :TRAPINCH, :CACNEA, :SWABLU, :ZANGOOSE, :SEVIPER, :LUNATONE, :SOLROCK, :BALTOY,
    :LILEEP, :ANORITH, :CASTFORM, :KECLEON, :SHUPPET, :DUSKULL, :TROPIUS, :ABSOL,
    :WYNAUT, :SNORUNT, :BAGON, :BELDUM, :TURTWIG, :CHIMCHAR, :STARLY, :BIDOOF,
    :KRICKETOT, :SHINX, :BUDEW, :CRANIDOS, :SHIELDON, :BURMY, :COMBEE, :PACHIRISU,
    :CHERUBI, :DRIFLOON, :BUNEARY, :GLAMEOW, :CHINGLING, :STUNKY, :BRONZOR, :BONSLY,
    :MIMEJR, :HAPPINY, :CHATOT, :SPIRITOMB, :GIBLE, :MUNCHLAX, :RIOLU, :HIPPOPOTAS,
    :SKORUPI, :CROAGUNK, :CARNIVINE, :SNOVER, :ROTOM
  ]
  # Forme de base de tipo Acqua (surf e pesca)
  SELVADEGHI_ACQUA = [
    :SQUIRTLE, :PSYDUCK, :POLIWAG, :TENTACOOL, :SLOWPOKE, :SEEL, :SHELLDER, :KRABBY,
    :HORSEA, :GOLDEEN, :STARYU, :MAGIKARP, :LAPRAS, :OMANYTE, :KABUTO, :TOTODILE,
    :CHINCHOU, :WOOPER, :QWILFISH, :CORSOLA, :REMORAID, :MUDKIP, :LOTAD, :WINGULL,
    :SURSKIT, :CARVANHA, :WAILMER, :BARBOACH, :CORPHISH, :FEEBAS, :SPHEAL, :CLAMPERL,
    :RELICANTH, :LUVDISC, :PIPLUP, :BUIZEL, :SHELLOS, :FINNEON, :MANTYKE
  ]
  # 1.84: coi ami se ciapa solo pessi e bestie de mar (no uceli come Wingull,
  # no Pokémon de tipo Volante, no quei che sta fora del'acqua)
  SELVADEGHI_PESCA = [
    :POLIWAG, :TENTACOOL, :SHELLDER, :KRABBY, :HORSEA, :GOLDEEN, :STARYU, :MAGIKARP,
    :OMANYTE, :KABUTO, :CHINCHOU, :QWILFISH, :CORSOLA, :REMORAID, :CARVANHA, :WAILMER,
    :BARBOACH, :CORPHISH, :FEEBAS, :CLAMPERL, :RELICANTH, :LUVDISC, :SHELLOS, :FINNEON
  ]
  # Leggendari e mitici (1 su 5000)
  LEGGENDARI_SELVADEGHI = [
    :ARTICUNO, :ZAPDOS, :MOLTRES, :MEWTWO, :MEW, :RAIKOU, :ENTEI, :SUICUNE,
    :LUGIA, :HOOH, :CELEBI, :REGIROCK, :REGICE, :REGISTEEL, :LATIAS, :LATIOS,
    :KYOGRE, :GROUDON, :RAYQUAZA, :JIRACHI, :DEOXYS, :UXIE, :MESPRIT, :AZELF,
    :DIALGA, :PALKIA, :HEATRAN, :REGIGIGAS, :GIRATINA, :CRESSELIA, :PHIONE, :MANAPHY,
    :DARKRAI, :SHAYMIN, :ARCEUS
  ]
  #-----------------------------------------------------------------------------
  # 1.85: ogni zona ga i so Pokémon "foresti". Prima el 35% dele volte saltava
  # fora uno a caso de TUTI; desso el vien dala lista dela zona, fata coi
  # tipi che ghe sta ben (al mar uceli e bestie de spiagia, in centro quei de
  # cità, nel verde erba e insetti, al castel fantasmi e sassi...).
  # Nel'erba resta 65 su 100 quei dela tabela dela mapa (PBS/encounters.txt).
  # De note se zonta Spetro e Buio. Le mape no nominade dopra tuta la lista.
  #-----------------------------------------------------------------------------
  TEMI_ZONA = {
    :mar     => [:FLYING, :GROUND],                          # uceli, sabia, sassi
    :zentro  => [:NORMAL, :DARK, :ELECTRIC],                 # cani, gati, ratti, lampioni
    :verde   => [:GRASS, :BUG, :FAIRY],                      # fiori, insetti, fate
    :storico => [:GHOST, :ROCK, :STEEL, :DRAGON, :FIGHTING], # fantasmi e muri vecii
    # isole dele palestre: solo el tipo dela compagnia
    :erba    => [:GRASS], :lampo => [:ELECTRIC], :giazo => [:ICE], :spetri => [:GHOST],
    :fogo    => [:FIRE], :psico => [:PSYCHIC], :lota => [:FIGHTING]
  }
  TEMI_NOTE = [:GHOST, :DARK]
  # Quei de tipo Veleno no entra in nissun tema: ogni zona ga i sui
  ZONTA_ZONA = {
    :zentro  => [:KOFFING, :GRIMER, :GULPIN],       # fumo e scovaze
    :verde   => [:NIDORANfE, :NIDORANmA, :EKANS],    # parchi e colina
    :storico => [:SEVIPER]                           # soto i sassi del Castel
  }
  ZONE = {
    # al mar
    79 => :mar, 81 => :mar, 83 => :mar, 87 => :mar, 128 => :mar,
    # piaze e vie del centro
    42 => :zentro, 85 => :zentro, 86 => :zentro, 89 => :zentro, 91 => :zentro,
    92 => :zentro, 93 => :zentro, 97 => :zentro, 106 => :zentro, 110 => :zentro,
    132 => :zentro,
    # parchi, giardini e la colina
    95 => :verde, 96 => :verde, 98 => :verde, 99 => :verde, 101 => :verde,
    103 => :verde, 104 => :verde, 105 => :verde, 107 => :verde, 108 => :verde,
    109 => :verde, 130 => :verde,
    # Castel e Muia Vecia
    131 => :storico, 129 => :storico,
    # Isole dele palestre
    135 => :erba, 136 => :lampo, 137 => :giazo, 138 => :spetri, 139 => :fogo, 140 => :psico, 141 => :lota
  }

  # Lista dei foresti par 'sta mapa e 'sto tipo de incontro
  def self.foresti(map_id, enc_type)
    tipo = enc_type.to_s
    return SELVADEGHI_ACQUA if tipo.start_with?("Water")
    return SELVADEGHI_PESCA if tipo.end_with?("Rod")
    tema = ZONE[map_id]
    return SELVADEGHI_TERA if !tema
    tipi = TEMI_ZONA[tema]
    isola = MuiaIsole.isola(map_id)   # su le isole anca de note solo el suo tipo
    tipi += TEMI_NOTE if tipo.include?("Night") && !isola
    @foresti_cache ||= {}
    chiave = [tema, tipo.include?("Night")]
    @foresti_cache[chiave] ||= SELVADEGHI_TERA.select do |sp|
      d = GameData::Species.try_get(sp)
      d && !(d.types & tipi).empty?
    end | (ZONTA_ZONA[tema] || [])
    return @foresti_cache[chiave]
  end

  def self.pesca_pesada(lista)
    pesi = lista.map { |sp| d = GameData::Species.try_get(sp); d ? [d.catch_rate, 3].max : 0 }
    tot = pesi.sum
    return nil if tot <= 0
    r = rand(tot)
    lista.each_with_index do |sp, i|
      r -= pesi[i]
      return sp if r < 0
    end
    return lista.last
  end

  # Come specie_per_livel, ma per i selvadeghi: tra più evoluzioni ne vien una a
  # caso (Eevee, Tyrogue, Wurmple...) e a volte el resta indrio, cussì se pol
  # trovar tuti i 493. Solo specie fin ala 4a generazion.
  RESTA_INDRIO = 25   # su 100, per ogni evoluzion

  def self.specie_selvadega(specie, livel)
    sp = specie
    5.times do
      evo = evoluzioni_pronte(sp, livel).select { |s| GEN1_4.include?(s) }
      break if evo.empty? || rand(100) < RESTA_INDRIO
      sp = evo.sample
    end
    return sp
  end

  def self.selvadego_acqua?(specie)
    d = GameData::Species.try_get(specie)
    return d && d.types.include?(:WATER)
  end

  def self.cambia_selvadego(encounter)
    return if !encounter || !encounter[0]
    # Coi ami la rarità dipendi dal'amo (018_Pesca.rb)
    if defined?(MuiaPesca) && (amo = MuiaPesca.canna)
      MuiaPesca.pesca(encounter, amo)
      return
    end
    livel = encounter[1] || 5
    if rand(PROB_LEGGENDARIO) == 0
      sp = LEGGENDARI_SELVADEGHI.select { |s| GameData::Species.exists?(s) }.sample
      if sp
        encounter[0] = sp
        encounter[1] = [livel + 5, GameData::GrowthRate.max_level].min
        return
      end
    end
    return if rand(100) >= PROB_RANDOM
    tipo_inc = $game_temp&.encounter_type
    lista = if tipo_inc
              foresti($game_map&.map_id, tipo_inc)
            else
              selvadego_acqua?(encounter[0]) ? SELVADEGHI_ACQUA : SELVADEGHI_TERA
            end
    sp = pesca_pesada(lista.select { |s| GameData::Species.exists?(s) })
    return if !sp
    encounter[0] = specie_selvadega(sp, livel)
  end
end

EventHandlers.add(:on_wild_species_chosen, :muia_selvadeghi_random,
  proc { |encounter|
    next if $game_map&.metadata&.has_flag?("LivelliFissi")
    MuiaStoria.cambia_selvadego(encounter)
  }
)
