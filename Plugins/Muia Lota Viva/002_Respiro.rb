#===============================================================================
# Muia - Lota Viva: i Pokémon respira (e quei che svola ondeza)
#
# Solo zoom e un pochi de pixel in su/zo, calcolai ogni frame: no costa gnente.
# Se qualcun altro sta movendo el Pokémon (mossa, entrada, KO, Volo/Fossa...)
# el respiro se ferma e po' riparti pian pian, cussì no se pesta i pie.
#===============================================================================
class Battle::Scene::BattlerSprite
  MUIA_RESPIRO_AMP   = 0.022   # quanto se gonfia (2,2%)
  MUIA_RESPIRO_TEMPO = 2.4     # secondi per un respiro
  MUIA_SVOLO_PIXEL   = 4       # quanto ondeza chi svola
  MUIA_SVOLO_TEMPO   = 1.7

  alias muia_viva_respiro_update update unless method_defined?(:muia_viva_respiro_update)
  def update
    muia_viva_respiro_update
    muia_viva_respiro if MuiaLotaViva::RESPIRO && !@muia_respiro_rotto
  end

  def muia_viva_respiro
    return if !@_iconBitmap || !@pkmn || disposed?
    # Pokémon novo: calcolemo una volta se svola e el suo ritmo
    if !@muia_pkmn.equal?(@pkmn)
      @muia_pkmn  = @pkmn
      @muia_vola  = muia_viva_vola?
      @muia_fase  = (@index * 1.3) + ((@pkmn.species.to_s.hash % 100) / 100.0 * Math::PI)
      @muia_ritmo = MUIA_RESPIRO_TEMPO + ((@pkmn.species.to_s.length % 5) * 0.12)
    end
    zx = self.zoom_x
    zy = self.zoom_y
    # Zoom cambià da qualcun altro (animazion): quel xe el novo punto de partenza
    if @muia_scr_zx.nil? || (zx - @muia_scr_zx).abs > 0.0005 || (zy - @muia_scr_zy).abs > 0.0005
      @muia_base_zx = ((zx - 1.0).abs < 0.05) ? 1.0 : zx
      @muia_base_zy = ((zy - 1.0).abs < 0.05) ? 1.0 : zy
      @muia_scr_zx = zx
      @muia_scr_zy = zy
      @muia_peso = 0.0
    end
    ora = System.uptime
    if MuiaLotaViva.occupato? || (respond_to?(:muia_via) && muia_via) || !self.visible
      @muia_peso = 0.0
      @muia_ultimo = ora
      return
    end
    dt = (@muia_ultimo) ? (ora - @muia_ultimo).clamp(0.0, 0.1) : 0.0
    @muia_ultimo = ora
    @muia_peso = [(@muia_peso || 0.0) + (dt * 2.0), 1.0].min   # riparti in mezo secondo
    peso = MuiaLotaViva.dolce(@muia_peso)
    amp = MUIA_RESPIRO_AMP * ((@index.even?) ? 0.8 : 1.0)   # quei de schena un fia' de meno
    s = Math.sin(((ora / @muia_ritmo) * 2 * Math::PI) + @muia_fase) * peso
    nzx = @muia_base_zx * (1 - (amp * 0.45 * s))
    nzy = @muia_base_zy * (1 + (amp * s))
    self.zoom_x = nzx
    self.zoom_y = nzy
    @muia_scr_zx = self.zoom_x
    @muia_scr_zy = self.zoom_y
    # Chi svola: su e zo (sora el movimento del "toca a ti" de Essentials)
    if @muia_vola
      v = (Math.sin(((ora / MUIA_SVOLO_TEMPO) * 2 * Math::PI) + @muia_fase) + 1) / 2.0
      @spriteYExtra -= (v * MUIA_SVOLO_PIXEL * peso).round
      @updating = true
      self.y = self.y
      @updating = false
    end
  rescue StandardError
    @muia_respiro_rotto = true   # se qualcossa no va, el respiro se spegni e basta
    @updating = false
  end

  def muia_viva_vola?
    begin
      return true if @pkmn.types.include?(:FLYING)
      return true if @pkmn.hasAbility?(:LEVITATE)
      m = GameData::SpeciesMetrics.get_species_form(@pkmn.species, @pkmn.form)
      return true if m && m.front_sprite_altitude.to_i > 0
    rescue
    end
    return false
  end
end
