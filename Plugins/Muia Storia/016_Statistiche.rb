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
  # Finestrela dopo la cattura
  #-----------------------------------------------------------------------------
  def finestrela(pk)
    return if !pk || pk.egg?
    w = 400
    h = 322
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99_999
    x = (Graphics.width - w) / 2
    y = (Graphics.height - h) / 2
    fondo = Window_UnformattedTextPokemon.newWithSize("", x, y, w, h, vp)
    testo = BitmapSprite.new(w, h, vp)
    testo.x = x
    testo.y = y
    testo.z = fondo.z + 1
    bmp = testo.bitmap
    pbSetSystemFont(bmp)
    b  = Color.new(64, 64, 64)
    sh = Color.new(176, 176, 176)
    su = Color.new(136, 96, 72)     # la natura alza
    zo = Color.new(64, 120, 152)    # la natura sbassa
    cambi = {}
    pk.nature_for_stats.stat_changes.each { |st, v| cambi[st] = (v > 0 ? su : zo) } rescue nil
    tp = []
    tp.push([_INTL("{1} Lv. {2}", pk.name, pk.level), 20, 14, :left, b, sh])
    tp.push([_INTL("Natura: {1}", pk.nature.name), 20, 44, :left, b, sh])
    tp.push([_INTL("Valor"), 230, 78, :right, b, sh])
    tp.push([_INTL("IV"), 300, 78, :right, b, sh])
    tp.push([_INTL("EV"), 370, 78, :right, b, sh])
    STAT.each_with_index do |s, i|
      yy = 106 + (i * 28)
      tp.push([nomi[i], 20, yy, :left, cambi[s] || b, sh])
      tp.push([valor(pk, s).to_s, 230, yy, :right, b, sh])
      tp.push([iv(pk, s).to_s, 300, yy, :right, colore_iv(iv(pk, s)), sh])
      tp.push([ev(pk, s).to_s, 370, yy, :right, b, sh])
    end
    t = total_iv(pk)
    tp.push([_INTL("IV: {1}/186, {2}", t, giudizio_total(t)), 20, 280, :left, b, sh])
    pbDrawTextPositions(bmp, tp)
    pbSEPlay("GUI menu open") rescue nil
    loop do
      Graphics.update
      Input.update
      fondo.update
      break if Input.trigger?(Input::USE) || Input.trigger?(Input::BACK)
    end
    pbPlayDecisionSE rescue nil
  ensure
    testo&.dispose
    fondo&.dispose
    vp&.dispose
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
