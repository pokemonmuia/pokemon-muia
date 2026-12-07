#===============================================================================
# Muia Componenti - Megaevoluzioni dei alenadori
#
# Prima de ogni lota con alenador (no online), el Pokémon più forte che pol
# megaevolverse ciol in man la so megapietra e l'alenador el Megacerchio:
# - Tubo, capipalestra, Super 4 e sindaco: se el Pokémon xe almeno a livel 30
#   (LIVEL_CAPI);
# - tuti i altri (strada e palestra): almeno a livel 35 (LIVEL_ALTRI).
# Una megaevoluzion sola par alenador (regola del zogo). Gli amighi ciamai in
# lota (muiaAiuto) no megaevolvi.
# Par far megaevolver circa la metà dei alenadori de strada, a qualchedun ghe
# zontemo un Pokémon che ghe sta ben (ZONTE).
# Dopo la megaevoluzion l'alenador disi una frase (FRASI), se el so script no
# ghe ne ga za una.
#===============================================================================
module MuiaMegaAlen
  LIVEL_CAPI  = 30
  LIVEL_ALTRI = 35
  CAPI_TIPI   = /^(LEADER_|ELITEFOUR_|CHAMPION$|TUBO$)/

  # Alenadori de strada (Muia Mondo) con un Pokémon in più: nome => specie
  ZONTE = {
    "Ivan"           => :HOUNDOUR,   # campegiador coi cani del buio
    "Stefano"        => :RIOLU,      # cintura nera
    "Rico"           => :ARON,       # motociclista de fero
    "Marinaio Dario" => :CARVANHA,   # marinaio coi pessi cativi
    "Luca"           => :LARVITAR    # campegiador dei sassi
  }

  FRASE_TUBO = "Polizia Locale, modalità MEGA! Desso te fazo la multa sul serio!"
  FRASI = {
    "Nerina dei Super 4"      => "El mar de Muja se alza... e anca el mio Pokémon!",
    "Capitan Ugo dei Super 4" => "L'otavo drago xe questo, mulo! Tuti a bordo!",
    "Nona Gigia dei Super 4"  => "Hihihi... gnanca i sete sindaci gaveva visto 'sta roba.",
    "el Sindaco Pochibori"    => "Un sindaco ga sempre un asso nela manega. Ecolo!",
    "Gigi"                    => "Dal Castel vien fora i spiriti... e i se megaevolvi!",
    "Toni"                    => "Altro che spritz: questo sì che xe fogo!",
    "Licia"                   => "Le carte lo diseva: megaevoluzion. No te podevi scampar!",
    "Pina"                    => "Bulli e Pupe, forza! Megaevoluzion e cento flessioni!"
  }
  FRASI_GENERICHE = [
    "Varda qua che roba! No te se l'aspetavi, eh?",
    "La megapietra la go trovada in giro par Muja. Desso te la fazo provar!",
    "Megaevoluzion! Adesso se ridi meno, mulo.",
    "Gnanca a la sagra de San Giovanni se vedi una roba cussì!"
  ]

  module_function

  # Megapietra che va ben par 'sto Pokémon (nil se no ghe ne xe)
  def pietra_per(pkmn)
    return nil if !pkmn || pkmn.egg? || pkmn.shadowPokemon?
    GameData::Species.each do |d|
      next if d.species != pkmn.species || !d.mega_stone || d.unmega_form != pkmn.form
      return d.mega_stone if GameData::Item.exists?(d.mega_stone)
    end
    return nil
  end

  def capo?(tr)
    return true if tr.respond_to?(:muia_tubo) && !tr.muia_tubo.nil?
    return tr.trainer_type.to_s.match?(CAPI_TIPI)
  end

  # Dà megapietra e Megacerchio. Torna true se l'alenador megaevolverà.
  def prepara(tr)
    return false if !tr || !tr.respond_to?(:party)
    minimo = capo?(tr) ? LIVEL_CAPI : LIVEL_ALTRI
    scelto = nil
    pietra = nil
    tr.party.each do |pkmn|
      p = pietra_per(pkmn)
      next if !p || pkmn.level < minimo
      next if scelto && scelto.level >= pkmn.level
      scelto = pkmn
      pietra = p
    end
    return false if !scelto
    scelto.item = pietra
    tr.items.push(:MEGARING) if tr.items && !tr.items.include?(:MEGARING)
    return true
  end

  def frase(tr)
    return FRASE_TUBO if tr.respond_to?(:muia_tubo) && !tr.muia_tubo.nil?
    return FRASI[tr.name.to_s] || FRASI_GENERICHE[tr.name.to_s.sum % FRASI_GENERICHE.length]
  end

  def prepara_lota(battle)
    return if !battle.trainerBattle?
    return if battle.respond_to?(:muia_lota_online?) && battle.muia_lota_online?
    (battle.opponent || []).each_with_index do |tr, i|
      next if !prepara(tr)
      next if i > 0   # la frase solo par el primo alenador
      script = battle.midbattleScript
      script = {} if !script.is_a?(Hash)
      script = script.clone
      script["AfterMegaEvolution_foe"] ||= frase(tr)
      battle.midbattleScript = script
    end
  end

  # Pokémon in più par qualche alenador de strada
  def zonta_squadre
    return if !defined?(MuiaMondo::ALENADORI)
    MuiaMondo::ALENADORI.each do |dati|
      sp = ZONTE[dati[5]]
      next if !sp || !dati[6].is_a?(Array) || dati[6].include?(sp)
      dati[6].push(sp) if GameData::Species.exists?(sp)
    end
  end
end

module BattleCreationHelperMethods
  module_function

  BattleCreationHelperMethods.singleton_class.alias_method :muia_mega_prepare_battle, :prepare_battle
  def prepare_battle(battle)
    BattleCreationHelperMethods.muia_mega_prepare_battle(battle)
    begin
      MuiaMegaAlen.prepara_lota(battle)
    rescue StandardError
      # se qualcossa no va, la lota parti istesso senza mega
    end
  end
end

EventHandlers.add(:on_game_map_setup, :muia_mega_squadre,
  proc { |*_args|
    begin
      MuiaMegaAlen.zonta_squadre
    rescue StandardError
    end
  }
)
