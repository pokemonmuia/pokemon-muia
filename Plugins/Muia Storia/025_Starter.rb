#===============================================================================
# Muia - Storia: IV del starter (1.97)
#
# El starter (Froakie, Torchic o Chikorita dal tavolo del Sindaco) ga IV
# casuali come nei zoghi veri, ma mai bruti: ogni IV xe tra IV_MINIMO e 31.
# La natura resta casual come sempre, e le statistiche vien fora da IV e
# natura. La prima lota con Tubo NO toca gnente del starter.
#
# Per i salvataggi de prima, la conversion in Muia Aggiornamenti (1.97) alza
# solo i IV del starter che xe soto IV_MINIMO (i altri resta come i xe).
#===============================================================================
module MuiaStoria
  IV_MINIMO = 10
  SPECIE_STARTER = [
    :FROAKIE, :FROGADIER, :GRENINJA,
    :TORCHIC, :COMBUSKEN, :BLAZIKEN,
    :CHIKORITA, :BAYLEEF, :MEGANIUM
  ]

  def self.iv_casual
    return IV_MINIMO + rand(Pokemon::IV_STAT_LIMIT - IV_MINIMO + 1)
  end

  # IV novi casuali per un starter apena nato
  def self.iv_starter_novi(pk)
    GameData::Stat.each_main { |s| pk.iv[s.id] = iv_casual }
    pk.calc_stats
    pk.hp = pk.totalhp
  end

  # Alza solo i IV massa bassi (salvataggi vecchi). Torna true se ga cambià.
  def self.sistema_iv_starter(pk)
    return false if !pk || pk.egg? || !SPECIE_STARTER.include?(pk.species)
    cambia = false
    GameData::Stat.each_main do |s|
      next if pk.iv[s.id].to_i >= IV_MINIMO
      pk.iv[s.id] = iv_casual
      cambia = true
    end
    return false if !cambia
    ps_prima = (pk.totalhp > 0) ? pk.hp.to_f / pk.totalhp : 1.0
    pk.calc_stats
    pk.hp = (pk.totalhp * ps_prima).round.clamp((pk.hp > 0) ? 1 : 0, pk.totalhp)
    return true
  end

  # El starter: el primo Pokémon ciapà nel Comun (mapa 4) dal zogador
  def self.starter_del_zogador?(pk, player)
    return false if !pk || pk.egg? || !SPECIE_STARTER.include?(pk.species)
    return false if pk.respond_to?(:obtain_map) && pk.obtain_map && pk.obtain_map != 4
    return false if pk.owner && player && pk.owner.id != player.id
    return true
  end
end

# El tavolo del Sindaco fa pbAddPokemon(:TORCHIC, 5) e dopo el meti la var 7:
# se la squadra xe voda e la var 7 xe ancora 0, questo xe el starter.
alias muia_starter_pbAddPokemon pbAddPokemon unless defined?(muia_starter_pbAddPokemon)
def pbAddPokemon(pkmn, level = 1, see_form = true)
  if $player && $player.party.empty? && $game_variables &&
     $game_variables[MuiaStoria::VAR_STARTER].to_i == 0
    begin
      pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon) && GameData::Species.exists?(pkmn)
      MuiaStoria.iv_starter_novi(pkmn) if pkmn.is_a?(Pokemon) && MuiaStoria::SPECIE_STARTER.include?(pkmn.species)
    rescue StandardError
      # se qualcossa no va, el starter resta come Essentials lo fa
    end
  end
  return muia_starter_pbAddPokemon(pkmn, level, see_form)
end
