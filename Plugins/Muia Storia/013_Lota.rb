#===============================================================================
# Muia - Storia: ritochi ale lote (1.55)
#
# - Tasti: in alto BIAVA | POKéMON, soto SACCOCCIA | SCAMPA (prima la
#   Saccoccia iera in alto e i Pokémon soto).
# - Gnente disobedienza: i pokemon del zogador ubidissi sempre, qualunque sia
#   el livel e quanti bolli che el ga (resta solo quela dei pokemon ombra).
#===============================================================================
class Battle::Scene::CommandMenu
  # Righe de cursor_command.png per posizion (0 BIAVA, 1 POKéMON, 2 SACCOCCIA, 3 SCAMPA...)
  [0, 1, 2].each do |m|
    MODES[m][1] = 1   # in alto a destra: POKéMON
    MODES[m][2] = 2   # in basso a sinistra: SACCOCCIA
  end
end

class Battle::Scene
  SCAMBIO_POSTI = { 1 => 2, 2 => 1 }

  alias muia_lota_pbCommandMenuEx pbCommandMenuEx unless method_defined?(:muia_lota_pbCommandMenuEx)
  def pbCommandMenuEx(idxBattler, texts, mode = 0)
    return muia_lota_pbCommandMenuEx(idxBattler, texts, mode) if mode > 2
    # I testi (se usadi) segue i posti novi; la scelta torna nel'ordine de Essentials
    texts = texts.dup
    texts[2], texts[3] = texts[3], texts[2] if texts.length >= 4
    ret = muia_lota_pbCommandMenuEx(idxBattler, texts, mode)
    return SCAMBIO_POSTI[ret] || ret
  end
end

class Battle::Battler
  def pbObedienceCheck?(choice)
    return true if usingMultiTurnAttack?
    return true if choice[0] != :UseMove
    return true if !@battle.internalBattle
    return true if !@battle.pbOwnedByPlayer?(@index)
    return true if pbHyperModeObedience(choice[2])
    return pbDisobey(choice, GameData::GrowthRate.max_level)
  end
end
