#===============================================================================
# Muia Componenti - Enhanced Battle UI de Lucidious89 col nostro zogo (1.95)
#
# El plugin verzi le so schermade coi boton JUMPUP (tasto A) e JUMPDOWN
# (tasto S). Su Game.exe i va ancora; nel browser e sul telefono no ghe xe,
# alora:
# - nel menu dei comandi (BIAVA / POKéMON / SACCOCCIA / SCAMPA) el tasto
#   SELECT (tastiera: D) verzi e sera INFO (i Pokémon in campo, i so cambi de
#   statistiche e i effeti sul campo);
# - nel menu dele mosse SELECT verzi e sera MOVE (potenza, precision, efeto
#   sul'avversario). Se in lota tripla se pol spostar el Pokémon, SELECT fa
#   quel come prima.
# Nel browser el cartelin a sinistra mostra solo la voce che se pol doprar,
# con scrito SELECT. El menu rapido dele Poké Ball (BALL) resta solo su
# Game.exe col tasto S: dapertuto se pol tirar dala Saccoccia come sempre.
#===============================================================================
module MuiaInterfacciaLota
  @contesto = nil

  class << self
    attr_accessor :contesto
  end

  def self.web?
    return defined?(MuiaWeb) && MuiaWeb.web?
  rescue StandardError
    return false
  end

  # Quale boton del plugin fa scatar SELECT, adesso
  def self.boton_select
    case @contesto
    when :comandi then return Input::JUMPUP
    when :mosse   then return Input::JUMPDOWN
    end
    return nil
  end
end

module Input
  class << self
    unless method_defined?(:muia_ebui_trigger?)
      alias_method :muia_ebui_trigger?, :trigger?
      def trigger?(boton)
        return true if muia_ebui_trigger?(boton)
        if (boton == Input::JUMPUP || boton == Input::JUMPDOWN) &&
           boton == MuiaInterfacciaLota.boton_select
          return muia_ebui_trigger?(Input::SPECIAL)
        end
        return false
      end
    end
  end
end

class Battle::Scene
  alias muia_ebui_pbCommandMenuEx pbCommandMenuEx unless method_defined?(:muia_ebui_pbCommandMenuEx)
  def pbCommandMenuEx(idxBattler, texts, mode = 0)
    prima = MuiaInterfacciaLota.contesto
    MuiaInterfacciaLota.contesto = :comandi
    return muia_ebui_pbCommandMenuEx(idxBattler, texts, mode)
  ensure
    MuiaInterfacciaLota.contesto = prima
  end

  alias muia_ebui_pbFightMenu pbFightMenu unless method_defined?(:muia_ebui_pbFightMenu)
  def pbFightMenu(idxBattler, specialAction = nil, &block)
    prima = MuiaInterfacciaLota.contesto
    MuiaInterfacciaLota.contesto = :mosse
    return muia_ebui_pbFightMenu(idxBattler, specialAction, &block)
  ensure
    MuiaInterfacciaLota.contesto = prima
  end
end

# Cartelin dei tasti a sinistra: nel browser una riga sola, con SELECT
class Battle::Scene::EnhancedUIPrompt
  alias muia_ebui_refresh refresh unless method_defined?(:muia_ebui_refresh)
  def refresh
    muia_ebui_refresh
    return if !@battler || !MuiaInterfacciaLota.web?
    meta = @bgBitmap.height / 2
    offset = 24
    if @window == Battle::Scene::FIGHT_BOX
      @bgSprite.src_rect.y = meta + 24   # riga MOVE
      offset -= 46 if @battle.pbCanShift?(@battler)
    else
      @bgSprite.src_rect.y = 0           # riga INFO
    end
    @bgSprite.src_rect.height = 28
    self.y = 236 + offset
    self.bitmap.clear
    pbDrawTextPositions(self.bitmap, [
      [_INTL(": SELECT"), 68, 7, :left, TEXT_BASE_COLOR, TEXT_SHADOW_COLOR, :outline]
    ])
  end
end
