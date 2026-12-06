#===============================================================================
# Muia - Voci nove del menu de pausa (VERSIONE DE PROVA, ramo "prova-volo")
#
# El menu de pausa xe quel de Voltseon (Plugins/Voltseon's Pause Menu, tema 10
# "Pokémon Muia"). Qua le voci nove, con le sue icone in Graphics/UI/VPM:
#   Bici   - monta/smonta la bici (se te la ga)
#   Cana   - pesca con la cana più bona che te ga
#   Volo   - svola libero sopra la mapa sul'uceleto nero (002_Volo.rb), col
#            primo Pokémon dela squadra che conossi Volo e no xe KO.
#            (Volo dala squadra resta quel de sempre: mapa e infermiere/vecie)
#   PC     - xe in Muia Storia/023_PC_Menu.rb (anca su main dala 1.88)
#
# (Fin al 6 dic qua iera el menu tondo: el xe nela storia de git, commit
# "Prova: menu tondo e volo libero".)
#===============================================================================
module MuiaMenuTondo
  BICI = [:ACROBIKE, :MACHBIKE, :BICYCLE]
  CANE = [:SUPERROD, :GOODROD, :OLDROD]

  def self.bici
    return nil if !$bag
    return BICI.find { |i| GameData::Item.exists?(i) && $bag.has?(i) }
  end

  def self.cana
    return nil if !$bag
    return CANE.find { |i| GameData::Item.exists?(i) && $bag.has?(i) }
  end
end

MenuHandlers.add(:pause_menu, :muia_bici, {
  "name"      => proc { next ($PokemonGlobal&.bicycle) ? _INTL("Smonta dala bici") : _INTL("Monta in bici") },
  "order"     => 32,
  "condition" => proc { next !MuiaMenuTondo.bici.nil? },
  "effect"    => proc { |menu|
    menu.pbEndScene
    $game_temp.in_menu = false
    pbUseKeyItemInField(MuiaMenuTondo.bici)
    next true
  }
})

MenuHandlers.add(:pause_menu, :muia_canna, {
  "name"      => proc { next _INTL("Pesca ({1})", GameData::Item.get(MuiaMenuTondo.cana).name) rescue _INTL("Pesca") },
  "order"     => 34,
  "condition" => proc { next !MuiaMenuTondo.cana.nil? },
  "effect"    => proc { |menu|
    menu.pbEndScene
    $game_temp.in_menu = false
    pbUseKeyItemInField(MuiaMenuTondo.cana)
    next true
  }
})

MenuHandlers.add(:pause_menu, :muia_volo, {
  "name"      => proc {
    pkmn = MuiaVolo.svolador rescue nil
    next pkmn ? _INTL("Svola con {1}", pkmn.name) : _INTL("Volo")
  },
  "order"     => 36,
  "condition" => proc { next $player.party_count > 0 },
  "effect"    => proc { |menu|
    menu.pbEndScene
    $game_temp.in_menu = false
    MuiaVolo.decolla
    next true
  }
})
