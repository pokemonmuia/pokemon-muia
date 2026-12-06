#===============================================================================
# Muia - PC nel menu de pausa (1.88)
#
# Manuel: "cussì no dobemo più andar in giro a cercar un PC par spostar i
# Pokémon tra la squadra e le scatole". Vien fora tra "Pokémon" e
# "Saccoccia" e verzi direto "Organizza scatole" del PC (sposta, deposita,
# ritira, tuto in una schermata). No in lota, no nel Safari o nel concorso.
#===============================================================================
MenuHandlers.add(:pause_menu, :muia_pc, {
  "name"      => _INTL("PC"),
  "order"     => 25,
  "condition" => proc {
    next false if !$PokemonStorage || !$player || $player.party_count == 0
    next false if pbInBugContest? || pbInSafari?
    next true
  },
  "effect"    => proc { |menu|
    pbPlayDecisionSE
    pbFadeOutIn do
      scene = PokemonStorageScene.new
      screen = PokemonStorageScreen.new(scene, $PokemonStorage)
      screen.pbStartScreen(0)
      menu.pbRefresh
    end
    next false
  }
})
