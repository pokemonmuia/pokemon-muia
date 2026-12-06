#===============================================================================
# Muia - Lota Viva: schermata "VS" prima dele lote coi allenadori
#
# Per tuti i allenadori che no ga zà un VS suo (quei HGSS/Kanto, Rocket ecc.
# resta come prima perché i ga priorità più alta). Fata tuta col codice:
#   1. lampo e el mondo se scurissi
#   2. do bande (rossa per l'avversario, azura per ti) entra coi strissi che
#      score, come in velocità
#   3. l'allenador entra in ombra, ti dal'altra parte
#   4. "VS" che sbati in mezo (el schermo trema) e l'allenador se ilumina
#   5. lampo bianco e via in lota
# Dura circa 2 secondi. Va anche per le lote online (contro l'altro zogador).
#===============================================================================
module MuiaLotaViva
  VS_TEMPO = 2.15

  module_function

  def vs_file_allenador(tipo)
    return nil if !tipo
    f = GameData::TrainerType.front_sprite_filename(tipo) rescue nil
    return nil if !f || !pbResolveBitmap(f)
    return f
  end

  def vs_possibile?(battle_type, foe)
    return false if !VS
    return false if ![1, 3].include?(battle_type)
    return false if !foe.is_a?(Array) || foe.empty? || !foe[0]
    return !vs_file_allenador(foe[0].trainer_type).nil?
  rescue
    return false
  end

  # Banda con sfumadura e strissi (larga el dopio del schermo, per farla scorer)
  def vs_banda(alto, c1, c2)
    b = Bitmap.new(W * 2, alto)
    alto.times do |y|
      k = (y.to_f / (alto - 1))
      k = 1 - ((k - 0.5).abs * 2)   # più ciaro in mezo
      r = c1.red + ((c2.red - c1.red) * k)
      g = c1.green + ((c2.green - c1.green) * k)
      bl = c1.blue + ((c2.blue - c1.blue) * k)
      b.fill_rect(0, y, W * 2, 1, Color.new(r, g, bl))
    end
    rng = MuiaLotaViva.rng
    24.times do
      x = rng.rand(W)
      y = 4 + rng.rand(alto - 8)
      l = 40 + rng.rand(160)
      a = 70 + rng.rand(120)
      [x, x + W].each { |xx| b.fill_rect(xx, y, l, 1 + rng.rand(2), Color.new(255, 255, 255, a)) }
    end
    b.fill_rect(0, 0, W * 2, 3, Color.new(255, 255, 255, 220))
    b.fill_rect(0, alto - 3, W * 2, 3, Color.new(255, 255, 255, 220))
    return b
  end

  def vs_testo(testo, largo, alto, mis, colore, bordo = 2)
    b = Bitmap.new(largo, alto)
    pbSetSystemFont(b)
    b.font.size = mis
    b.font.bold = true
    b.font.color = Color.new(20, 20, 30)
    # bordo scuro: 8 direzion (no tuti i pixel, che nel browser xe lento)
    [[-1, -1], [0, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [0, 1], [1, 1]].each do |ox, oy|
      b.draw_text(ox * bordo, oy * bordo, largo, alto, testo, 1)
    end
    b.font.color = colore
    b.draw_text(0, 0, largo, alto, testo, 1)
    return b
  end

  def vs_animazione(viewport, foe)
    sprites = []
    bitmaps = []
    nuovo = lambda do |bmp, z|
      s = Sprite.new(viewport)
      s.bitmap = bmp
      s.z = z
      sprites.push(s)
      bitmaps.push(bmp) if bmp
      next s
    end
    begin
      # Scuro sora el mondo
      nero = nuovo.call(Bitmap.new(W, H), 1)
      nero.bitmap.fill_rect(0, 0, W, H, Color.new(0, 0, 0))
      nero.opacity = 0
      # Bande
      ba = 118
      banda_foe = nuovo.call(vs_banda(ba, Color.new(150, 20, 30), Color.new(250, 90, 60)), 2)
      banda_foe.src_rect = Rect.new(0, 0, W, ba)
      banda_foe.y = 34
      banda_pl = nuovo.call(vs_banda(ba, Color.new(20, 60, 160), Color.new(70, 170, 255)), 2)
      banda_pl.src_rect = Rect.new(0, 0, W, ba)
      banda_pl.y = H - 34 - ba
      # Allenadori (avversari: fin a 2)
      foe_sp = []
      foe.first(2).each_with_index do |tr, i|
        f = vs_file_allenador(tr.trainer_type)
        next if !f
        bmp = Bitmap.new(f)
        s = nuovo.call(bmp, 4 - i)
        fw = (bmp.width > bmp.height * 2) ? bmp.width / 5 : bmp.width   # strissa animada: primo frame
        s.src_rect = Rect.new(0, 0, fw, bmp.height)
        s.ox = fw / 2
        s.oy = bmp.height
        s.zoom_x = s.zoom_y = 1.3
        s.color = Color.new(0, 0, 0, 255)
        foe_sp.push([s, W - 110 - (i * 90), banda_foe.y + ba + 8 - (i * 6)])
      end
      pl_sp = nil
      pf = vs_file_allenador($player&.trainer_type)
      if pf
        bmp = Bitmap.new(pf)
        s = nuovo.call(bmp, 4)
        fw = (bmp.width > bmp.height * 2) ? bmp.width / 5 : bmp.width
        s.src_rect = Rect.new(0, 0, fw, bmp.height)
        s.ox = fw / 2
        s.oy = bmp.height
        s.mirror = true
        s.zoom_x = s.zoom_y = 1.3
        pl_sp = [s, 110, banda_pl.y + ba + 8]
      end
      # Nomi
      nome_foe = foe.first(2).map { |t| t.name }.join(" & ")
      t_foe = nuovo.call(vs_testo(nome_foe, 260, 32, 26, Color.new(255, 255, 255)), 6)
      t_foe.x = 24
      t_foe.y = banda_foe.y + ba - 40
      t_foe.opacity = 0
      nome_pl = ($player) ? $player.name : ""
      t_pl = nuovo.call(vs_testo(nome_pl, 260, 32, 26, Color.new(255, 255, 255)), 6)
      t_pl.x = W - 24 - 260
      t_pl.y = banda_pl.y + 8
      t_pl.opacity = 0
      # VS
      vs = nuovo.call(vs_testo("VS", 200, 110, 92, Color.new(255, 214, 40), 4), 8)
      vs.ox = 100
      vs.oy = 55
      vs.x = W / 2
      vs.y = H / 2
      vs.opacity = 0
      # Lampo iniziale
      viewport.color = Color.new(255, 255, 255, 255)
      pbSEPlay("Vs flash") rescue nil
      sbatu = false
      inizio = System.uptime
      loop do
        t = System.uptime - inizio
        # lampo che va via
        viewport.color = Color.new(255, 255, 255, (255 * (1 - (t / 0.18))).clamp(0, 255)) if t < 0.2
        nero.opacity = (190 * (t / 0.2)).clamp(0, 190)
        # bande che entra (0,1-0,35) e po' i strissi score
        k = MuiaLotaViva.facile((t - 0.1) / 0.25)
        banda_foe.x = (W * (1 - k)).round
        banda_pl.x = (-W * (1 - k)).round
        scorr = ((t * 900) % W).to_i
        banda_foe.src_rect.x = scorr
        banda_pl.src_rect.x = W - scorr
        # allenadori che entra (0,25-0,6)
        k = MuiaLotaViva.facile((t - 0.25) / 0.35)
        foe_sp.each do |s, fx, fy|
          s.x = (fx + ((W + 60 - fx) * (1 - k))).round
          s.y = fy
        end
        if pl_sp
          pl_sp[0].x = (pl_sp[1] - ((pl_sp[1] + 100) * (1 - k))).round
          pl_sp[0].y = pl_sp[2]
        end
        t_foe.opacity = t_pl.opacity = (255 * ((t - 0.5) / 0.2)).clamp(0, 255)
        # VS che sbati (0,6)
        if t >= 0.6
          kv = MuiaLotaViva.facile((t - 0.6) / 0.16)
          vs.opacity = 255
          vs.zoom_x = vs.zoom_y = 3.0 - (2.0 * kv)
          if kv >= 1 && !sbatu
            sbatu = true
            pbSEPlay("Vs sword") rescue nil
            viewport.color = Color.new(255, 255, 255, 140)
          end
          if sbatu
            ts = t - 0.76
            f = [1 - (ts / 0.3), 0].max
            vs.x = (W / 2) + (Math.sin(ts * 80) * 6 * f)
            vs.y = (H / 2) + (Math.cos(ts * 65) * 4 * f)
            viewport.color = Color.new(255, 255, 255, (140 * f).to_i) if ts < 0.35
            # pulsa piano dopo
            vs.zoom_x = vs.zoom_y = 1 + (Math.sin(ts * 9) * 0.04) if ts > 0.3
          end
        end
        # l'allenador se ilumina (0,95)
        if t >= 0.95
          ki = ((t - 0.95) / 0.15).clamp(0.0, 1.0)
          foe_sp.each do |s, _fx, _fy|
            s.color = (ki < 1) ? Color.new(255, 255, 255, (255 * (1 - ki)).to_i) : Color.new(0, 0, 0, 0)
          end
        end
        # lampo finale e nero
        if t >= VS_TEMPO - 0.4
          kf = ((t - (VS_TEMPO - 0.4)) / 0.25).clamp(0.0, 1.0)
          if kf < 1
            viewport.color = Color.new(255, 255, 255, (255 * kf).to_i)
          else
            kn = ((t - (VS_TEMPO - 0.15)) / 0.15).clamp(0.0, 1.0)
            viewport.color = Color.new((255 * (1 - kn)).to_i, (255 * (1 - kn)).to_i, (255 * (1 - kn)).to_i, 255)
          end
        end
        Graphics.update
        Input.update
        break if t >= VS_TEMPO
      end
    ensure
      viewport.color = Color.new(0, 0, 0, 255)   # schermo nero: la lota parti da qua
      sprites.each { |s| s.dispose if !s.disposed? }
      bitmaps.each { |b| b.dispose if !b.disposed? }
    end
  end
end

#===============================================================================
# Registrada con priorità 40: i VS che ga zà la so grafica (60) vinzi sempre
#===============================================================================
SpecialBattleIntroAnimations.register("muia_vs_animation", 40,
  proc { |battle_type, foe, location|
    next MuiaLotaViva.vs_possibile?(battle_type, foe)
  },
  proc { |viewport, battle_type, foe, location|
    begin
      MuiaLotaViva.vs_animazione(viewport, foe)
    rescue StandardError => e
      echoln("Muia VS: #{e.class}: #{e.message}") rescue nil
      viewport.color = Color.new(0, 0, 0, 255)
    end
    pbWait(0.1)
  }
)
