#===============================================================================
# Muia Componenti: le robe che servi par far andar d'acordo i componenti de
# Lucidious89 (Deluxe Battle Kit, SOS Battles) e i Hotfix de Maruno col nostro
# zogo, senza tocar i file dei plugin.
#
# - Chiamate d'aiuto (SOS): interruttore 106 (el 62 dell'originale da noi xe
#   "TROPPO.GHIACCIO"). Se impizza da solo la prima volta che se zoga.
# - Musica coi HP bassi: la fa già Muia Musica, quela del DBK la stuo.
# - species.dat e map_metadata.dat xe stai compiladi prima del plugin SOS:
#   i campi novi i xe vodi, alora i vien dal file 002_Dati_SOS.rb.
#===============================================================================
module MuiaComponenti
  SWITCH_SOS = 106

  def self.cambia_costante(mod, nome, valor)
    mod.send(:remove_const, nome) if mod.const_defined?(nome, false)
    mod.const_set(nome, valor)
  end

  cambia_costante(Settings, :SOS_CALL_SWITCH, SWITCH_SOS)
  cambia_costante(Settings, :PLAY_LOW_HP_MUSIC, false)

  # Impizza le chiamate d'aiuto una volta sola: dopo la storia le pol studar.
  def self.impizza_sos
    return if !$game_switches || !$PokemonGlobal
    return if $PokemonGlobal.instance_variable_get(:@muia_sos_pronto)
    $game_switches[SWITCH_SOS] = true
    $PokemonGlobal.instance_variable_set(:@muia_sos_pronto, true)
  end
end

EventHandlers.add(:on_enter_map, :muia_componenti_sos,
  proc { |_old_map_id| MuiaComponenti.impizza_sos }
)
EventHandlers.add(:on_calling_wild_battle, :muia_componenti_sos,
  proc { |*_args| MuiaComponenti.impizza_sos }
)

module GameData
  class Species
    def sos_call_rate
      return @sos_call_rate if !@sos_call_rate.nil?
      d = MuiaComponenti::DATI_SOS[@id] || MuiaComponenti::DATI_SOS[@species] || {}
      return d[:rate] || 0
    end

    def sos_species
      return @sos_species if !@sos_species.nil?
      d = MuiaComponenti::DATI_SOS[@id] || {}
      return d[:species] || [@species]
    end

    def sos_conditional
      return @sos_conditional if !@sos_conditional.nil?
      d = MuiaComponenti::DATI_SOS[@id] || {}
      return d[:cond] || []
    end

    def rival_species
      return @rival_species if !@rival_species.nil?
      d = MuiaComponenti::DATI_SOS[@id] || {}
      return d[:rival] || []
    end
  end

  class MapMetadata
    def special_sos
      return @special_sos || []
    end
  end
end
