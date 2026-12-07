#===============================================================================
# Muia Vita - el primo Pokémon dela squadra te vien drio (Following Pokemon EX)
#
# - Parte da solo apena te ga un Pokémon: nissun evento da meter nele mape.
# - Cambi el primo dela squadra? Quel vecio torna nela ball e vien fora el novo.
# - Altri zogadori (multiplayer) e la gente ghe passa sora (IMPASSABLE_FOLLOWER
#   = false in Following Pokemon EX/Configuration/000_Config.rb).
# - In svolo sul'uccel nero (Muia Volo) e in bici el se scondi.
# - Se distuda in Conza el zogo > "Pokémon che vien drio".
#===============================================================================
module MuiaSegue
  ID_EVENTO = 8888   # ID finto: nissuna mapa lo dopra

  FintoEvento = Struct.new(:id, :name, :x, :y, :direction, :character_name, :character_hue)

  module_function

  def pronto?
    return false if !$player || !$PokemonGlobal || !$game_temp || !$game_map || !$game_player
    return false if !$scene.is_a?(Scene_Map)
    return false if !$player.first_able_pokemon
    return false if $game_temp.player_transferring || $game_temp.in_menu || $game_temp.in_battle
    return false if pbMapInterpreterRunning? || $game_player.moving?
    return true
  end

  # Crea el Pokémon che vien drio se no 'l ghe xe ancora
  def avvia
    return if !FollowingPkmn.can_check? || FollowingPkmn.get
    return if !pronto?
    leader = $game_player
    dietro = $map_factory.getFacingTile(10 - leader.direction, leader)
    x, y = leader.x, leader.y
    if dietro && dietro[0] == $game_map.map_id && $game_map.passable?(dietro[1], dietro[2], leader.direction)
      x, y = dietro[1], dietro[2]
    end
    finto = FintoEvento.new(ID_EVENTO, "FollowingPkmn", x, y, leader.direction, "", 0)
    era = $PokemonGlobal.follower_toggled
    $game_temp.followers.add_follower(finto, "FollowingPkmn", FollowingPkmn::FOLLOWER_COMMON_EVENT)
    $PokemonGlobal.follower_toggled = (era != false)   # se el zogador lo gaveva distudà, resta distudà
    FollowingPkmn.refresh(false)
  rescue StandardError => e
    echoln("MuiaSegue.avvia: #{e.message}") rescue nil
  end

  @conta = 0
  def controla
    @conta += 1
    return if @conta < 20
    @conta = 0
    avvia
  end
end

class Scene_Map
  alias muia_segue_update update unless method_defined?(:muia_segue_update)
  def update(*args)
    muia_segue_update(*args)
    MuiaSegue.controla
  end
end

#-------------------------------------------------------------------------------
# In svolo (Muia Volo) el Pokémon no vien drio: el xe quel che te porta
#-------------------------------------------------------------------------------
EventHandlers.add(:following_pkmn_appear, :muia_volo, proc { |_pkmn|
  next false if defined?(MuiaVolo) && MuiaVolo.in_volo?
})

if defined?(MuiaVolo)
  module MuiaVolo
    class << self
      alias muia_segue_decolla decolla unless method_defined?(:muia_segue_decolla)
      alias muia_segue_fine_volo fine_volo unless method_defined?(:muia_segue_fine_volo)
      alias muia_segue_atera atera unless method_defined?(:muia_segue_atera)

      def decolla(*args)
        ret = muia_segue_decolla(*args)
        FollowingPkmn.refresh(false) if ret
        return ret
      end

      def fine_volo(*args)
        ret = muia_segue_fine_volo(*args)
        $PokemonGlobal.call_refresh = [true, false] if $PokemonGlobal
        return ret
      end

      def atera(*args)
        ret = muia_segue_atera(*args)
        $PokemonGlobal.call_refresh = [true, true] if $PokemonGlobal && !in_volo?
        return ret
      end
    end
  end
end

#-------------------------------------------------------------------------------
# Le regole muiesane devi vignir prima de quele del plugin
#-------------------------------------------------------------------------------
module MuiaSegue
  def self.metti_prima(evento, chiave)
    ne = EventHandlers.class_variable_get(:@@events)[evento] rescue nil
    return if !ne
    cb = ne.instance_variable_get(:@callbacks)
    return if !cb || !cb[chiave]
    nuovo = { chiave => cb[chiave] }
    cb.each { |k, v| nuovo[k] = v if k != chiave }
    ne.instance_variable_set(:@callbacks, nuovo)
  end

  # dopo la chiave "dopo" (per esempio dopo :status)
  def self.metti_dopo(evento, chiave, dopo)
    ne = EventHandlers.class_variable_get(:@@events)[evento] rescue nil
    return if !ne
    cb = ne.instance_variable_get(:@callbacks)
    return if !cb || !cb[chiave] || !cb[dopo]
    nuovo = {}
    cb.each do |k, v|
      next if k == chiave
      nuovo[k] = v
      nuovo[chiave] = cb[chiave] if k == dopo
    end
    ne.instance_variable_set(:@callbacks, nuovo)
  end
end
MuiaSegue.metti_prima(:following_pkmn_appear, :muia_volo)

#-------------------------------------------------------------------------------
# Robe trovade dal Pokémon: più modeste (niente Caramele Rare o PP Max)
#-------------------------------------------------------------------------------
EventHandlers.remove(:following_pkmn_item, :regular)
EventHandlers.add(:following_pkmn_item, :muia, proc { |_pkmn, _random_val|
  robe = [:POTION, :POTION, :POTION, :SUPERPOTION, :ANTIDOTE, :PARALYZEHEAL, :AWAKENING,
          :POKEBALL, :POKEBALL, :GREATBALL, :REPEL, :ORANBERRY, :ORANBERRY, :PECHABERRY,
          :CHERIBERRY, :HONEY, :TINYMUSHROOM, :PEARL, :ESCAPEROPE, :ETHER]
  robe = robe.select { |r| GameData::Item.exists?(r) }
  next true if !robe.empty? && FollowingPkmn.item(robe.sample)
})

#-------------------------------------------------------------------------------
# Frasi muiesane quando te parli col Pokémon (una volta su tre, per zona)
#-------------------------------------------------------------------------------
module MuiaSegue
  FRASI = {
    :mar     => ["{1} varda el mar e el par che el pensi a Trieste.",
                 "{1} nasa l'odor del salso e el xe contento.",
                 "{1} ga visto un gabian e el lo varda fisso.",
                 "{1} gavessi voia de tuffarse dal molo!"],
    :zentro  => ["{1} varda la gente che passa in piazza.",
                 "{1} ga sentì l'odor de strucolo che vien dal bar.",
                 "{1} se ferma a vardar i coriandoli par tera.",
                 "{1} xe curioso de tuto el casin del Carneval."],
    :verde   => ["{1} rodola nel'erba tuto contento.",
                 "{1} ascolta i uccei sui alberi.",
                 "{1} ga trovà un bel posto all'ombra."],
    :storico => ["{1} varda el golfo dal'alto, incantà.",
                 "{1} xe un fià straco dopo tute 'ste scale.",
                 "{1} tira la testa indrio par veder le mura del Castel."],
    :tuti    => ["{1} camina tuto fiero vizin a {2}.",
                 "Ciò! {1} par che el disi: «Ndemo, mulo!»",
                 "{1} ga sentì la bora e el se ga strucà a {2}.",
                 "{1} xe contento de esser a Muia con {2}."]
  }

  def self.frase_zona
    zona = defined?(MuiaStoria::ZONE) ? MuiaStoria::ZONE[$game_map.map_id] : nil
    lista = (FRASI[zona] || []) + FRASI[:tuti]
    return lista.sample
  end
end

EventHandlers.add(:following_pkmn_talk, :muia_zona, proc { |pkmn, _random_val|
  next if rand(3) != 0
  md = $game_map.metadata
  next if md && !md.outdoor_map
  FollowingPkmn.animation(FollowingPkmn::ANIMATION_EMOTE_HAPPY)
  pbMoveRoute($game_player, [PBMoveRoute::WAIT, 20])
  pbMessage(_INTL(MuiaSegue.frase_zona, pkmn.name, $player.name))
  next true
})
MuiaSegue.metti_dopo(:following_pkmn_talk, :muia_zona, :status)
