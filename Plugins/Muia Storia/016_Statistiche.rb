#===============================================================================
# Muia - IV ed EV dei Pokémon (1.72)
#
# 1. Sommario del Pokémon: do pagine nove dopo le statistiche, IV (rosse) e
#    EV (blu), fate come la pagina dele statistiche.
# 2. Apena te ciapi un Pokémon, prima del soranome, vien fora una finestrela
#    con natura, statistiche, IV ed EV. Se la pol tirar via in
#    Opzioni > Info cattura.
# Solo vista: no se cambia gnente nei Pokémon né nei salvataggi.
#===============================================================================
module MuiaStatistiche
  STAT = [:HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]

  module_function

  def nomi
    return [_INTL("HP"), _INTL("Attack"), _INTL("Defense"),
            _INTL("Sp. Atk"), _INTL("Sp. Def"), _INTL("Speed")]
  end

  def valor(pk, s)
    case s
    when :HP              then return pk.totalhp
    when :ATTACK          then return pk.attack
    when :DEFENSE         then return pk.defense
    when :SPECIAL_ATTACK  then return pk.spatk
    when :SPECIAL_DEFENSE then return pk.spdef
    when :SPEED           then return pk.speed
    end
    return 0
  end

  def iv(pk, s); return pk.iv[s].to_i; end
  def ev(pk, s); return pk.ev[s].to_i; end

  # Giudizio de un IV (0-31)
  def giudizio(v)
    return _INTL("Perfeto") if v >= 31
    return _INTL("Otimo")   if v >= 26
    return _INTL("Bon")     if v >= 16
    return _INTL("Scarso")  if v >= 1
    return _INTL("Zero")
  end

  # Color de un IV: 31 rosso, 26-30 verde, 0-10 blu, el resto normal
  def colore_iv(v)
    return Color.new(192, 64, 48)  if v >= 31
    return Color.new(48, 128, 48)  if v >= 26
    return Color.new(48, 96, 176)  if v <= 10
    return Color.new(64, 64, 64)
  end

  # Giudizio del total dei IV (0-186)
  def giudizio_total(t)
    return _INTL("Un fenomeno!")       if t >= 170
    return _INTL("Forte assai")        if t >= 140
    return _INTL("Sora la media")      if t >= 110
    return _INTL("Nela media")         if t >= 80
    return _INTL("Soto la media")
  end

  def total_iv(pk); return STAT.sum { |s| iv(pk, s) }; end
  def total_ev(pk); return STAT.sum { |s| ev(pk, s) }; end

  def info_cattura?
    return !$PokemonSystem || $PokemonSystem.muia_info_cattura.to_i == 0
  end

  #-----------------------------------------------------------------------------
  # Finestrela dopo la cattura ("scheda"): el Pokémon a sinistra, natura soto,
  # a destra la tabela con Valor (statistiche), IV ed EV
  #-----------------------------------------------------------------------------
  SCHEDA_X = 16
  SCHEDA_Y = 36
  SCHEDA_W = 480
  SCHEDA_H = 312

  def finestrela(pk)
    return if !pk || pk.egg?
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99_999
    x = (Graphics.width - SCHEDA_W) / 2
    y = (Graphics.height - SCHEDA_H) / 2
    fondo = BitmapSprite.new(Graphics.width, Graphics.height, vp)
    disegna_scheda(fondo.bitmap, pk, x, y)
    sprite = PokemonSprite.new(vp)
    sprite.setOffset(PictureOrigin::CENTER)
    sprite.setPokemonBitmap(pk)
    sprite.x = x + 89
    sprite.y = y + 131
    adata_al_quadro(sprite, 148)
    sprite.z = fondo.z + 1
    pbSEPlay("GUI menu open") rescue nil
    loop do
      Graphics.update
      Input.update
      sprite.update
      break if Input.trigger?(Input::USE) || Input.trigger?(Input::BACK)
    end
    pbPlayDecisionSE rescue nil
  ensure
    sprite&.dispose
    fondo&.dispose
    vp&.dispose
  end

  # I Pokémon grandi (Lugia...) vien rimpicolidi par star nel quadro: se varda
  # dove che xe el disegno vero (pixel no trasparenti) e se lo centra
  def adata_al_quadro(sprite, lato)
    bm = sprite.bitmap
    return if !bm
    x0 = bm.width
    y0 = bm.height
    x1 = -1
    y1 = -1
    (0...bm.height).step(2) do |yy|
      (0...bm.width).step(2) do |xx|
        next if bm.get_pixel(xx, yy).alpha == 0
        x0 = xx if xx < x0
        x1 = xx if xx > x1
        y0 = yy if yy < y0
        y1 = yy if yy > y1
      end
    end
    return if x1 < 0
    lw = x1 - x0 + 2
    lh = y1 - y0 + 2
    zoom = [1.0, lato.to_f / [lw, lh].max].min
    sprite.zoom_x = zoom
    sprite.zoom_y = zoom
    sprite.ox = (x0 + x1) / 2
    sprite.oy = (y0 + y1) / 2
  rescue StandardError
  end

  def disegna_scheda(bmp, pk, x, y)
    w = SCHEDA_W
    h = SCHEDA_H
    bianco = Color.new(248, 248, 248)
    ombra  = Color.new(104, 104, 104)
    b  = Color.new(64, 64, 64)
    sh = Color.new(176, 176, 176)
    su = Color.new(136, 96, 72)
    zo = Color.new(64, 120, 152)
    # Cornise, fondo e bara in alto
    bmp.fill_rect(x, y, w, h, Color.new(64, 64, 64))
    bmp.fill_rect(x + 4, y + 4, w - 8, h - 8, Color.new(224, 232, 232))
    bmp.fill_rect(x + 4, y + 4, w - 8, 40, Color.new(240, 128, 72))
    bmp.fill_rect(x + 4, y + 44, w - 8, 2, Color.new(176, 72, 40))
    # Quadro del Pokémon
    bmp.fill_rect(x + 10, y + 52, 158, 158, Color.new(136, 152, 168))
    bmp.fill_rect(x + 13, y + 55, 152, 152, bianco)
    pbSetSystemFont(bmp)
    cambi = {}
    begin
      pk.nature_for_stats.stat_changes.each { |st, v| cambi[st] = (v > 0 ? su : zo) }
    rescue StandardError
    end
    tp = []
    tp.push([_INTL("CIAPÀ! {1} Lv. {2}", pk.name, pk.level), x + 14, y + 10, :left, bianco, ombra])
    tp.push([_INTL("Natura"), x + 14, y + 218, :left, b, sh])
    tp.push([pk.nature.name, x + 14, y + 248, :left, su, sh])
    # Tabela
    tx = x + 176
    tp.push([_INTL("Valor"), x + 340, y + 48, :right, b, sh])
    tp.push([_INTL("IV"), x + 404, y + 48, :right, b, sh])
    tp.push([_INTL("EV"), x + 464, y + 48, :right, b, sh])
    STAT.each_with_index do |st, i|
      yy = y + 78 + (i * 30)
      scuro = i.even? ? Color.new(120, 136, 152) : Color.new(136, 152, 168)
      ciaro = i.even? ? Color.new(200, 208, 216) : Color.new(224, 232, 232)
      bmp.fill_rect(tx, yy, 120, 28, scuro)
      bmp.fill_rect(tx + 120, yy, w - 308, 28, ciaro)
      tp.push([nomi[i], tx + 8, yy - 1, :left, bianco, cambi[st] || ombra])
      tp.push([valor(pk, st).to_s, x + 340, yy - 1, :right, b, sh])
      tp.push([iv(pk, st).to_s, x + 404, yy - 1, :right, colore_iv(iv(pk, st)), sh])
      tp.push([ev(pk, st).to_s, x + 464, yy - 1, :right, b, sh])
    end
    t = total_iv(pk)
    tp.push([_INTL("IV {1}/186, {2}", t, giudizio_total(t)), tx, y + 262, :left, b, sh])
    pbDrawTextPositions(bmp, tp)
  end
end

class PokemonSystem
  attr_writer :muia_info_cattura

  def muia_info_cattura
    return @muia_info_cattura || 0   # 0 = Sì, 1 = No
  end
end

MenuHandlers.add(:options_menu, :muia_info_cattura, {
  "name"        => _INTL("Info cattura"),
  "order"       => 55,
  "type"        => EnumOption,
  "parameters"  => [_INTL("Sì"), _INTL("No")],
  "description" => _INTL("Dopo una cattura mostra natura, statistiche, IV ed EV del Pokémon."),
  "get_proc"    => proc { next $PokemonSystem.muia_info_cattura },
  "set_proc"    => proc { |value, _scene| $PokemonSystem.muia_info_cattura = value }
})

#-------------------------------------------------------------------------------
# Dopo la cattura (prima del soranome)
#-------------------------------------------------------------------------------
module Battle::CatchAndStoreMixin
  alias muia_stat_pbStorePokemon pbStorePokemon unless method_defined?(:muia_stat_pbStorePokemon)

  def pbStorePokemon(pkmn)
    begin
      MuiaStatistiche.finestrela(pkmn) if MuiaStatistiche.info_cattura?
    rescue StandardError => e
      echoln("Muia Statistiche: #{e.message}") rescue nil
    end
    muia_stat_pbStorePokemon(pkmn)
  end
end

#-------------------------------------------------------------------------------
# Sommario: do pagine nove dopo le statistiche, IV (rosso) e EV (blu), fate
# tale e quale ala pagina dele statistiche. Ordine con sinistra/destra:
# Info, Memo, Statistiche, IV, EV, Mosse, Nastri.
#-------------------------------------------------------------------------------
class PokemonSummary_Scene
  MUIA_PAGINA_IV = 6
  MUIA_PAGINA_EV = 7
  MUIA_ORDINE = [1, 2, 3, MUIA_PAGINA_IV, MUIA_PAGINA_EV, 4, 5]

  alias muia_stat_drawPage drawPage unless method_defined?(:muia_stat_drawPage)
  alias muia_stat_drawPageThree drawPageThree unless method_defined?(:muia_stat_drawPageThree)

  def drawPage(page)
    if ![MUIA_PAGINA_IV, MUIA_PAGINA_EV].include?(page) || @pokemon.egg?
      @muia_pagina = nil
      return muia_stat_drawPage(page)
    end
    @muia_pagina = page
    begin
      muia_stat_drawPage(3)   # tuto come la pagina dele statistiche...
    ensure
      @muia_pagina = nil
    end
    # ...ma col so fondo e el so titolo
    iv = (page == MUIA_PAGINA_IV)
    @sprites["background"].setBitmap(iv ? "Graphics/UI/Summary/bg_iv" : "Graphics/UI/Summary/bg_ev")
    overlay = @sprites["overlay"].bitmap
    overlay.fill_rect(0, 14, 224, 44, Color.new(0, 0, 0, 0))
    titolo = iv ? _INTL("VALORI IV") : _INTL("VALORI EV")
    pbDrawTextPositions(overlay, [[titolo, 26, 22, :left, Color.new(248, 248, 248), Color.new(104, 104, 104)]])
  end

  def drawPageThree
    return muia_stat_drawPageThree if !@muia_pagina
    iv = (@muia_pagina == MUIA_PAGINA_IV)
    overlay = @sprites["overlay"].bitmap
    base   = Color.new(248, 248, 248)
    shadow = Color.new(104, 104, 104)
    vb = Color.new(64, 64, 64)
    vs = Color.new(176, 176, 176)
    pk = @pokemon
    # Come nele statistiche: el color dei nomi mostra cossa che la natura alza/sbassa
    statshadows = {}
    GameData::Stat.each_main { |st| statshadows[st.id] = shadow }
    if !pk.shadowPokemon? || pk.heartStage <= 3
      pk.nature_for_stats.stat_changes.each do |change|
        statshadows[change[0]] = Color.new(136, 96, 72) if change[1] > 0
        statshadows[change[0]] = Color.new(64, 120, 152) if change[1] < 0
      end
    end
    nomi  = MuiaStatistiche.nomi
    stat  = MuiaStatistiche::STAT
    righe = [82, 126, 158, 190, 222, 254]
    textpos = []
    stat.each_with_index do |st, i|
      if i == 0
        textpos.push([nomi[i], 292, righe[i], :center, base, statshadows[st]])
      else
        textpos.push([nomi[i], 248, righe[i], :left, base, statshadows[st]])
      end
      if iv
        v = MuiaStatistiche.iv(pk, st)
        textpos.push([v.to_s, 456, righe[i], :right, MuiaStatistiche.colore_iv(v), vs])
      else
        textpos.push([MuiaStatistiche.ev(pk, st).to_s, 456, righe[i], :right, vb, vs])
      end
    end
    if iv
      t = MuiaStatistiche.total_iv(pk)
      textpos.push([_INTL("Totale"), 224, 290, :left, base, shadow])
      textpos.push([_INTL("{1}/186", t), 362, 290, :left, vb, vs])
      descr = _INTL("{1}. Rosso 31, verde 26-30, blu 0-10.", MuiaStatistiche.giudizio_total(t))
    else
      t = MuiaStatistiche.total_ev(pk)
      textpos.push([_INTL("Totale"), 224, 290, :left, base, shadow])
      textpos.push([_INTL("{1}/510", t), 362, 290, :left, vb, vs])
      descr = _INTL("Punti ciapai lotando: max 252 par statistica.")
    end
    pbDrawTextPositions(overlay, textpos)
    drawTextEx(overlay, 224, 322, 282, 2, descr, vb, vs)
  end

  # Come quel de Essentials, ma sinistra/destra segue MUIA_ORDINE (7 pagine)
  def pbScene
    @pokemon.play_cry
    loop do
      Graphics.update
      Input.update
      pbUpdate
      dorefresh = false
      if Input.trigger?(Input::ACTION)
        pbSEStop
        @pokemon.play_cry
      elsif Input.trigger?(Input::BACK)
        pbPlayCloseMenuSE
        break
      elsif Input.trigger?(Input::USE)
        if @page == 4
          pbPlayDecisionSE
          pbMoveSelection
          dorefresh = true
        elsif @page == 5
          pbPlayDecisionSE
          pbRibbonSelection
          dorefresh = true
        elsif !@inbattle
          pbPlayDecisionSE
          dorefresh = pbOptions
        end
      elsif Input.trigger?(Input::UP) && @partyindex > 0
        oldindex = @partyindex
        pbGoToPrevious
        if @partyindex != oldindex
          pbChangePokemon
          @ribbonOffset = 0
          dorefresh = true
        end
      elsif Input.trigger?(Input::DOWN) && @partyindex < @party.length - 1
        oldindex = @partyindex
        pbGoToNext
        if @partyindex != oldindex
          pbChangePokemon
          @ribbonOffset = 0
          dorefresh = true
        end
      elsif (Input.trigger?(Input::LEFT) || Input.trigger?(Input::RIGHT)) && !@pokemon.egg?
        oldpage = @page
        pos = MUIA_ORDINE.index(@page) || 0
        pos += Input.trigger?(Input::LEFT) ? -1 : 1
        pos = pos.clamp(0, MUIA_ORDINE.length - 1)
        @page = MUIA_ORDINE[pos]
        if @page != oldpage   # Move to next page
          pbSEPlay("GUI summary change page")
          @ribbonOffset = 0
          dorefresh = true
        end
      end
      drawPage(@page) if dorefresh
    end
    return @partyindex
  end
end
