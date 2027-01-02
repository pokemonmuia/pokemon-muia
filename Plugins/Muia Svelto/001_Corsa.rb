#===============================================================================
# Muia Svelto: mapa e personagi più svelti
#-------------------------------------------------------------------------------
# El disegno original dele mape rilegi ogni tochetin de tera (17x13x3) a ogni
# fotograma, anca se no xe cambià niente. Qua se fa solo quel che servi:
#   - fermi: gnente (solo i tochi animai, quando i cambia figura);
#   - in movimento: se sposta i tochi che se vedi e se rilegi solo la riga o la
#     colona nova;
#   - tuto el resto (mapa cambiada, tochi cambiai, refresh): se rilegi tuto con
#     le stesse regole de prima.
# Se do mape se sovraponi sul schermo, lavora el metodo original.
# Personagi fora del schermo: fermi, finché no i torna vizin.
# Tinta giorno/note: se conta una volta par fotograma, no una par personagio.
# Par tornar al vecio: MuiaSvelto.mapa = false, MuiaSvelto.personagi = false
#===============================================================================
module MuiaSvelto
  @mapa      = true
  @personagi = true
  @tinta     = nil   # tinta de sto fotograma; false = de contar; nil = fora dela mapa
  @tochi = 0   # cressi ogni volta che se scrivi in una Table (tochi dele mape)

  class << self
    attr_accessor :mapa
    attr_accessor :tochi
    attr_accessor :personagi
    attr_accessor :tinta
  end
end

class Table
  alias muia_svelto_scrivi []= unless method_defined?(:muia_svelto_scrivi)
  def []=(*args)
    MuiaSvelto.tochi += 1
    muia_svelto_scrivi(*args)
  end
end

class TilemapRenderer
  class TilesetBitmaps
    attr_reader :bitmap_wraps
  end

  class AutotileBitmaps
    # Come l'original, ma i tochi con una figura sola no i se riconta
    def update
      @bitmaps.each do |filename, bitmap|
        old_frame = @current_frames[filename]
        next if old_frame == 0 && @frame_counts[filename] == 1
        next if !bitmap || bitmap.disposed?
        set_current_frame(filename)
        @changed = true if @current_frames[filename] != old_frame
      end
    end
  end

  class TileSprite
    attr_reader :muia_pien   # false = toco svodo, no se vedi

    alias muia_svelto_set_bitmap set_bitmap unless method_defined?(:muia_svelto_set_bitmap)
    def set_bitmap(filename, tile_id, autotile, animated, priority, bitmap)
      if bitmap.nil? && @muia_pien == false
        # Za svodo: basta i dati
        @filename         = filename
        @tile_id          = tile_id
        @is_autotile      = autotile
        @animated         = animated
        @priority         = priority
        @shows_reflection = false
        @bridge           = false
        @need_refresh     = true
        return
      end
      muia_svelto_set_bitmap(filename, tile_id, autotile, animated, priority, bitmap)
      @muia_pien = !bitmap.nil?
      @muia_figura = bitmap
    end

    # Toco normal del tileset: stesso risultato, senza far un Rect ogni volta
    def muia_meti(filename, tile_id, priority, bitmap, sx, sy)
      if !@muia_pien || !@muia_figura.equal?(bitmap)
        self.bitmap  = bitmap
        self.zoom_x  = ZOOM_X
        self.zoom_y  = ZOOM_Y
        self.visible = true
        @muia_pien   = true
        @muia_figura = bitmap
      end
      self.src_rect.set(sx, sy, SOURCE_TILE_WIDTH, SOURCE_TILE_HEIGHT)
      @filename    = filename
      @tile_id     = tile_id
      @is_autotile = false
      @animated    = false
      @priority    = priority
    end
  end

  #-----------------------------------------------------------------------------

  unless method_defined?(:muia_svelto_update)
    alias muia_svelto_update update
  end

  unless method_defined?(:muia_svelto_refresh_tile_bitmap)
    alias muia_svelto_refresh_tile_bitmap refresh_tile_bitmap
  end

  def refresh_tile_bitmap(tile, map, tile_id)
    if tile_id >= TILESET_START_ID && MuiaSvelto.mapa && !EXTRA_AUTOTILES[map.tileset_id]
      filename = map.tileset_name
      bitmap = @tilesets[filename]
      if bitmap && !nil_or_empty?(filename) && !@tilesets.bitmap_wraps[filename]
        id = tile_id - TILESET_START_ID
        tile.muia_meti(filename, tile_id, map.priorities[tile_id] || 0, bitmap,
                       (id % TILESET_TILES_PER_ROW) * SOURCE_TILE_WIDTH,
                       (id / TILESET_TILES_PER_ROW) * SOURCE_TILE_HEIGHT)
        dati = GameData::TerrainTag.try_get(map.terrain_tags[tile_id] || 0)
        tile.shows_reflection = dati&.shows_reflections
        tile.bridge           = dati&.bridge
        return
      end
    end
    muia_svelto_refresh_tile_bitmap(tile, map, tile_id)
  end

  def update
    MuiaSvelto.tinta = nil   # dopo dela mapa vien i gestori: lori come prima
    if !MuiaSvelto.mapa || ZOOM_X != 1 || ZOOM_Y != 1
      @muia_mape = nil
      return muia_svelto_update
    end
    # Dove xe ogni mapa sul schermo
    maps = $map_factory.maps
    n    = maps.length
    @muia_geo_nova ||= []
    geo   = @muia_geo_nova
    cols  = @tiles_horizontal_count
    rows  = @tiles_vertical_count
    piene = 0
    k = 0
    while k < n
      map = maps[k]
      dx = (map.display_x.to_f / Game_Map::X_SUBPIXELS).round / DISPLAY_TILE_WIDTH
      dy = (map.display_y.to_f / Game_Map::Y_SUBPIXELS).round / DISPLAY_TILE_HEIGHT
      x0 = (dx < 0) ? -dx : 0
      y0 = (dy < 0) ? -dy : 0
      x1 = map.width - dx - 1
      x1 = cols - 1 if x1 > cols - 1
      y1 = map.height - dy - 1
      y1 = rows - 1 if y1 > rows - 1
      q = k * 6
      geo[q] = dx
      geo[q + 1] = dy
      geo[q + 2] = x0
      geo[q + 3] = y0
      geo[q + 4] = x1
      geo[q + 5] = y1
      if x0 <= x1 && y0 <= y1
        piene += (x1 - x0 + 1) * (y1 - y0 + 1)
        # Mape una sora l'altra: ghe pensa l'original
        z = 0
        while z < k
          w = z * 6
          if geo[w + 2] <= x1 && x0 <= geo[w + 4] && geo[w + 3] <= y1 && y0 <= geo[w + 5] &&
             geo[w + 2] <= geo[w + 4] && geo[w + 3] <= geo[w + 5]
            @muia_mape = nil
            return muia_svelto_update
          end
          z += 1
        end
      end
      k += 1
    end
    # Tinta e color
    if @old_tone != @tone
      @tiles.each { |col| col.each { |coord| coord.each { |tile| tile.tone = @tone } } }
      @old_tone = @tone.clone
    end
    if @old_color != @color
      @tiles.each { |col| col.each { |coord| coord.each { |tile| tile.color = @color } } }
      @old_color = @color.clone
    end
    @tilesets.update
    @autotiles.update
    full = @need_refresh || @terra_da_far   # terra_da_far: vedi 003_Terra
    if @viewport.ox != @old_viewport_ox || @viewport.oy != @old_viewport_oy
      @old_viewport_ox = @viewport.ox
      @old_viewport_oy = @viewport.oy
      full = true
    end
    @screen_moved = false
    @screen_moved_vertically = false
    ponte = false
    if $PokemonGlobal.bridge != @bridge
      @bridge = $PokemonGlobal.bridge
      ponte = true
    end
    old_px = @pixel_offset_x
    old_py = @pixel_offset_y
    full = true if muia_sposta_schermo
    gira_x = @muia_gira_x
    gira_y = @muia_gira_y
    # Le mape xe quele de prima, e le se ga mosso giusto come el schermo?
    vecie = @muia_mape
    prima = @muia_geo
    pulido = !full && vecie && vecie.length == n && @muia_tochi == MuiaSvelto.tochi
    if pulido
      k = 0
      while k < n
        q = k * 6
        if !vecie[k].equal?(maps[k]) || !@muia_dati[k].equal?(maps[k].data) ||
           geo[q] != prima[q] + gira_x || geo[q + 1] != prima[q + 1] + gira_y
          pulido = false
          break
        end
        k += 1
      end
    end
    if !pulido
      muia_rilegi_tuto(maps, geo, full, piene < cols * rows)
      @muia_mape  = maps.clone
      @muia_dati  = maps.map { |m| m.data }
      @muia_tochi = MuiaSvelto.tochi
    elsif gira_x != 0 || gira_y != 0
      muia_rilegi_novi(maps, geo)
    end
    @muia_geo_nova = prima || []
    @muia_geo = geo
    # Tochi animai
    if @autotiles.changed
      @tiles.each do |col|
        col.each do |coord|
          coord.each { |tile| refresh_tile_frame(tile, tile.tile_id) if tile.animated && tile.muia_pien }
        end
      end
    end
    # Posizion: solo de quei che se vedi, e solo quel che cambia
    mx = (gira_x != 0 || old_px != @pixel_offset_x)
    my = (gira_y != 0 || old_py != @pixel_offset_y)
    muia_sposta_tochi(mx, my) if mx || my
    # Altessa: cambia solo co' cambia la riga o el ponte
    if ponte || gira_y != 0
      @tiles.each do |col|
        j = 0
        while j < rows
          coord = col[j]
          l = 0
          while l < 3
            tile = coord[l]
            refresh_tile_z(tile, nil, j, l, tile.tile_id) if tile.muia_vivo
            l += 1
          end
          j += 1
        end
      end
    end
    @need_refresh = false
    @autotiles.changed = false
  end

  #-----------------------------------------------------------------------------

  private

  def muia_sposta_tochi(mx, my)
    rows = @tiles_vertical_count
    i = 0
    cols = @tiles_horizontal_count
    while i < cols
      col = @tiles[i]
      x = (i * DISPLAY_TILE_WIDTH) - @pixel_offset_x
      j = 0
      while j < rows
        a, b, c = col[j]
        if my
          y = (j * DISPLAY_TILE_HEIGHT) - @pixel_offset_y
          a.y = y if a.muia_vivo
          b.y = y if b.muia_vivo
          c.y = y if c.muia_vivo
        end
        if mx
          a.x = x if a.muia_vivo
          b.x = x if b.muia_vivo
          c.x = x if c.muia_vivo
        end
        j += 1
      end
      i += 1
    end
  end

  # Tute le caselle, cole regole del metodo original
  def muia_rilegi_tuto(maps, geo, full, busi)
    maps.each_with_index do |map, k|
      q  = k * 6
      dx = geo[q]
      dy = geo[q + 1]
      y0 = geo[q + 3]
      x1 = geo[q + 4]
      y1 = geo[q + 5]
      next if y0 > y1
      data = map.data
      i = geo[q + 2]
      while i <= x1
        col = @tiles[i]
        j = y0
        while j <= y1
          coord = col[j]
          l = 0
          while l < 3
            tile = coord[l]
            tile_id = data[i + dx, j + dy, l]
            if full || tile.need_refresh || tile.tile_id != tile_id
              refresh_tile(tile, i, j, map, l, tile_id)
            end
            l += 1
          end
          j += 1
        end
        i += 1
      end
    end
    return if !busi
    @tiles.each_with_index do |col, i|
      col.each_with_index do |coord, j|
        muia_svoda(coord) if !muia_mapa_qua(geo, maps.length, i, j)
      end
    end
  end

  # Solo le caselle apena girade de l'altra parte del schermo
  def muia_rilegi_novi(maps, geo)
    n = maps.length
    @tiles.each_with_index do |col, i|
      col.each_with_index do |coord, j|
        next if !coord[0].need_refresh
        k = muia_mapa_qua(geo, n, i, j)
        if k
          map = maps[k]
          q = k * 6
          l = 0
          while l < 3
            refresh_tile(coord[l], i, j, map, l, map.data[i + geo[q], j + geo[q + 1], l])
            l += 1
          end
        else
          muia_svoda(coord)
        end
      end
    end
  end

  def muia_mapa_qua(geo, n, i, j)
    k = 0
    while k < n
      q = k * 6
      return k if i >= geo[q + 2] && i <= geo[q + 4] && j >= geo[q + 3] && j <= geo[q + 5]
      k += 1
    end
    return nil
  end

  def muia_svoda(coord)
    coord.each { |tile| tile.set_bitmap("", 0, false, false, 0, nil) }
  end

  # check_if_screen_moved, ma tien anca conto de quante caselle se ga girà
  def muia_sposta_schermo
    ret = false
    @muia_gira_x = 0
    @muia_gira_y = 0
    if @current_map_id != $game_map.map_id
      if MapFactoryHelper.hasConnections?(@current_map_id)
        offsets = $map_factory.getRelativePos(@current_map_id, 0, 0, $game_map.map_id, 0, 0)
        if offsets
          @tile_offset_x -= offsets[0]
          @tile_offset_y -= offsets[1]
        else
          ret = true
        end
      else
        ret = true
      end
      @current_map_id = $game_map.map_id
    end
    display_x = ($game_map.display_x.to_f / Game_Map::X_SUBPIXELS).round
    display_y = ($game_map.display_y.to_f / Game_Map::Y_SUBPIXELS).round
    new_x = display_x / SOURCE_TILE_WIDTH
    new_y = display_y / SOURCE_TILE_HEIGHT
    if new_x != @tile_offset_x
      gira = new_x - @tile_offset_x
      if gira.abs >= @tiles_horizontal_count
        @tiles.each { |col| muia_segna(col) }
      elsif gira > 0
        gira.times do
          c = @tiles.shift
          @tiles.push(c)
          muia_segna(c)
        end
      else
        (-gira).times do
          c = @tiles.pop
          @tiles.unshift(c)
          muia_segna(c)
        end
      end
      @muia_gira_x = gira
      @tile_offset_x = new_x
      @screen_moved = true
    end
    if new_y != @tile_offset_y
      gira = new_y - @tile_offset_y
      if gira.abs >= @tiles_vertical_count
        @tiles.each { |col| muia_segna(col) }
      else
        @tiles.each do |col|
          if gira > 0
            gira.times do
              c = col.shift
              col.push(c)
              c.each { |tile| tile.need_refresh = true }
            end
          else
            (-gira).times do
              c = col.pop
              col.unshift(c)
              c.each { |tile| tile.need_refresh = true }
            end
          end
        end
      end
      @muia_gira_y = gira
      @tile_offset_y = new_y
      @screen_moved = true
      @screen_moved_vertically = true
    end
    new_x = display_x % SOURCE_TILE_WIDTH
    new_y = display_y % SOURCE_TILE_HEIGHT
    if new_x != @pixel_offset_x
      @screen_moved = true
      @pixel_offset_x = new_x
    end
    if new_y != @pixel_offset_y
      @screen_moved = true
      @screen_moved_vertically = true
      @pixel_offset_y = new_y
    end
    return ret
  end

  def muia_segna(col)
    col.each { |coord| coord.each { |tile| tile.need_refresh = true } }
  end
end

#===============================================================================
# Tinta giorno/note: durante el disegno dela mapa la xe la stessa par tuti
#===============================================================================
class Scene_Map
  alias muia_svelto_updateSpritesets updateSpritesets unless method_defined?(:muia_svelto_updateSpritesets)
  def updateSpritesets(*args)
    MuiaSvelto.tinta = false
    muia_svelto_updateSpritesets(*args)
  ensure
    MuiaSvelto.tinta = nil
  end
end

alias muia_svelto_pbDayNightTint pbDayNightTint unless defined?(muia_svelto_pbDayNightTint)
def pbDayNightTint(object)
  t = MuiaSvelto.tinta
  return muia_svelto_pbDayNightTint(object) if t.nil?
  if !t
    return if !$scene.is_a?(Scene_Map)
    if Settings::TIME_SHADING && $game_map.metadata&.outdoor_map
      tone = PBDayNight.getTone
      t = [tone.red, tone.green, tone.blue, tone.gray]
    else
      t = [0, 0, 0, 0]
    end
    MuiaSvelto.tinta = t
  end
  object.tone.set(t[0], t[1], t[2], t[3])
end

#===============================================================================
# Personagi e figure
#===============================================================================
class Sprite_Character
  MUIA_ORLO = 64   # pixel fora del schermo (el toco lontan do caselle)

  alias muia_svelto_update update unless method_defined?(:muia_svelto_update)
  def update
    if MuiaSvelto.personagi && @charbitmap && muia_fora_schermo?
      # La prima volta el se sposta fora, dopo no servi più tocarlo
      return if @muia_fora
      muia_svelto_update
      @muia_fora = true
      return
    end
    @muia_fora = false
    muia_svelto_update
  end

  private

  # Solo eventi normali: chi ga riflesso, surf, ombre, nome o animazion resta come prima
  def muia_fora_schermo?
    c = @character
    return false if !c.is_a?(Game_Event) || @reflection || @surfbase || @vms_nametag
    return false if @ombrelist && !@ombrelist.empty?
    return false if c.animation_id != 0 || !@animations.empty? || !@loopAnimations.empty?
    return false if @tile_id != c.tile_id || @character_name != c.character_name ||
                    @character_hue != c.character_hue
    x = c.screen_x
    w = @cw / 2
    return true if x + w < -MUIA_ORLO || x - w > Graphics.width + MUIA_ORLO
    y = c.screen_y
    return y < -MUIA_ORLO || y - @ch > Graphics.height + MUIA_ORLO
  end
end

class Sprite_Picture
  alias muia_svelto_update update unless method_defined?(:muia_svelto_update)
  def update
    return if !@sprite && @picture_name == "" && @picture.name == ""
    muia_svelto_update
  end
end
