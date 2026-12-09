#===============================================================================
# Muia Componenti: el pokemon selvatico che se vedi in svantagio ciama subito
# aiuto, al primo turno (prima che te sceli la mossa).
#
# Svantagio = el to pokemon xe almeno LIVEI_SVANTAGIO livei sora el suo, o el
# to pokemon ga un tipo superefficace contro de lu.
# In svantagio el ciama con PROBABILITA_INIZIO % de probabilità e l'aiuto riva
# sempre. Dopo, durante la lota, vali le regole normali del plugin SOS
# (più facile con pochi PS), con una sola chiamata risposta per lota.
#
# 1.97: DISATIVADO (Man): i selvatici no ciama più aiuto al primo turno. Resta
# solo el plugin SOS come de fabrica, con la so frequenza normale.
# Per riativarlo: SOS_INIZIO_ATIVO = true.
#===============================================================================
module MuiaComponenti
  SOS_INIZIO_ATIVO   = false
  LIVEI_SVANTAGIO    = 3
  PROBABILITA_INIZIO = 70

  def self.svantagio?(battle, foe)
    mio = battle.battlers[0]
    return false if !mio || mio.fainted?
    return true if mio.level >= foe.level + LIVEI_SVANTAGIO
    tipi_foe = foe.pbTypes(true)
    mio.pbTypes(true).each do |t|
      eff = Effectiveness.calculate(t, *tipi_foe)
      return true if Effectiveness.super_effective?(eff)
    end
    return false
  end
end

MidbattleHandlers.add(:midbattle_global, :muia_sos_inizio,
  proc { |battle, idxBattler, idxTarget, trigger|
    next if !MuiaComponenti::SOS_INIZIO_ATIVO
    next if trigger != "RoundStartCommand_1_foe"
    next if !battle.wildBattle? || !battle.sosBattle || battle.totemBattle
    next if battle.instance_variable_get(:@muia_sos_inizio)
    battle.instance_variable_set(:@muia_sos_inizio, true)
    next if battle.pbSideSize(1) > 1   # coppie e branchi: za i xe in tanti
    foe = battle.battlers[1]
    next if !foe || foe.fainted? || !foe.canSOSCallSimple?
    next if foe.sos_call_rate <= 0
    next if !MuiaComponenti.svantagio?(battle, foe)
    next if battle.pbRandom(100) >= MuiaComponenti::PROBABILITA_INIZIO
    PBDebug.log("[SOS Muia] #{foe.pbThis} se vedi in svantagio e ciama aiuto")
    battle.pbCallForHelpSimple(foe)
  }
)
