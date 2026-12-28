#===============================================================================
# Muia - Storia: el risveglio de Kyogre e Groudon (scena granda, 512x384)
#
# Le figure xe Graphics/Pictures/risv_*.png. Tuto se movi col tempo vero, donca la
# dura compagno anca se el computer xe lento. MuiaRisveglio.new.cori la mostra
# intiera (un minuto scarso, col primo e l'ultimo quadro neri).
#   @f     robe sul schermo: ciave => Roba (posto, grandeza, giro, opacità)
#   @az    animazion in corso     @pt  particele     @cam  telecamera
#===============================================================================
class MuiaRisveglio
  CELA = [340, 270, 24, 6]                 # fotograma dei do leggendari
  BOCA = { kyogre: [94, 17], groudon: [-110, -2] }   # boca rispeto al centro (170,135)
  KP, GP = [186, 150], [528, 118]
  BLU, ROSSO = "blu", "rosso"
  class Roba
    attr_accessor :s, :x, :y, :zx, :zy, :rot, :op, :par, :dx, :dy, :fisso
    def initialize(s, x, y, zx = 1.0, zy = nil, rot = 0, op = 255)
      @s = s; @x = x.to_f; @y = y.to_f; @zx = zx; @zy = zy || zx; @rot = rot; @op = op; @par = 1.0; @dx = @dy = 0.0
    end
    def zoom = @zx
    def zoom=(v); @zx = @zy = v; end
  end
  attr_reader :f
  def initialize
    @vp = Viewport.new(0, 0, 512, 384); @vp.z = 99_000
    @f = {}; @t0 = @ult = System.uptime; @az = []; @pt = []; @onde = []; @scossa = 0.0
    @cam = Roba.new(nil, 360, 232, 1.0); @tempo = { piova: 1.0, sol: 1.0, lampi: true }; @prox = 1.0
    @nero = schermo(:nero, Color.new(0, 0, 0), 900, 255); @lampo = schermo(:lampo, Color.new(255, 255, 255), 800, 0)
    @bande = [0, 1].map { |i| s = Sprite.new(@vp); b = Bitmap.new(512, 30); b.fill_rect(0, 0, 512, 30, Color.new(0, 0, 0)); s.bitmap = b; s.z = 850; s.y = i == 0 ? -30 : 384; s }
    @bz = 0.0
  end
  def t = System.uptime - @t0
  def bmp(n) = RPG::Cache.load_bitmap("Graphics/Pictures/", "risv_#{n}")
  def schermo(k, c, z, op)
    s = Sprite.new(@vp); b = Bitmap.new(512, 384); b.fill_rect(0, 0, 512, 384, c); s.bitmap = b; s.z = z; s.opacity = op
    r = Roba.new(s, 0, 0, 1.0, nil, 0, op); r.fisso = true; @f[k] = r
  end
  # nova roba, ancorada al centro (o in basso)
  def met(k, b, x, y, z, zoom = 1.0, op: 255, add: false, soto: false, rect: nil)
    cava(k); s = Sprite.new(@vp); s.bitmap = b.is_a?(Bitmap) ? b : bmp(b); s.z = z; s.blend_type = 1 if add
    s.src_rect.set(*rect) if rect
    w, h = rect ? rect[2, 2] : [s.bitmap.width, s.bitmap.height]; s.ox = w / 2; s.oy = soto ? h : h / 2
    @f[k] = Roba.new(s, x, y, zoom, nil, 0, op)
  end
  def cava(*ks) = ks.each { |k| (r = @f.delete(k)) && r.s.dispose; @az.reject! { |a| a[0].equal?(r) } if r }
  FAC = { fora: ->(p) { 1 - (1 - p)**3 }, entro: ->(p) { p**3 }, dolze: ->(p) { p * p * (3 - 2 * p) }, driz: ->(p) { p }, salto: ->(p) { q = p - 1; 1 + 2.2 * q**3 + 1.2 * q * q } }
  def movi(k, a, v, d, fac = :fora, ritardo = 0)
    r = k.is_a?(Roba) ? k : @f[k]; return if !r
    @az.reject! { |z| z[0].equal?(r) && z[1] == a } if ritardo == 0
    @az << [r, a, nil, v.to_f, t + ritardo, d.to_f, FAC[fac]]
  end
  def camera(x, y, z, d, fac = :dolze) = (movi(@cam, :x, x, d, fac); movi(@cam, :y, y, d, fac); movi(@cam, :zoom, z, d, fac))
  def son(n, v = 90, p = 100) = (pbSEPlay(n, v, p) rescue nil)
  def verso(k, p = 100) = (GameData::Species.play_cry(k, 100, p) rescue nil)
  def scossa(n) = @scossa = [@scossa, n].max
  def lampo(op = 255, d = 0.6) = (@lampo.op = op; movi(@lampo, :op, 0, d))
  def speta(s) = (fin = t + s; ag while t < fin)
  def dì(chi, s) = pbMessage("#{chi}: #{s}") { ag(false) }

  # particela: grafica, posto, velocità, vita, gravità, grandeza, adiv
  def pt(b, x, y, vx, vy, vita, g: 0, z: 60, zoom: 1.0, zf: nil, add: true, op: 255, attr: 0, rot: 0, seg: false)
    return if @pt.length > 260
    s = Sprite.new(@vp); s.bitmap = bmp(b); s.ox = s.bitmap.width / 2; s.oy = s.bitmap.height / 2; s.z = z; s.blend_type = 1 if add; s.angle = rot
    @pt << [s, x.to_f, y.to_f, vx.to_f, vy.to_f, t, vita.to_f, g, zoom, zf || zoom * 0.2, op, attr, seg]
  end
  def spruzo(x, y, n, cs, v, vita, g: 300, z: 62, zoom: 0.7, su: 0)
    n.times { a = rand * 6.283; q = v * (0.25 + rand * 0.9); pt("punto_#{cs.sample}", x, y, q * Math.cos(a), q * Math.sin(a) - su, vita * (0.5 + rand * 0.6), g: g, z: z, zoom: zoom * (0.5 + rand)) }
  end
  def fumo(x, y, n, v, c = nil) = n.times { a = rand * 6.283; pt("fumo", x + rand(40) - 20, y, v * Math.cos(a), v * Math.sin(a) * 0.5 - 24, 1.1 + rand * 0.8, z: 45, zoom: 0.3, zf: 1.2, add: false, op: 120, rot: rand(360)) }
  def onda(x, y, col, gr = 2.6, d = 0.8, z = 58, sch = 1.0)
    k = :"o#{@no = (@no || 0) + 1}"; r = met(k, "anel_#{col}", x, y, z, 0.1, add: true); @onde << [k, t, d, gr, sch]
  end
  def urlo(k, col) = (x, y = boca(k); 4.times { |i| @az << [:ciama, nil, nil, nil, t + i * 0.15, 0, proc { onda(x, y, col, 3.2, 0.9) }] })
  def dopo(s, &b) = @az << [:ciama, nil, nil, nil, t + s, 0, b]

  def boca(k)
    r = @f[k]; bx, by = BOCA[k]; a = r.rot * Math::PI / 180; bx *= r.zx; by *= r.zy
    [r.x + r.dx + bx * Math.cos(a) + by * Math.sin(a), r.y + r.dy - bx * Math.sin(a) + by * Math.cos(a)]
  end
  def poke(k, x, y, z, zoom) = met(k, k.to_s, x, y, z, zoom, rect: [0, 0, 340, 270])
  def colona(k, x) = (r = met(k, k.to_s, x, 264, 24, 1.0, soto: true, rect: [0, 0, 210, 280]); r.zy = 0.01; q = met(:"b_#{k}", k == :aqua ? "alone_bianco" : "alone_oro", x, 258, 26, 0.95, add: true, op: 0); q.zy = 0.16; movi(q, :op, 210, 0.5); r)
  def capo(k, nome, x)
    b = RPG::Cache.load_bitmap("Graphics/Characters/", nome); w, h = b.width / 4, b.height / 4
    r = met(k, b, x, 281, 42, 1.0, soto: true, rect: [0, h * 3, w, h]); r
  end
  def colpo(k, forza, dir)
    r = @f[k]; r.s.color = Color.new(255, 255, 255, 230); @bianco ||= {}; @bianco[k] = t
    r.dx = dir * 26 * forza; movi(r, :dx, 0, 0.7, :salto); r.rot = -dir * 7 * forza; movi(r, :rot, 0, 0.8, :salto); scossa(9 * forza)
  end

  def ag(input = true)
    Graphics.update; Input.update if input
    n = t; dt = [[n - (@ultt || n), 0.0].max, 0.1].min; @ultt = n
    @az.dup.each do |z|
      next if n < z[4]
      if z[0] == :ciama then @az.delete(z); z[6].call; next end
      z[2] ||= z[0].send(z[1]).to_f; p = [(n - z[4]) / z[5], 1.0].min
      z[0].send(:"#{z[1]}=", z[2] + (z[3] - z[2]) * z[6].call(p)); @az.delete(z) if p >= 1
    end
    anima(n, dt)
    # telecamera
    @scossa *= 0.03**dt; q = @scossa < 0.2 ? 0 : @scossa
    zo = [@cam.zx, 0.86].max; mx = 256 / zo; my = 192 / zo
    cx = [[@cam.x, mx + 3].max, 717 - mx].min + q * Math.sin(n * 71) * 0.9; cy = [[@cam.y, my + 2].max, 434 - my].min + q * Math.sin(n * 83 + 1) * 0.7
    cx = [[cx, mx].max, 720 - mx].min; cy = [[cy, my].max, 436 - my].min; @vista = [cx, cy, zo]
    @f.each_value do |r|
      s = r.s; s.opacity = r.op
      next if r.fisso
      s.x = ((r.x + r.dx - cx) * zo + 256).round(2); s.y = ((r.y + r.dy - cy) * zo + 192).round(2); s.zoom_x = r.zx * zo; s.zoom_y = r.zy * zo; s.angle = r.rot
    end
    @pt.reject! do |q2|
      s, x, y, vx, vy, i, vita, g, z0, z1, op, attr, seg = q2; e = n - i; next (s.dispose; true) if e > vita
      p = e / vita; k = attr > 0 ? (1 - Math.exp(-attr * e)) / attr : e
      s.x = (x + vx * k - cx) * zo + 256; s.y = (y + vy * k + g * e * e / 2 - cy) * zo + 192; s.zoom_x = s.zoom_y = (z0 + (z1 - z0) * p) * zo
      s.opacity = op * [p * 12, 1, (1 - p) * 2.2].min; false
    end
    @bande.each_with_index { |s, i| s.y = i == 0 ? -30 + 26 * @bz : 384 - 26 * @bz }
  end

  def anima(n, dt)
    @f[:mar]&.s&.bitmap = bmp("mar#{(n * 13).to_i % 16}")
    [:kyogre, :groudon].each do |k|
      r = @f[k] or next; j = (n * (k == :kyogre ? 14 : 15) * (@furia || 1.0)).to_i % 24; r.s.src_rect.set(j % 6 * 340, j / 6 * 270, 340, 270)
      r.dy = 5 * Math.sin(n * 1.7) if k == :kyogre && !@fermo
      if @bianco && (b = @bianco[k]) then a = 230 * (1 - (n - b) / 0.35); r.s.color = Color.new(255, 255, 255, [a, 0].max); @bianco.delete(k) if a <= 0 end
    end
    [:aqua, :lava].each do |k|
      r = @f[k] or next; j = (n * 14).to_i % 10; r.s.src_rect.set(j % 5 * 210, j / 5 * 280, 210, 280); next if r.zy < 0.08
      rand_n(dt * 46 * r.zy) { h = 264 - 280 * r.zy * rand; pt(k == :aqua ? "punto_bianco" : "punto_#{%w[rosso oro].sample}", r.x + rand(110) - 55, h, rand(170) - 85, -70 - rand(150), 1.0, g: 360, zoom: 0.3 + rand * 0.5) }
      rand_n(dt * 9) { pt("fumo", r.x + rand(150) - 75, 262, rand(60) - 30, -18 - rand(20), 1.3, z: 44, zoom: 0.25, zf: 0.8, add: false, op: k == :aqua ? 120 : 60, rot: rand(360)) }
    end
    # tempo: piova de una parte, brase e sol del'altra
    cx, cy, zo = @vista || [360, 232, 1.0]
    rand_n(dt * 95 * @tempo[:piova]) { x = cx - 256 / zo + rand * 560 / zo; next if x > 372 + rand(50); pt("goza", x + 30, cy - 200 / zo, -120, 700, 0.62, z: 70, zoom: 0.8 + rand * 0.6, zf: 1.0, add: false, op: 190, rot: -10) }
    rand_n(dt * 16 * @tempo[:piova]) { pt("anel_bianco", 60 + rand(290), 262 + rand(150), 0, 0, 0.5, z: 12, zoom: 0.01, zf: 0.07, op: 120) }
    rand_n(dt * 26 * @tempo[:sol]) { pt("punto_#{%w[oro rosso oro].sample}", 380 + rand(300), 430, -14 - rand(40), -50 - rand(90), 3.2, z: 66, zoom: 0.18 + rand * 0.35, zf: 0.1) }
    (r = @f[:ragi]) && (r.rot = n * 5; r.op = 150 + 50 * Math.sin(n * 1.3))
    (r = @f[:nuv]) && (r.x = 360 - (n * 16 * (@vento || 1)) % 1024 + 512; @f[:nuv2].x = r.x + (r.x > 360 ? -1024 : 1024); @f[:nuv2].op = r.op)
    if @tempo[:lampi] && n > @prox
      @prox = n + 1.4 + rand * 2.4; fulmine(60 + rand(230))
    end
    @onde.reject! { |k, i, d, gr, sch| r = @f[k]; p = (n - i) / d; next (cava(k); true) if p >= 1 || !r; q = 1 - (1 - p)**2; r.zx = 0.1 + gr * q; r.zy = r.zx * sch; r.op = 255 * (1 - p); false }
    [:gb, :gr].each { |k| (r = @f[k]) && (r.dy = 4 * Math.sin(n * 2.4 + (k == :gb ? 0 : 2)); a = @f[:"#{k}a"]; a.x = r.x; a.y = r.y; a.dy = r.dy; a.zoom = r.zx * (0.5 + 0.09 * Math.sin(n * 7)) * (@gforza || 1); a.op = r.op) }
    ragi(n, dt) if @scontro
    @ogni&.call(n, dt)
  end
  def rand_n(q) = ((q.to_i + (rand < q % 1 ? 1 : 0)).times { yield })
  def fulmine(x)
    met(:ful, "fulmine#{rand(3)}", x, 118, 8, 1.0, add: true); movi(:ful, :op, 0, 0.55, :entro)
    met(:fula, "alone_bianco", x, 70, 7, 2.4, add: true, op: 190); movi(:fula, :op, 0, 0.6); son(%w[Anim/Thunder1 Anim/Thunder3].sample, 55, 90 + rand(20))
  end
  # ragi che se spenzi: de una boca a l'altra
  def ragi(n, dt)
    ax, ay = boca(:kyogre); bx, by = boca(:groudon); p = 0.5 + @scontro * 0.13 * Math.sin(n * 2.3) + (@spinta || 0)
    mx = ax + (bx - ax) * p + rand * 5 - 2.5; my = ay + (by - ay) * p + rand * 5 - 2.5; @nodo = [mx, my]
    [[:rb, ax, ay, mx, my], [:rr, bx, by, mx, my]].each_with_index do |(k, x0, y0, x1, y1), i|
      r = @f[k] or next; l = Math.hypot(x1 - x0, y1 - y0); j = (n * 24).to_i % 8; r.s.src_rect.set(j % 2 * 256, j / 2 * 96, 256, 96)
      r.x = (x0 + x1) / 2; r.y = (y0 + y1) / 2; r.zx = (l + 12) / 256.0; r.zy = (@grosso || 0.8) * (0.92 + 0.12 * Math.sin(n * 37 + i)); r.rot = -Math.atan2(y1 - y0, x1 - x0) * 180 / Math::PI; r.s.mirror = false
    end
    [[:bb, ax, ay], [:br, bx, by]].each { |k, x, y| r = @f[k] or next; r.x = x; r.y = y; r.zoom = 0.34 + 0.05 * Math.sin(n * 41) }
    r = @f[:nodo]; r.x = mx; r.y = my; r.zoom = (0.5 + @scontro * 0.55) * (1 + 0.12 * Math.sin(n * 39)); r.rot = n * 160
    r = @f[:nodoa]; r.x = mx; r.y = my; r.zoom = 0.55 + @scontro * 0.6
    rand_n(dt * 110 * @scontro) { a = rand * 6.283; v = 120 + rand(260); pt("punto_#{%w[blu rosso bianco oro].sample}", mx, my, v * Math.cos(a), v * Math.sin(a), 0.7, g: 220, zoom: 0.3 + rand * 0.6) }
  end
  # primo pian: striscia in diagonal
  def primo_pian(k, col, dir)
    @pp ||= {}
    b = @pp[k] ||= Bitmap.new(512, 150).tap { |q|
      150.times { |y| d = 1 - ((y - 75).abs / 75.0)**2; q.fill_rect(0, y, 512, 1, Color.new((col[0] * (0.35 + d)).to_i.clamp(0, 255), (col[1] * (0.35 + d)).to_i.clamp(0, 255), (col[2] * (0.35 + d)).to_i.clamp(0, 255))) }
      70.times { |i| y = 4 + rand(142); q.fill_rect(rand(512), y, 80 + rand(260), 1, Color.new(255, 255, 255, 30 + rand(70))) } }
    fs = Sprite.new(@vp); fs.bitmap = b; fs.z = 700; fs.y = 117; m = Sprite.new(@vp); m.bitmap = bmp("muso_#{k}"); m.z = 702; m.oy = m.bitmap.height / 2; m.y = 192; m.zoom_x = m.zoom_y = 1.0
    li = [115, 266].map { |y| s = Sprite.new(@vp); q = Bitmap.new(512, 3); q.fill_rect(0, 0, 512, 3, Color.new(255, 255, 255)); s.bitmap = q; s.z = 703; s.y = y; s }
    son("Anim/PRSFX- Hyper Fang", 70, 80); i = t; ver = false
    while (e = t - i) < 1.55
      a = [e / 0.28, 1].min; a = 1 - (1 - a)**3; u = [(e - 1.3) / 0.25, 0].max; u = u**2
      ap = a * (1 - u); fs.zoom_y = ap; fs.y = 192 - 75 * ap; li[0].y = 191 - 76 * ap; li[1].y = 191 + 75 * ap; [fs, *li].each { |s| s.opacity = 255 * [ap * 3, 1].min }
      m.zoom_y = ap; m.x = (dir < 0 ? -54 : -54) + dir * (560 * (1 - a) - 26 * e) - dir * 500 * u
      (ver = true; verso(k.to_s.upcase.to_sym, 85); scossa(6)) if !ver && e > 0.3
      ag
    end
    [fs, m, *li].each(&:dispose)
  end

  def cori
    met(:ciel, "ciel", 360, 148, 2); met(:mar, "mar0", 360, 336, 10)
    met(:ragi, "ragi_sol", 520, 104, 4, 1.3, add: true); r = met(:nuv, "nuvole", 360, 66, 5, 1.0, op: 200); r.zy = 1.0; met(:nuv2, "nuvole", -664, 66, 5, 1.0, op: 200)
    met(:scoio, "scoio", 360, 304, 40); capo(:cinghio, "trainer_CINGHIO", 322); capo(:henry, "trainer_HENRY", 398)
    @cam.x = 360; @cam.y = 286; @cam.zoom = 1.7; movi(@nero, :op, 0, 1.4, :dolze); camera(360, 262, 1.25, 4.5); movi_bande(1); speta(2.6)
    dì("CINGHIO", _INTL("La mia pietra xe più granda!")); dì("HENRY", _INTL("La mia ga el certificato!"))
    pietre; nassi(:kyogre); nassi(:groudon); archei; lota; calma
    dì("CINGHIO", _INTL("Se ga distudà.")); dì("HENRY", _INTL("El certificato no copri le baterie.")); speta(0.8)
    movi(@nero, :op, 255, 0.9); movi_bande(0); speta(1.0)
    @pt.each { |q| q[0].dispose }; @f.each_value { |q| q.s.dispose }; @bande.each(&:dispose); @vp.dispose
  end
  def movi_bande(v) = (s = self; @bzr ||= Roba.new(nil, 0, 0); @bzr.x = @bz; movi(@bzr, :x, v, 0.8); @ogni = proc { @bz = @bzr.x })

  def pietre
    camera(360, 206, 1.05, 2.2)
    [[:gb, BLU, 322, -1], [:gr, ROSSO, 398, 1]].each { |k, c, x, d| met(:"#{k}a", "alone_#{c}", x, 236, 49, 0.4, add: true, op: 0); r = met(k, "gema_#{c}", x, 236, 50, 0.45, op: 0)
      movi(r, :op, 255, 0.4); movi(r, :y, 168, 1.7, :dolze); movi(r, :x, x + d * 6, 1.7); movi(r, :zoom, 0.8, 1.7) }
    son("Anim/PRSFX- Charge Beam", 80, 80); speta(1.7)
    # do colone de luce fin al ciel
    [[:lb, "ragio_blu", 316], [:lr, "ragio_rosso", 404]].each { |k, b, x| r = met(k, b, x, 40, 48, 1.3, add: true, rect: [0, 0, 256, 96]); r.rot = 90; r.zy = 0.02; movi(r, :zy, 0.5, 0.3); }
    @gforza = 1.9; lampo(200, 0.5); scossa(7); son("Anim/PRSFX- Earthquake1", 100); fulmine(150); onda(316, 168, BLU, 2.2); onda(404, 168, ROSSO, 2.2); @vento = 5; speta(0.45)
    3.times { |i| scossa(6); speta(0.35); fulmine(90 + rand(180)) }
    movi(:lb, :zy, 0, 0.4); movi(:lr, :zy, 0, 0.4); movi(:lb, :op, 0, 0.4); movi(:lr, :op, 0, 0.4); @gforza = 1.2; speta(0.35)
  end

  def nassi(k)
    ky = k == :kyogre; col = ky ? BLU : ROSSO; x, y = ky ? KP : GP; cs = ky ? %w[blu bianco blu] : %w[rosso oro oro]; co = ky ? :aqua : :lava
    camera(ky ? 262 : 458, 226, 1.22, 1.3); speta(0.7)
    # el lusor soto el mar
    r = met(:soto, "alone_#{col}", x, 268, 14, 0.3, add: true, op: 0); movi(r, :op, 255, 1.0); movi(r, :zx, 1.5, 1.3); movi(r, :zy, 0.32, 1.3); son(ky ? "Anim/PRSFX- Surf" : "Anim/PRSFX- Earth Power", 90, 70)
    7.times { |i| scossa(1.5 + i); spruzo(x, 262, 5 + i, cs, 70 + i * 20, 0.8, g: 420, su: 90 + i * 14, zoom: 0.5); onda(x, 268, col, 1.4, 1.0, 13, 0.22) if i.even?; speta(0.16) }
    colona(co, x); movi(co, :zy, 0.95, 0.55, :salto); son(ky ? "Anim/PRSFX- Hydro Pump" : "Anim/PRSFX- Eruption1", 100, 80); lampo(120, 0.4); scossa(12); spruzo(x, 256, 50, cs, 260, 1.2, g: 480, su: 170)
    speta(0.3); p = poke(k, x, y + 60, 23, 0.8); p.s.color = ky ? Color.new(4, 14, 44, 255) : Color.new(44, 6, 4, 255); p.op = 0; movi(p, :op, 235, 0.5); movi(p, :y, y, 1.0); speta(0.75)
    primo_pian(k, ky ? [24, 84, 190] : [190, 44, 20], ky ? -1 : 1)
    # fora!
    p.op = 255; p.s.z = 30; p.s.color = Color.new(0, 0, 0, 0); (@bianco ||= {})[k] = t; lampo(255, 0.7); scossa(16); movi(co, :zy, ky ? 0.3 : 0.16, 0.8); movi(co, :zx, ky ? 0.95 : 1.15, 0.8)
    p.zoom = 1.25; movi(p, :zoom, ky ? 0.92 : 0.9, 0.9); p.y = y - 34; movi(p, :y, y, 1.0, :salto); p.rot = ky ? 14 : -8; movi(p, :rot, 0, 1.1, :salto)
    spruzo(x, 190, 70, cs, 330, 1.4, g: 420, su: 80, zoom: 0.9); fumo(x, 250, 8, 60); verso(k.to_s.upcase.to_sym, 90); son("Anim/Explosion4", 80, 90); movi(:soto, :op, 0, 1.2); camera(ky ? 236 : 484, 190, 1.32, 0.35, :fora); speta(0.35)
    urlo(k, col); scossa(8); speta(0.5); camera(ky ? 262 : 458, 212, 1.15, 1.2); speta(1.0)
  end

  # le pietre sburta e i do torna ala forma arcaica
  def archei
    camera(360, 200, 0.94, 1.2); speta(1.0); @gforza = 2.4; son("Anim/PRSFX- Charge Beam", 100, 120)
    tuti = [[:kyogre, :gb, "alfa", BLU, KP], [:groudon, :gr, "omega", ROSSO, GP]]
    20.times { |i| tuti.each { |k, g, _, c, pp| r = @f[g]; a = rand * 6.283; pt("punto_#{c}", r.x + rand(12) - 6, r.y, (pp[0] - r.x) * 1.7 + rand(40) - 20, (pp[1] - r.y) * 1.7 + rand(60) - 30, 0.6, z: 63, zoom: 0.8); d = 130 + rand(40); pt("punto_#{c}", pp[0] + d * Math.cos(a), pp[1] + d * Math.sin(a), -d * 1.6 * Math.cos(a), -d * 1.6 * Math.sin(a), 0.6, z: 63, zoom: 0.7) }; speta(0.05) }
    tuti.each { |k, _, s, c, pp| r = met(:"s#{k}", "sfera_#{s}", pp[0], pp[1] + 8, 54, 0.1, add: true); movi(r, :zoom, 1.28, 0.55, :salto); r2 = met(:"a#{k}", "alone_#{c}", pp[0], pp[1], 53, 0.5, add: true, op: 0); movi(r2, :op, 255, 0.9); movi(r2, :zoom, 1.7, 0.9) }
    son("Anim/PRSFX- Solar Beam1", 90, 110); @bianco = {}; 14.times { |i| [:kyogre, :groudon].each { |k| @f[k].s.color = Color.new(255, 255, 255, i * 18) }; speta(0.06) }; scossa(5); speta(0.35)
    [:kyogre, :groudon].each { |k| @f[k].s.bitmap = bmp("#{k}1"); @f[k].s.color = Color.new(255, 255, 255, 255); @bianco[k] = t + 0.15 }
    @furia = 1.35; lampo(255, 0.9); scossa(18); son("Anim/Explosion7", 100, 90)
    tuti.each { |k, _, _, c, pp| movi(:"s#{k}", :zoom, 3.2, 0.5); movi(:"s#{k}", :op, 0, 0.45); movi(:"a#{k}", :op, 70, 1.2); onda(pp[0], pp[1], c, 3.6, 0.9); spruzo(pp[0], pp[1], 60, [c, "bianco"], 380, 1.1, g: 60, zoom: 0.9); r = @f[k]; r.zoom = r.zx * 1.25; movi(r, :zoom, 0.98, 0.9) }
    @tempo[:piova] = 1.8; @tempo[:sol] = 1.9; @gforza = 1.5; speta(0.4); verso(:KYOGRE, 75); urlo(:kyogre, BLU); speta(0.35); verso(:GROUDON, 75); urlo(:groudon, ROSSO); scossa(9); speta(0.5); speta(0.7); cava(:skyogre, :sgroudon)
  end

  def lota
    k, g = @f[:kyogre], @f[:groudon]
    # 1. Primopulsar: sfere de aqua
    camera(320, 196, 1.02, 0.6); son("Anim/PRSFX- Bubblebeam", 100, 80); bale = []
    7.times { |i| a = i * 6.283 / 7; r = met(:"b#{i}", "bala_aqua", k.x, k.y, 56, 0.1, add: true); movi(r, :zoom, 0.62, 0.35, :salto); bale << [r, a, nil, i] }
    i0 = t; og = @ogni; ax = k.x; fine = 0
    @ogni = proc { |n, dt| og.call(n, dt)
      bale.each { |b| r, a, via, i = b; next if !r
        if !via
          e = n - i0; d = 118 * [e / 0.5, 1].min; r.x = k.x + 20 + d * Math.cos(a + e * 4.5); r.y = k.y + 10 + d * 0.62 * Math.sin(a + e * 4.5); b[2] = [n, r.x, r.y] if e > 0.95 + i * 0.13
        else
          p = (n - via[0]) / 0.42; tx, ty = g.x - 40 + (i % 3) * 22, g.y + 10 + (i * 37 % 70) - 30
          r.x = via[1] + (tx - via[1]) * p; r.y = via[2] + (ty - via[2]) * p - (i.even? ? 90 : -30) * Math.sin(p * Math::PI)
          pt("punto_blu", r.x, r.y, rand(40) - 20, rand(40) - 20, 0.45, z: 55, zoom: 1.1)
          if p >= 1
            cava(:"b#{i}"); b[0] = nil; fine += 1; colpo(:groudon, 0.55, 1); onda(tx, ty, BLU, 1.1, 0.45); spruzo(tx, ty, 22, %w[blu bianco], 260, 0.8, g: 380); son("Anim/PRSFX- Hydro Cannon1", 80, 110 + i * 4) if i.even?
          end
        end } }
    speta(0.95); k.dx = 0; movi(k, :rot, -8, 0.2); camera(430, 190, 1.12, 0.6); speta(0.55); speta(0.1) while fine < 7; @ogni = og; movi(k, :rot, 0, 0.4)
    fumo(g.x, g.y + 60, 8, 60); speta(0.35)
    # 2. Spade Telluriche
    verso(:GROUDON, 80); movi(g, :dy, -46, 0.32, :fora); movi(g, :rot, -9, 0.32); camera(440, 210, 1.05, 0.4); speta(0.34); movi(g, :dy, 0, 0.13, :entro); movi(g, :rot, 0, 0.13); speta(0.13)
    scossa(17); lampo(110, 0.3); son("Anim/PRSFX- Earthquake2", 100); son("Anim/Explosion1", 90); spruzo(g.x, 262, 50, %w[rosso oro], 330, 1.1, g: 460, su: 150); onda(g.x, 262, ROSSO, 3.0, 0.8, 58, 0.25); camera(280, 212, 1.05, 0.9)
    6.times { |i| x = 448 - i * 52; z = 0.62 + i * 0.12; r = met(:"l#{i}", "lama", x, 275 + (i % 2) * 6, i < 3 ? 38 : 34, z, soto: true); r.zy = 0.02; movi(r, :zy, z, 0.2, :salto); movi(r, :zy, 0.0, 0.35, :entro, 0.75); movi(r, :op, 0, 0.3, :entro, 0.8)
      onda(x, 268, "oro", 0.9, 0.5, 36, 0.3); spruzo(x, 250, 20, %w[rosso oro oro], 230, 0.8, g: 420, su: 170); scossa(8 + i); son("Anim/Earth3", 80, 90 + i * 5) if i.even? if i == 4; speta(0.13) }
    @fermo = true; colpo(:kyogre, 1.5, -1); k.dy = -34; movi(k, :dy, 0, 0.9, :salto); son("Anim/PRSFX- Explosion", 90); spruzo(k.x + 30, k.y + 60, 50, %w[rosso oro bianco], 340, 1.0, g: 260); onda(k.x + 30, k.y + 50, "oro", 2.0, 0.6); speta(0.9); @fermo = false; 6.times { |i| cava(:"l#{i}") }
    # 3. scontro corpo a corpo
    camera(360, 190, 0.96, 0.5); movi(k, :dx, -34, 0.45, :dolze); movi(k, :rot, 10, 0.45); movi(g, :dx, 30, 0.45, :dolze); movi(g, :rot, -6, 0.45); son("Anim/PRSFX- Noble Roar1", 90, 90); speta(0.5)
    movi(k, :dx, 78, 0.2, :entro); movi(k, :rot, -10, 0.2); movi(g, :dx, -66, 0.2, :entro); movi(g, :rot, 8, 0.2); camera(360, 176, 1.3, 0.22, :entro); speta(0.2)
    lampo(255, 0.45); scossa(22); son("Anim/Explosion7", 100, 110); met(:st, "stela", 362, 172, 64, 0.7, add: true); movi(:st, :zoom, 2.3, 0.5); movi(:st, :op, 0, 0.5); movi(:st, :rot, 40, 0.5); onda(362, 172, "bianco", 3.8, 0.8); onda(362, 172, "oro", 2.4, 0.9); spruzo(362, 172, 90, %w[blu rosso oro bianco], 460, 1.1, g: 200, zoom: 0.9)
    speta(0.14); fulmine(250); [[k, -1], [g, 1]].each { |r, d| movi(r, :dx, d * 30, 0.4); movi(r, :rot, d * -9, 0.35) }; camera(360, 198, 0.94, 0.9); speta(0.5); [k, g].each { |r| movi(r, :dx, 0, 0.7, :dolze); movi(r, :rot, 0, 0.7, :dolze) }; speta(0.5)
    # 4. i do ragi
    son("Anim/PRSFX- Charge Beam", 100, 90); [[:bb, :kyogre, BLU], [:br, :groudon, ROSSO]].each { |b, q, c| x, y = boca(q); met(b, "alone_#{c}", x, y, 57, 0.05, add: true); movi(b, :zoom, 0.55, 1.0) }
    22.times { [[:kyogre, BLU], [:groudon, ROSSO]].each { |q, c| x, y = boca(q); a = rand * 6.283; d = 60 + rand(60); pt("punto_#{[c, 'bianco'].sample}", x + d * Math.cos(a), y + d * Math.sin(a), -d * 2.2 * Math.cos(a), -d * 2.2 * Math.sin(a), 0.42, z: 63, zoom: 0.7) }; speta(0.045) }
    rb = met(:rb, "ragio_blu", 0, 0, 52, 1.0, add: true, rect: [0, 0, 256, 96]); rr = met(:rr, "ragio_rosso", 0, 0, 52, 1.0, add: true, rect: [0, 0, 256, 96]); met(:nodoa, "alone_bianco", 0, 0, 57, 1.0, add: true, op: 160); met(:nodo, "stela", 0, 0, 59, 1.0, add: true)
    @scontro = 0.25; @grosso = 0.4; lampo(230, 0.4); scossa(14); son("Anim/PRSFX- Hyper Beam", 100, 90); son("Anim/PRSFX- Hydro Cannon", 100, 80); movi(k, :dx, -10, 0.3); movi(g, :dx, 10, 0.3)
    camera(360, 186, 1.32, 3.2, :entro); 14.times { |i| @scontro = 0.25 + i * 0.055; @grosso = 0.4 + i * 0.03; scossa(4 + i * 0.55); (fulmine(80 + rand(250)); onda(*@nodo, "bianco", 1.8, 0.6)) if i % 4 == 2 if i == 8; speta(0.22) }
    son("Anim/PRSFX- Solar Beam2", 100, 80); movi(:nodoa, :op, 255, 0.4); movi(@lampo, :op, 255, 0.45, :entro); speta(0.46)
  end

  def calma
    @scontro = nil; cava(:rb, :rr, :nodo, :nodoa, :bb, :br, :akyogre, :agroudon); @furia = 0.8; @gforza = 0.0; @vento = 1; @tempo = { piova: 0.7, sol: 0.7, lampi: false }
    [:kyogre, :groudon].each { |q| r = @f[q]; r.s.bitmap = bmp(q.to_s); r.dx = 0; r.zoom = 0.9 }; @pt.each { |q| q[0].dispose }; @pt.clear
    @cam.x = 360; @cam.y = 200; @cam.zoom = 1.05; son("Anim/PRSFX- Explosion", 100, 70); scossa(20); 3.times { |i| dopo(i * 0.12) { onda(360, 180, %w[bianco blu rosso][i], 5.0, 1.4) } }
    spruzo(360, 180, 110, %w[blu rosso oro bianco], 420, 2.2, g: 130, zoom: 0.8); movi(@lampo, :op, 0, 1.8, :dolze); camera(360, 224, 1.0, 3.0)
    [:gb, :gr].each { |q| @f[q].s.tone = Tone.new(-60, -60, -60, 220); movi(q, :y, 262, 1.6, :entro); movi(q, :op, 0, 0.4, :entro, 1.5) }; speta(1.7)
    [:cinghio, :henry].each_with_index { |q, i| @f[q].s.src_rect.y = 0; movi(q, :dy, -14, 0.13, :fora, i * 0.1); movi(q, :dy, 0, 0.13, :entro, 0.13 + i * 0.1) if false }
    speta(0.9); camera(360, 236, 1.0, 1.6); speta(1.2)
  end
end
