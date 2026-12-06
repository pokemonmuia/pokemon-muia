#===============================================================================
# Muia - Lota Viva: la "telecamera"
#
# Se move solo el campo (sfondo, basi, Pokémon, ombre): riquadri dei PS,
# messaggi e meteo resta fermi. La telecamera torna sempre al suo posto prima
# che parti l'animazion dela mossa, cussì le animazion no se sposta.
#
#   Spinta: prima de ogni mossa, avizinada svelta a chi ataca (~0,35 s)
#   Scossa: quando un colpo riva, el campo trema (no zonta tempo: va insieme
#           al lampeggio che Essentials fa zà)
#===============================================================================
class Battle::Scene
  MUIA_CAM_ZOOM        = 1.10   # quanto se avizina
  MUIA_CAM_DENTRO      = 0.14   # secondi per andar dentro
  MUIA_CAM_FERMO       = 0.08
  MUIA_CAM_FORA        = 0.13
  MUIA_SCOSSA_TEMPO    = 0.32
  MUIA_SCOSSA_PIXEL    = [3, 2, 6]   # normale, poco efficace, superefficace

  #-----------------------------------------------------------------------------
  # Base: ricorda dove xe tuto, sposta, rimeti a posto
  #-----------------------------------------------------------------------------
  def muia_cam_sprites
    chiavi = ["battle_bg", "battle_bg2", "base_0", "base_1"]
    @battle.battlers.each_index do |i|
      chiavi.push("pokemon_#{i}", "shadow_#{i}")
    end
    ret = []
    chiavi.each do |k|
      s = @sprites[k]
      ret.push(s) if s && !s.disposed?
    end
    return ret
  end

  def muia_cam_inizia
    return if @muia_cam_orig
    @muia_cam_orig = muia_cam_sprites.map { |s| [s, s.x, s.y, s.zoom_x, s.zoom_y] }
  end

  # z = zoom attorno a (fx, fy); dx/dy = spostamento dopo el zoom
  def muia_cam_applica(z, fx, fy, dx = 0, dy = 0)
    return if !@muia_cam_orig
    @muia_cam_orig.each do |s, x, y, zx, zy|
      next if s.disposed?
      s.x = (fx + ((x - fx) * z) + dx).round
      s.y = (fy + ((y - fy) * z) + dy).round
      s.zoom_x = zx * z
      s.zoom_y = zy * z
    end
  end

  def muia_cam_fine
    @muia_cam_effetto = nil
    return if !@muia_cam_orig
    @muia_cam_orig.each do |s, x, y, zx, zy|
      next if s.disposed?
      s.x = x
      s.y = y
      s.zoom_x = zx
      s.zoom_y = zy
    end
    @muia_cam_orig = nil
  end

  # Quanto se pol spostar senza che se vedi el nero fora del sfondo
  def muia_cam_limiti(z, fx, fy)
    bg = @sprites["battle_bg"]
    bw = (bg&.bitmap && !bg.bitmap.disposed?) ? bg.bitmap.width : Graphics.width
    bh = (bg&.bitmap && !bg.bitmap.disposed?) ? bg.bitmap.height : Graphics.height
    bw = [bw, Graphics.width].min
    bh = [bh, Graphics.height].min
    dx_min = (bw - fx) * (1 - z)
    dx_max = fx * (z - 1)
    dy_min = (bh - fy) * (1 - z)
    dy_max = fy * (z - 1)
    return dx_min, dx_max, dy_min, dy_max
  end

  #-----------------------------------------------------------------------------
  # Efeti che va avanti da soli a ogni frame (la scossa)
  #-----------------------------------------------------------------------------
  alias muia_cam_pbFrameUpdate pbFrameUpdate unless method_defined?(:muia_cam_pbFrameUpdate)
  def pbFrameUpdate(cw = nil)
    muia_cam_pbFrameUpdate(cw)
    muia_cam_aggiorna if @muia_cam_effetto
  end

  def muia_cam_aggiorna
    e = @muia_cam_effetto
    t = System.uptime - e[:inizio]
    if t >= e[:durata]
      muia_cam_fine
      return
    end
    MuiaLotaViva.segna!
    f = 1 - (t / e[:durata])
    dx = Math.sin(t * 70) * e[:forza] * f
    dy = Math.cos(t * 55) * e[:forza] * 0.5 * f
    muia_cam_applica(1.0, 0, 0, dx, dy)
  rescue
    muia_cam_fine
  end

  def muia_cam_scossa(forza)
    return if !MuiaLotaViva::CAMERA || !@battle.showAnims || forza <= 0
    muia_cam_fine
    muia_cam_inizia
    @muia_cam_effetto = { inizio: System.uptime, durata: MUIA_SCOSSA_TEMPO, forza: forza }
  end

  #-----------------------------------------------------------------------------
  # Spinta verso chi ataca
  #-----------------------------------------------------------------------------
  def muia_cam_spinta(user)
    return if !MuiaLotaViva::CAMERA || !@battle.showAnims || !user
    sprite = @sprites["pokemon_#{user.index}"]
    return if !sprite || sprite.disposed? || !sprite.visible || !sprite.bitmap
    return if sprite.respond_to?(:muia_via) && sprite.muia_via
    muia_cam_fine
    alto = sprite.bitmap.height * sprite.zoom_y
    fx = sprite.x.to_f
    fy = (sprite.y - (alto / 2)).to_f
    z = MUIA_CAM_ZOOM
    # Porta chi ataca un fia' verso el centro, ma senza mostrar el bordo
    dx_min, dx_max, dy_min, dy_max = muia_cam_limiti(z, fx, fy)
    dx = ((Graphics.width / 2.0) - fx) * 0.3
    dy = ((Graphics.height * 0.38) - fy) * 0.3
    dx = dx.clamp(dx_min, dx_max) if dx_min <= dx_max
    dy = dy.clamp(dy_min, dy_max) if dy_min <= dy_max
    MuiaLotaViva.blocca do
      muia_cam_inizia
      inizio = System.uptime
      totale = MUIA_CAM_DENTRO + MUIA_CAM_FERMO + MUIA_CAM_FORA
      loop do
        t = System.uptime - inizio
        if t < MUIA_CAM_DENTRO
          k = MuiaLotaViva.facile(t / MUIA_CAM_DENTRO)
        elsif t < MUIA_CAM_DENTRO + MUIA_CAM_FERMO
          k = 1.0
        else
          k = 1 - MuiaLotaViva.dolce((t - MUIA_CAM_DENTRO - MUIA_CAM_FERMO) / MUIA_CAM_FORA)
        end
        muia_cam_applica(1 + ((z - 1) * k), fx, fy, dx * k, dy * k)
        pbUpdate
        break if t >= totale
      end
    ensure
      muia_cam_fine
    end
  end

  #-----------------------------------------------------------------------------
  # Dove se taca
  #-----------------------------------------------------------------------------
  alias muia_cam_pbAnimation pbAnimation unless method_defined?(:muia_cam_pbAnimation)
  def pbAnimation(moveID, user, targets, hitNum = 0)
    if hitNum == 0
      begin
        muia_cam_spinta(user)
      rescue
        muia_cam_fine
      end
    end
    muia_cam_pbAnimation(moveID, user, targets, hitNum)
  end

  alias muia_cam_pbHitAndHPLossAnimation pbHitAndHPLossAnimation unless method_defined?(:muia_cam_pbHitAndHPLossAnimation)
  def pbHitAndHPLossAnimation(targets)
    begin
      forza = 0
      targets.each { |t| forza = [forza, MUIA_SCOSSA_PIXEL[t[2]] || 3].max }
      muia_cam_scossa(forza)
    rescue
      muia_cam_fine
    end
    muia_cam_pbHitAndHPLossAnimation(targets)
    muia_cam_fine
  end

  alias muia_cam_pbDamageAnimation pbDamageAnimation unless method_defined?(:muia_cam_pbDamageAnimation)
  def pbDamageAnimation(battler, effectiveness = 0)
    begin
      muia_cam_scossa((MUIA_SCOSSA_PIXEL[effectiveness] || 3) - 1)
    rescue
      muia_cam_fine
    end
    muia_cam_pbDamageAnimation(battler, effectiveness)
    muia_cam_fine
  end

  # Prima de cose che move i Pokémon per conto suo, la telecamera torna a posto
  alias muia_cam_pbFaintBattler pbFaintBattler unless method_defined?(:muia_cam_pbFaintBattler)
  def pbFaintBattler(battler)
    muia_cam_fine
    muia_cam_pbFaintBattler(battler)
  end

  alias muia_cam_pbChangePokemon pbChangePokemon unless method_defined?(:muia_cam_pbChangePokemon)
  def pbChangePokemon(idxBattler, pkmn)
    muia_cam_fine
    muia_cam_pbChangePokemon(idxBattler, pkmn)
  end

  alias muia_cam_pbDisposeSprites pbDisposeSprites unless method_defined?(:muia_cam_pbDisposeSprites)
  def pbDisposeSprites
    @muia_cam_effetto = nil
    @muia_cam_orig = nil
    muia_cam_pbDisposeSprites
  end
end
