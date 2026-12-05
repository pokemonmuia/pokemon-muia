#===============================================================================
# Muia - Pokémon speciali nel'erba (1.73)
#
# Ogni zogador, dopo un tot de Pokémon selvadeghi visti, trova de sicuro un
# Pokémon SPECIAL: o SHINY (la specie che saltava fora, ma col color raro e
# le stele) o RARO (una specie dificile da trovar, de quele che se ciapa poco).
#   - el primo riva tra PRIMO_MIN e PRIMO_MAX Pokémon visti (par apassionarse)
#   - dopo, uno ogni DOPO_MIN - DOPO_MAX (no massa spesso)
#   - SHINY_SU_100 volte su 100 xe shiny, le altre raro
# Resta anca la fortuna normale de Essentials (1 su 4096 shiny).
# Conta solo i incontri nel'erba, in acqua e coi ami (no i eventi).
# El conto sta nel salvataggio ($PokemonGlobal).
#===============================================================================
module MuiaSpeciali
  PRIMO_MIN = 40
  PRIMO_MAX = 70
  DOPO_MIN  = 120
  DOPO_MAX  = 180
  SHINY_SU_100 = 50
  CATCH_RATE_RARO = 45   # specie "rare": quele dificili da ciapar (no leggendari)

  @pendente = nil   # [specie, shiny?] decisi par el prossimo Pokémon creà

  module_function

  def obiettivo(primo)
    return primo ? PRIMO_MIN + rand(PRIMO_MAX - PRIMO_MIN + 1) : DOPO_MIN + rand(DOPO_MAX - DOPO_MIN + 1)
  end

  def specie_rara(specie_de_prima, livel)
    acqua = MuiaStoria.selvadego_acqua?(specie_de_prima)
    lista = acqua ? MuiaStoria::SELVADEGHI_ACQUA : MuiaStoria::SELVADEGHI_TERA
    # coi ami, solo pessi (1.84)
    lista = MuiaStoria::SELVADEGHI_PESCA if defined?(MuiaPesca) && MuiaPesca.canna
    rare = lista.select do |s|
      d = GameData::Species.try_get(s)
      d && d.catch_rate <= CATCH_RATE_RARO && !MuiaStoria::LEGGENDARI_SELVADEGHI.include?(s)
    end
    sp = rare.sample
    return nil if !sp
    sp = MuiaStoria.specie_per_livel(sp, livel)
    return GameData::Species.exists?(sp) ? sp : nil
  end

  # Specie sielta par un incontro: se xe ora, se decidi el special
  def specie_sielta(encounter)
    g = $PokemonGlobal
    return if !g || !encounter || !encounter[0]
    g.muia_speciali_obiettivo ||= obiettivo(true)
    g.muia_speciali_visti = g.muia_speciali_visti.to_i + 1
    @pendente = nil
    return if g.muia_speciali_visti < g.muia_speciali_obiettivo
    if rand(100) < SHINY_SU_100
      @pendente = [encounter[0], true]
    else
      sp = specie_rara(encounter[0], encounter[1] || 5)
      if sp
        encounter[0] = sp
        @pendente = [sp, false]
      else
        @pendente = [encounter[0], true]
      end
    end
  end

  # Pokémon creà: se el xe quel deciso, el diventa special e el conto riparti.
  # (Se el repelente ga fermà l'incontro, el special vien al prossimo.)
  def pokemon_crea(pkmn)
    return if !@pendente || !pkmn
    sp, shiny = @pendente
    @pendente = nil
    return if pkmn.species != sp
    pkmn.shiny = true if shiny
    g = $PokemonGlobal
    g.muia_speciali_visti = 0
    g.muia_speciali_obiettivo = obiettivo(false)
    g.muia_speciali_trovai = g.muia_speciali_trovai.to_i + 1
    echoln("Muia Speciali: #{sp} #{shiny ? 'shiny' : 'raro'}") rescue nil
  end
end

class PokemonGlobalMetadata
  attr_accessor :muia_speciali_visti, :muia_speciali_obiettivo, :muia_speciali_trovai
end

EventHandlers.add(:on_wild_species_chosen, :muia_speciali,
  proc { |encounter|
    begin
      MuiaSpeciali.specie_sielta(encounter)
    rescue StandardError
    end
  }
)

EventHandlers.add(:on_wild_pokemon_created, :muia_speciali,
  proc { |pkmn|
    begin
      MuiaSpeciali.pokemon_crea(pkmn)
    rescue StandardError
    end
  }
)
