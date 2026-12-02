#===============================================================================
# Muia: lote online che no se pianta (1.59, strumenti 1.61)
#
# Ogni zogador calcola la lota per conto suo e i do resta uguai solo se i tira
# fora i stessi numeri a caso, nel stesso ordine. Tre robe le podeva far
# andar fora de passo, e alora ognun spetava la mossa del'altro per sempre:
#
# 1. pbRandom usava i numeri a caso "online" solo se VMS.is_connected? iera
#    vero in quel momento: con la latenza del browser bastava un atimo de
#    conession persa per tirar un numero diverso. Desso conta solo el tipo de
#    lota (AI online), e el numero vien da un generador suo (Random.new), che
#    no toca i numeri a caso del resto del zogo (animazioni ecc.).
# 2. Con la stessa velocità, chi va prima lo decide un ordine a caso fato per
#    posizion: ma la mia posizion 0 per l'altro xe la 1. Desso l'ordine xe
#    calcolà su posizioni "comuni" ai do zogadori (chi ga l'id più basso xe
#    sempre el lato 0).
# 3. Se resta fermi a "Speto che..." più de 45 secondi, se pol tignir premù B
#    per finir la lota (come se l'altro se fussi desconetù) invece de restar
#    piantai per sempre.
#===============================================================================
class Battle
  # Lota online a do (singola o dopia contro un altro zogador)
  def muia_lota_online?
    return false if @internalBattle
    return true if defined?(Battle::VMS_AI) && @battleAI.is_a?(Battle::VMS_AI)
    return true if defined?(Battle::VMS_Multibattle_AI) && @battleAI.is_a?(Battle::VMS_Multibattle_AI)
    return false
  end

  def pbRandom(x)
    return rand(x) if !muia_lota_online?
    seed = $game_temp.vms[:seed]
    seed = seed.to_i unless seed.is_a?(Integer)
    @vms_random_calls ||= 0
    @vms_random_calls += 1
    return Random.new(seed + (@turnCount * 1000) + @vms_random_calls).rand(x)
  end

  # Posizion "comune": chi ga l'id più basso tien le sue posizioni, l'altro
  # le gira (0<->1, 2<->3), cussì un pokemon ga la stessa posizion per tuti do.
  def muia_posizion_comune(idx)
    altro = $game_temp.vms[:battle_player]
    return idx if !altro || !$player
    return ($player.id.to_i <= altro.id.to_i) ? idx : (idx ^ 1)
  end

  alias muia_sinc_pbCalculatePriority pbCalculatePriority unless method_defined?(:muia_sinc_pbCalculatePriority)
  def pbCalculatePriority(fullCalc = false, indexArray = nil)
    ret = muia_sinc_pbCalculatePriority(fullCalc, indexArray)
    return ret if !fullCalc || !muia_lota_online? || !(defined?(Battle::VMS_AI) && @battleAI.is_a?(Battle::VMS_AI))
    # El "tie-breaker" xe sta calcolà per posizion locale: lo riassegno per
    # posizion comune, cussì i do zogadori ga lo stesso ordine.
    per_posizion = {}
    @priority.each { |e| per_posizion[e[0].index] = e[6] }
    @priority.each do |e|
      comune = muia_posizion_comune(e[0].index)
      e[6] = per_posizion[comune] if per_posizion.key?(comune)
    end
    @priority.sort! do |a, b|
      if a[5] != b[5]
        b[5] <=> a[5]
      elsif a[4] != b[4]
        b[4] <=> a[4]
      elsif @priorityTrickRoom
        (a[1] == b[1]) ? b[6] <=> a[6] : a[1] <=> b[1]
      else
        (a[1] == b[1]) ? b[6] <=> a[6] : b[1] <=> a[1]
      end
    end
    return ret
  end

  # In lota online i strumenti no se consuma (vedi pbConsumeItemInBag in
  # 003_VMS_Battle_Handler): alora gnanca no se torna indrio quei no doperai,
  # se no se ciapava strumenti gratis (e l'avversario no ga una borsa).
  alias muia_sinc_pbReturnUnusedItemToBag pbReturnUnusedItemToBag unless method_defined?(:muia_sinc_pbReturnUnusedItemToBag)
  def pbReturnUnusedItemToBag(item, idxBattler)
    return if muia_lota_online?
    muia_sinc_pbReturnUnusedItemToBag(item, idxBattler)
  end

  alias muia_sinc_pbEndOfBattle pbEndOfBattle unless method_defined?(:muia_sinc_pbEndOfBattle)
  def pbEndOfBattle
    ret = muia_sinc_pbEndOfBattle
    $game_temp.vms[:muia_molo] = nil if $game_temp&.vms
    @scene.muia_attesa_da = nil if @scene.respond_to?(:muia_attesa_da=)
    return ret
  end
end

class Battle::Scene
  attr_accessor :muia_attesa_da
  ATTESA_PER_MOLAR = 45   # secondi

  alias muia_sinc_pbUpdate pbUpdate unless method_defined?(:muia_sinc_pbUpdate)
  def pbUpdate(cw = nil)
    muia_sinc_pbUpdate(cw)
    muia_controla_attesa
  end

  def muia_controla_attesa
    return if !@battle || !@battle.respond_to?(:muia_lota_online?) || !@battle.muia_lota_online?
    win = @sprites && @sprites["messageWindow"]
    testo = win ? win.text.to_s : ""
    if !testo.start_with?(_INTL("Speto che")) && !testo.start_with?(_INTL("Speto ancora"))
      @muia_attesa_da = nil
      return
    end
    @muia_attesa_da ||= System.uptime
    return if System.uptime - @muia_attesa_da < ATTESA_PER_MOLAR
    if !testo.start_with?(_INTL("Speto ancora"))
      win.setText(_INTL("Speto ancora... Se la lota xe piantada, tien premù B per finirla."))
    end
    if Input.press?(Input::BACK)
      $game_temp.vms[:muia_molo] = true
      @muia_attesa_da = nil
    end
  end
end

module VMS
  class << self
    alias muia_sinc_get_player get_player unless method_defined?(:muia_sinc_get_player)
    # Se el zogador ga molà una lota piantada, l'avversario risulta "desconetù"
    # (solo per la lota: VMS lo vedi nil e la lota finissi).
    def get_player(id)
      if $game_temp&.vms && $game_temp.vms[:muia_molo]
        altro = $game_temp.vms[:battle_player]
        return nil if altro && altro.id == id
      end
      return muia_sinc_get_player(id)
    end
  end
end
