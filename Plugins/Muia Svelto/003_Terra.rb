#===============================================================================
# Muia Svelto: el teren fermo in una figura sola
#-------------------------------------------------------------------------------
# Essentials tien un sprite par ogni toco de mapa (17x13x3) e la scheda grafica
# li disegna un par un, 40 volte al secondo, anca co' no se movi niente: sul
# telefono xe calor e bateria. Qua i tochi fermi che sta soto de tuti (priorità
# 0, no animai) vien copiai in una figura granda come el schermo, disegnada in
# 1-4 volte. Resta sprite normali: aqua e altri tochi animai, quel che ghe sta
# sora, riflessi, ponti e i tochi che passa davanti ai personagi.
#
# La figura la xe un "anel": co' se camina se rifà solo la riga o la colona
# nova, el resto resta dove che el xe e se sposta solo i quatro sprite.
# Par tornar al vecio: MuiaSvelto.terra = false
#===============================================================================
module MuiaSvelto
  @terra      = true
  @terra_nova = false   # qualche toco xe cambià: de controlar a fine update

  class << self
    attr_accessor :terra
    attr_accessor :terra_nova
  end
end

class TilemapRenderer
  class TileSprite
    attr_accessor :muia_novo   # cambià, de controlar
    attr_accessor :muia_coto   # xe drento la figura granda: el sprite xe sconto
    attr_accessor :muia_vivo   # de spostar sul schermo: ga figura e no'l xe coto

    alias muia_terra_set_bitmap set_bitmap unless method_defined?(:muia_terra_set_bitmap)
    def set_bitmap(filename, tile_id, autotile, animated, priority, bitmap)
      muia_segna_novo if !bitmap.nil? || @muia_pien != false
      muia_terra_set_bitmap(filename, tile_id, autotile, animated, priority, bitmap)
      @muia_vivo = @muia_pien
    end

    alias muia_terra_meti muia_meti unless method_defined?(:muia_terra_meti)
    def muia_meti(filename, tile_id, priority, bitmap, sx, sy)
      muia_segna_novo
      muia_terra_meti(filename, tile_id, priority, bitmap, sx, sy)
      @muia_vivo = true
    end

    def muia_segna_novo
      @muia_novo = true
      MuiaSvelto.terra_nova = true
    end

  end

  #-----------------------------------------------------------------------------

  alias muia_terra_initialize initialize unless method_defined?(:muia_terra_initialize)
  def initialize(viewport)
    # Prima dei tochi: a parità de z chi nassi prima sta soto
    @terra_sprite = (viewport) ? Array.new(4) { Sprite.new(viewport) } : nil
    @terra_ativa  = false
    muia_terra_initialize(viewport)
    return if !@terra_sprite
    @terra_figura = Bitmap.new(@tiles_horizontal_count * SOURCE_TILE_WIDTH,
                               @tiles_vertical_count * SOURCE_TILE_HEIGHT)
    @terra_sprite.each { |s| s.bitmap = @terra_figura; s.visible = false }
    @terra_segni = Array.new(@tiles_horizontal_count * @tiles_vertical_count)
    @terra_x = 0   # casela del'anel che sta al bordo de sinistra / in alto
    @terra_y = 0
  end

  alias muia_terra_dispose dispose unless method_defined?(:muia_terra_dispose)
  def dispose
    return if disposed?
    muia_terra_dispose
    @terra_sprite&.each { |s| s.dispose }
    @terra_figura&.dispose
  end

  # El disegno original (do mape una sora l'altra, o mapa = false) move i tochi
  # par conto suo: la figura granda sparissi e i sprite torna tuti
  alias muia_terra_svelto_update muia_svelto_update unless method_defined?(:muia_terra_svelto_update)
  def muia_svelto_update
    if @terra_ativa
      muia_terra_via
      @need_refresh = true
    end
    muia_terra_svelto_update
    muia_terra_scovri
  end

  alias muia_terra_update update unless method_defined?(:muia_terra_update)
  def update
    vol = MuiaSvelto.terra && !@terra_sprite.nil?
    if vol != @terra_ativa
      if @terra_ativa
        muia_terra_via
        @need_refresh = true
      end
      # (no need_refresh: co' lavora l'original el rifaria tuto ogni fotograma)
      @terra_da_far = vol
    end
    tinta = (@old_tone != @tone)
    color = (@old_color != @color)
    @muia_gira_x = @muia_gira_y = 0
    vecio_x = @pixel_offset_x
    vecio_y = @pixel_offset_y
    @terra_vecia = false
    muia_terra_update
    if !vol
      muia_terra_scovri if MuiaSvelto.terra_nova
      return
    end
    return if @terra_vecia   # ga lavorà l'original
    if @muia_gira_x != 0 || @muia_gira_y != 0
      @terra_x = (@terra_x + @muia_gira_x) % @tiles_horizontal_count
      @terra_y = (@terra_y + @muia_gira_y) % @tiles_vertical_count
      muovi = true
    end
    muovi ||= !@terra_ativa || vecio_x != @pixel_offset_x || vecio_y != @pixel_offset_y
    @terra_ativa = true
    @terra_da_far = false
    muia_terra_cusi if MuiaSvelto.terra_nova
    @terra_sprite.each { |s| s.tone = @tone } if tinta
    @terra_sprite.each { |s| s.color = @color } if color
    muia_terra_meti_sprite if muovi
  end

  private

  def muia_terra_via
    @terra_ativa = false
    @terra_segni.fill(nil)
    @terra_figura.clear
    @terra_sprite.each { |s| s.visible = false }
  end

  # Tuti i tochi torna sprite normali
  def muia_terra_scovri
    @terra_vecia = true
    MuiaSvelto.terra_nova = false
    @tiles.each do |col|
      col.each do |coord|
        coord.each do |t|
          next if !t.muia_novo && !t.muia_coto
          t.muia_novo = t.muia_coto = false
          t.muia_vivo = t.muia_pien
          t.visible = !!t.muia_pien
        end
      end
    end
  end

  # Va in figura: tocheti fermi a z 0, dal basso fin al primo che no pol
  def muia_terra_cusi
    MuiaSvelto.terra_nova = false
    cols = @tiles_horizontal_count
    rows = @tiles_vertical_count
    i = 0
    while i < cols
      col = @tiles[i]
      j = 0
      while j < rows
        coord = col[j]
        a, b, c = coord
        if a.muia_novo || b.muia_novo || c.muia_novo
          muia_terra_casela(coord, (@terra_x + i) % cols, (@terra_y + j) % rows)
        end
        j += 1
      end
      i += 1
    end
  end

  def muia_terra_casela(coord, sx, sy)
    segno  = nil
    ferma  = false   # da qua in su no se cusi più gnente
    coord.each do |t|
      t.muia_novo = false
      coto = false
      if t.muia_pien
        if t.shows_reflection
          # z -100: el sta soto dela figura, no'l disturba
        elsif t.priority != 0
          # Davanti ai personagi (o ponte: el pol vignir a z 0, quindi basta)
          ferma = true if t.bridge
        elsif t.animated || ferma
          ferma = true
        else
          coto = true
          r = t.src_rect
          (segno ||= []).push(t.bitmap.object_id, r.x, r.y)
        end
      end
      t.muia_coto = coto
      vis = (t.muia_pien && !coto) ? true : false
      t.muia_vivo = vis
      t.visible = vis if t.visible != vis
    end
    posto = (sx * @tiles_vertical_count) + sy
    return if @terra_segni[posto] == segno
    vecio = @terra_segni[posto]
    @terra_segni[posto] = segno
    x = sx * SOURCE_TILE_WIDTH
    y = sy * SOURCE_TILE_HEIGHT
    @terra_figura.clear_rect(x, y, SOURCE_TILE_WIDTH, SOURCE_TILE_HEIGHT) if vecio
    return if !segno
    coord.each { |t| @terra_figura.blt(x, y, t.bitmap, t.src_rect) if t.muia_coto }
  end

  # I quatro tochi del'anel al so posto sul schermo
  def muia_terra_meti_sprite
    w  = @tiles_horizontal_count * SOURCE_TILE_WIDTH
    h  = @tiles_vertical_count * SOURCE_TILE_HEIGHT
    tx = @terra_x * SOURCE_TILE_WIDTH
    ty = @terra_y * SOURCE_TILE_HEIGHT
    4.times do |n|
      s  = @terra_sprite[n]
      dx = (n & 1 == 0)
      dy = (n & 2 == 0)
      sw = dx ? w - tx : tx
      sh = dy ? h - ty : ty
      if sw == 0 || sh == 0
        s.visible = false
        next
      end
      s.src_rect.set(dx ? tx : 0, dy ? ty : 0, sw, sh)
      s.x = (dx ? 0 : w - tx) - @pixel_offset_x
      s.y = (dy ? 0 : h - ty) - @pixel_offset_y
      s.visible = true
    end
  end
end
