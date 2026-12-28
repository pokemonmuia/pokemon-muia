#===============================================================================
# Muia - Volo libero (VERSIONE DE PROVA, ramo "prova-volo")
#
# "Volo" nel menu tondo: el zogador monta in groppa a un Pokémon dela squadra
# che conossi la mossa Volo (el primo, se no xe KO) e el svola sopra la mapa:
#   - se passa sora tuto (muri, alberi, acqua, case), anca tra le mape tacade;
#   - nissun Pokémon selvadego, nissun alenador che te vedi, nissun evento;
#   - se vedi un uceleto nero (uguale par tuti), ombra par tera, el sbati le ale e el va su e zo pianin;
#   - Indrio tegnù = più svelto;
#   - Conferma o Menu = atera, ma solo su una casela dove se pol caminar.
# Se decola solo fora (mape "Outdoor"), no in acqua e senza Pokémon che te
# segue. Gnente vien salvà: se el zogo vien salvà o caricà in svolo, se atera.
#===============================================================================
module MuiaVolo
  ALTEZZA   = 34    # pixel sora la tera in svolo
  VELOCE    = 5     # come la bici
  VELOCISSIMO = 6   # con Indrio tegnù
  TEMPO_SU  = 0.45  # secondi par andar su o vignir zo

  @svolo = nil      # nil = a tera; se no { pkmn:, altezza:, meta: }

  def self.in_volo?
    return !@svolo.nil?
  end

  def self.stato
    return @svolo
  end

  def self.puo_svolar?(pkmn)
    return false if pkmn.nil? || pkmn.egg? || pkmn.fainted?
    # Man (6 dic): solo chi conossi davero Volo, no basta esser Volante
    return pkmn.hasMove?(:FLY)
  rescue StandardError
    return false
  end

  # El primo dela squadra che pol svolar (quel che se vedi nel menu)
  def self.svolador
    return nil if !$player
    return $player.party.find { |p| puo_svolar?(p) }
  end

  # nil se se pol decolar, se no el perché
  def self.motivo_no
    return _INTL("Te servi in squadra un Pokémon in forma che conossi Volo.") if svolador.nil?
    meta = $game_map.metadata rescue nil
    return _INTL("Qua dentro no se pol svolar!") if !meta || !meta.outdoor_map
    return _INTL("No se pol svolar dal'acqua!") if $PokemonGlobal.surfing || $PokemonGlobal.diving
    if $game_player.respond_to?(:has_follower?) && $game_player.has_follower?
      return _INTL("No se pol svolar con qualchedun che te vien drio.")
    end
    return nil
  rescue StandardError
    return _INTL("Adesso no se pol svolar.")
  end

  def self.decolla
    motivo = motivo_no
    if motivo
      pbMessage(motivo)
      return false
    end
    pkmn = svolador
    pbDismountBike if $PokemonGlobal.bicycle
    @svolo = { pkmn: pkmn, altezza: 0.0, meta: ALTEZZA.to_f }
    $game_player.instance_variable_set(:@muia_volo, true)
    $game_player.through = true
    $game_player.transparent = true
    $game_player.straighten
    pbSEPlay("Fly") rescue nil
    pkmn.play_cry rescue nil
    aspetta_altezza
    return true
  end

  # Mape de chiusura ai bordi (piante, scoi, coni): se le vedi, ma no se ghe va
  BORDI = (182..193)

  # Casela sotto el zogador dove se pol caminar?
  def self.puo_aterar?
    x = $game_player.x
    y = $game_player.y
    mapa = $game_map
    return false if !mapa.valid?(x, y)
    return false if BORDI.include?(mapa.map_id)
    return false if defined?(MuiaMar) && MuiaMar.serada?(mapa.map_id)
    tag = $game_player.pbTerrainTag
    return false if tag.can_surf || tag.waterfall || tag.waterfall_crest || tag.ledge
    # un evento con grafica (persona, ogeto, albero) sula casela
    mapa.events.each_value do |ev|
      next if !ev.at_coordinate?(x, y) || ev.through
      return false if ev.character_name != "" || ev.tile_id > 0
    end
    $game_player.through = false
    ok = [2, 4, 6, 8].any? { |d| mapa.passable?(x, y, d, $game_player) }
    $game_player.through = true
    return ok
  rescue StandardError
    $game_player.through = true if in_volo?
    return false
  end

  def self.atera
    return if !in_volo?
    if !puo_aterar?
      pbSEPlay("Player bump") rescue nil
      if defined?(MuiaMar) && MuiaMar.serada?($game_map.map_id)
        pbMessage(_INTL("Su 'sta isola no se pol ancora aterar! Prima te ga de vinzer i altri bolli."))
      else
        pbMessage(_INTL("Qua no se pol aterar! Cerca un posto dove se pol caminar."))
      end
      return false
    end
    @svolo[:meta] = 0.0
    aspetta_altezza
    fine_volo
    pbSEPlay("Player jump") rescue nil
    return true
  end

  # Senza animazion (cambio mapa con un evento, salvataggio...)
  def self.fine_volo
    @svolo = nil
    return if !$game_player
    $game_player.instance_variable_set(:@muia_volo, false)
    $game_player.through = false
    $game_player.transparent = false
    $game_player.refresh_charset rescue nil
    pbUpdateVehicle rescue nil
  end

  def self.aspetta_altezza
    t0 = System.uptime
    loop do
      Graphics.update
      Input.update
      pbUpdateSceneMap
      break if (@svolo[:altezza] - @svolo[:meta]).abs < 0.5
      break if System.uptime - t0 > TEMPO_SU * 3
    end
    @svolo[:altezza] = @svolo[:meta]
  end

  # Ogni fotograma (dal'aggiornamento dela mapa)
  def self.aggiorna(dt)
    # salvataggio vecio caricà a metà svolo: se torna a tera
    if !in_volo? && $game_player && $game_player.instance_variable_get(:@muia_volo)
      fine_volo
      return
    end
    return if !in_volo?
    passo = ALTEZZA * dt / TEMPO_SU
    a = @svolo[:altezza]
    m = @svolo[:meta]
    @svolo[:altezza] = (a < m) ? [a + passo, m].min : [a - passo, m].max
  end
end

#===============================================================================
# El zogador in svolo
#===============================================================================
class Game_Player
  alias muia_volo_set_movement_type set_movement_type unless method_defined?(:muia_volo_set_movement_type)
  alias muia_volo_move_generic move_generic unless method_defined?(:muia_volo_move_generic)
  alias muia_volo_update_event_triggering update_event_triggering unless method_defined?(:muia_volo_update_event_triggering)
  alias muia_volo_check_event_trigger_there check_event_trigger_there unless method_defined?(:muia_volo_check_event_trigger_there)
  alias muia_volo_check_event_trigger_here check_event_trigger_here unless method_defined?(:muia_volo_check_event_trigger_here)

  def set_movement_type(type)
    if MuiaVolo.in_volo?
      if !@move_route_forcing
        self.move_speed = Input.press?(Input::BACK) ? MuiaVolo::VELOCISSIMO : MuiaVolo::VELOCE
      end
      return
    end
    muia_volo_set_movement_type(type)
  end

  # In svolo: gnente salti, cascate, surf o urti; solo un passo avanti
  def move_generic(dir, turn_enabled = true)
    return muia_volo_move_generic(dir, turn_enabled) if !MuiaVolo.in_volo?
    turn_generic(dir, true) if turn_enabled
    return if !can_move_in_direction?(dir)
    x_offset = (dir == 4) ? -1 : (dir == 6) ? 1 : 0
    y_offset = (dir == 8) ? -1 : (dir == 2) ? 1 : 0
    @move_initial_x = @x
    @move_initial_y = @y
    @x += x_offset
    @y += y_offset
    @move_timer = 0.0
    @stop_count = 0
  end

  def update_event_triggering
    return if MuiaVolo.in_volo?
    muia_volo_update_event_triggering
  end

  def check_event_trigger_there(triggers)
    return false if MuiaVolo.in_volo?
    return muia_volo_check_event_trigger_there(triggers)
  end

  def check_event_trigger_here(triggers)
    return false if MuiaVolo.in_volo?
    return muia_volo_check_event_trigger_here(triggers)
  end
end

# Eventi "tocà dal'evento" sula casela del zogador: no in svolo
class Game_Event
  alias muia_volo_check_event_trigger_auto check_event_trigger_auto unless method_defined?(:muia_volo_check_event_trigger_auto)

  def check_event_trigger_auto
    return if @trigger == 2 && MuiaVolo.in_volo?
    muia_volo_check_event_trigger_auto
  end
end

# Nissun selvadego in svolo (anca girandose sul posto)
alias muia_volo_pbBattleOnStepTaken pbBattleOnStepTaken
def pbBattleOnStepTaken(repel_active)
  return if MuiaVolo.in_volo?
  muia_volo_pbBattleOnStepTaken(repel_active)
end

#===============================================================================
# Mapa: in svolo Conferma o Menu = atera; un evento che cambia mapa = a tera
#===============================================================================
class Scene_Map
  alias muia_volo_update update unless method_defined?(:muia_volo_update)
  alias muia_volo_transfer_player transfer_player unless method_defined?(:muia_volo_transfer_player)

  def update
    return muia_volo_update if !MuiaVolo.in_volo?
    loop do
      pbMapInterpreter.update
      $game_player.update
      updateMaps
      $game_system.update
      $game_screen.update
      break if !$game_temp.player_transferring
      transfer_player(false)
      break if $game_temp.transition_processing
    end
    updateSpritesets
    if $game_temp.title_screen_calling
      MuiaVolo.fine_volo
      SaveData.mark_values_as_unloaded
      $scene = pbCallTitle
      return
    end
    if $game_temp.transition_processing
      $game_temp.transition_processing = false
      if $game_temp.transition_name == ""
        Graphics.transition
      else
        Graphics.transition(40, "Graphics/Transitions/" + $game_temp.transition_name)
      end
    end
    return if $game_temp.message_window_showing
    return if pbMapInterpreterRunning? || $game_player.moving?
    $game_temp.menu_calling = false
    $game_temp.interact_calling = false
    $game_temp.ready_menu_calling = false
    if Input.trigger?(Input::USE) || Input.trigger?(Input::ACTION)
      MuiaVolo.atera
    end
  end

  def transfer_player(*args)
    MuiaVolo.fine_volo if MuiaVolo.in_volo?
    muia_volo_transfer_player(*args)
  end
end

# Salvar in svolo no: prima se atera (el salvataggio resta giusto)
module SaveData
  class << self
    alias muia_volo_save_to_file save_to_file unless method_defined?(:muia_volo_save_to_file)

    def save_to_file(*args)
      if MuiaVolo.in_volo?
        MuiaVolo.fine_volo
      end
      muia_volo_save_to_file(*args)
    end
  end
end

#===============================================================================
# Grafica: Pokémon col zogador in groppa, e l'ombra par tera
#===============================================================================
module MuiaVolo
  class Sprites
    def initialize(viewport)
      @viewport = viewport
      @ombra = Sprite.new(viewport)
      @ombra.bitmap = Bitmap.new(40, 14)
      disegna_ombra(@ombra.bitmap)
      @ombra.ox = 20
      @ombra.oy = 7
      @ombra.visible = false
      @cavalier = Sprite.new(viewport)
      @cavalier.visible = false
      @chiave = nil
      @ultimo = System.uptime
    end

    def disegna_ombra(bmp)
      c = Color.new(0, 0, 0, 90)
      # elisse fata a righe
      7.times do |r|
        dy = (r - 3).abs
        largo = (40 * Math.sqrt(1 - (dy / 4.0) ** 2)).round
        bmp.fill_rect((40 - largo) / 2, r * 2, largo, 2, c)
      end
    end

    def dispose
      @ucelo&.dispose
      @zogador&.dispose
      @ombra.bitmap&.dispose
      @ombra.dispose
      @cavalier.bitmap&.dispose
      @cavalier.dispose
    end

    def disposed?
      return @ombra.disposed?
    end

    # Uceleto nero (uguale par tuti i Pokémon, Man 6 dic) + zogador sentà
    # Graphics/Characters/muia_volo_uccello.png: 2 colone (ale su/zo) x 4 righe
    # (zo, sinistra, destra, su), fotogrami 64x64
    UCELO = "Graphics/Characters/muia_volo_uccello"

    def componi(_pkmn, dir, fotograma)
      @cavalier.bitmap&.dispose
      bmp = Bitmap.new(64, 72)
      # le imagini se carica una volta sola (lexer file nel browser fa lag)
      begin
        if @ucelo.nil? || @ucelo.disposed?
          file = pbResolveBitmap(UCELO)
          @ucelo = Bitmap.new(file) if file
        end
        nome = $game_player.character_name
        if nome != @nome_zogador || @zogador.nil? || @zogador.disposed?
          @zogador&.dispose
          @zogador = nil
          file = pbResolveBitmap("Graphics/Characters/" + nome) if nome && nome != ""
          @zogador = Bitmap.new(file) if file
          @nome_zogador = nome
        end
      rescue StandardError
        nil
      end
      ucelo = @ucelo
      zogador = @zogador
      riga = { 2 => 0, 4 => 1, 6 => 2, 8 => 3 }[dir] || 0
      bmp.blt(0, 8, ucelo, Rect.new(fotograma * 64, riga * 64, 64, 64)) if ucelo
      if zogador
        fw = zogador.width / 4
        fh = zogador.height / 4
        riga_z = { 2 => 0, 4 => 1, 6 => 2, 8 => 3 }[dir] || 0
        alto = (fh * 0.8).round    # senza i pie (sentà)
        giu = (dir == 8) ? 6 : 0   # verso su: un fià più indrio, cussì se vedi la testa
        bmp.blt(32 - fw / 2, 8 + 44 - alto + giu, zogador, Rect.new(0, riga_z * fh, fw, alto))
      end
      @cavalier.bitmap = bmp
      @cavalier.ox = 32
      @cavalier.oy = 72
      @cavalier.mirror = false
    end

    def update
      ora = System.uptime
      dt = ora - @ultimo
      @ultimo = ora
      MuiaVolo.aggiorna(dt.clamp(0, 0.1))
      st = MuiaVolo.stato
      if st.nil? || !$game_player
        @ombra.visible = false
        @cavalier.visible = false
        @chiave = nil
        return
      end
      dir = $game_player.direction
      fotograma = ((ora * (($game_player.moving?) ? 6 : 3)).to_i) % 2
      chiave = [st[:pkmn].object_id, dir, fotograma, $game_player.character_name]
      if chiave != @chiave
        componi(st[:pkmn], dir, fotograma)
        @chiave = chiave
      end
      oscilla = (st[:altezza] > MuiaVolo::ALTEZZA - 1) ? (Math.sin(ora * 3) * 2).round : 0
      x = $game_player.screen_x
      y = $game_player.screen_y
      @ombra.x = x
      @ombra.y = y - 4
      @ombra.z = $game_player.screen_z(0) - 1
      @ombra.visible = true
      scala = 1.0 - (st[:altezza] / MuiaVolo::ALTEZZA.to_f) * 0.35
      @ombra.zoom_x = @ombra.zoom_y = scala
      @cavalier.x = x
      @cavalier.y = y + 10 - st[:altezza].round + oscilla
      @cavalier.z = 2500   # sora alberi e tetti
      @cavalier.visible = true
    end
  end
end

class Spriteset_Global
  alias muia_volo_initialize initialize unless method_defined?(:muia_volo_initialize)
  alias muia_volo_dispose dispose unless method_defined?(:muia_volo_dispose)
  alias muia_volo_update update unless method_defined?(:muia_volo_update)

  def initialize
    @muia_volo = MuiaVolo::Sprites.new(Spriteset_Map.viewport)
    muia_volo_initialize
  end

  def dispose
    @muia_volo&.dispose
    @muia_volo = nil
    muia_volo_dispose
  end

  def update
    muia_volo_update
    @muia_volo.update if @muia_volo && !@muia_volo.disposed?
  end
end
