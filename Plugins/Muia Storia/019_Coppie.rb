#===============================================================================
# Muia - Coppie e branchi nel'erba (1.77)
#
# Dopo la prima cattura E dopo aver ciolto el Libreto dela Siora Ornella
# (trama >= 6), nel'erba:
#   - PROB_COPIA su 100 incontri xe una COPIA (lota dopia, do Pokémon a caso
#     dala tabela, come sempre)
#   - PROB_BRANCO su 100 xe un BRANCO de 3 Pokémon uguali (lota tripla).
#     De più de 3 no se pol: Essentials ga al massimo 3 Pokémon par parte.
# Serve almeno 2 Pokémon in forma in squadra (con 2 el branco xe un 2 contro 3).
# I livei xe quei de sempre (Muia Livelli Selvatici).
# Come nei zoghi veri, la Poké Ball se pol tirar solo quando ghe ne resta uno.
# No vale in acqua, coi ami, nel Safari, né se el zogo vol una lota singola.
#===============================================================================
module MuiaCoppie
  PROB_COPIA  = 25
  PROB_BRANCO = 4
  TRAMA_LIBRETO = 6

  module_function

  def prima_cattura?
    return true if $PokemonGlobal&.muia_prima_cattura
    return ($stats && $stats.caught_pokemon_count >= 2)   # starter + uno
  rescue StandardError
    return false
  end

  def ativo?(encounter_type)
    return false if !encounter_type || !$player
    return false if $game_temp.force_single_battle || pbInSafari? || $PokemonGlobal.partner
    return false if $player.able_pokemon_count < 2
    return false if ($game_variables[MuiaStoria::VAR_TRAMA] || 0) < TRAMA_LIBRETO
    tipo = GameData::EncounterType.try_get(encounter_type)
    return false if !tipo || tipo.type != :land
    return prima_cattura?
  end

  # :singola, :copia o :branco
  def sielta(encounter_type)
    return :singola if !ativo?(encounter_type)
    r = rand(100)
    return :branco if r < PROB_BRANCO
    return :copia if r < PROB_BRANCO + PROB_COPIA
    return :singola
  end

  def livel(base)
    nuovo = MuiaLivelliSelvatici.livello if defined?(MuiaLivelliSelvatici)
    return nuovo || base
  end
end

class PokemonGlobalMetadata
  attr_accessor :muia_prima_cattura
end

module Battle::CatchAndStoreMixin
  alias muia_coppie_pbStorePokemon pbStorePokemon unless method_defined?(:muia_coppie_pbStorePokemon)

  def pbStorePokemon(pkmn)
    $PokemonGlobal.muia_prima_cattura = true if $PokemonGlobal
    muia_coppie_pbStorePokemon(pkmn)
  end
end

# Copia de quela de Essentials 21.1, con le copie e i branchi
def pbBattleOnStepTaken(repel_active)
  return if $player.able_pokemon_count == 0
  return if !$PokemonEncounters.encounter_possible_here?
  encounter_type = $PokemonEncounters.encounter_type
  return if !encounter_type
  return if !$PokemonEncounters.encounter_triggered?(encounter_type, repel_active)
  $game_temp.encounter_type = encounter_type
  encounter = $PokemonEncounters.choose_wild_pokemon(encounter_type)
  EventHandlers.trigger(:on_wild_species_chosen, encounter)
  if $PokemonEncounters.allow_encounter?(encounter, repel_active)
    tipo = (MuiaCoppie.sielta(encounter_type) rescue :singola)
    if tipo == :branco
      altri = Array.new(2) { [encounter[0], MuiaCoppie.livel(encounter[1])] }
      WildBattle.start(encounter, *altri, can_override: true)
    elsif tipo == :copia || $PokemonEncounters.have_double_wild_battle?
      encounter2 = $PokemonEncounters.choose_wild_pokemon(encounter_type)
      EventHandlers.trigger(:on_wild_species_chosen, encounter2)
      WildBattle.start(encounter, encounter2, can_override: true)
    else
      WildBattle.start(encounter, can_override: true)
    end
    $game_temp.encounter_type = nil
    $game_temp.encounter_triggered = true
  end
  $game_temp.force_single_battle = false
end
