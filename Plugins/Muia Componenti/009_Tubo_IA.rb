#===============================================================================
# Muia Componenti: Tubo ala prima lota (in piazza) zoga perfeto (1.97)
#
# Nela prima lota Tubo ga l'IA al massimo e el sceglie SEMPRE la mossa col
# punteggio più alto (gnente scelte a caso tra le bone). El to starter NO vien
# tocà: IV, statistiche e livel resta quei che el ga.
# Le altre lote con Tubo resta come prima.
#===============================================================================
class NPCTrainer
  alias muia_tubo_ia_skill_level skill_level unless method_defined?(:muia_tubo_ia_skill_level)
  def skill_level
    return 255 if @muia_tubo == 0
    return muia_tubo_ia_skill_level
  end
end

class Battle::AI
  def muia_tubo_perfeto?
    return false if !@battle.trainerBattle? || !@user
    return false if !@user.battler.opposes?
    tr = @battle.pbGetOwnerFromBattlerIndex(@user.index) rescue nil
    return tr.is_a?(NPCTrainer) && tr.muia_tubo == 0
  end

  alias muia_tubo_ia_pbChooseMove pbChooseMove unless method_defined?(:muia_tubo_ia_pbChooseMove)
  def pbChooseMove(choices)
    if !choices.empty? && muia_tubo_perfeto?
      max = choices.map { |c| c[1] }.max
      choices = choices.select { |c| c[1] == max }
      PBDebug.log_ai("Tubo (prima lota) sceglie solo la mossa migliore (punti #{max})")
    end
    return muia_tubo_ia_pbChooseMove(choices)
  end
end
