#===============================================================================
# Muia - Storia: el tempo se vedi in lota (1.78)
#
# Prima, quando un Pokémon usava Pioggiadanza, Giornodisole, Grandine o
# Terrempesta (o un'abilità come Piovischio, Siccità, Sabbiafiume, Scendineve,
# Mare Primordiale, Terra Estrema, Flusso Delta) se vedeva solo un lampo de
# animazion e po' basta. Desso el tempo resta sul campo fin che el dura:
#
#   Pioggia / Pioggia forte  -> gocie che vien zo (più fite e scuro se forte)
#   Sol / Sol che brusa      -> luse calda, ragi che gira, el campo che lusi
#   Terrempesta             -> sabia che svola de traverso, aria color sabia
#   Grandine                -> grani de giazo che vien zo, aria fredda
#   Vento forte (Flusso Delta) -> strisse de vento
#   Ciel Ombra (Pokémon ombra) -> ciel viola scuro
#
# Quando el tempo cambia o finissi, l'efeto sfuma via pian pian.
# Con Antimeteo o Riparo in campo no se vedi gnente,
# perché el tempo no conta.
#===============================================================================
module MuiaMeteoLota
  W = Settings::SCREEN_WIDTH
  H = Settings::SCREEN_HEIGHT
  Z = 100   # sora i Pokémon (50 circa), soto i riquadri (150) e i messaggi (195)

  TIPI = {
    :Rain        => :pioggia,
    :HeavyRain   => :pioggia_forte,
    :Sun         => :sol,
    :HarshSun    => :sol_forte,
    :Sandstorm   => :sabia,
    :Hail        => :grandine,
    :Snow        => :grandine,
    :StrongWinds => :vento,
    :ShadowSky   => :ombra
  }

  module_function

  def tipo_per(battle)
    return nil if !battle
    meteo = (battle.respond_to?(:pbWeather)) ? battle.pbWeather : battle.field.weather
    return TIPI[meteo]
  end

  #-----------------------------------------------------------------------------
  # Disegni (fati una volta sola par lota)
  #-----------------------------------------------------------------------------
  def bitmap_pioggia(n, colore, lungo)
    bmp = Bitmap.new(128, 128)
    n.times do
      x = rand(128)
      y = rand(128)
      lungo.times do |i|
        # strissa in diagonal (el vento la tira un fia' a sinistra)
        bmp.fill_rect((x - (i / 3)) % 128, (y + i) % 128, 1, 1, colore)
      end
    end
    return bmp
  end

  def bitmap_grani(n, colori, mis)
    bmp = Bitmap.new(128, 128)
    n.times do
      x = rand(128)
      y = rand(128)
      c = colori[rand(colori.length)]
      bmp.fill_rect(x, y, mis, mis, c)
      bmp.fill_rect(x + 1, y + 1, [mis - 1, 1].max, [mis - 1, 1].max, Color.new(255, 255, 255, 230)) if mis > 2
    end
    return bmp
  end

  def bitmap_strisse(n, colore, lungo)
    bmp = Bitmap.new(256, 128)
    n.times do
      x = rand(256)
      y = rand(128)
      l = lungo / 2 + rand(lungo)
      bmp.fill_rect(x, y, [l, 256 - x].min, 1, colore)
    end
    return bmp
  end

  def bitmap_tinta(colore)
    bmp = Bitmap.new(W, H)
    bmp.fill_rect(0, 0, W, H, colore)
    return bmp
  end

  # Luse tonda sfumada (picia, po' ingrandida)
  def bitmap_luse(r, g, b)
    d = 64
    bmp = Bitmap.new(d, d)
    c = d / 2.0
    d.times do |y|
      d.times do |x|
        dist = Math.sqrt(((x - c) ** 2) + ((y - c) ** 2)) / c
        next if dist >= 1
        a = ((1 - dist) ** 2) * 255
        bmp.set_pixel(x, y, Color.new(r, g, b, a.to_i))
      end
    end
    return bmp
  end

  # Ragio: un cuneo longo che sfuma
  def bitmap_ragio
    bmp = Bitmap.new(320, 24)
    320.times do |x|
      f = 1 - (x / 320.0)
      half = (2 + (x * 10 / 320)).to_i
      a = (f * 150).to_i
      next if a <= 0
      bmp.fill_rect(x, 12 - half, 1, half * 2, Color.new(255, 240, 170, a))
    end
    return bmp
  end

  #-----------------------------------------------------------------------------
  # Strati: ogni strato xe un hash con :sprite, :base (opacità piena) e
  # :moto (proc che lo move col tempo)
  #-----------------------------------------------------------------------------
  def crea(tipo, viewport)
    strati = []
    piano = lambda do |bmp, base, vx, vy, z = 0, blend = 0|
      p = Plane.new(viewport)
      p.bitmap = bmp
      p.z = Z + z
      p.blend_type = blend
      p.opacity = 0
      strati << { :sprite => p, :base => base, :bmp => bmp,
                  :moto => proc { |t|
                    p.ox = ((t * vx) % bmp.width).to_i
                    p.oy = ((t * vy) % bmp.height).to_i
                  } }
    end
    tinta = lambda do |colore, base, blend = 0|
      s = Sprite.new(viewport)
      bmp = bitmap_tinta(colore)
      s.bitmap = bmp
      s.z = Z - 1
      s.blend_type = blend
      s.opacity = 0
      strati << { :sprite => s, :base => base, :bmp => bmp }
    end
    case tipo
    when :pioggia, :pioggia_forte
      forte = (tipo == :pioggia_forte)
      tinta.call(Color.new(10, 20, 60), forte ? 110 : 60)
      piano.call(bitmap_pioggia(forte ? 22 : 12, Color.new(170, 190, 255, 150), 10), 255, 60, -420, 1)
      piano.call(bitmap_pioggia(forte ? 16 : 8, Color.new(210, 225, 255, 210), 16), 255, 100, -700, 2)
      piano.call(bitmap_pioggia(14, Color.new(200, 215, 255, 190), 18), 255, 120, -820, 3) if forte
    when :sol, :sol_forte
      forte = (tipo == :sol_forte)
      tinta.call(Color.new(90, 60, 0), forte ? 120 : 80, 1)   # 1 = somma: el campo lusi
      # Luse granda in alto
      luse = Sprite.new(viewport)
      lbmp = bitmap_luse(255, 230, 150)
      luse.bitmap = lbmp
      luse.ox = 32
      luse.oy = 32
      luse.x = W - 70
      luse.y = 20
      luse.zoom_x = luse.zoom_y = 6
      luse.z = Z + 1
      luse.blend_type = 1
      luse.opacity = 0
      strati << { :sprite => luse, :base => forte ? 230 : 180, :bmp => lbmp,
                  :polso => proc { |t| 0.8 + (0.2 * Math.sin(t * 2.2)) } }
      # Ragi che gira pian
      rbmp = bitmap_ragio
      6.times do |i|
        r = Sprite.new(viewport)
        r.bitmap = rbmp
        r.ox = 0
        r.oy = 12
        r.x = W - 70
        r.y = 20
        r.z = Z + 2
        r.blend_type = 1
        r.opacity = 0
        ang0 = 150 + (i * 14)
        vel = (i.even?) ? 3 : -2
        strati << { :sprite => r, :base => forte ? 150 : 110, :bmp => (i == 0) ? rbmp : nil,
                    :moto => proc { |t| r.angle = ang0 + (Math.sin((t * 0.4) + i) * 6) + (vel * Math.sin(t * 0.2)) },
                    :polso => proc { |t| 0.6 + (0.4 * Math.sin((t * 1.5) + (i * 1.7)).abs) } }
      end
    when :sabia
      tinta.call(Color.new(190, 150, 80), 90)
      sab = [Color.new(220, 180, 110, 220), Color.new(190, 150, 90, 220), Color.new(240, 210, 150, 200)]
      piano.call(bitmap_grani(60, sab, 2), 255, 420, -60, 1)
      piano.call(bitmap_grani(30, sab, 3), 255, 650, -110, 2)
      piano.call(bitmap_strisse(10, Color.new(230, 200, 140, 120), 60), 200, 520, -40, 3)
    when :grandine
      tinta.call(Color.new(170, 200, 255), 45, 1)
      gia = [Color.new(200, 230, 255, 240), Color.new(240, 250, 255, 250)]
      piano.call(bitmap_grani(16, gia, 3), 255, 70, -300, 1)
      piano.call(bitmap_grani(10, gia, 4), 255, 110, -480, 2)
    when :vento
      piano.call(bitmap_strisse(14, Color.new(235, 245, 255, 150), 70), 220, 700, -20, 1)
      piano.call(bitmap_strisse(8, Color.new(255, 255, 255, 190), 110), 220, 1000, -35, 2)
    when :ombra
      tinta.call(Color.new(40, 0, 60), 120)
      piano.call(bitmap_grani(18, [Color.new(120, 60, 160, 160)], 2), 200, -20, 40, 1)
    end
    return strati
  end
end

class Battle::Scene
  alias muia_meteo_pbFrameUpdate pbFrameUpdate unless method_defined?(:muia_meteo_pbFrameUpdate)
  def pbFrameUpdate(cw = nil)
    muia_meteo_pbFrameUpdate(cw)
    muia_meteo_aggiorna rescue nil
  end

  alias muia_meteo_pbEndBattle pbEndBattle unless method_defined?(:muia_meteo_pbEndBattle)
  def pbEndBattle(result)
    muia_meteo_libera
    muia_meteo_pbEndBattle(result)
  end

  alias muia_meteo_pbDisposeSprites pbDisposeSprites unless method_defined?(:muia_meteo_pbDisposeSprites)
  def pbDisposeSprites
    muia_meteo_libera
    muia_meteo_pbDisposeSprites
  end

  def muia_meteo_aggiorna
    return if !@battle || !@viewport || @viewport.disposed?
    ora = System.uptime
    dt = (@muia_meteo_ultimo) ? [ora - @muia_meteo_ultimo, 0.1].min : 0
    @muia_meteo_ultimo = ora
    @muia_meteo_alfa ||= 0.0
    vol = MuiaMeteoLota.tipo_per(@battle)
    if vol != @muia_meteo_tipo
      # Prima sfuma via quel vecio, po' parti quel novo
      @muia_meteo_alfa -= dt * 2.5
      if @muia_meteo_alfa <= 0 || !@muia_meteo_strati
        muia_meteo_libera
        @muia_meteo_tipo = vol
        @muia_meteo_strati = (vol) ? MuiaMeteoLota.crea(vol, @viewport) : nil
        @muia_meteo_alfa = 0.0
      end
    elsif @muia_meteo_alfa < 1
      @muia_meteo_alfa = [@muia_meteo_alfa + (dt * 1.5), 1.0].min
    end
    return if !@muia_meteo_strati
    @muia_meteo_strati.each do |s|
      sp = s[:sprite]
      next if sp.disposed?
      s[:moto]&.call(ora)
      f = (s[:polso]) ? s[:polso].call(ora) : 1
      sp.opacity = (s[:base] * @muia_meteo_alfa * f).to_i
    end
  end

  def muia_meteo_libera
    @muia_meteo_strati&.each do |s|
      s[:sprite].dispose if !s[:sprite].disposed?
      s[:bmp].dispose if s[:bmp] && !s[:bmp].disposed?
    end
    @muia_meteo_strati = nil
    @muia_meteo_tipo = nil
    @muia_meteo_alfa = 0.0
  end
end
