#===============================================================================
# Muia - Storia: Svolo, Rimbalzo, Fossa, Dorada e compagnia (1.78)
#
# Le mosse in do turni dove el Pokémon no xe più sul campo (el primo turno el
# va in aria, soto tera, soto acqua o el sparissi) prima lo lassava là fermo
# come se gnente fussi. Desso:
#
#   Svolo, Rimbalzo, Cadutalibera -> el Pokémon ciapa el svolo e va fora del
#                                    schermo in alto; el torna zo in picchiata
#                                    el turno dopo, prima de colpir.
#                                    (Cadutalibera porta su anche l'avversario.)
#   Fossa                         -> el se sprofonda soto tera e el salta fora.
#   Dorada                        -> el se tufa soto acqua e el riemerge.
#   Oscurotuffo, Spettrotuffo     -> el sparissi nel'ombra e el ricompari.
#
# Dala prova Gen 9: se la mossa ga la sua animazion intiera (carica e colpo),
# se vedi quela e el Pokémon sparissi/torna sensa el nostro moto.
#
# Se la mossa va a vuoto, la vien fermada o el Pokémon va KO, el torna (o resta
# zo) come che el devi. Con "Efeti lota: No" el sparissi e el torna sensa moto.
#===============================================================================
module MuiaVoloLota
  TIPO_MOSSA = {
    "TwoTurnAttackInvulnerableInSky"                => :cielo,
    "TwoTurnAttackInvulnerableInSkyParalyzeTarget"  => :cielo,
    "TwoTurnAttackInvulnerableInSkyTargetCannotAct" => :cielo,
    "TwoTurnAttackInvulnerableUnderground"          => :tera,
    "TwoTurnAttackInvulnerableUnderwater"           => :acqua,
    "TwoTurnAttackInvulnerableRemoveProtections"    => :ombra
  }

  SUONI_VIA = {
    :cielo => "Fly",
    :tera  => "Anim/Earth4",
    :acqua => "Anim/Water1",
    :ombra => "Anim/Darkness2"
  }
  SUONI_TORNA = {
    :cielo => "Anim/Wind1",
    :tera  => "Anim/Earth3",
    :acqua => "Anim/Water2",
    :ombra => "Anim/Darkness6"
  }

  module_function

  # Dove xe el Pokémon desso (nil = sul campo)
  def tipo_battler(battler)
    return nil if !battler || battler.fainted?
    if battler.effects[PBEffects::TwoTurnAttack]
      fc = GameData::Move.try_get(battler.effects[PBEffects::TwoTurnAttack])&.function_code
      return TIPO_MOSSA[fc] if fc && TIPO_MOSSA[fc]
    end
    return :cielo if battler.effects[PBEffects::SkyDrop] >= 0
    return nil
  end

  def suono(tab, tipo)
    nome = tab[tipo]
    pbSEPlay(nome) if nome
  rescue StandardError
  end
end

#===============================================================================
# Sprite del Pokémon: se xe "via" no se lo vedi, qualunque cossa disi el resto
#===============================================================================
class Battle::Scene::BattlerSprite
  attr_accessor :muia_via

  alias muia_volo_update update unless method_defined?(:muia_volo_update)
  def update
    muia_volo_update
    return if !@muia_via
    @updating = true
    self.visible = false
    @updating = false
  end
end

#===============================================================================
# Le animazion
#===============================================================================
class Battle::Scene
  MUIA_VOLO_VIA_TEMPO   = 0.55
  MUIA_VOLO_TORNA_TEMPO = 0.40

  def muia_volo_via?(idx)
    return @sprites["pokemon_#{idx}"]&.muia_via ? true : false
  end

  # El Pokémon va fora del campo
  # La mossa ga un'animazion sua (no quela de riserva)?
  def muia_volo_anim_propria?(move_id, user)
    return pbFindMoveAnimDetails(pbLoadMoveToAnim, move_id, user.index) ? true : false
  rescue StandardError
    return false
  end

  def muia_volo_via(battler, tipo, moto = true)
    sprite = @sprites["pokemon_#{battler.index}"]
    return if !sprite || sprite.disposed? || sprite.muia_via
    sprite.instance_variable_set(:@muia_tipo, tipo)
    if moto && @battle.showAnims && sprite.visible
      MuiaVoloLota.suono(MuiaVoloLota::SUONI_VIA, tipo)
      muia_volo_moto(sprite, tipo, MUIA_VOLO_VIA_TEMPO, true)
    end
    sprite.muia_via = true
    muia_volo_ombra(battler.index, false)
    sprite.update
  end

  # El Pokémon torna sul campo
  def muia_volo_torna(battler, tipo = nil, moto = true)
    sprite = @sprites["pokemon_#{battler.index}"]
    return if !sprite || sprite.disposed? || !sprite.muia_via
    tipo ||= sprite.instance_variable_get(:@muia_tipo) || :cielo
    sprite.muia_via = false
    muia_volo_ombra(battler.index, true)
    sprite.update
    if moto && @battle.showAnims && !battler.fainted?
      MuiaVoloLota.suono(MuiaVoloLota::SUONI_TORNA, tipo)
      muia_volo_moto(sprite, tipo, MUIA_VOLO_TORNA_TEMPO, false)
    end
  end

  # L'ombra soto el Pokémon (se la ga) sparissi e torna con lu
  def muia_volo_ombra(idx, mostra)
    sh = @sprites["shadow_#{idx}"]
    return if !sh || sh.disposed?
    @muia_ombre_via ||= {}
    if mostra
      sh.visible = @muia_ombre_via.delete(idx) if @muia_ombre_via.key?(idx)
    else
      @muia_ombre_via[idx] = sh.visible if !@muia_ombre_via.key?(idx)
      sh.visible = false
    end
  end

  # andar = true: dal posto fora; false: da fora al posto
  def muia_volo_moto(sprite, tipo, durata, andar)
    sprite.instance_variable_set(:@muia_tipo, tipo)
    x0 = sprite.x
    y0 = sprite.y
    op0 = sprite.opacity
    zx0 = sprite.zoom_x
    zy0 = sprite.zoom_y
    alto = [sprite.y + 40, Graphics.height].max   # quanto el devi andar su par sparir
    inizio = System.uptime
    loop do
      t = [(System.uptime - inizio) / durata, 1.0].min
      # andar: parti piano e acelera; tornar: rivà svelto e frena
      k = (andar) ? t * t : 1 - ((1 - t) ** 3)
      f = (andar) ? k : 1 - k   # 0 = al posto, 1 = fora
      case tipo
      when :cielo
        # un piccolo saltin prima de partir, po' su de colpo
        salto = (andar && t < 0.25) ? Math.sin(t / 0.25 * Math::PI) * 6 : 0
        sprite.y = y0 - (f * alto) + salto
        sprite.x = x0 + (f * 30 * ((sprite.index.even?) ? 1 : -1))
        sprite.zoom_y = zy0 * (1 + (f * 0.25))
        sprite.zoom_x = zx0 * (1 - (f * 0.15))
        sprite.opacity = op0
      when :tera, :acqua
        # se sprofonda: el se schizza in zo e el sparissi dal fondo
        sprite.y = y0 + (f * 24)
        sprite.zoom_y = zy0 * (1 - f)
        sprite.zoom_x = zx0 * (1 + (f * 0.2))
        sprite.opacity = op0 * (1 - (f * 0.4))
      when :ombra
        sprite.opacity = op0 * (1 - f)
        sprite.zoom_x = zx0 * (1 - (f * 0.3))
        sprite.zoom_y = zy0 * (1 + (f * 0.3))
      end
      pbUpdate
      break if t >= 1
    end
    # Rimeti tuto come prima (la visibilità la decidi muia_via)
    sprite.x = x0
    sprite.y = y0
    sprite.zoom_x = zx0
    sprite.zoom_y = zy0
    sprite.opacity = op0
    sprite.pbSetOrigin
  end

  # Meti d'acordo quel che se vedi con quel che xe nela lota
  def muia_volo_sincronizza
    return if !@battle || !@sprites
    @battle.battlers.each do |b|
      next if !b
      sprite = @sprites["pokemon_#{b.index}"]
      next if !sprite || sprite.disposed?
      tipo = MuiaVoloLota.tipo_battler(b)
      if tipo && !sprite.muia_via
        muia_volo_via(b, tipo)
      elsif !tipo && sprite.muia_via
        if b.fainted?
          sprite.muia_via = false
        else
          muia_volo_torna(b)
        end
      end
    end
  end

  # Un Pokémon novo nel stesso posto no xe "via"
  alias muia_volo_pbChangePokemon pbChangePokemon unless method_defined?(:muia_volo_pbChangePokemon)
  def pbChangePokemon(idxBattler, pkmn)
    muia_volo_pbChangePokemon(idxBattler, pkmn)
    idx = (idxBattler.respond_to?(:index)) ? idxBattler.index : idxBattler
    b = @battle.battlers[idx]
    return if b && MuiaVoloLota.tipo_battler(b)
    @sprites["pokemon_#{idx}"]&.muia_via = false
    @muia_ombre_via&.delete(idx)
  end

  # Se el va KO mentre el xe via, el resta via (la caduta no se vedi)
  alias muia_volo_pbFaintBattler pbFaintBattler unless method_defined?(:muia_volo_pbFaintBattler)
  def pbFaintBattler(battler)
    muia_volo_pbFaintBattler(battler)
    @sprites["pokemon_#{battler.index}"]&.muia_via = false
    @muia_ombre_via&.delete(battler.index)
  end
end

#===============================================================================
# Quando partir e quando tornar
#===============================================================================
class Battle::Move::TwoTurnMove
  alias muia_volo_pbShowAnimation pbShowAnimation unless method_defined?(:muia_volo_pbShowAnimation)
  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    tipo = MuiaVoloLota::TIPO_MOSSA[@function_code]
    scene = @battle.scene
    if tipo && scene.respond_to?(:muia_volo_via) && scene.muia_volo_anim_propria?(@id, user)
      # La mossa ga la sua animazion intiera (Gen 9): la fa tuto ela, sparir
      # e tornar. Noi metemo solo el Pokémon via/indrio sensa moto nostro.
      if @chargingTurn && !@damagingTurn
        muia_volo_pbShowAnimation(id, user, targets, hitNum, showAnimation)
        scene.muia_volo_via(user, tipo, false)
        if @function_code == "TwoTurnAttackInvulnerableInSkyTargetCannotAct"
          Array(targets).each { |t| scene.muia_volo_via(t, :cielo, false) if t }
        end
        return
      end
      if @damagingTurn
        scene.muia_volo_torna(user, tipo, false)
        Array(targets).each { |t| scene.muia_volo_torna(t, :cielo, false) if t }
      end
    elsif tipo && scene.respond_to?(:muia_volo_via)
      if @chargingTurn && !@damagingTurn
        # Primo turno: invece del'animazion de carica (che spesso iera un
        # Azione de riserva), el Pokémon va via
        scene.muia_volo_via(user, tipo)
        return
      end
      if @damagingTurn
        # Secondo turno: prima el torna (e se iera Cadutalibera, anche l'altro)
        scene.muia_volo_torna(user, tipo)
        Array(targets).each { |t| scene.muia_volo_torna(t, :cielo) if t }
      end
    end
    muia_volo_pbShowAnimation(id, user, targets, hitNum, showAnimation)
  end
end

class Battle::Battler
  alias muia_volo_pbUseMove pbUseMove unless method_defined?(:muia_volo_pbUseMove)
  def pbUseMove(choice, specialUsage = false)
    ret = muia_volo_pbUseMove(choice, specialUsage)
    sc = @battle.scene
    sc.muia_volo_sincronizza if sc.respond_to?(:muia_volo_sincronizza)
    return ret
  end
end

class Battle
  alias muia_volo_pbEndOfRoundPhase pbEndOfRoundPhase unless method_defined?(:muia_volo_pbEndOfRoundPhase)
  def pbEndOfRoundPhase
    ret = muia_volo_pbEndOfRoundPhase
    @scene.muia_volo_sincronizza if @scene.respond_to?(:muia_volo_sincronizza)
    return ret
  end
end
