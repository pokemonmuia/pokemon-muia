#===============================================================================
# Muia - Storia: la marea granda
#
# scene["marea"]:  nil     mar normal
#                  "ziel"  el ziel xe spacà in do (meza piova, mezo sol)
#                  "sali"  se xe al Mandracchio e l'aqua ga ancora de vignir su
#                  "alta"  aqua alta: el mar coverzi bordo, pai e lampioni; solo le
#                          barche resta a gala. El primo quadrato se fa a pìe, po'
#                          ghe vol Surf. El Delfin Verde e le isole xe feme.
# Dopo la catura (041_Isoloto.rb) torna nil.
#
# MuiaMarea   l'aqua de una mapa (disegno, casele bagnade, casele fonde)
# MuiaZiel    la piova e el sol sul schermo
#===============================================================================
module MuiaStoria
  # Mape col mar tacade al Mandracchio e al Molo dei Bersaglieri
  MAPE_MAREA = [76, 22]

  def self.marea?
    return $game_variables && !scene["marea"].nil?
  end

  def self.marea_alta?
    return $game_variables && scene["marea"] == "alta"
  end

  # La marea la se disegna qua? (:sali = la vien su desso, :alta = ferma in alto)
  def self.marea_su(map_id)
    return nil if !MAPE_MAREA.include?(map_id) || !$game_variables
    return $muia_marea_moto if $muia_marea_moto && map_id == $game_map.map_id
    return marea_alta? ? :alta : nil
  end

  #-----------------------------------------------------------------------------
  # Al Mandracchio: l'aqua vien su davanti ai oci
  #-----------------------------------------------------------------------------
  def self.zonta_marea(map_id, map)
    return if map_id != 76
    if scene["marea"] == "sali"
      metti(map, evento(2236, 0, 0, [{ trig: 3, through: true, cmd: "MuiaStoria.scena_marea" }], "La marea sali"))
    end
    if marea_alta? || scene["marea"] == "sali"
      metti(map, evento(2237, 30, 4, [{ gfx: "trainer_SAILOR", dir: 2, cmd: "MuiaStoria.canoto" }], "Pescador col canoto"))
    end
  end

  def self.speta_mapa(secondi)
    fin = System.uptime + secondi
    while System.uptime < fin
      Graphics.update
      Input.update
      $scene.miniupdate
    end
  end

  # Chi che xe sul bordo cori verso le case prima che rivi l'aqua: [evento, x, y]
  SCAMPA = [[955, 31, 3], [8, 24, 3]]

  def self.scampa_dela_marea
    SCAMPA.each do |id, x, y|
      e = ev(id)
      next if !e || e.character_name == ""
      cmd = strada(e.x, e.y, x, y)
      next if !cmd
      passi(e, PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 4, cmd,
            PBMoveRoute::THROUGH_OFF, PBMoveRoute::TURN_DOWN)
    end
  end

  def self.scena_marea
    if scene["marea"] != "sali"
      ev(2236)&.erase
      return
    end
    CAPI_FERMI.each_value { |id, _x, _y, _d| ev(id)&.erase }   # i xe za in mezo al mar
    $game_player.turn_down
    speta_mapa(0.6)
    passi($game_player, PBMoveRoute::DOWN, PBMoveRoute::DOWN)
    aspetta($game_player)
    pbSEPlay("Anim/PRSFX- Surf", 80, 80) rescue nil
    pbExclaim($game_player)
    scampa_dela_marea
    # l'aqua vien su e te va indrio, senza molar el mar coi oci
    $muia_marea_moto = :sali
    speta_mapa(0.8)
    4.times do
      passi($game_player, PBMoveRoute::DIRECTION_FIX_ON, PBMoveRoute::UP, PBMoveRoute::DIRECTION_FIX_OFF)
      aspetta($game_player)
      speta_mapa(0.7)
    end
    fin = System.uptime + 12
    speta_mapa(0.2) while System.uptime < fin && !(MuiaMarea.di(76)&.in_colmo?)
    speta_mapa(1.0)
    scene["marea"] = "alta"
    $muia_marea_moto = nil
    pbMessage(_INTL("El mar ga magnà el bordo, i pai e i lampioni. Resta a gala solo le barche. E un pescador che varda el orologio."))
    pbSEPlay("Battle recall") rescue nil
    pbMessage(_INTL("Drin drin! Drin drin! Te sona el telefonin..."))
    [["SIORA ORNELLA", "Ciò, {NOME}! Metà Comun xe a mollo e metà brusa! Pochibori xe montà sul armadio e el disi che lu xe in ferie!"],
     ["SIORA ORNELLA", "Xe stai quei do mati: Cinghio e Henry! I ga le pietre dela Copa e i xe andai in mezo al mar. Le isole xe tute soto aqua: per fortuna la gente iera qua, a barufarse per i posti suti."],
     ["SIORA ORNELLA", "El Delfin Verde no parti, el ga paura. Va' al MOLO DEI BERSAGLIERI e buta in aqua un Pokémon che sa SURF: i xe su un isoloto, in fondo, verso sinistra."],
     ["SIORA ORNELLA", "E co te li trovi, dighe che la boleta dela luce del'aqua la paga lori!"]].each { |chi, t| dì(chi, _INTL(t.gsub("{NOME}", $player.name))) }
    pbMessage(_INTL("Clic."))
    ev(2236)&.erase
  end

  # Chi che ga za visto el final: apena scelta la squadra, el mar vien su subito
  class << self
    alias muia_marea_scena scena unless method_defined?(:muia_marea_scena)
    def scena(ciave)
      prima = scena_fata?(ciave)
      muia_marea_scena(ciave)
      return if ciave != :squadre || prima || !scena_fata?(:squadre) || !$game_switches[SW_FINAL]
      pbMessage(_INTL("Un ton. El ziel sora Muia se spaca in do: de qua piovi, de là brusa el sol."))
      dì(altra[:capo], _INTL("...Orpo. Te gavevi impizà la pietra in scarsela?!"))
      scene["marea"] = "sali"
      pbFadeOutIn do
        $game_player.moveto(27, 5)
        $game_player.center(27, 5)
        $game_map.update
      end
      scena_marea
    end
  end

  # Chi che no ga nissun che noda riva istesso
  def self.canoto
    gira_verso_zogador(ev(2237))
    if !marea_alta?
      dì("PESCADOR", _INTL("Bela giornada, no? Meza."))
      return
    end
    if $player.get_pokemon_with_move(:SURF)
      dì("PESCADOR", _INTL("Go visto passar Cinghio e Henry in pedalò. I pedalava in do direzion diverse. I xe al largo del MOLO DEI BERSAGLIERI."))
      dì("PESCADOR", _INTL("Te ga un Pokémon che sa Surf? Alora te riva prima de mi."))
      return
    end
    dì("PESCADOR", _INTL("No te ga nissun Pokémon che sa Surf? E come te riva da quei do mati, a pìe?"))
    dì("PESCADOR", _INTL("Go el canoto de mio nevodo. Xe a forma de Lapras. Te porto mi, ma no sta moverte."))
    return if !pbConfirmMessage(_INTL("Te monti sul canoto?"))
    $PokemonGlobal.surfing = false
    trasferisci(MAPA_MOLO, *RIVO_ISOLOTO, 8, false)
  end
end

#===============================================================================
# L'aqua de una mapa
#===============================================================================
class MuiaMarea
  Q = 4                  # quadreti de 4 pixel: riva morbida
  S = 32 / Q
  VELOCITA = 4.4         # quadreti al secondo

  @tute = {}
  class << self
    def tute; return @tute; end
    def di(map_id); return @tute.empty? ? nil : @tute[map_id]; end
  end

  attr_reader :livel, :picco

  def initialize(viewport, map)
    @map = map
    @map_id = map.map_id
    # la mapa come che la xe sul disco: se se ga salvà co l'aqua alta i lampioni mancassi
    dati = map.instance_variable_get(:@map)
    dati.data = load_data(sprintf("Data/Map%03d.rxdata", @map_id)).data
    MuiaStoria.meti_isoloto(@map_id, dati)
    @w = map.width * S
    @h = map.height * S
    @livel = -1
    lp = map.width * 32
    ap = map.height * 32
    @tex = RPG::Cache.load_bitmap("Graphics/Autotiles/", "Sea without shore")
    @frame = Array.new(4) { Bitmap.new(lp, ap) }
    @soto    = sprite(viewport, 1, Bitmap.new(lp, ap))     # robe finide soto
    @acqua   = sprite(viewport, 2, @frame[0])
    @schiuma = sprite(viewport, 3, Bitmap.new(lp, ap))
    @robe    = sprite(viewport, 4, Bitmap.new(lp, ap))     # barche a gala
    @ts = $data_tilesets[dati.tileset_id]
    @im = RPG::Cache.load_bitmap("Graphics/Tilesets/", @ts.tileset_name)
    @cavade = []
    @sconti = nil
    distanze
    mar_e_barche
    @picco = [massimo, 5 * S].min
    @fonde = {}
    map.width.times { |x| map.height.times { |y| @fonde[[x, y]] = true if fonda_tile?(x, y) } }
    @inizio = System.uptime
    MuiaMarea.tute[@map_id] = self
  end

  def sprite(viewport, z, bitmap)
    s = Sprite.new(viewport)
    s.z = z
    s.bitmap = bitmap
    return s
  end

  def dispose
    @sconti&.each { |e| mostra_evento(e, true) }
    @cavade.each { |x, _y, yy, z, id| @map.data[x, yy, z] = id }
    MuiaMarea.tute.delete(@map_id) if MuiaMarea.tute[@map_id].equal?(self)
    ([@soto.bitmap, @schiuma.bitmap, @robe.bitmap] + @frame).each(&:dispose)
    [@soto, @acqua, @schiuma, @robe].each(&:dispose)
  end

  #-----------------------------------------------------------------------------
  # Dove xe mar, dove pol rivar l'aqua, e quanto lontan xe ogni quadreto
  #-----------------------------------------------------------------------------
  def mar?(x, y)
    return false if !@map.valid?(x, y)
    @mar ||= {}
    c = (y * 1000) + x
    return @mar[c] if @mar.key?(c)
    return @mar[c] = [2, 1, 0].any? do |z|
      id = @map.data[x, y, z]
      id != 0 && GameData::TerrainTag.try_get(@ts.terrain_tags[id])&.can_surf
    end && !MuiaStoria.isoloto?(@map_id, x, y)
  end

  def passa?(x, y)
    return [2, 4, 6, 8].any? { |d| @map.muia_passa_suta?(x, y, d) }
  end

  def libera?(x, y)
    return false if MuiaStoria.isoloto?(@map_id, x, y)
    return true if mar?(x, y) || passa?(x, y)
    # pai, lampioni, bite: bloca, ma l'aqua ghe passa intorno
    return [[1, 0], [-1, 0], [0, 1], [0, -1]].count do |a, b|
      @map.valid?(x + a, y + b) && (mar?(x + a, y + b) || passa?(x + a, y + b))
    end >= 3
  end

  def distanze
    fila = []
    @dist = Array.new(@w * @h)
    @lib = {}
    @map.height.times do |y|
      @map.width.times do |x|
        ok = @lib[[x, y]] = libera?(x, y)
        m = mar?(x, y)
        # del mar in largo no servi la fila: solo dove che el toca tera
        riva = m && [[1, 0], [-1, 0], [0, 1], [0, -1]].any? { |a, b| @map.valid?(x + a, y + b) && !mar?(x + a, y + b) }
        S.times do |j|
          S.times do |i|
            c = (((y * S) + j) * @w) + (x * S) + i
            @dist[c] = !ok ? -2 : (m ? 0 : nil)
            fila.push(c) if riva
          end
        end
      end
    end
    i = 0
    while i < fila.length
      c = fila[i]
      i += 1
      x = c % @w
      d = @dist[c] + 1
      break if d > (6 * S) + 6
      [[c - 1, x > 0], [c + 1, x < @w - 1], [c - @w, c >= @w], [c + @w, c + @w < @dist.length]].each do |k, ok|
        next if !ok || !@dist[k].nil?
        @dist[k] = d
        fila.push(k)
      end
    end
    # riva ondada, no driti come una riga
    @per = Hash.new { |h, k| h[k] = [] }
    @dist.each_with_index do |d, c|
      next if !d || d <= 0
      x = c % @w
      y = c / @w
      l = [1, (d + (2.4 * Math.sin(x * 0.11)) + (1.6 * Math.sin((y * 0.2) + (x * 0.21)))).round].max
      @dist[c] = l
      @per[l] << c
    end
  end

  # Livel che coverzi circa metà dela tera
  def massimo(quota = 0.5)
    tot = @dist.count { |d| d.nil? || d != 0 }
    n = 0
    (1..120).each do |l|
      n += @per[l].length
      return l - 1 if n > tot * quota
    end
    return 120
  end

  #-----------------------------------------------------------------------------
  # Disegno
  #-----------------------------------------------------------------------------
  def tile(bitmap, id, x, y)
    bitmap.blt(x * 32, y * 32, @im, Rect.new((id - 384) % 8 * 32, (id - 384) / 8 * 32, 32, 32))
  end

  def mar_e_barche
    @alte = []
    @map.height.times do |y|
      @map.width.times do |x|
        if mar?(x, y)
          id = @map.data[x, y, 2]
          tile(@robe.bitmap, id, x, y) if id >= 384 && @ts.priorities[id] == 0
          4.times { |f| @frame[f].blt(x * 32, y * 32, @tex, Rect.new((f * 192) + 32, 64, 32, 32)) }
        elsif @lib[[x, y]] && palo?(x, y)
          # lampioni: la parte alta (sora el personagio) va soto insieme ala base
          yy = y - 1
          while yy >= 0 && (z = [1, 2].find { |q| @map.data[x, yy, q] >= 384 && @ts.priorities[@map.data[x, yy, q]] > 0 })
            @alte << [x, y, yy, z, @map.data[x, yy, z]]
            yy -= 1
          end
        end
      end
    end
  end

  def palo?(x, y)
    return [1, 2].any? do |z|
      id = @map.data[x, y, z]
      id >= 384 && @ts.priorities[id] == 0 && @ts.passages[id] & 0x0f != 0
    end
  end

  def quadreto(c, l)
    x = c % @w
    y = c / @w
    op = 255 - ([l, 28].min * 1.4)
    4.times do |f|
      @frame[f].blt(x * Q, y * Q, @tex, Rect.new((f * 192) + 32 + ((x % S) * Q), 64 + ((y % S) * Q), Q, Q), op)
    end
  end

  def sali_a(l)
    return if @livel >= l
    while @livel < l
      @livel += 1
      @per[@livel].each { |c| quadreto(c, @livel) }
    end
    cambia = false
    @alte.each do |q|
      x, y, yy, z, id = q
      next if @cavade.include?(q) || !bagna?(x, y)
      @cavade << q
      tile(@soto.bitmap, id, x, yy)
      @map.data[x, yy, z] = 0
      cambia = true
    end
    rifa_mapa if cambia
    riva
  end

  def cala_a(l)
    return if @livel <= l
    vodo = Color.new(0, 0, 0, 0)
    while @livel > l
      @per[@livel].each { |c| 4.times { |f| @frame[f].fill_rect(c % @w * Q, c / @w * Q, Q, Q, vodo) } }
      @livel -= 1
    end
    prima = @cavade.length
    @cavade.reject! do |x, y, yy, z, id|
      next false if bagna?(x, y)
      @map.data[x, yy, z] = id
      @soto.bitmap.fill_rect(x * 32, yy * 32, 32, 32, vodo)
      true
    end
    rifa_mapa if prima != @cavade.length
    riva
  end

  def rifa_mapa
    $scene.map_renderer.refresh if $scene.is_a?(Scene_Map) && $scene.map_renderer
  end

  # La schiuma dove l'aqua finissi
  def riva
    b = @schiuma.bitmap
    b.clear
    return if @livel < 1
    ciara = Color.new(240, 250, 255, 235)
    scura = Color.new(170, 220, 255, 120)
    ([@livel - 3, 1].max..@livel).each do |l|
      @per[l].each do |c|
        x = c % @w
        y = c / @w
        suto = [[1, 0], [-1, 0], [0, 1], [0, -1]].any? do |a, e|
          nx = x + a
          ny = y + e
          next false if nx < 0 || ny < 0 || nx >= @w || ny >= @h
          v = @dist[(ny * @w) + nx]
          v.nil? || v > @livel
        end
        if suto
          b.fill_rect(x * Q, y * Q, Q, Q, ciara)
        elsif l == @livel - 3
          b.fill_rect(x * Q, y * Q, Q, 2, scura)
        end
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Casele
  #-----------------------------------------------------------------------------
  def bagna?(x, y, l = @livel)
    return false if !@map.valid?(x, y) || mar?(x, y)
    d = @dist[(((y * S) + (S / 2)) * @w) + (x * S) + (S / 2)]
    return !d.nil? && d >= 0 && d <= l
  end

  # Aqua fonda: bagnada, e no la toca el suto. El primo quadrato se fa a pìe.
  def fonda_tile?(x, y)
    return false if !bagna?(x, y, @picco)
    return [[1, 0], [-1, 0], [0, 1], [0, -1]].all? do |a, b|
      nx = x + a
      ny = y + b
      !@map.valid?(nx, ny) || mar?(nx, ny) || !@lib[[nx, ny]] || bagna?(nx, ny, @picco)
    end
  end

  def alta?(x, y)
    return @fonde && @fonde[[x, y]] && bagna?(x, y)
  end

  def in_colmo?; return @livel >= @picco - 1; end

  def mostra_evento(e, si)
    e.transparent = !si
    e.through = !si
  end

  #-----------------------------------------------------------------------------
  def update(moto)
    case moto
    when :sali
      @inizio_moto ||= System.uptime
      sali_a([((System.uptime - @inizio_moto) * VELOCITA).to_i, @picco].min)
    when :alta
      sali_a(@picco) if @livel < 0
      @fermo ||= System.uptime
      respira
    when :cala
      @cala ||= [System.uptime, @livel]
      cala_a([@cala[1] - ((System.uptime - @cala[0]) * 6).to_i, -1].max)
    end
    if @livel >= @picco - 2
      @sconti ||= @map.events.values.select { |e| alta?(e.x, e.y) }.each { |e| mostra_evento(e, false) }
    elsif @sconti
      @sconti.each { |e| mostra_evento(e, true) }
      @sconti = nil
    end
    t = System.uptime - @inizio
    ox = (@map.display_x / Game_Map::X_SUBPIXELS).round
    oy = (@map.display_y / Game_Map::Y_SUBPIXELS).round
    @acqua.bitmap = @frame[(t * 3).to_i % 4]
    @acqua.visible = @robe.visible = @livel > 0
    [@soto, @acqua, @schiuma].each do |s|
      s.ox = ox
      s.oy = oy
    end
    @robe.ox = ox
    @robe.oy = oy + (@livel > 0 ? (1.5 * Math.sin(t * 1.8)).round : 0)
    @schiuma.opacity = 185 + (70 * Math.sin(t * 2.4))
  end

  # Al colmo l'aqua va un poco su e zo
  def respira
    l = @picco + (Math.sin((System.uptime - @fermo) * 1.3) * 1.4).round
    (l > @livel) ? sali_a(l) : cala_a(l)
  end
end

#===============================================================================
# Meza mapa soto la piova, meza col sol che brusa. Sta sul schermo intiero: cussì
# el passa liscio de una mapa a l'altra.
#===============================================================================
class MuiaZiel
  def initialize(viewport)
    @spaco = 256.0
    @forza = 0.0
    @t0 = @ultimo = System.uptime
    b = Bitmap.new(1024, 4)
    256.times do |i|
      x = i * 4
      k = ((x - 512) / 160.0).clamp(-1, 1)
      b.fill_rect(x, 0, 4, 4, k < 0 ? Color.new(16, 26, 70, (-k * 125).to_i) : Color.new(255, 150, 30, (k * 78).to_i))
    end
    @velo = sprite(viewport, b, 5000)
    @velo.zoom_y = 200
    g = Bitmap.new(2, 22)
    11.times { |i| g.fill_rect(0, i * 2, 2, 2, Color.new(190, 220, 255, 60 + (i * 15))) }
    @goze = Array.new(90) do
      s = sprite(viewport, g, 5001)
      s.angle = -14
      [s, rand(600).to_f, rand(400).to_f, rand(70)]
    end
    r = Bitmap.new(90, 560)
    90.times { |i| r.fill_rect(i, 0, 1, 560, Color.new(255, 236, 160, (46 * Math.sin(i * Math::PI / 90)).to_i)) }
    @ragi = Array.new(4) do
      s = sprite(viewport, r, 5002)
      s.blend_type = 1
      s.angle = 24
      s
    end
    @bitmap = [b, g, r]
  end

  def sprite(viewport, bitmap, z)
    s = Sprite.new(viewport)
    s.bitmap = bitmap
    s.z = z
    return s
  end

  def dispose
    (@goze.map { |q| q[0] } + @ragi + [@velo]).each(&:dispose)
    @bitmap.each(&:dispose)
  end

  def spento?; return @forza <= 0; end

  def update(acceso)
    adesso = System.uptime
    dt = [adesso - @ultimo, 0.1].min
    @ultimo = adesso
    @forza = (@forza + (acceso ? dt / 1.5 : -dt / 4.0)).clamp(0.0, 1.0)
    (@goze.map { |q| q[0] } + @ragi + [@velo]).each { |s| s.visible = @forza > 0 }
    return if @forza <= 0
    # el confin sta in mezo ala mapa, ma sempre un poco dentro el schermo
    meta = (($game_map.width * 16) - ($game_map.display_x / Game_Map::X_SUBPIXELS)).clamp(130, 382)
    @spaco += (meta - @spaco) * [dt * 2.5, 1].min
    t = adesso - @t0
    @velo.x = @spaco - 512
    @velo.opacity = 255 * @forza
    @goze.each do |q|
      s, x, y, r = q
      y += 620 * dt
      x -= 150 * dt
      if y > 390
        y = -30 - rand(60)
        x = rand(640)
      end
      q[1] = x
      q[2] = y
      s.x = x
      s.y = y
      s.visible = x < @spaco - 10 + r
      s.opacity = 255 * @forza
    end
    @ragi.each_with_index do |s, i|
      s.x = @spaco + 60 + (i * 130)
      s.y = -60
      s.opacity = @forza * (130 + (90 * Math.sin((t * 1.1) + (i * 2))))
    end
  end
end

#===============================================================================
# Tacai al motor
#===============================================================================
class Game_Map
  alias muia_marea_terrain_tag terrain_tag unless method_defined?(:muia_marea_terrain_tag)
  def terrain_tag(x, y, countBridge = false)
    return GameData::TerrainTag.get(:Water) if MuiaMarea.di(@map_id)&.alta?(x, y)
    return muia_marea_terrain_tag(x, y, countBridge)
  end

  alias muia_marea_playerPassable playerPassable? unless method_defined?(:muia_marea_playerPassable)
  def playerPassable?(x, y, d, self_event = nil)
    if MuiaMarea.di(@map_id)&.alta?(x, y)
      # se l'aqua te ciapa a pìe, te pol sempre tornar indrio
      ciapà = !$PokemonGlobal.surfing && $game_player.x == x && $game_player.y == y
      return $PokemonGlobal.surfing ? true : false if !ciapà
    end
    return muia_marea_playerPassable(x, y, d, self_event)
  end

  # Passagio dela mapa suta, senza eventi
  def muia_passa_suta?(x, y, d)
    bit = (1 << ((d / 2) - 1)) & 0x0f
    [2, 1, 0].each do |i|
      id = data[x, y, i]
      next if id == 0
      next if GameData::TerrainTag.try_get(@terrain_tags[id])&.ignore_passability
      return false if @passages[id] & bit != 0 || @passages[id] & 0x0f == 0x0f
      return true if @priorities[id] == 0
    end
    return true
  end
end

class Game_Character
  alias muia_marea_bush_depth bush_depth unless method_defined?(:muia_marea_bush_depth)
  def bush_depth
    if !MuiaMarea.tute.empty? && !(self == $game_player && $PokemonGlobal.surfing) &&
       MuiaMarea.di(self.map.map_id)&.bagna?(self.x, self.y)
      return 12
    end
    return muia_marea_bush_depth
  end
end

class Spriteset_Map
  alias muia_marea_update update unless method_defined?(:muia_marea_update)
  def update
    muia_marea_update
    moto = MuiaStoria.marea_su(@map.map_id)
    if moto
      @muia_marea ||= MuiaMarea.new(@@viewport1, @map)
      @muia_marea.update(moto)
    elsif @muia_marea
      @muia_marea.dispose
      @muia_marea = nil
      $scene.map_renderer&.refresh if $scene.is_a?(Scene_Map)
    end
  end

  alias muia_marea_dispose dispose unless method_defined?(:muia_marea_dispose)
  def dispose
    @muia_marea&.dispose
    @muia_marea = nil
    muia_marea_dispose
  end
end

class Spriteset_Global
  alias muia_ziel_update update unless method_defined?(:muia_ziel_update)
  def update
    muia_ziel_update
    acceso = MuiaStoria.marea? && $game_map&.metadata&.outdoor_map && $muia_marea_moto != :cala
    return if !acceso && !@muia_ziel
    @muia_ziel ||= MuiaZiel.new(Spriteset_Map.viewport)
    @muia_ziel.update(acceso)
    return if acceso || !@muia_ziel.spento?
    @muia_ziel.dispose
    @muia_ziel = nil
  end

  alias muia_ziel_dispose dispose unless method_defined?(:muia_ziel_dispose)
  def dispose
    @muia_ziel&.dispose
    @muia_ziel = nil
    muia_ziel_dispose
  end
end

# Col mar in burasca no se va oltra: la corente te porta indrio (e le isole xe soto)
class Game_Player
  alias muia_marea_move_generic move_generic unless method_defined?(:muia_marea_move_generic)
  def move_generic(dir, turn_enabled = true)
    if $PokemonGlobal&.surfing && !moving? && MuiaStoria.marea? && MuiaStoria.corente?(self, dir)
      turn_generic(dir) if turn_enabled
      if System.uptime - (@muia_corente || -99) > 4 && !pbMapInterpreterRunning? && !$game_temp.message_window_showing
        @muia_corente = System.uptime
        pbMessage(_INTL("La corente xe massa forte: la te porta indrio."))
      end
      return
    end
    muia_marea_move_generic(dir, turn_enabled)
  end
end

module MuiaStoria
  def self.corente?(personagio, dir)
    dx, dy = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }[dir]
    return false if !dx
    x = personagio.x + dx
    y = personagio.y + dy
    return false if $game_map.valid?(x, y)
    facia = $map_factory&.getNewMap(x, y)
    return true if !facia
    return facia[0].map_id >= 135 || !MAPE_MAREA.include?(facia[0].map_id) && facia[0].terrain_tag(facia[1], facia[2]).can_surf
  end
end

class PokemonEncounters
  alias muia_marea_encounter_triggered? encounter_triggered? unless method_defined?(:muia_marea_encounter_triggered?)
  def encounter_triggered?(*args)
    return false if MuiaStoria.marea?   # i Pokémon xe scampai tuti
    return muia_marea_encounter_triggered?(*args)
  end
end
