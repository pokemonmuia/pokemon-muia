#===============================================================================
# Muia - Storia: animazion dele mosse lizere nel browser (1.99)
#
# Con le animazion Gen 9 (1.98) el file Data/PkmnAnimations.rxdata xe diventà
# 12 volte più grando. Essentials lo carga intiero apena parti el zogo e lo
# tien in memoria sempre: nel browser la memoria piena de ogeti fa durar de più
# ogni pulizia (GC), e el zogo scatava anca caminando, e in lota se podeva
# fermar.
#
# Par la version web, pages.yml divide el file (web/gioca/dividi_animazioni.rb)
# in Data/PkmnAnimations_web.dat: qua se carga solo i nomi, e ogni animazion
# vien verta solo quando la serve (le ultime 40 resta pronte).
# Su Game.exe e in RPG Maker quel file no ghe xe, e va tuto come prima.
#===============================================================================
class MuiaAnimazioniLizere
  FILE      = "Data/PkmnAnimations_web.dat"
  CACHE_MAX = 40

  def initialize(path)
    data = load_data(path)
    @names = data[0]
    @blobs = data[1]
    @cache = {}
    @order = []
    @index = {}
    @names.each_with_index { |n, i| @index[n] ||= i if n }
  end

  def length; return @names.length; end
  alias size length

  def selected; return 0; end

  def index_of(name); return @index[name]; end

  def [](i)
    return nil if !i.is_a?(Integer) || i < 0 || i >= @blobs.length || !@blobs[i]
    anim = @cache[i]
    return anim if anim
    anim = Marshal.load(@blobs[i])
    @cache[i] = anim
    @order.push(i)
    @cache.delete(@order.shift) while @order.length > CACHE_MAX
    return anim
  end

  # Par chi le zerca una par una (lento, ma nissun lo fa in lota)
  def each
    @names.length.times { |i| yield self[i] }
  end
end

def pbLoadBattleAnimations
  $game_temp = Game_Temp.new if !$game_temp
  if !$game_temp.battle_animations_data
    if pbRgssExists?(MuiaAnimazioniLizere::FILE)
      $game_temp.battle_animations_data = MuiaAnimazioniLizere.new(MuiaAnimazioniLizere::FILE)
    elsif pbRgssExists?("Data/PkmnAnimations.rxdata")
      $game_temp.battle_animations_data = load_data("Data/PkmnAnimations.rxdata")
    end
  end
  return $game_temp.battle_animations_data
end

class Battle::Scene
  alias muia_lizere_pbCommonAnimation pbCommonAnimation unless method_defined?(:muia_lizere_pbCommonAnimation)
  def pbCommonAnimation(animName, user = nil, target = nil)
    animations = pbLoadBattleAnimations
    if !animations.is_a?(MuiaAnimazioniLizere)
      return muia_lizere_pbCommonAnimation(animName, user, target)
    end
    return if nil_or_empty?(animName)
    i = animations.index_of("Common:" + animName)
    return if !i
    target = target[0] if target.is_a?(Array)
    pbAnimationCore(animations[i], user, target || user)
  end

  if method_defined?(:pbCommonAnimationExists?)
    alias muia_lizere_pbCommonAnimationExists? pbCommonAnimationExists? unless method_defined?(:muia_lizere_pbCommonAnimationExists?)
    def pbCommonAnimationExists?(animName)
      animations = pbLoadBattleAnimations
      if animations.is_a?(MuiaAnimazioniLizere)
        return !animations.index_of("Common:" + animName).nil?
      end
      return muia_lizere_pbCommonAnimationExists?(animName)
    end
  end
end

#-------------------------------------------------------------------------------
# 2.35: su un telefono o un PC lento l'animazion salta dei fotogrami. Se la
# saltava proprio quel dove Essentials se segna de dove parti el sfondo
# (oldbg/oldfo), i valori restava nil e la lota se blocava (visto con
# Fintoattacco del Pikachu de Marieta). Qua i valori che manca se ciol de come
# che el sfondo xe adesso.
#-------------------------------------------------------------------------------
class PBAnimation
  alias muia_lizere_playTiming playTiming unless method_defined?(:muia_lizere_playTiming)
  def playTiming(frame, bgGraphic, bgColor, foGraphic, foColor, oldbg = [], oldfo = [], user = nil)
    [[oldbg, bgGraphic, bgColor], [oldfo, foGraphic, foColor]].each do |vecio, grafica, color|
      next if vecio[3]
      sora = grafica.bitmap ? grafica : color
      vecio[0] ||= grafica.ox || 0
      vecio[1] ||= grafica.oy || 0
      vecio[2] ||= sora.opacity || 0
      vecio[3] = sora.color ? sora.color.clone : Color.new(0, 0, 0, 0)
    end
    muia_lizere_playTiming(frame, bgGraphic, bgColor, foGraphic, foColor, oldbg, oldfo, user)
  end
end
