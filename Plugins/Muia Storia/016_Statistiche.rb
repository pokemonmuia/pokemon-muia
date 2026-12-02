#===============================================================================
# Muia - IV ed EV dei Pokémon (1.72)
#
# 1. Sommario del Pokémon, pagina dele statistiche: A (Z o Spazio) cambia
#    vista: Statistiche -> IV -> EV -> Statistiche.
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
# Sommario: A sula pagina dele statistiche cambia vista
#-------------------------------------------------------------------------------
class PokemonSummary_Scene
  alias muia_stat_drawPageThree drawPageThree unless method_defined?(:muia_stat_drawPageThree)
  alias muia_stat_pbOptions pbOptions unless method_defined?(:muia_stat_pbOptions)

  def pbOptions
    if @page == 3
      @muia_vista = ((@muia_vista || 0) + 1) % 3
      return true
    end
    return muia_stat_pbOptions
  end

  def drawPageThree
    vista = @muia_vista || 0
    return muia_stat_drawPageThree if vista == 0
    overlay = @sprites["overlay"].bitmap
    base   = Color.new(248, 248, 248)
    shadow = Color.new(104, 104, 104)
    vb = Color.new(64, 64, 64)
    vs = Color.new(176, 176, 176)
    pk = @pokemon
    nomi = MuiaStatistiche.nomi
    righe = [82, 126, 158, 190, 222, 254]
    textpos = []
    MuiaStatistiche::STAT.each_with_index do |s, i|
      if i == 0
        textpos.push([nomi[i], 292, righe[i], :center, base, shadow])
      else
        textpos.push([nomi[i], 248, righe[i], :left, base, shadow])
      end
      if vista == 1
        v = MuiaStatistiche.iv(pk, s)
        textpos.push([v.to_s, 462, righe[i], :right, MuiaStatistiche.colore_iv(v), vs])
      else
        textpos.push([MuiaStatistiche.ev(pk, s).to_s, 462, righe[i], :right, vb, vs])
      end
    end
    if vista == 1
      t = MuiaStatistiche.total_iv(pk)
      textpos.push([_INTL("IV"), 224, 290, :left, base, shadow])
      textpos.push([_INTL("{1}/186", t), 362, 290, :left, vb, vs])
      drawTextEx(overlay, 224, 322, 282, 2,
                 _INTL("{1}. Rosso 31, verde otimo, blu scarso.", MuiaStatistiche.giudizio_total(t)), vb, vs)
    else
      t = MuiaStatistiche.total_ev(pk)
      textpos.push([_INTL("EV"), 224, 290, :left, base, shadow])
      textpos.push([_INTL("{1}/510", t), 362, 290, :left, vb, vs])
      drawTextEx(overlay, 224, 322, 282, 2,
                 _INTL("Punti ciapai lotando (max 252 par statistica). A: torna."), vb, vs)
    end
    pbDrawTextPositions(overlay, textpos)
    # Bara dei PS come nela vista normal
    if pk.hp > 0
      w = pk.hp * 96 / pk.totalhp.to_f
      w = 1 if w < 1
      w = ((w / 2).round) * 2
      zona = 0
      zona = 1 if pk.hp <= (pk.totalhp / 2).floor
      zona = 2 if pk.hp <= (pk.totalhp / 4).floor
      pbDrawImagePositions(overlay, [["Graphics/UI/Summary/overlay_hp", 360, 110, 0, zona * 6, w, 6]])
    end
  end
end
