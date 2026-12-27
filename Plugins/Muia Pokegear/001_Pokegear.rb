#===============================================================================
# Muia - Pokégear (1.63)
#
# - La mama lo dà dopo el primo KO (o, se no te go mai perso, quando te
#   torni a casa col primo bollo).
# - MAPA: tuta Muia vera, con le mape colegade come nel debug, e ti in mezo.
#   Freze: movi la vista, A: torna su de ti, B: fora. L'imagine la se rifà
#   con Strumenti/mapa_mondo (vedi README) quando le mape cambia.
# - TELEFONO: la mama, e i alenadori de strada che te ga dà el numero dopo
#   una lota persa. Ciamandoli i torna subito a sfidarte, senza spetar 24
#   ore: una volta sola per alenador.
# - JUKEBOX: quel de Essentials.
# - Livei: i alenadori dele mape e i capipalestra (e i alenadori in palestra)
#   sta nel stesso limite dei alenadori de strada: el più forte dela squadra
#   tra 4 soto e 2 sora el tuo pokemon più forte (la squadra se sposta tuta).
#===============================================================================
module MuiaPokegear
  MAPA_CASA   = 3
  EV_MAMA     = 1096          # (1095 xe restà libero apposta: no riusarlo)
  LIVEL_SOTO  = 4
  LIVEL_SORA  = 2
  TIPI_FISSI  = /\A(ELITEFOUR|CHAMPION|TUBO)/

  module_function

  #-----------------------------------------------------------------------------
  # La mama dà el Pokégear
  #-----------------------------------------------------------------------------
  def da_dar?
    return false if !$player || $player.has_pokegear
    return true if $stats && $stats.blacked_out_count > 0
    return $player.badge_count >= 1
  end

  def mama_pokegear
    ev = $game_map.events[EV_MAMA]
    if !da_dar?
      ev&.erase
      return
    end
    if $stats && $stats.blacked_out_count > 0
      MuiaStoria.dì("MAMA", _INTL("Ciao Picio! Ma varda come che te son conzà... i tui pokemon xe tuti sfinidi!"))
      MuiaStoria.dì("MAMA", _INTL("Te son un foresto, te gira in tondo tra le cali e po' te finissi KO in qualche canton."))
    else
      MuiaStoria.dì("MAMA", _INTL("Ciao Picio! Un bollo za? Bravo! Ma te son ancora un foresto: no te sa gnanca dove che xe el marcà."))
    end
    MuiaStoria.dì("MAMA", _INTL("Ciol, xe el POKÉGEAR de tuo zio. El lo doprava per ciamar la nona e scoltar Radio Capodistria."))
    pbMEPlay("Item get") rescue nil
    $player.has_pokegear = true
    pbMessage(_INTL("{1} ga ciapà el POKÉGEAR!", $player.name))
    MuiaStoria.dì("MAMA", _INTL("Drento ghe xe la MAPA: almeno no te se perdi più, foresto. E el TELEFONO: ciamime ogni tanto, che no te me ciami mai!"))
    MuiaStoria.dì("MAMA", _INTL("Lo trovi nel menu. E se qualchedun te dà el suo numero, el resta drento."))
    ev&.erase
  end

  #-----------------------------------------------------------------------------
  # Posizion del zogador sula mapa del mondo
  #-----------------------------------------------------------------------------
  def ricorda_posizion
    return if !$game_map || !$game_player || !$PokemonGlobal
    return if !MAPE_MONDO[$game_map.map_id]
    $PokemonGlobal.muia_ultimo_fora = [$game_map.map_id, $game_player.x, $game_player.y]
  end

  # [x, y] in pixel sula imagine, e se el zogador xe dentro (casa, palestra...)
  def posizion_zogador
    m = $game_map&.map_id
    if m && MAPE_MONDO[m]
      return [MAPE_MONDO[m][0] + $game_player.x, MAPE_MONDO[m][1] + $game_player.y, false]
    end
    u = $PokemonGlobal&.muia_ultimo_fora
    if u && MAPE_MONDO[u[0]]
      return [MAPE_MONDO[u[0]][0] + u[1], MAPE_MONDO[u[0]][1] + u[2], true]
    end
    p = MAPE_MONDO[22] || [0, 0]
    return [p[0] + 59, p[1] + 12, true]
  end

  # Nome dela mapa che xe in quela casela del mondo
  def mapa_in(cx, cy)
    MAPE_MONDO.each do |id, (x, y, w, h, nome)|
      return [id, nome] if cx >= x && cy >= y && cx < x + w && cy < y + h
    end
    return nil
  end

  def nome_mapa(id)
    return MAPE_MONDO[id][4] if MAPE_MONDO[id]
    return (pbGetMapNameFromId(id) rescue "?")
  end

  #-----------------------------------------------------------------------------
  # Telefono
  #-----------------------------------------------------------------------------
  def rubrica
    return $PokemonGlobal.muia_rubrica
  end

  # Dopo aver batù un alenador de strada: el te dà el numero (una volta)
  def offri_numero(map_id, ev_id, tipo, nome)
    chiave = "#{map_id}|#{ev_id}"
    return if rubrica[chiave]
    $PokemonGlobal.muia_numeri_da_dar ||= []
    return if $PokemonGlobal.muia_numeri_da_dar.any? { |n| n[0] == chiave }
    $PokemonGlobal.muia_numeri_da_dar.push([chiave, map_id, ev_id, tipo, nome])
  end

  def dai_numeri_pendenti
    lista = $PokemonGlobal&.muia_numeri_da_dar
    return if !lista || lista.empty?
    while (n = lista.shift)
      chiave, map_id, ev_id, tipo, nome = n
      next if rubrica[chiave]
      if !$player.has_pokegear
        pbMessage(_INTL("{1}: Te gavessi dà el mio numero, ma no te ga gnanca un Pokégear! Foresto...", nome))
        next
      end
      pbMessage(_INTL("{1}: Bela lota! Ciol el mio numero: se te vol la rivincita, ciamime.", nome))
      rubrica[chiave] = { "nome" => nome, "tipo" => tipo.to_s, "mapa" => map_id, "ev" => ev_id, "usada" => false }
      pbSEPlay("Item get") rescue nil
      pbMessage(_INTL("Te ga registrà el numero de {1} nel Pokégear.", nome))
    end
  end

  FRASI_MAMA = [
    "Picio! Te ga magnà? No sta magnar solo pizze al taglio in Piazza.",
    "Xe vignù la vicina a domandar de ti. Ghe go dito che te son a far el campion.",
    "Ricordite de cambiar le mudande, che i pokemon no se acorzi ma i altri sì.",
    "Tuo zio domanda se te ga trovà el suo ombrela. Quel del Pokégear, sì.",
    "Se te vedi el Delfin Verde, saludime el capitan. Ma no sta montar senza el bollo!",
    "Go fato la jota. Se te torni a casa, ghe ne xe ancora.",
    "No sta far tardi, che de sera in Muia Vecia tira la bora."
  ]

  def telefono
    loop do
      voci = [_INTL("Mama")]
      chiavi = [nil]
      rubrica.each do |chiave, c|
        dove = nome_mapa(c["mapa"])
        voci.push(_INTL("{1} ({2})", c["nome"], dove))
        chiavi.push(chiave)
      end
      voci.push(_INTL("Sera"))
      scelta = pbMessage(_INTL("Chi te vol ciamar?"), voci, voci.length)
      return if scelta < 0 || scelta >= chiavi.length
      pbMessage(_INTL("Drin... drin...\\wtnp[20]"))
      if chiavi[scelta].nil?
        MuiaStoria.dì("MAMA", _INTL(FRASI_MAMA.sample))
      else
        ciama_alenador(chiavi[scelta])
      end
      pbMessage(_INTL("Clic."))
    end
  end

  def ciama_alenador(chiave)
    c = rubrica[chiave]
    nome = c["nome"]
    dove = nome_mapa(c["mapa"])
    batù = $game_self_switches[[c["mapa"], c["ev"], "A"]]
    if !batù
      pbMessage(_INTL("{1}: Son qua in {2} che te speto! Movite, foresto!", nome, dove))
      return
    end
    if c["usada"]
      pbMessage(_INTL("{1}: Ancora ti? Go za fato la rivincita! Speta doman, che i mii pokemon xe strachi.", nome))
      return
    end
    pbMessage(_INTL("{1}: Te vol la rivincita? Va ben! Te speto in {2}, stavolta te bato mi!", nome, dove))
    $game_self_switches[[c["mapa"], c["ev"], "A"]] = false
    MuiaStoria.vitorie.delete([c["mapa"], c["ev"]]) rescue nil
    c["usada"] = true
    $game_map.need_refresh = true if $game_map
  end

  # Dopo la rivincita normale (24 ore) se pol ciamar de novo
  def rinova_ciamada(map_id, ev_id)
    c = rubrica["#{map_id}|#{ev_id}"]
    c["usada"] = false if c
  end

  #-----------------------------------------------------------------------------
  # Livei dei alenadori dele mape e dei capipalestra
  #-----------------------------------------------------------------------------
  def regola_livei(trainer)
    return if !trainer || trainer.party.empty?
    return if trainer.trainer_type.to_s =~ TIPI_FISSI
    massimo = MuiaStoria.livel_max
    sposta_squadra(trainer.party, massimo - LIVEL_SOTO, massimo + LIVEL_SORA)
  end

  # Sposta tuta la squadra in su o in zo cussì el più forte sta tra min e max
  def sposta_squadra(squadra, min, max)
    forte = squadra.map(&:level).max
    novo = forte.clamp(min, max)
    delta = novo - forte
    return if delta == 0
    limite = GameData::GrowthRate.max_level
    squadra.each do |pk|
      liv = (pk.level + delta).clamp(2, limite)
      sp = MuiaStoria.specie_per_livel(pk.species, liv)
      pk.species = sp if sp != pk.species && GameData::Species.exists?(sp)
      pk.level = liv
      pk.calc_stats
    end
  end
end

class PokemonGlobalMetadata
  attr_accessor :muia_ultimo_fora, :muia_numeri_da_dar

  def muia_rubrica
    @muia_rubrica ||= {}
    return @muia_rubrica
  end
end

#-------------------------------------------------------------------------------
# Scena dela mapa
#-------------------------------------------------------------------------------
class MuiaMapa_Scene
  PASSO = 4   # casele per ogni pressada

  def pbStart
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99_999
    @sprites = {}
    @sprites["fondo"] = Sprite.new(@viewport)
    @sprites["fondo"].bitmap = Bitmap.new(Graphics.width, Graphics.height)
    @sprites["fondo"].bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(24, 40, 56))
    @sprites["mondo"] = Sprite.new(@viewport)
    @sprites["mondo"].bitmap = Bitmap.new("Graphics/UI/Muia Mapa/mondo")
    @px = MuiaPokegear::MAPA_PX
    @sprites["ti"] = Sprite.new(@viewport)
    @sprites["ti"].bitmap = segno_ti
    @sprites["ti"].ox = @sprites["ti"].bitmap.width / 2
    @sprites["ti"].oy = @sprites["ti"].bitmap.height / 2
    @sprites["cursor"] = Sprite.new(@viewport)
    @sprites["cursor"].bitmap = segno_cursor
    @sprites["cursor"].ox = @sprites["cursor"].bitmap.width / 2
    @sprites["cursor"].oy = @sprites["cursor"].bitmap.height / 2
    @sprites["barra"] = Sprite.new(@viewport)
    @sprites["barra"].bitmap = Bitmap.new(Graphics.width, 64)
    @sprites["barra"].z = 10
    pbSetSystemFont(@sprites["barra"].bitmap)
    @tx, @ty, @dentro = MuiaPokegear.posizion_zogador
    @cx, @cy = @tx, @ty
    @tempo = 0
    aggiorna
    pbFadeInAndShow(@sprites)
  end

  def segno_ti
    b = Bitmap.new(20, 20)
    rosso = Color.new(232, 48, 48)
    bianco = Color.new(255, 255, 255)
    [[4, 8, 12, 4], [6, 6, 8, 8], [8, 4, 4, 12]].each { |x, y, w, h| b.fill_rect(x - 2, y - 2, w + 4, h + 4, bianco) }
    [[4, 8, 12, 4], [6, 6, 8, 8], [8, 4, 4, 12]].each { |x, y, w, h| b.fill_rect(x, y, w, h, rosso) }
    return b
  end

  def segno_cursor
    b = Bitmap.new(@px * 3, @px * 3)
    c = Color.new(255, 240, 64)
    w = b.width
    b.fill_rect(0, 0, w, 2, c); b.fill_rect(0, w - 2, w, 2, c)
    b.fill_rect(0, 0, 2, w, c); b.fill_rect(w - 2, 0, 2, w, c)
    return b
  end

  def aggiorna
    sw = Graphics.width
    sh = Graphics.height
    larg = MuiaPokegear::MAPA_LARGHEZZA
    alt  = MuiaPokegear::MAPA_ALTEZZA
    vx = (@cx * @px + (@px / 2)) - (sw / 2)
    vy = (@cy * @px + (@px / 2)) - (sh / 2)
    vx = vx.clamp(0, [larg - sw, 0].max) if larg > sw
    vy = vy.clamp(0, [alt - sh, 0].max) if alt > sh
    vx = (larg - sw) / 2 if larg <= sw
    vy = (alt - sh) / 2 if alt <= sh
    @sprites["mondo"].x = -vx
    @sprites["mondo"].y = -vy
    @sprites["ti"].x = (@tx * @px) + (@px / 2) - vx
    @sprites["ti"].y = (@ty * @px) + (@px / 2) - vy
    @sprites["cursor"].x = (@cx * @px) + (@px / 2) - vx
    @sprites["cursor"].y = (@cy * @px) + (@px / 2) - vy
    @sprites["cursor"].visible = (@cx != @tx || @cy != @ty)
    scrivi_barra
  end

  def scrivi_barra
    b = @sprites["barra"].bitmap
    b.clear
    b.fill_rect(0, 0, b.width, 56, Color.new(0, 0, 0, 170))
    qui = MuiaPokegear.mapa_in(@tx, @ty)
    dove = qui ? qui[1] : "?"
    dove = _INTL("{1} (te son dentro)", dove) if @dentro
    riga1 = _INTL("Ti te son qua: {1}", dove)
    sotto = MuiaPokegear.mapa_in(@cx, @cy)
    riga2 = if @cx == @tx && @cy == @ty
              _INTL("Freze: movi la mapa · A: torna su de ti · B: sera")
            else
              _INTL("Cursor: {1}", sotto ? sotto[1] : _INTL("mar e campagna"))
            end
    pbDrawTextPositions(b, [
      [riga1, 12, 6, :left, Color.new(248, 248, 248), Color.new(40, 40, 40)],
      [riga2, 12, 30, :left, Color.new(248, 232, 128), Color.new(40, 40, 40)]
    ])
  end

  def pbMain
    loop do
      Graphics.update
      Input.update
      @tempo += 1
      @sprites["ti"].visible = (@tempo / 16).even? || (@cx != @tx || @cy != @ty)
      break if Input.trigger?(Input::BACK)
      if Input.trigger?(Input::USE)
        @cx, @cy = @tx, @ty
        aggiorna
        next
      end
      dx = dy = 0
      dx -= 1 if Input.repeat?(Input::LEFT)
      dx += 1 if Input.repeat?(Input::RIGHT)
      dy -= 1 if Input.repeat?(Input::UP)
      dy += 1 if Input.repeat?(Input::DOWN)
      next if dx == 0 && dy == 0
      maxx = MuiaPokegear::MAPA_LARGHEZZA / @px - 1
      maxy = MuiaPokegear::MAPA_ALTEZZA / @px - 1
      @cx = (@cx + dx * PASSO).clamp(0, maxx)
      @cy = (@cy + dy * PASSO).clamp(0, maxy)
      aggiorna
    end
  end

  def pbEnd
    pbFadeOutAndHide(@sprites)
    @sprites.each_value do |s|
      s.bitmap&.dispose
      s.dispose
    end
    @viewport.dispose
  end
end

def pbMuiaMapa
  pbFadeOutIn do
    scene = MuiaMapa_Scene.new
    scene.pbStart
    scene.pbMain
    scene.pbEnd
  end
end

#-------------------------------------------------------------------------------
# Pokégear: Mapa, Telefono, Jukebox
#-------------------------------------------------------------------------------
MenuHandlers.add(:pokegear_menu, :map, {
  "name"      => _INTL("Mapa"),
  "icon_name" => "map",
  "order"     => 10,
  "effect"    => proc { |_menu|
    pbMuiaMapa
    next false
  }
})

MenuHandlers.add(:pokegear_menu, :phone, {
  "name"      => _INTL("Telefono"),
  "icon_name" => "phone",
  "order"     => 20,
  "effect"    => proc { |_menu|
    MuiaPokegear.telefono
    next false
  }
})

#-------------------------------------------------------------------------------
# Eventi
#-------------------------------------------------------------------------------
EventHandlers.add(:on_game_map_setup, :muia_pokegear,
  proc { |map_id, map, _tileset|
    next if map_id != MuiaPokegear::MAPA_CASA || !MuiaPokegear.da_dar?
    next if map.events[MuiaPokegear::EV_MAMA]
    MuiaStoria.metti(map, MuiaStoria.evento(MuiaPokegear::EV_MAMA, 0, 0,
      [{ trig: 3, through: true, cmd: "MuiaPokegear.mama_pokegear" }], "Mama (Pokégear)"))
  }
)

EventHandlers.add(:on_player_step_taken, :muia_pokegear_posizion,
  proc { MuiaPokegear.ricorda_posizion }
)

EventHandlers.add(:on_enter_map, :muia_pokegear_posizion,
  proc { |_old| MuiaPokegear.ricorda_posizion }
)

EventHandlers.add(:on_frame_update, :muia_pokegear_numeri,
  proc {
    next if !$PokemonGlobal || !$PokemonGlobal.muia_numeri_da_dar || $PokemonGlobal.muia_numeri_da_dar.empty?
    next if $game_temp.in_battle || $game_temp.in_menu || pbMapInterpreterRunning?
    next if $game_temp.message_window_showing
    MuiaPokegear.dai_numeri_pendenti
  }
)

EventHandlers.add(:on_trainer_load, :muia_livei_alenadori,
  proc { |trainer|
    MuiaPokegear.regola_livei(trainer)
  }
)
