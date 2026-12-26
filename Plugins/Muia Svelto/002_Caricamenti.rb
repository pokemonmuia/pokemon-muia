#===============================================================================
# Muia Svelto - 002 Caricamenti
#
# Cambiar mapa sul browser costava mezo secondo e passa, e quasi tuto iera roba
# rifata uguale ogni volta:
#   - el tileset e i autotile (i xe sempre quei) vigniva butadi via e rileti;
#   - i disegni dei personaggi, idem;
#   - la finestra col nome del posto la se disegnava più volte;
#   - el file dela mapa el vigniva leto do volte de fila.
# Qua se tien da parte quel che se ga za pronto, con un teto de memoria. L'aspeto
# e el comportamento no cambia. Gnente de quel che xe qua finissi nei salvataggi.
#===============================================================================
module MuiaSvelto
  # Teto de roba tignuda pronta ma NON in uso (byte). El tileset de fora xe 24 MB,
  # coi sui autotile 33: soto sta cifra no convien andar.
  DEPOSITO_MASSIMO    = 48 * 1024 * 1024
  # Teto dei disegni dei personaggi (byte)
  PERSONAGGI_MASSIMO  = 12 * 1024 * 1024
  CARTELA_PERSONAGGI  = "Graphics/Characters/"

  #-----------------------------------------------------------------------------
  # Deposito: tileset e autotile za pronti che nissun sta doprando.
  # Chi li ciol li cava de qua; chi li mola li rimeti. El più vecio va via prima.
  #-----------------------------------------------------------------------------
  module Deposito
    @robe = {}
    @peso = 0

    module_function

    def peso; return @peso; end

    def ga?(ciave)
      roba = @robe[ciave]
      return !roba.nil? && !roba[0].disposed?
    end

    def cava(ciave)
      roba = @robe.delete(ciave)
      return nil if !roba
      @peso -= roba[2]
      return nil if roba[0].disposed?
      return roba
    end

    def meti(ciave, bitmap, piegado)
      return if bitmap.nil? || bitmap.disposed?
      vecia = cava(ciave)
      vecia[0].dispose if vecia && !vecia[0].equal?(bitmap)
      byte = bitmap.width * bitmap.height * 4
      @robe[ciave] = [bitmap, piegado, byte]
      @peso += byte
      while @peso > DEPOSITO_MASSIMO && @robe.length > 0
        fora = @robe.shift[1]
        @peso -= fora[2]
        fora[0].dispose if !fora[0].disposed?
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Personaggi: el deposito tien un riferimento per conto suo, cussì el disegno
  # no vien butà co i sprite dela mapa vecia sparissi.
  #-----------------------------------------------------------------------------
  module Personaggi
    @robe = {}
    @peso = 0

    module_function

    def peso; return @peso; end

    def dopra(ciave, bitmap)
      roba = @robe[ciave]
      if roba && roba[0].equal?(bitmap)
        @robe[ciave] = @robe.delete(ciave)   # el più fresco va in fondo
        return
      end
      mola(ciave) if roba
      bitmap.addRef
      byte = bitmap.width * bitmap.height * 4
      @robe[ciave] = [bitmap, byte]
      @peso += byte
      mola(@robe.first[0]) while @peso > PERSONAGGI_MASSIMO && @robe.length > 1
    end

    def mola(ciave)
      roba = @robe.delete(ciave)
      return if !roba
      @peso -= roba[1]
      roba[0].dispose if !roba[0].disposed?
    end

    # Dopo che la cache dei disegni xe stada svodada
    def rimeti
      @robe.delete_if do |_ciave, roba|
        next false if !roba[0].disposed?
        @peso -= roba[1]
        next true
      end
      @robe.each { |ciave, roba| RPG::Cache.setKey(ciave, roba[0]) }
    end
  end

  #-----------------------------------------------------------------------------
  # File dele mape leti in anticipo. Ogni copia la se dopra UNA volta sola: chi
  # carica la mapa pol zontar eventi e cambiarla, quindi no la va mai spartida.
  #-----------------------------------------------------------------------------
  module Mape
    MASSIMO = 10
    @pronte = {}

    module_function

    def nome(id); return sprintf("Data/Map%03d.rxdata", id); end
    def ga?(id);  return @pronte.has_key?(nome(id)); end

    def prepara(id)
      file = nome(id)
      return @pronte[file] if @pronte[file]
      @pronte.shift if @pronte.length >= MASSIMO
      return @pronte[file] = load_data(file)
    end

    def cava(file)
      return nil if @pronte.empty?
      return @pronte.delete(file)
    end
  end
end

module MuiaSvelto
  # Ogni quanti cambi de mapa se fa la pulizia grossa dela memoria
  PULIZIA_OGNI = 6
  @cambi = 0
  @in_cambio = false

  module_function

  def in_cambio=(si); @in_cambio = si; end

  def salta_pulizia?
    return false if !@in_cambio
    @cambi += 1
    return @cambi % PULIZIA_OGNI != 0
  end

  # Quadratin (o più) cavà dal tileset za in memoria; nil se no se pol
  def toco_de_tileset(filename, tile_id, hue, width, height)
    return nil if !$scene.is_a?(Scene_Map)
    render = $scene.map_renderer
    return nil if !render || render.disposed?
    tileset = render.tilesets[filename]
    return nil if !tileset || tileset.disposed?
    x = ((tile_id - 384) % 8) * 32
    y = (((tile_id - 384) / 8) - height + 1) * 32
    return nil if y < 0 || x + (32 * width) > 256
    if render.tilesets.piegado?(filename)
      col = y / tileset.height
      return nil if (y + (32 * height) - 1) / tileset.height != col
      x += col * 256
      y -= col * tileset.height
    end
    return nil if y + (32 * height) > tileset.height
    ret = BitmapWrapper.new(32 * width, 32 * height)
    ret.blt(0, 0, tileset, Rect.new(x, y, 32 * width, 32 * height))
    ret.hue_change(hue) if hue != 0
    return ret
  end
end

#===============================================================================
# Tileset e autotile
#===============================================================================
class TilemapRenderer
  class TilesetBitmaps
    alias muia_sv_add add unless method_defined?(:muia_sv_add)

    def muia_sv_ciave(filename); return [:tileset, filename]; end
    def piegado?(filename);      return @bitmap_wraps[filename];  end

    def add(filename)
      return if nil_or_empty?(filename)
      return muia_sv_add(filename) if @bitmaps[filename]
      roba = MuiaSvelto::Deposito.cava(muia_sv_ciave(filename))
      return muia_sv_add(filename) if !roba
      self[filename] = roba[0]
      @bitmap_wraps[filename] = roba[1]
      @load_counts[filename] = 1
    end

    # Uguale a quel de prima, ma inveze de butar via se meti in deposito
    def remove(filename)
      return if nil_or_empty?(filename) || !@bitmaps[filename]
      if @load_counts[filename] > 1
        @load_counts[filename] -= 1
        return
      end
      MuiaSvelto::Deposito.meti(muia_sv_ciave(filename), @bitmaps[filename], @bitmap_wraps[filename])
      @bitmaps.delete(filename)
      @bitmap_wraps.delete(filename)
      @load_counts.delete(filename)
    end
  end

  class AutotileBitmaps < TilesetBitmaps
    alias muia_sv_add_autotile add unless method_defined?(:muia_sv_add_autotile)

    def muia_sv_ciave(filename); return [:autotile, filename]; end

    def add(filename)
      return if nil_or_empty?(filename)
      return muia_sv_add_autotile(filename) if @bitmaps[filename]
      roba = MuiaSvelto::Deposito.cava(muia_sv_ciave(filename))
      return muia_sv_add_autotile(filename) if !roba
      duration = AUTOTILE_FRAME_DURATION
      duration = $~[1].to_i if filename[/\[\s*(\d+?)\s*\]\s*$/]
      @frame_durations[filename] = duration.to_f / 20
      self[filename] = roba[0]
      @bitmap_wraps[filename] = roba[1]
      @load_counts[filename] = 1
    end
  end
end

#===============================================================================
# Disegni dei personaggi
#===============================================================================
module RPG
  module Cache
    class << self
      alias muia_sv_load_bitmap load_bitmap unless method_defined?(:muia_sv_load_bitmap)
      alias muia_sv_clear clear unless method_defined?(:muia_sv_clear)
      alias muia_sv_tileEx tileEx unless method_defined?(:muia_sv_tileEx)

      def load_bitmap(folder_name, filename, hue = 0)
        ret = muia_sv_load_bitmap(folder_name, filename, hue)
        if filename != "" && folder_name.start_with?(MuiaSvelto::CARTELA_PERSONAGGI)
          path = folder_name + filename
          MuiaSvelto::Personaggi.dopra((hue == 0) ? path : [path, hue], ret)
        end
        return ret
      end

      # Eventi disegnai co un toco de tileset: prima per un quadratin 32x32 se
      # rilegeva tuto el tileset (50 ms). Se la mapa lo ga za, se copia de là.
      def tileEx(filename, tile_id, hue, width = 1, height = 1, &block)
        key = [filename, tile_id, hue, width, height]
        ret = fromCache(key)
        if ret
          ret.addRef
        else
          ret = MuiaSvelto.toco_de_tileset(filename, tile_id, hue, width, height)
          if ret
            setKey(key, ret)
          else
            ret = muia_sv_tileEx(filename, tile_id, hue, width, height, &block)
          end
        end
        MuiaSvelto::Personaggi.dopra(key, ret)
        return ret
      end

      # GC.start (drento el clear del motor) costa sui 60 ms: ai cambi de mapa
      # se lo fa solo ogni tanto, che tanto i disegni grandi li molemo noi.
      def clear
        if MuiaSvelto.salta_pulizia?
          @cache = {}
        else
          muia_sv_clear
        end
        MuiaSvelto::Personaggi.rimeti
      end
    end
  end
end

#===============================================================================
# File dele mape: quel leto per le musiche (autofade) xe lo stesso che un atimo
# dopo ghe servi ala mapa, quindi no se lo rilegi.
#===============================================================================
class Scene_Map
  alias muia_sv_autofade autofade unless method_defined?(:muia_sv_autofade)

  def autofade(mapid)
    MuiaSvelto::Mape.prepara(mapid) if $game_map.map_id != mapid
    @muia_sv_legi = true
    muia_sv_autofade(mapid)
  ensure
    @muia_sv_legi = false
  end

  def load_data(file)
    if @muia_sv_legi
      pronta = MuiaSvelto::Mape.vardi(file)
      return pronta if pronta
    end
    return super
  end
  private :load_data
end

class Game_Map
  def load_data(file)
    return MuiaSvelto::Mape.cava(file) || super
  end
  private :load_data
end

module MuiaSvelto
  module Mape
    module_function

    # Solo per leger (musiche): la copia resta pronta per la mapa
    def vardi(file); return @pronte[file]; end
  end
end

#===============================================================================
# Finestra col nome del posto. Window_AdvancedTextPokemon.new la xe za dela
# misura giusta (el fa lu' resizeToFit); rifarlo voleva dir ridisegnar tuto.
# E quele dele mape vizine le vien fate prima, sconte, e doprade una volta sola.
#===============================================================================
module MuiaSvelto
  module Nomi
    MASSIMO = 10
    @pronte = {}

    module_function

    # Se el zogador cambia cornise, la finestra vecia no val più
    def ciave(nome)
      return [nome, MessageConfig.pbGetSystemFrame, MessageConfig.pbGetTextSpeed]
    end

    def ga?(nome)
      w = @pronte[ciave(nome)]
      return !w.nil? && !w.disposed?
    end

    def prepara(nome)
      return if ga?(nome)
      w = Window_AdvancedTextPokemon.new(nome)
      w.visible = false
      w.y = -w.height
      @pronte[ciave(nome)] = w
      return if @pronte.length <= MASSIMO
      vecia = @pronte.shift[1]
      vecia.dispose if !vecia.disposed?
    end

    def cava(nome)
      w = @pronte.delete(ciave(nome))
      return Window_AdvancedTextPokemon.new(nome) if !w || w.disposed?
      w.visible = true
      return w
    end
  end
end

class LocationWindow
  def initialize(name)
    @window = MuiaSvelto::Nomi.cava(name)
    @window.x        = 0
    @window.y        = -@window.height
    @window.viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @window.viewport.z = 99999
    @currentmap = $game_map.map_id
    @timer_start = System.uptime
  end
end

#===============================================================================
# Misure dele mape: nel browser ghe xe un file con tute (web/gioca/misure_mape.rb)
#===============================================================================
module MapFactoryHelper
  class << self
    alias muia_sv_getMapDims getMapDims unless method_defined?(:muia_sv_getMapDims)

    def getMapDims(id)
      if @muia_sv_misure.nil?
        file = "Data/MisureMape_web.dat"
        @muia_sv_misure = (pbRgssExists?(file) && load_data(file)) || {}
      end
      return @muia_sv_misure[id] || muia_sv_getMapDims(id)
    end
  end
end

#===============================================================================
# Scaldar: quel che servirà tra poco se lo prepara un toco par fotograma, dopo
# che la mapa xe comparsa, inveze che tuto insieme quando el zogador ghe riva.
#===============================================================================
module MuiaSvelto
  module Caldo
    # Apena partì el zogo, par sti fotogrami (soto la bara) se lavora sempre
    FRESCO        = 60
    # De fermo, una roba ogni tanti fotogrami
    OGNI_FERMO    = 3
    # Se el zogador camina, una roba sola ogni tanti fotogrami
    OGNI_CAMINANDO = 8
    # Apena passai de mapa no se taca subito: quel fotograma xe za caricà
    RIPOSO        = 12
    # A quante caselle dal confin se prepara la finestra col nome
    PASSI_PRIMA   = 5
    # Tileset che se incontra zogando (i autotile vien da soli)
    TILESET = ["Outside_V11", "Interior general", "Gyms interior"]

    @pesanti = nil    # tileset e autotile, solo de fermo o soto la bara
    @lizere  = []     # file dele mape e personaggi
    @viste   = {}
    @mapa    = nil
    @fresco  = 0
    @conta   = 0
    @riposo  = 0

    module_function

    def fresco!
      @fresco = FRESCO if @pesanti.nil? || !@pesanti.empty?
    end

    # Mapa nova: varda cossa podessi servir de qua
    def mapa_nova
      @viste.clear
      @lizere = []
      MapFactoryHelper.eachConnectionForMap(@mapa) do |conn|
        @lizere.push([:nome, (conn[0] == @mapa) ? conn[3] : conn[0]])
      end
      $map_factory.maps.each { |m| @lizere.push([:eventi, m.map_id]) }
      MapFactoryHelper.eachConnectionForMap(@mapa) do |conn|
        id = (conn[0] == @mapa) ? conn[3] : conn[0]
        @lizere.push([:mapa, id]) if !$map_factory.hasMap?(id)
      end
      $game_map.events.each_value do |ev|
        porte(ev).each { |id| @lizere.push([:mapa, id]) if !$map_factory.hasMap?(id) }
      end
      @lizere.uniq!
      return if @pesanti
      @pesanti = []
      TILESET.each do |nome|
        dati = $data_tilesets.find { |t| t && t.tileset_name == nome }
        next if !dati
        @pesanti.push([:tilesets, nome])
        dati.autotile_names.each { |a| @pesanti.push([:autotiles, a]) if !nil_or_empty?(a) }
      end
      @pesanti.uniq!
    end

    def pagine(ev)
      dati = ev.instance_variable_get(:@event)
      return (dati && dati.pages) || []
    end

    # Mape dove che porta i "Teletrasporto" de un evento
    def porte(ev)
      ret = []
      pagine(ev).each do |pag|
        (pag.list || []).each do |com|
          ret.push(com.parameters[1]) if com.code == 201 && com.parameters[0] == 0
        end
      end
      return ret
    end

    def personaggi(eventi_rpg)
      eventi_rpg.each do |ev|
        next if !ev
        ev.pages.each do |pag|
          nome = pag.graphic.character_name
          next if nil_or_empty?(nome) || pag.graphic.tile_id >= 384
          @lizere.push([:personaggio, nome, pag.graphic.character_hue])
        end
      end
    end

    def fotograma
      return if !$game_map || !$map_factory || !$scene.is_a?(Scene_Map)
      if @mapa != $game_map.map_id
        @mapa = $game_map.map_id
        @riposo = (@fresco > 0) ? 1 : RIPOSO
        return
      end
      if @riposo > 0
        @riposo -= 1
        mapa_nova if @riposo == 0
        return
      end
      @conta += 1
      if @fresco > 0
        @fresco -= 1
      elsif $game_player.moving?
        return if @conta % OGNI_CAMINANDO != 0
        return if nome_in_vista
        return un_lizer(true)
      elsif $game_temp.in_battle || $game_temp.in_menu || $game_temp.message_window_showing ||
            Input.dir4 != 0 || @conta % OGNI_FERMO != 0
        return
      end
      # Prima i tileset, che i pesa: se fa intanto che la bara xe ancora su
      return un_lizer if @pesanti.empty? || !un_pesante
    end

    # false se no iera gnente de far
    def un_pesante
      while (roba = @pesanti.shift)
        campo, nome = roba
        render = $scene.map_renderer
        next if render.send(campo)[nome]
        ciave = [(campo == :tilesets) ? :tileset : :autotile, nome]
        next if Deposito.ga?(ciave)
        provisorio = ((campo == :tilesets) ? TilemapRenderer::TilesetBitmaps : TilemapRenderer::AutotileBitmaps).new
        provisorio.add(nome)
        provisorio.remove(nome)   # el finissi in deposito
        return true
      end
      return false
    rescue StandardError
      return true
    end

    # Se el zogador sta par passar in n'altra mapa, se prepara la sua finestra
    def nome_in_vista
      x = $game_player.x
      y = $game_player.y
      case $game_player.direction
      when 2 then y += PASSI_PRIMA
      when 4 then x -= PASSI_PRIMA
      when 6 then x += PASSI_PRIMA
      when 8 then y -= PASSI_PRIMA
      end
      return false if $game_map.valid?(x, y)
      $map_factory.maps.each do |m|
        next if m.map_id == @mapa
        dx, dy = $map_factory.getRelativePos(@mapa, 0, 0, m.map_id, 0, 0)
        next if !m.valid?(x - dx, y - dy) || !m.metadata&.announce_location
        next if Nomi.ga?(m.name)
        Nomi.prepara(m.name)
        return true
      end
      return false
    rescue StandardError
      return false
    end

    # In movimento le finestre coi nomi no se le fa: le xe pesantote
    def un_lizer(in_moto = false)
      i = in_moto ? @lizere.index { |r| r[0] != :nome } : 0
      while i && (roba = @lizere.delete_at(i))
        next if @viste[roba]
        @viste[roba] = true
        case roba[0]
        when :nome
          next if !GameData::MapMetadata.try_get(roba[1])&.announce_location
          nome = pbGetMapNameFromId(roba[1])
          next if Nomi.ga?(nome)
          Nomi.prepara(nome)
          return
        when :eventi
          m = $map_factory.maps.find { |x| x.map_id == roba[1] }
          personaggi(m.events.values.map { |e| e.instance_variable_get(:@event) }) if m
        when :mapa
          next if Mape.ga?(roba[1]) || $map_factory.hasMap?(roba[1])
          personaggi(Mape.prepara(roba[1]).events.values)
          return
        when :personaggio
          path = CARTELA_PERSONAGGI + roba[1]
          next if RPG::Cache.fromCache((roba[2] == 0) ? path : [path, roba[2]])
          AnimatedBitmap.new(path, roba[2]).dispose
          return
        end
      end
    rescue StandardError
      return   # xe solo un anticipo: se va mal, se carica dopo come sempre
    end
  end
end

# Quando entra una mapa colegada, in quel fotograma se la carica e in quel dopo
# se fa i sui sprite (la xe ancora fora del schermo)
class Scene_Map
  alias muia_sv_car_updateSpritesets updateSpritesets unless method_defined?(:muia_sv_car_updateSpritesets)

  def updateSpritesets(refresh = false)
    ultima = $map_factory.maps.last
    if refresh || !@spritesets || @spritesets.empty? || !ultima || ultima.equal?($game_map) ||
       @spritesets[ultima.map_id] || @muia_sv_rimandada.equal?(ultima)
      @muia_sv_rimandada = nil
      return muia_sv_car_updateSpritesets(refresh)
    end
    @muia_sv_rimandada = ultima
    begin
      $map_factory.maps.pop
      muia_sv_car_updateSpritesets(refresh)
    ensure
      $map_factory.maps.push(ultima)
    end
  end
end

class Scene_Map
  alias muia_sv_car_transfer_player transfer_player unless method_defined?(:muia_sv_car_transfer_player)
  alias muia_sv_car_createSpritesets createSpritesets unless method_defined?(:muia_sv_car_createSpritesets)
  alias muia_sv_car_update update unless method_defined?(:muia_sv_car_update)

  def transfer_player(*args)
    MuiaSvelto.in_cambio = true
    muia_sv_car_transfer_player(*args)
  ensure
    MuiaSvelto.in_cambio = false
  end

  def createSpritesets(*args)
    MuiaSvelto::Caldo.fresco!
    muia_sv_car_createSpritesets(*args)
  end

  def update(*args)
    muia_sv_car_update(*args)
    MuiaSvelto::Caldo.fotograma
  end
end

#===============================================================================
# Corendo pol entrar in vista do o tre mape colegade nel stesso passo: ognuna
# costa, quindi se ne carica una par passo. Se le carica 6 caselle prima che le
# se vedi; se una xe za a men de 3 caselle, no se speta.
#===============================================================================
module MapFactoryHelper
  class << self
    alias muia_sv_mapInRangeById? mapInRangeById? unless method_defined?(:muia_sv_mapInRangeById?)
    attr_accessor :muia_sv_una_ala_volta

    def mapInRangeById?(id, dispx, dispy)
      return false if !muia_sv_mapInRangeById?(id, dispx, dispy)
      return true if muia_sv_una_ala_volta.nil?
      if muia_sv_una_ala_volta > 0 && !muia_sv_vizin?(id, dispx, dispy)
        return false
      end
      self.muia_sv_una_ala_volta += 1
      return true
    end

    def muia_sv_vizin?(id, dispx, dispy)
      range = 3
      dims = getMapDims(id)
      return dispx < (dims[0] + range) * Game_Map::REAL_RES_X &&
             dispy < (dims[1] + range) * Game_Map::REAL_RES_Y &&
             dispx > -(Graphics.width + (range * Game_Map::TILE_WIDTH)) * Game_Map::X_SUBPIXELS &&
             dispy > -(Graphics.height + (range * Game_Map::TILE_HEIGHT)) * Game_Map::Y_SUBPIXELS
    end
  end
end

class PokemonMapFactory
  alias muia_sv_updateMapsInternal updateMapsInternal unless method_defined?(:muia_sv_updateMapsInternal)

  def updateMapsInternal
    MapFactoryHelper.muia_sv_una_ala_volta = 0
    muia_sv_updateMapsInternal
  ensure
    MapFactoryHelper.muia_sv_una_ala_volta = nil
  end
end
