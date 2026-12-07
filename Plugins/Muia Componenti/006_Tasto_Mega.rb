#===============================================================================
# Muia Componenti - Tasto MEGA che se sceglie coi tasti
#
# Nel menu dele mosse del Deluxe Battle Kit el tasto MEGA se impizzava solo
# col tasto Funzion (Shift). Desso:
# - dala riga de sora dele mosse, SU porta el cursor sul tasto MEGA (el
#   tasto lampeggia);
# - Conferma (Invio/Spazio/Z) impizza o studa la megaevoluzion e el cursor
#   torna sule mosse;
# - ZO o Indrio torna sule mosse.
# Shift funziona come prima. Gnente touch.
# Xe la stessa pbFightMenu del DBK ([003] Command Menu Refactor.rb) con el
# pezo del tasto zontà.
#===============================================================================
class Battle::Scene
  def muia_tasto_mega_luce(cw, acceso)
    btn = cw.instance_variable_get(:@actionButton)
    return if !btn || btn.disposed?
    if acceso
      a = 60 + (Math.sin(System.uptime * 8) * 50).round
      btn.color = Color.new(255, 255, 255, a)
    else
      btn.color = Color.new(0, 0, 0, 0)
    end
  end

  def pbFightMenu(idxBattler, specialAction = nil)
    battler = @battle.battlers[idxBattler]
    cw = @sprites["fightWindow"]
    cw.battler = battler
    moveIndex = 0
    if battler.moves[@lastMove[idxBattler]]&.id
      moveIndex = @lastMove[idxBattler]
    end
    cw.setIndexAndMode(moveIndex, (!specialAction.nil?) ? 1 : 0)
    pbSetSpecialActionModes(idxBattler, specialAction, cw)
    cw.refresh
    needFullRefresh = true
    needRefresh = false
    sul_tasto = false
    loop do
      if needFullRefresh
        pbShowWindow(FIGHT_BOX)
        pbSelectBattler(idxBattler)
        needFullRefresh = false
      end
      if needRefresh
        newMode = (@battle.pbBattleMechanicIsRegistered?(idxBattler, specialAction)) ? 2 : 1
        if newMode != cw.mode
          cw.mode = newMode
          pbFightMenu_Update(battler, specialAction, cw)
        end
        needRefresh = false
      end
      oldIndex = cw.index
      pbUpdate(cw)
      sul_tasto = false if !specialAction || cw.mode == 0
      muia_tasto_mega_luce(cw, sul_tasto)
      if sul_tasto
        # Cursor sul tasto MEGA
        if Input.trigger?(Input::DOWN) || Input.trigger?(Input::BACK)
          sul_tasto = false
          pbPlayCursorSE
        elsif Input.trigger?(Input::USE) || Input.trigger?(Input::ACTION)
          needFullRefresh = pbFightMenu_Action(battler, specialAction, cw)
          break if yield specialAction
          needRefresh = true
          sul_tasto = false   # el cursor torna sule mosse
        end
        pbFightMenu_Extra(battler, specialAction, cw)
        next
      end
      if Input.trigger?(Input::LEFT)
        cw.index -= 1 if (cw.index & 1) == 1
      elsif Input.trigger?(Input::RIGHT)
        cw.index += 1 if battler.moves[cw.index + 1]&.id && (cw.index & 1) == 0
      elsif Input.trigger?(Input::UP)
        if (cw.index & 2) == 2
          cw.index -= 2
        elsif specialAction && cw.mode > 0
          sul_tasto = true
          pbPlayCursorSE
          next
        end
      elsif Input.trigger?(Input::DOWN)
        cw.index += 2 if battler.moves[cw.index + 2]&.id && (cw.index & 2) == 0
      end
      if cw.index != oldIndex
        pbPlayCursorSE
        pbFightMenu_Update(battler, specialAction, cw)
      end
      if Input.trigger?(Input::USE)
        pbPlayDecisionSE
        break if yield pbFightMenu_Confirm(battler, specialAction, cw)
        needFullRefresh = true
        needRefresh = true
      elsif Input.trigger?(Input::BACK)
        break if yield pbFightMenu_Cancel(battler, specialAction, cw)
        needRefresh = true
      elsif Input.trigger?(Input::ACTION)
        if specialAction
          needFullRefresh = pbFightMenu_Action(battler, specialAction, cw)
          break if yield specialAction
          needRefresh = true
        end
      elsif Input.trigger?(Input::SPECIAL)
        if cw.shiftMode > 0
          break if yield pbFightMenu_Shift(battler, cw)
          needRefresh = true
        end
      end
      pbFightMenu_Extra(battler, specialAction, cw)
    end
    muia_tasto_mega_luce(cw, false)
    pbFightMenu_End(battler, specialAction, cw)
    @lastMove[idxBattler] = cw.index
  end
end
