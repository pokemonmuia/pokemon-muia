#===============================================================================
# Poké Ball anca quando i selvadeghi xe più de un (coppie, branchi, aiuti SOS).
# Essentials no lassava tirar: "impossibile mirare con due Pokémon". Desso se
# sielgi a chi tirarla (come par una mossa) e, se te lo ciapi, la lota va avanti
# solo con quei che resta. Coi alenadori resta tuto come prima.
#===============================================================================
ItemHandlers::CanUseInBattle.addIf(:poke_balls,
  proc { |item| GameData::Item.get(item).is_poke_ball? },
  proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
    if battle.pbPlayer.party_full? && $PokemonStorage.full?
      scene.pbDisplay(_INTL("There is no room left in the PC!")) if showMessages
      next false
    end
    if battle.disablePokeBalls
      scene.pbDisplay(_INTL("You can't throw a Poké Ball!")) if showMessages
      next false
    end
    if !firstAction
      scene.pbDisplay(_INTL("It's impossible to aim without being focused!")) if showMessages
      next false
    end
    if battler.semiInvulnerable?
      scene.pbDisplay(_INTL("It's no good! It's impossible to aim at a Pokémon that's not in sight!")) if showMessages
      next false
    end
    # Muia: coi selvadeghi se pol tirar anca se i xe più de un
    if battle.trainerBattle? && battle.pbOpposingBattlerCount > 1 &&
       !GameData::Item.get(item).is_snag_ball?
      if battle.pbOpposingBattlerCount == 2
        scene.pbDisplay(_INTL("It's no good! It's impossible to aim when there are two Pokémon!")) if showMessages
      elsif showMessages
        scene.pbDisplay(_INTL("It's no good! It's impossible to aim when there is more than one Pokémon!"))
      end
      next false
    end
    next true
  }
)
