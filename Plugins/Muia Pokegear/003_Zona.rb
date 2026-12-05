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
# Le specie xe quele dele tabele (PBS/encounters.txt). Ogni tanto salta fora
# anca un Pokémon foresto a caso (Muia Storia/010_Selvadeghi.rb): lo disi la
# riga in fondo.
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

  # [[nome modo, [[specie, percentual], ...]], ...] solo i modi che ghe xe
  def pagine(map_id)
    enc = GameData::Encounter.get(map_id, versione) rescue nil
    return [] if !enc
    ret = []
    MODI.each do |nome, tipi|
      tot = Hash.new(0)
      somma = 0
      tipi.each do |t|
        lista = enc.types[t]
        next if !lista
        lista.each do |e|
          tot[e[1]] += e[0]
          somma += e[0]
        end
        break if somma > 0   # Mattina/Giorno: basta la prima tabela che ghe xe
      end
      next if somma <= 0
      specie = tot.map { |sp, p| [sp, (p * 100.0 / somma).round] }
      specie.sort_by! { |sp, p| [-p, GameData::Species.get(sp).name] }
      ret << [nome, specie]
    end
    return ret
  end

  def rarita(perc)
    return [_INTL("Comun"),      Color.new(120, 216, 120)] if perc >= 30
    return [_INTL("Poco comun"), Color.new(232, 216, 96)]  if perc >= 15
    return [_INTL("Raro"),       Color.new(240, 152, 72)]  if perc >= 6
    return [_INTL("Rarissimo"),  Color.new(240, 96, 96)]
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
      testi << ["#{rar} #{perc}%", cx + 80, cy + 36, :left, col, OMBRA]
    end
    righe_tot = (specie.length + COLONE - 1) / COLONE
    aiuto = (@pagine.length > 1) ? _INTL("Sinistra/Destra: cambia") : ""
    aiuto += (aiuto.empty? ? "" : " · ") + _INTL("Su/Zo: altri") if righe_tot > RIGHE
    aiuto += (aiuto.empty? ? "" : " · ") + _INTL("B: sera")
    if righe_tot < RIGHE
      testi << [_INTL("E ogni tanto salta fora un Pokémon foresto a caso."),
                Graphics.width / 2, CIMA + (righe_tot * CELA_H) + 12, :center, Color.new(168, 184, 200), OMBRA]
    end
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
