#===============================================================================
# Muia - Lota Viva: entrada col "potere" del tipo
#
# Quando un Pokémon riva in campo (mandà fora o selvadego che se mostra):
#   - el se ilumina del color del suo primo tipo e se gonfia un atimo
#   - un anel de energia se slarga per tera soto de lu
#   - una luse drio de lu e sintile che va su
# Dura poco più de mezo secondo. Con "Animazioni lota" spente no se vedi.
#===============================================================================
class Battle::Scene
  MUIA_ENTRADA_TEMPO   = 0.65
  MUIA_ENTRADA_SINTILE = 14

  alias muia_viva_pbSendOutBattlers pbSendOutBattlers unless method_defined?(:muia_viva_pbSendOutBattlers)
  def pbSendOutBattlers(sendOuts, startBattle = false)
    muia_viva_pbSendOutBattlers(sendOuts, startBattle)
    begin
      muia_viva_entrada(sendOuts.map { |b| b[0] })
    rescue
    end
  end

  alias muia_viva_pbBattleIntroAnimation pbBattleIntroAnimation unless method_defined?(:muia_viva_pbBattleIntroAnimation)
  def pbBattleIntroAnimation
    muia_viva_pbBattleIntroAnimation
    return if @battle.trainerBattle?
    begin
      idx = []
      @battle.sideSizes[1].times do |i|
        idx.push((2 * i) + 1) if @battle.battlers[(2 * i) + 1]
      end
      muia_viva_entrada(idx)
    rescue
    end
  end

  # Anche el respiro se ferma durante Volo/Fossa (021_Volo_Lota)
  if method_defined?(:muia_volo_moto)
    alias muia_viva_muia_volo_moto muia_volo_moto unless method_defined?(:muia_viva_muia_volo_moto)
    def muia_volo_moto(*args)
      MuiaLotaViva.blocca { muia_viva_muia_volo_moto(*args) }
    end
  end

  def muia_viva_entrada(indici)
    return if !MuiaLotaViva::ENTRADA || !@battle.showAnims
    rng = MuiaLotaViva.rng
    efeti = []
    indici.each do |i|
      sp = @sprites["pokemon_#{i}"]
      next if !sp || sp.disposed? || !sp.visible || !sp.bitmap || !sp.pkmn
      next if sp.respond_to?(:muia_via) && sp.muia_via
      col = MuiaLotaViva.colore_tipo(sp.pkmn)
      alto = sp.bitmap.height * sp.zoom_y
      largo = sp.bitmap.width * sp.zoom_x
      e = { sprite: sp, colore: col, zx: sp.zoom_x, zy: sp.zoom_y, extra: [] }
      # Luse drio el Pokémon
      luse = Sprite.new(@viewport)
      luse.bitmap = MuiaLotaViva.bitmap(:luse)
      luse.ox = luse.bitmap.width / 2
      luse.oy = luse.bitmap.height / 2
      luse.x = sp.x
      luse.y = sp.y - (alto * 0.45)
      luse.z = sp.z - 1
      luse.blend_type = 1
      luse.color = Color.new(col.red, col.green, col.blue, 190)
      luse.opacity = 0
      e[:luse] = luse
      e[:luse_mis] = [largo, alto].max / luse.bitmap.width.to_f * 0.8
      e[:extra].push(luse)
      # Anel per tera
      anel = Sprite.new(@viewport)
      anel.bitmap = MuiaLotaViva.bitmap(:anel)
      anel.ox = anel.bitmap.width / 2
      anel.oy = anel.bitmap.height / 2
      anel.x = sp.x
      anel.y = sp.y - 4
      anel.z = sp.z - 1
      anel.blend_type = 1
      anel.color = Color.new(col.red, col.green, col.blue, 120)
      anel.opacity = 0
      e[:anel] = anel
      e[:anel_mis] = [largo * 0.6, 64].max / anel.bitmap.width.to_f * 1.6
      e[:extra].push(anel)
      # Sintile
      e[:sintile] = []
      MUIA_ENTRADA_SINTILE.times do
        s = Sprite.new(@viewport)
        s.bitmap = MuiaLotaViva.bitmap(:punto)
        s.ox = s.bitmap.width / 2
        s.oy = s.bitmap.height / 2
        s.z = sp.z + 1
        s.blend_type = 1
        s.color = Color.new(col.red, col.green, col.blue, 110)
        s.opacity = 0
        x0 = sp.x + ((rng.rand - 0.5) * largo * 0.9)
        y0 = sp.y - (rng.rand * alto * 0.35)
        e[:sintile].push([s, x0, y0, 40 + rng.rand(70), rng.rand * 0.25, 0.8 + (rng.rand * 1.0)])
        e[:extra].push(s)
      end
      efeti.push(e)
    end
    return if efeti.empty?
    MuiaLotaViva.blocca do
      inizio = System.uptime
      loop do
        t = (System.uptime - inizio) / MUIA_ENTRADA_TEMPO
        efeti.each { |e| muia_viva_entrada_frame(e, [t, 1.0].min) }
        pbUpdate
        break if t >= 1
      end
    ensure
      efeti.each do |e|
        e[:extra].each { |s| s.dispose if !s.disposed? }
        sp = e[:sprite]
        next if sp.disposed?
        sp.color = Color.new(0, 0, 0, 0)
        sp.zoom_x = e[:zx]
        sp.zoom_y = e[:zy]
      end
    end
  end

  def muia_viva_entrada_frame(e, t)
    sp = e[:sprite]
    col = e[:colore]
    # El Pokémon: lampo del color del tipo e un "gonfiarse" de potere
    if !sp.disposed?
      lampo = (t < 0.15) ? t / 0.15 : (1 - ((t - 0.15) / 0.85))**2
      sp.color = Color.new(col.red, col.green, col.blue, (225 * lampo).to_i)
      pop = Math.sin([t / 0.55, 1.0].min * Math::PI) * 0.08
      sp.zoom_x = e[:zx] * (1 + pop)
      sp.zoom_y = e[:zy] * (1 + pop)
    end
    # Luse drio
    l = e[:luse]
    k = MuiaLotaViva.facile(t / 0.5)
    l.zoom_x = l.zoom_y = e[:luse_mis] * (0.5 + (0.7 * k))
    l.opacity = (t < 0.2) ? (255 * t / 0.2) : (255 * (1 - ((t - 0.2) / 0.8)))
    # Anel che se slarga per tera
    a = e[:anel]
    k = MuiaLotaViva.facile(t)
    a.zoom_x = e[:anel_mis] * (0.2 + (0.9 * k))
    a.zoom_y = a.zoom_x * 0.32
    a.opacity = 255 * (1 - t)
    # Sintile che va su
    e[:sintile].each do |s, x0, y0, su, ritardo, mis|
      tt = (t - ritardo) / (1 - ritardo)
      if tt <= 0
        s.opacity = 0
        next
      end
      s.x = x0 + (Math.sin((tt * 6) + x0) * 4)
      s.y = y0 - (su * MuiaLotaViva.facile(tt))
      s.zoom_x = s.zoom_y = mis * (1 - (tt * 0.5))
      s.opacity = (tt < 0.2) ? 255 * tt / 0.2 : 255 * (1 - tt)
    end
  end
end
