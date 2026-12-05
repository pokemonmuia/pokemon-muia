#===============================================================================
# Muia - Pokégear: Pokémon dela zona (1.84)
#
# Nel Pokégear, la vose "Pokémon zona" mostra i Pokémon selvadeghi che se
# trova nela mapa dove te son (se te son dentro una casa, quela de fora):
#   - una pagina par ogni modo: Erba, Erba de note, Surf, Cana Vecia,
#     Cana Bona, Super Amo... (Sinistra / Destra par cambiar)
#   - in ordine de rarità: prima i più comuni, ultimi i più rari, con la
#     scrita Comun / Poco comun / Raro / Rarissimo e la percentual
#   - miniatura grisa e "?????" se no te lo ga mai visto, colorada se te lo
#     ga visto, colorada con una Poké Ball picia se te lo ga ciapà
# 1.85: ghe xe TUTI quei che pol saltar fora: quei dela tabela dela mapa
# (PBS/encounters.txt), i "foresti" dela zona (Muia Storia/010_Selvadeghi.rb)
# o dei ami (018_Pesca.rb), e l'ultima pagina coi leggendari (1 su 5000),
# con le percentuali vere.
#===============================================================================
module MuiaZona
  # [nome, tipi de incontro]
  MODI = [
    [_INTL("Erba"),          [:Land, :LandMorning, :LandDay]],
    [_INTL("Erba de note"),  [:LandNight]],
    [_INTL("Grota"),         [:Cave]],
    [_INTL("Surf"),          [:Water]],
    [_INTL("Cana Vecia"),    [:OldRod]],
    [_INTL("Cana Bona"),     [:GoodRod]],
    [_INTL("Super Amo"),     [:SuperRod]]
  ]

  module_function

  # Mapa da mostrar: quela dove te son, o l'ultima de fora
  def mapa
    m = $game_map&.map_id
    return m if m && GameData::Encounter.exists?(m)
    u = $PokemonGlobal&.muia_ultimo_fora
    return u[0] if u && GameData::Encounter.exists?(u[0])
    return m
  rescue StandardError
    return $game_map&.map_id
  end

  def versione
    return $PokemonGlobal&.encounter_version || 0
  end

  # [[nome modo, [[specie, percentual], ...]], ...] solo i modi che ghe xe.
  # 1.85: le percentuali xe quele vere: tabela dela mapa + i "foresti" dela
  # zona (Muia Storia/010_Selvadeghi.rb) o dei ami (018_Pesca.rb), e in fondo
  # la pagina dei leggendari.
  def pagine(map_id)
    enc = GameData::Encounter.get(map_id, versione) rescue nil
    return [] if !enc
    ret = []
    leggendari = false
    MODI.each do |nome, tipi|
      tab = Hash.new(0)
      somma = 0
      tipo_usa = nil
      tipi.each do |t|
        lista = enc.types[t]
        next if !lista
        lista.each do |e|
          tab[e[1]] += e[0]
          somma += e[0]
        end
        tipo_usa = t
        break if somma > 0   # Mattina/Giorno: basta la prima tabela che ghe xe
      end
      next if somma <= 0
      prob = Hash.new(0.0)
      tab.each { |sp, p| prob[sp] += p.to_f / somma }
      prob = misto(prob, map_id, tipo_usa)
      leggendari = true if !tipo_usa.to_s.end_with?("Rod")
      specie = prob.map { |sp, p| [sp, p * 100] }.select { |_sp, p| p > 0 }
      specie.sort_by! { |sp, p| [-p, GameData::Species.get(sp).name] }
      ret << [nome, specie]
    end
    if leggendari
      leg = MuiaStoria::LEGGENDARI_SELVADEGHI.select { |sp| GameData::Species.exists?(sp) }
      p = 100.0 / MuiaStoria::PROB_LEGGENDARIO / [leg.length, 1].max
      ret << [_INTL("Leggendari"), leg.map { |sp| [sp, p] }] if !leg.empty?
    end
    return ret
  end

  # Zonta ala tabela i Pokémon foresti, con la stessa probabilità del zogo
  def misto(tab, map_id, tipo)
    pesca = tipo.to_s.end_with?("Rod")
    if pesca
      regole = defined?(MuiaPesca) ? MuiaPesca::PESCA[tipo] : nil
      return tab if !regole
      resto = 1.0                         # coi ami no salta fora leggendari
      c = regole[:cambio] / 100.0
      lista = MuiaStoria::SELVADEGHI_PESCA.select do |sp|
        d = GameData::Species.try_get(sp)
        d && d.catch_rate >= regole[:catch_min] && !MuiaStoria::LEGGENDARI_SELVADEGHI.include?(sp)
      end
      pesi = lista.map do |sp|
        cr = GameData::Species.get(sp).catch_rate
        case regole[:peso]
        when :comuni then [cr, 3].max
        when :rari   then [256 - cr, 3].max
        else              10
        end
      end
    else
      resto = 1.0 - (1.0 / MuiaStoria::PROB_LEGGENDARIO)   # el leggendario vien prima
      c = MuiaStoria::PROB_RANDOM / 100.0
      lista = MuiaStoria.foresti(map_id, tipo).select { |sp| GameData::Species.exists?(sp) }
      pesi = lista.map { |sp| [GameData::Species.get(sp).catch_rate, 3].max }
    end
    tot = pesi.sum.to_f
    c = 0.0 if tot <= 0
    ret = Hash.new(0.0)
    tab.each { |sp, p| ret[sp] += resto * (1 - c) * p }
    lista.each_with_index { |sp, i| ret[sp] += resto * c * pesi[i] / tot } if tot > 0
    return ret
  end

  def rarita(perc)
    return [_INTL("Comun"),       Color.new(120, 216, 120)] if perc >= 10
    return [_INTL("Poco comun"),  Color.new(232, 216, 96)]  if perc >= 3
    return [_INTL("Raro"),        Color.new(240, 152, 72)]  if perc >= 0.5
    return [_INTL("Rarissimo"),   Color.new(240, 96, 96)]   if perc >= 0.01
    return [_INTL("Leggendario"), Color.new(208, 128, 248)]
  end

  def testo_perc(perc)
    return "#{perc.round}%" if perc >= 1
    return "#{format('%.1f', perc).sub('.', ',')}%" if perc >= 0.1
    return _INTL("1 su {1}", (100.0 / perc).round.to_s.reverse.scan(/\d{1,3}/).join(".").reverse) if perc > 0
    return "?"
  end

  def visto?(sp)
    return $player.seen?(sp) || $player.owned?(sp)
  rescue StandardError
    return false
  end

  def ciolto?(sp)
    return $player.owned?(sp)
  rescue StandardError
    return false
  end
end

class MuiaZona_Scene
  COLONE  = 2
  RIGHE   = 4
  CELA_W  = 256
  CELA_H  = 72
  CIMA    = 56
  BIANCO  = Color.new(248, 248, 248)
  OMBRA   = Color.new(40, 40, 40)

  def pbStart
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99_999
    @sprites = {}
    @sprites["fondo"] = Sprite.new(@viewport)
    @sprites["fondo"].bitmap = Bitmap.new(Graphics.width, Graphics.height)
    f = @sprites["fondo"].bitmap
    f.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(24, 40, 56))
    f.fill_rect(0, 0, Graphics.width, 48, Color.new(16, 24, 36))
    f.fill_rect(0, Graphics.height - 40, Graphics.width, 40, Color.new(16, 24, 36))
    @sprites["testo"] = Sprite.new(@viewport)
    @sprites["testo"].bitmap = Bitmap.new(Graphics.width, Graphics.height)
    @sprites["testo"].z = 5
    pbSetSystemFont(@sprites["testo"].bitmap)
    @icone = []
    @balle = []
    (COLONE * RIGHE).times do |i|
      ic = Sprite.new(@viewport)
      ic.z = 2
      @icone << ic
      b = Sprite.new(@viewport)
      b.bitmap = (Bitmap.new("Graphics/UI/Summary/icon_ball_POKEBALL") rescue nil)
      b.z = 3
      b.visible = false
      @balle << b
    end
    @map_id = MuiaZona.mapa
    @nome_mapa = (MuiaPokegear.nome_mapa(@map_id) rescue (pbGetMapNameFromId(@map_id) rescue "?"))
    @pagine = MuiaZona.pagine(@map_id)
    @pagina = 0
    @scroll = 0
    disegna
    pbFadeInAndShow(@sprites)
  end

  def disegna
    b = @sprites["testo"].bitmap
    b.clear
    testi = []
    testi << [_INTL("Pokémon de: {1}", @nome_mapa), 12, 12, :left, BIANCO, OMBRA]
    @icone.each { |ic| ic.bitmap&.dispose; ic.bitmap = nil }
    @balle.each { |bl| bl.visible = false }
    if @pagine.empty?
      testi << [_INTL("Qua no se trova Pokémon selvadeghi."), Graphics.width / 2, 160, :center, BIANCO, OMBRA]
      testi << [_INTL("B: sera"), 12, Graphics.height - 30, :left, Color.new(248, 232, 128), OMBRA]
      pbDrawTextPositions(b, testi)
      return
    end
    nome, specie = @pagine[@pagina]
    titolo = (@pagine.length > 1) ? "< #{nome} >  (#{@pagina + 1}/#{@pagine.length})" : nome
    testi << [titolo, Graphics.width - 12, 12, :right, Color.new(248, 232, 128), OMBRA]
    per_pag = COLONE * RIGHE
    visibili = specie[@scroll * COLONE, per_pag] || []
    visibili.each_with_index do |(sp, perc), i|
      cx = (i % COLONE) * CELA_W
      cy = CIMA + ((i / COLONE) * CELA_H)
      visto = MuiaZona.visto?(sp)
      ic = @icone[i]
      begin
        bmp = Bitmap.new(GameData::Species.icon_filename(sp))
        ic.bitmap = bmp
        ic.src_rect.set(0, 0, bmp.height, bmp.height)   # primo fotograma
      rescue StandardError
        ic.bitmap = nil
      end
      ic.x = cx + 8
      ic.y = cy
      if visto
        ic.tone = Tone.new(0, 0, 0, 0)
        ic.color = Color.new(0, 0, 0, 0)
      else
        ic.tone = Tone.new(-40, -40, -40, 255)   # grisa
        ic.color = Color.new(60, 60, 70, 120)
      end
      if MuiaZona.ciolto?(sp)
        bl = @balle[i]
        bl.x = cx + 8
        bl.y = cy + 4
        bl.visible = true
      end
      nome_sp = visto ? GameData::Species.get(sp).name : "?????"
      rar, col = MuiaZona.rarita(perc)
      testi << [nome_sp, cx + 80, cy + 8, :left, visto ? BIANCO : Color.new(168, 168, 176), OMBRA]
      testi << ["#{rar} #{MuiaZona.testo_perc(perc)}", cx + 80, cy + 36, :left, col, OMBRA]
    end
    righe_tot = (specie.length + COLONE - 1) / COLONE
    aiuto = (@pagine.length > 1) ? _INTL("Sinistra/Destra: cambia") : ""
    aiuto += (aiuto.empty? ? "" : " · ") + _INTL("Su/Zo: altri") if righe_tot > RIGHE
    aiuto += (aiuto.empty? ? "" : " · ") + _INTL("B: sera")
    testi << [aiuto, 12, Graphics.height - 30, :left, Color.new(248, 232, 128), OMBRA]
    pbDrawTextPositions(b, testi)
  end

  def pbMain
    loop do
      Graphics.update
      Input.update
      break if Input.trigger?(Input::BACK) || Input.trigger?(Input::USE)
      next if @pagine.empty?
      if Input.trigger?(Input::LEFT) && @pagine.length > 1
        @pagina = (@pagina - 1) % @pagine.length
        @scroll = 0
        pbPlayCursorSE
        disegna
      elsif Input.trigger?(Input::RIGHT) && @pagine.length > 1
        @pagina = (@pagina + 1) % @pagine.length
        @scroll = 0
        pbPlayCursorSE
        disegna
      elsif Input.repeat?(Input::DOWN)
        righe_tot = (@pagine[@pagina][1].length + COLONE - 1) / COLONE
        if @scroll + RIGHE < righe_tot
          @scroll += 1
          pbPlayCursorSE
          disegna
        end
      elsif Input.repeat?(Input::UP) && @scroll > 0
        @scroll -= 1
        pbPlayCursorSE
        disegna
      end
    end
  end

  def pbEnd
    pbFadeOutAndHide(@sprites)
    @sprites.each_value do |s|
      s.bitmap&.dispose
      s.dispose
    end
    (@icone + @balle).each do |s|
      s.bitmap&.dispose
      s.dispose
    end
    @viewport.dispose
  end
end

def pbMuiaZona
  pbFadeOutIn do
    scene = MuiaZona_Scene.new
    scene.pbStart
    scene.pbMain
    scene.pbEnd
  end
end

MenuHandlers.add(:pokegear_menu, :muia_zona, {
  "name"      => _INTL("Pokémon zona"),
  "icon_name" => "zona",
  "order"     => 15,
  "effect"    => proc { |_menu|
    pbMuiaZona
    next false
  }
})
