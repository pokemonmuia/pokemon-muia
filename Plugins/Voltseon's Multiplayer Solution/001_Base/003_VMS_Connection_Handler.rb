module VMS
  # Nel browser el motor pol no gaver la libreria dei socket: no la serve, che'l
  # zogo parla col server par el ponte dela pagina (004_VMS_Web_Bridge.rb).
  begin
    require 'socket'
  rescue LoadError
    @web = true   # cussì VMS.web? no la prova gnanca a verzer un socket
  end
  require "zlib"

  # Usage: VMS.join(id #<Integer>) (connects to the server with the specified ID)
  def self.join(id=-1)
    if id == -1 # Invalid ID
      VMS.log("No ID specified", true)
      return
    end
    if !$game_temp.vms[:socket].nil? # Already connected
      VMS.log("Already connected to a server")
      return
    end
    # Determine connection parameters based on runtime server type
    host = $game_temp.vms[:using_external_server] ? VMS::EXTERNALHOST : VMS.target_host
    port = $game_temp.vms[:using_external_server] ? VMS::EXTERNALPORT : VMS::PORT
    # Create socket
    begin
      if VMS.web?
        # Nel browser no ghe xe socket: se passa dalla pagina (vedi 004_VMS_Web_Bridge.rb)
        socket = VMS::WebBridge.new
        socket = nil if !socket.connetti
      elsif VMS::USE_TCP
        socket = TCPSocket.new(host, port)
      else
        socket = UDPSocket.new
        socket.connect(host, port)
      end
    rescue Errno::ECONNREFUSED, Errno::ECONNRESET
      VMS.log("Server is not active", true)
    rescue => e
      VMS.log("Failed to connect to server: #{e}", true)
    ensure
      return if socket.nil?
    end
    # Initialize variables
    $game_temp.vms[:cluster] = id
    # Muia 1.44: memorie dei invii e dei passi della conession precedente
    [:muia_inviati, :muia_ultima_pos, :muia_tuto_frame, :muia_passi, :muia_rtt_min].each { |k| $game_temp.vms[k] = nil }
    player_data = VMS.generate_player_data
    $game_temp.vms[:socket] = socket
    # Send connect message
    VMS.send_message(["connect", player_data])
    VMS.log("Connected to server")
  end

  # Usage: VMS.leave (disconnects from the server)
  def self.leave(show_message = true)
    # Only stop integrated server if not using external server
    VMS::IntegratedServer.stop if !$game_temp.vms[:using_external_server] && defined?(VMS::IntegratedServer)
    if $game_temp.vms[:socket].nil? # Not connected
      VMS.log("Not connected to a server") if show_message
      return
    end
    VMS.clear_events
    # Send disconnect message
    VMS.send_message(["disconnect", VMS.generate_player_data])
    # Close socket
    $game_temp.vms[:socket].close
    # Reset variables
    System.set_window_title(System.game_title) if VMS::SHOW_PING
    $game_temp.vms[:socket] = nil
    $game_temp.vms[:cluster] = -1
    $game_temp.vms[:ping_log] = []
    $game_temp.vms[:time_since_last_message] = 0
    $game_temp.vms[:ping_stamp] = 0
    $game_temp.vms[:players] = {}
    $game_temp.vms[:online_variables] = {}
    $game_temp.vms[:using_external_server] = false
    VMS.log("Disconnected from server") if show_message
    VMS.message(VMS::DISCONNECTED_MESSAGE) if !(VMS::DISCONNECTED_MESSAGE.nil? || VMS::DISCONNECTED_MESSAGE == "" || !show_message)
  end

  # Usage: VMS.update (sends and receives data from the server)
  def self.update
    return if $game_temp.vms[:socket].nil? # Not connected
    # Show ping
    if VMS::SHOW_PING
      $game_temp.vms[:ping_log].push((VMS.ping * 500).round)
      $game_temp.vms[:ping_log].shift if $game_temp.vms[:ping_log].size > 50
      ping = [$game_temp.vms[:ping_log].sum / $game_temp.vms[:ping_log].size, 0].max
      cluster_id = VMS.get_cluster_id
      cluster_str = cluster_id && cluster_id >= 0 ? " [Cluster #{cluster_id}]" : ""
      System.set_window_title(System.game_title + (ping != -1 ? " (#{ping}ms)" : "") + cluster_str)
    end
    # Muia: movimento fluido dei altri zogadori, a ogni fotogramma
    VMS.smooth_players
    # Actually communicate with the server
    begin
      # Send update message
      # Muia: un invio al massimo par fotogramma. VMS.update vien ciamà anca da
      # PBDebug.log e dalle transizioni, che in lota capita tante volte nel
      # stesso fotogramma: prima el stesso messagio partiva più volte.
      tick = VMS.web? ? VMS::TICK_RATE_WEB : VMS::TICK_RATE
      frame = Graphics.frame_count
      # Muia: se el stato (invito, risposta, scambio, lota...) xe cambià, se
      # manda subito senza spetar el giro: ogni passo tra do zogadori ghe
      # meteva un giro de invio in più.
      stato_cambia = $game_temp.vms[:last_sent_state] != $game_temp.vms[:state]
      # Muia 1.44: anca un passo (casela nova), un giro o un cambio de mapa
      # parte subito: prima el spetava el prossimo giro de invio.
      posizion = [$game_map.map_id, $game_player.x, $game_player.y, $game_player.direction] rescue nil
      passo = !posizion.nil? && $game_temp.vms[:muia_ultima_pos] != posizion
      if (tick == 0 || frame % (60 / tick) == 0 || stato_cambia || passo) && $game_temp.vms[:last_send_frame] != frame
        $game_temp.vms[:last_send_frame] = frame
        $game_temp.vms[:last_sent_state] = $game_temp.vms[:state].dup rescue $game_temp.vms[:state]
        $game_temp.vms[:muia_ultima_pos] = posizion
        send_data = VMS.generate_player_data
        # Muia 1.44: se manda solo quel che xe cambià rispetto all'ultimo invio
        # (prima rispetto alla copia che rimandava el server: adesso el server
        # no la rimanda più a ogni messagio). Ogni secondo se manda tuto, nel
        # caso che un messagio se gabi perso.
        inviati = ($game_temp.vms[:muia_inviati] ||= {})
        tuto = frame - ($game_temp.vms[:muia_tuto_frame] || -9999) >= 60 || frame < ($game_temp.vms[:muia_tuto_frame] || 0)
        $game_temp.vms[:muia_tuto_frame] = frame if tuto
        update_data = tuto ? send_data : send_data.reject do |key, value|
          sym = VMS::REVERSE_KEYS[key]
          next false if [:state, :cluster_id, :id, :heartbeat].include?(sym)
          next false unless inviati.key?(key)
          value.is_a?(Array) ? VMS.array_compare(inviati[key], value) : inviati[key] == value
        end
        send_data.each { |key, value| inviati[key] = (value.dup rescue value) }
        VMS.send_message(["update", update_data])
      end
      # Receive data
      # Muia: se lexe TUTI i messagi arivai, no uno solo par fotogramma. Prima,
      # dopo un menu, una lota o un caricamento (quando VMS.update no gira) i
      # messagi se ingrumava e el zogo li smaltiva uno a la volta: i altri
      # zogadori se vedeva in ritardo de secondi.
      ricevui = []
      VMS::MAX_PACKETS_PER_UPDATE.times do
        data = $game_temp.vms[:socket].read_nonblock(65536, exception: false)
        break if data == :wait_readable || data == :wait_writable || data.nil?
        ricevui << data
      end
      # No data received
      if ricevui.empty?
        $game_temp.vms[:time_since_last_message] += Graphics.delta
        VMS.leave if $game_temp.vms[:time_since_last_message] > VMS::TIMEOUT_SECONDS
        return
      end
      $game_temp.vms[:time_since_last_message] = 0
      ricevui.each do |raw|
        return unless VMS.handle_server_message(Marshal.load(Zlib::Inflate.inflate(raw)))
      end
    rescue Errno::ECONNREFUSED, Errno::ECONNRESET
      # Server is not active
      VMS.log("Server is not active", true)
      VMS.leave(false)
      VMS.message(VMS::SERVER_INACTIVE_MESSAGE) if !(VMS::DISCONNECTED_MESSAGE.nil? || VMS::DISCONNECTED_MESSAGE == "")
      return
    rescue => e
      # Something went wrong so disconnect
      VMS.log("Failed to communicate with server: #{e}", true)
      VMS.leave
      return
    end
    # Check all players for timeouts (and disconnect them if necessary)
    VMS.get_players.each do |player|
      next if player.id == $player.id
      VMS.check_timeout(player)
      VMS.check_interaction(player) if $game_temp.vms[:state][0] == :idle && VMS.interaction_possible?
    end
  end

  # Muia: gestisse un messagio del server. Torna false se la conession xe finia.
  def self.handle_server_message(data)
    # Disconnect data
    if data.is_a?(Symbol)
      if [:disconnect, :disconnect_full].include?(data)
        suffix = data == :disconnect_full ? " (server full)" : ""
        VMS.log("Disconnected from server#{suffix}")
        VMS.leave(false)
        VMS.message(data == :disconnect_full ? VMS::CLUSTER_FULL_MESSAGE : VMS::SERVER_DISCONNECT_MESSAGE) if !(VMS::DISCONNECTED_MESSAGE.nil? || VMS::DISCONNECTED_MESSAGE == "")
        return false
      elsif data == :disconnect_wrong_game
        VMS.log("Disconnected from server (wrong game)", true)
        VMS.leave(false)
        VMS.message(VMS::DIFFERENT_GAME_MESSAGE) if !(VMS::DISCONNECTED_MESSAGE.nil? || VMS::DISCONNECTED_MESSAGE == "")
        return false
      elsif data == :disconnect_wrong_version
        VMS.log("Disconnected from server (wrong version)", true)
        VMS.leave(false)
        VMS.message(VMS::DIFFERENT_VERSION_MESSAGE) if !(VMS::DISCONNECTED_MESSAGE.nil? || VMS::DISCONNECTED_MESSAGE == "")
        return false
      end
      return true
    end
    return true unless data.is_a?(Array)
    # Check if a player has disconnected
    if data[0] == :disconnect_player
      id = data[1]
      player = VMS.get_player(id)
      return true if player.nil?
      VMS.log("Player #{player.name} (#{id}) has disconnected from the server")
      Rf.delete_event(player.rf_event) if VMS.event_deletion_possible?(player)
      $game_temp.vms[:players].delete(id)
      return true
    end
    return true if data[0] == :cluster_list
    # Actually use the data
    VMS.process(data)
    return !$game_temp.vms[:socket].nil?
  end

  # Usage: VMS.process(data #<Hash>) (processes data received from the server)
  def self.process(data)
      # Sync seed
      VMS.sync_seed if VMS::SEED_SYNC && $game_temp.vms[:battle_player].nil?
      # Iterate through players
      data.each do |pl|
        # Check for online variables
        if pl[0] == :online_variables
          $game_temp.vms[:online_variables] = pl[1]
          next
        end
        # Get player
        id_key = VMS::PACKET_KEYS[:id]
        hb_key = VMS::PACKET_KEYS[:heartbeat]
        id = pl[id_key]
        player = $game_temp.vms[:players][id]
        is_self = id == $player.id
        if player.nil? # Player doesn't exist yet
          # Create player
          $game_temp.vms[:players][id] = VMS::Player.new(id, "", 0)
          player = $game_temp.vms[:players][id]
        end
        # Update ping if this is the player
        $game_temp.vms[:ping_stamp] = pl[hb_key] if is_self
        # Muia: andata e ritorno vero = el più svelto tra i "battiti" rimandai
        # dal server (VMS::Perf lo scrive ogni 5 secondi e lo azzera)
        if is_self && pl[hb_key].is_a?(Time)
          rtt = Time.now - pl[hb_key]
          minimo = $game_temp.vms[:muia_rtt_min]
          $game_temp.vms[:muia_rtt_min] = rtt if rtt >= 0 && (minimo.nil? || rtt < minimo)
        end
        # Check if packet is new
        new_packet = pl[hb_key] <= player.heartbeat - VMS::ADDED_DELAY
        next if !VMS::HANDLE_MORE_PACKETS && new_packet
        # Update player
        player.update(pl)
        player.is_new = new_packet
        # Muia: el server manda solo i dati cambiai; fin che no riva el primo
        # invio completo de un zogador novo, no se sa dove el xe
        next if player.map_id.nil?
      # Don't create event if player is self and SHOW_SELF is false
      next unless VMS::SHOW_SELF if is_self
      # Create event if necessary
      if player.rf_event.nil? || player.rf_event[:event].erased?
        if $map_factory.areConnected?(player.map_id, $game_map.map_id) # Map connection check
          player.rf_event = VMS.create_event(player.map_id, id)
        end
      elsif $map_factory.areConnected?(player.map_id, $game_map.map_id)
        if player.rf_event[:event].map_id != player.map_id # Map change check
          Rf.delete_event(player.rf_event) if VMS.event_deletion_possible?(player)
          player.rf_event = VMS.create_event(player.map_id, id)
        end
      else # Event is on a different map, so delete it
        Rf.delete_event(player.rf_event) if VMS.event_deletion_possible?(player)
        player.rf_event = nil
      end
      # Handle player
      VMS.handle_player(player)
    end
  end

  # Usage: VMS.clear_events (deletes all player events)
  def self.clear_events
    VMS.get_players.each do |player|
      next unless VMS.event_deletion_possible?(player)
      Rf.delete_event(player.rf_event)
      player.rf_event = nil
    end
  end

  # Usage: VMS.clean_up_events (deletes all player events that are no longer necessary)
  def self.clean_up_events
    return unless $game_map
    $game_map.events.each_value do |event|
      next if event.nil?
      next if event.erased?
      next unless event.name && event.name&.include?("vms_player")
      id = (event.name.gsub("vms_player_","")).to_i
      player = VMS.get_player(id)
      if player.nil? || !$map_factory.areConnected?(player.map_id, $game_map.map_id)
        event.character_name = ""
        event.through = true
        event.erase
      end
    end
  end

  # Usage: VMS.send_message(message #<String>) (sends a message to the server)
  def self.send_message(message)
    if $game_temp.vms[:socket].nil? # Not connected
      VMS.log("Not connected to a server")
      return
    end
    # Send message
    message = Zlib::Deflate.deflate(Marshal.dump(message), Zlib::BEST_SPEED)
    $game_temp.vms[:socket].send(message, 0)
  end

  # Usage: VMS.generate_player_data (generates a hash of the player's data)
  def self.generate_player_data
    # Generate party data
    party = []
    $player.party.each do |pkmn|
      party.push(VMS.hash_pokemon(pkmn))
    end
    # Generate player data
    data = {}
    data[VMS::PACKET_KEYS[:cluster_id]]       = $game_temp.vms[:cluster] || -1        # What cluster to connect to
    data[VMS::PACKET_KEYS[:id]]               = $player.id                            # Player ID
    data[VMS::PACKET_KEYS[:heartbeat]]        = Time.now                              # Used to calculate ping
    data[VMS::PACKET_KEYS[:game_name]]        = System.game_title                     # The name of the game
    data[VMS::PACKET_KEYS[:game_version]]     = Settings::GAME_VERSION                # The version of the game
    data[VMS::PACKET_KEYS[:online_variables]] = $game_temp.vms[:online_variables]     # Online variables
    data[VMS::PACKET_KEYS[:party]]            = party
    data[VMS::PACKET_KEYS[:name]]             = $player.name
    data[VMS::PACKET_KEYS[:trainer_type]]     = $player.trainer_type
    data[VMS::PACKET_KEYS[:map_id]]           = $game_map.map_id
    data[VMS::PACKET_KEYS[:x]]                = $game_player.x
    data[VMS::PACKET_KEYS[:y]]                = $game_player.y
    data[VMS::PACKET_KEYS[:real_x]]           = $game_player.real_x
    data[VMS::PACKET_KEYS[:real_y]]           = $game_player.real_y
    data[VMS::PACKET_KEYS[:direction]]        = $game_player.direction
    data[VMS::PACKET_KEYS[:pattern]]          = $game_player.pattern
    data[VMS::PACKET_KEYS[:graphic]]          = $game_player.character_name
    data[VMS::PACKET_KEYS[:offset_x]]         = $game_player.x_offset
    data[VMS::PACKET_KEYS[:offset_y]]         = $game_player.y_offset
    data[VMS::PACKET_KEYS[:opacity]]          = $game_player.opacity
    data[VMS::PACKET_KEYS[:stop_animation]]   = $game_player.step_anime
    data[VMS::PACKET_KEYS[:animation]]        = $scene.spriteset.getAnimationSprites if $scene.is_a?(Scene_Map) && $scene.spriteset
    data[VMS::PACKET_KEYS[:jump_offset]]      = $game_player.screen_y_ground - $game_player.screen_y - $game_player.y_offset
    data[VMS::PACKET_KEYS[:jumping_on_spot]]  = $game_player.jumping_on_spot
    data[VMS::PACKET_KEYS[:surfing]]          = $PokemonGlobal.surfing
    data[VMS::PACKET_KEYS[:diving]]           = $PokemonGlobal.diving
    data[VMS::PACKET_KEYS[:surf_base_coords]] = $game_temp.surf_base_coords || [nil, nil]
    data[VMS::PACKET_KEYS[:state]]            = $game_temp.vms[:state]
    data[VMS::PACKET_KEYS[:busy]]             = !VMS.interaction_possible?
    data[VMS::PACKET_KEYS[:move_speed]]       = $game_player.move_speed
    return data
  end
end