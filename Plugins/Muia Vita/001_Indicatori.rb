#===============================================================================
# Muia Vita - segni e fumeti sora la gente (plugin "Event Indicators")
#
# I eventi dele mape no i xe tocai: el segno vien sielto qua, guardando cossa
# che fa l'evento (el so codice) e a che punto xe la storia.
#   "!" zalo che saltela  = chi che te fa andar avanti nela storia adesso
#   fumeto rosso          = alenador che te pol ancora sfidar
#   fumeto blu / zalo     = vecie che cura, botege, bar, banditor
#   "?"                   = robe curiose de veder
#   fumeto bianco         = ciacole dela gente (cambia con zona, ora e tempo)
# Chi fa una mapa in RPG Maker pol anca meter el segno a man con un Comento
# "Event Indicator" (vedi Plugins/Event Indicators/000_Settings.rb): quel vinci.
# Se distuda tuto in Conza el zogo > "Fumeti sora la gente".
#===============================================================================
module MuiaIndicatori
  G = "Graphics/UI/Event Indicators/"

  Settings::EVENT_INDICATORS.merge!({
    "muia_storia" => { :graphic => G + "flair_important", :movement_speed => 14, :y_adjustment => -2 },
    "muia_sfida"  => { :graphic => G + "message_4", :text => true, :no_movement => true,
                       :min_distance => 3, :text_bubble_flair => { 1 => G + "flair_pokeball" } },
    "muia_cura"   => { :graphic => G + "message_3", :text => true, :no_movement => true,
                       :min_distance => 3, :text_bubble_flair => { 1 => G + "flair_pokeball" } },
    "muia_botega" => { :graphic => G + "message_2", :text => true, :no_movement => true,
                       :min_distance => 3, :text_bubble_flair => { 1 => G + "flair_item" } },
    "muia_parla"  => { :graphic => G + "message_2", :text => true, :no_movement => true,
                       :min_distance => 3, :text_bubble_flair => { 1 => G + "flair_talk" } },
    "muia_curiosa" => { :graphic => G + "event_question", :min_distance => 7 },
    "muia_ciacola" => { :graphic => G + "message_1", :text => true, :no_movement => true,
                        :min_distance => 3 }
  })

  SFIDA = ["Ciò! Lota?", "Te sfido, foresto!", "Fermo là, mulo!", "Femo una lota?",
           "Vien qua che te bato!", "Foresto! Ocio!"]
  SPETADORI = ["Viva el Carneval!", "Che bel caro!", "Ocio ai coriandoli!", "No se passa: sfilata!",
               "Xe passada la Bora?", "Che musica!"]
  PESCADORI = ["Gara de pesca!", "Zito, che i pessi scampa!", "Solo con tre bolli!"]
  CIACOLE = {
    :mar     => ["Che bel mar ogi!", "Ocio ai gransi!", "Xe ora de un bagno", "El Delfin xe in ritardo",
                 "Che profumo de salso", "Ciò, i pessi magna ogi?"],
    :zentro  => ["Un spritz, dai!", "Xe Carneval!", "Ciò, el foresto!", "Gnente parcheggio...",
                 "Ndemo de Jimmy?", "Che casin in piazza", "Te ga visto Tubo?"],
    :verde   => ["Che bel fresco qua", "Ocio al'erba alta!", "Go visto un Pokémon!", "Bel posto par un picnic"],
    :storico => ["Che vista sul golfo!", "Mile ani de storia!", "Qua tira la bora", "Che fadiga 'ste scale"],
    :dentro  => ["Vol un cafè?", "Sentite pur", "Ocio ai mobili!", "Fora xe meio, no?"],
    :tuti    => ["Bondì!", "Ciò, come la va?", "Che bora ogi!", "Ti te son quel novo?",
                 "No go tempo, mulo!", "Pian pian se va lontan", "Ah, la Muia de una volta..."],
    :notte   => ["Xe tardi, mulo", "Che sonno...", "Bela luna stasera", "Ndemo a dormir?"],
    :piova   => ["Che piova!", "Go desmentegà l'ombrela", "Speremo che smeti"]
  }
  LEADER_ORDINE = [:LEADER_BORA, :LEADER_BELLEZZE, :LEADER_LAMPO, :LEADER_BRIVIDO,
                   :LEADER_MANDRIOI, :LEADER_ONGIA, :LEADER_TROTTOLA, :LEADER_BULLI]

  module_function

  def trama;  return defined?(MuiaStoria) ? MuiaStoria.trama : 0; end
  def medaje; return $player ? $player.badge_count : 0; end
  def ga?(item); return $bag && GameData::Item.exists?(item) && $bag.has?(item); end

  # Tuto el testo e i script dela pagina ativa, in una riga (in cache)
  def firma(ev)
    lista = ev.list
    return "" if !lista
    cache = ev.instance_variable_get(:@muia_firma)
    return cache[1] if cache && cache[0].equal?(lista)
    pezzi = []
    lista.each do |c|
      next if ![101, 401, 355, 655, 111].include?(c.code)
      pezzi << c.parameters[0].to_s if c.parameters[0].is_a?(String)
      pezzi << c.parameters[1].to_s if c.code == 111 && c.parameters[1].is_a?(String)
    end
    f = pezzi.join("\n")
    ev.instance_variable_set(:@muia_firma, [lista, f])
    return f
  end

  def prima_frase(ev)
    lista = ev.list || []
    c = lista.find { |x| x.code == 101 }
    return nil if !c
    t = c.parameters[0].to_s.dup
    t.gsub!(/\\[A-Za-z]+\[[^\]]*\]/, "")
    t.gsub!(/\\[A-Za-z]/, "")
    t.gsub!(/[{}<>]/, "")
    t.sub!(/^\s*[A-ZÀ-Ü][A-ZÀ-Ü .'']{1,24}:\s*/, "")   # "NOME: "
    t.strip!
    t = t[/\A.*?[.!?](?=\s|\z)/] || t
    t.strip!
    return nil if t.length < 6 || t.length > 32
    return t
  end

  def pagina_self?(ev)
    pg = ev.instance_variable_get(:@page)
    return pg && pg.condition.self_switch_valid
  end

  def dentro?
    md = $game_map&.metadata
    return md && !md.outdoor_map
  end

  def ciacola(ev, propria = nil)
    seme = ($game_map.map_id * 7919 + ev.id * 131 + (pbGetTimeNow.hour / 2) * 17) rescue (ev.id * 131)
    return nil if seme % 10 >= 9   # quasi tuti parla: 9 su 10
    lista = []
    lista << propria if propria
    lista << propria if propria
    zona = defined?(MuiaStoria::ZONE) ? MuiaStoria::ZONE[$game_map.map_id] : nil
    zona = :dentro if dentro?
    lista.concat(CIACOLE[zona]) if zona && CIACOLE[zona]
    lista.concat(CIACOLE[:tuti])
    lista.concat(CIACOLE[:notte] * 2) if !dentro? && PBDayNight.isNight?
    lista.concat(CIACOLE[:piova] * 2) if !dentro? && [:Rain, :HeavyRain, :Storm].include?($game_screen&.weather_type)
    return lista[(seme / 10) % lista.length]
  end

  def pick(lista, ev)
    return lista[(ev.id * 31 + $game_map.map_id) % lista.length]
  end

  def segno(tipo, testo = "")
    return [[tipo], testo.to_s.dup]
  end

  # El segno giusto par 'sto evento adesso, o nil
  def per(ev)
    return nil if ev.is_a?(Game_Follower)
    return nil if !$game_map || ev.map_id != $game_map.map_id rescue nil
    f = firma(ev)
    gfx = ev.character_name.to_s
    nome = ev.name.to_s
    #--- Storia -------------------------------------------------------------
    return segno("muia_storia") if f[/MuiaStoria\.ornella/] && trama == 5
    return segno("muia_storia") if f[/MuiaStoria\.posto_de_bloco/] && trama == 6 && gfx != ""
    return segno("muia_storia") if nome[/^Capopalestra .*\(in giro\)/] && gfx != ""
    if f[/pbTrainerIntro\(:(LEADER_\w+)\)/] && gfx != "" && !pagina_self?(ev)
      i = LEADER_ORDINE.index($1.to_sym)
      return segno("muia_storia") if i && i == medaje && trama >= 7
    end
    if f[/MuiaMondo\.lega\((\d+)\)/] && defined?(MuiaMondo)
      id = $1.to_i
      if MuiaMondo.lega_verta?
        prossimo = MuiaMondo::LEGA.find { |a| !MuiaMondo.batù?(a[0], MuiaMondo::LEGA_MAPA) }
        return segno("muia_storia") if prossimo && prossimo[0] == id
      end
      return nil
    end
    if f[/MuiaMondo\.sindaco/] && defined?(MuiaMondo)
      return nil if !MuiaMondo.lega_verta? || MuiaStoria.sindaco_batù?
      return nil if !MuiaMondo::LEGA.all? { |a| MuiaMondo.batù?(a[0], MuiaMondo::LEGA_MAPA) }
      return segno("muia_storia")
    end
    if f[/MuiaStoria\.controlor/]
      return segno("muia_storia") if MuiaStoria.sindaco_batù? && !$game_switches[88]
      return nil
    end
    return segno("muia_storia") if f[/MuiaMega\.gasparo/] && !ga?(:MEGARING)
    return segno("muia_storia") if f[/MuiaPesca\.mauretto/] && !ga?(:OLDROD)
    if f[/MuiaPesca\.marinaio\((\d+)\)/]
      return segno("muia_storia") if $1 == "973" && medaje >= 3 && !ga?(:GOODROD)
      return segno("muia_storia") if $1 == "974" && medaje >= 6 && !ga?(:SUPERROD)
      return segno("muia_parla", "Cane da pesca")
    end
    return segno("muia_storia") if nome == "Mom" && $game_map.map_id == 3 && $player && !$player.has_pokegear
    if f[/MuiaStoria\.sacrestan/]
      col = defined?(MuiaStoria::MAPA_COLINA) ? MuiaStoria::MAPA_COLINA : 129
      return segno("muia_storia") if !$game_self_switches[[col, 1402, "A"]]
      return segno("muia_ciacola", "Benvignù a Muggia Vecia")
    end
    #--- Sfide ----------------------------------------------------------------
    if f[/MuiaMondo\.alenador\((\d+)\)/] && defined?(MuiaMondo)
      return nil if MuiaMondo.batù?($1.to_i)
      return segno("muia_sfida", pick(SFIDA, ev))
    end
    return segno("muia_sfida", f[/mulo_rion\(true\)/] ? "Qua comando mi!" : pick(SFIDA, ev)) if f[/MuiaStoria\.mulo_rion/] && $game_switches[85]
    if f[/MuiaStoria\.palestra_lota/] || (f[/pbTrainerIntro\(:(?!LEADER_)/] && !pagina_self?(ev))
      return nil if gfx == "" || pagina_self?(ev)
      return segno("muia_sfida", pick(SFIDA, ev))
    end
    #--- Servizi --------------------------------------------------------------
    return segno("muia_cura", "Te curo i Pokémon!") if f[/MuiaMondo\.vecia/]
    return segno("muia_botega", "Botega") if f[/MuiaMondo\.market/]
    return segno("muia_parla", pick(["Ordina qua!", "Cossa te bevi?", "Go roba bona!"], ev)) if f[/MuiaStoria\.bar_parla/]
    return segno("muia_parla", "Novità in zità!") if f[/MuiaMondo\.banditor/]
    return segno("muia_curiosa") if f[/MuiaStoria\.panorama/]
    #--- Ciacole --------------------------------------------------------------
    return segno("muia_ciacola", pick(SPETADORI, ev)) if f[/MuiaStoria\.spetador/]
    return segno("muia_ciacola", pick(PESCADORI, ev)) if f[/MuiaStoria\.pescador/] && gfx != ""
    return nil if gfx == "" || gfx[/^Object/] || ev.trigger != 0
    return nil if gfx[/door|^tile/i]
    return nil if !(ev.list || []).any? { |c| c.code == 101 || c.code == 355 }
    t = ciacola(ev, prima_frase(ev))
    return t ? segno("muia_ciacola", t) : nil
  rescue StandardError
    return nil
  end

  # Quando cambia qualcossa dela storia, se rifà i segni dela mapa
  def stato
    return [trama, medaje, ga?(:MEGARING), ga?(:OLDROD), ga?(:GOODROD), ga?(:SUPERROD),
            $player&.has_pokegear, $game_switches[85], $game_switches[88],
            (PBDayNight.isNight? rescue false), $game_screen&.weather_type, (pbGetTimeNow.hour / 2 rescue 0)]
  end

  @ultimo = nil
  @conta = 0
  def controla
    @conta += 1
    return if @conta < 40
    @conta = 0
    s = stato
    if @ultimo && s != @ultimo && $game_map
      $game_map.need_refresh = true
    end
    @ultimo = s
  end
end

class Game_Event
  alias muia_ind_pbCheckForActiveIndicator pbCheckForActiveIndicator unless method_defined?(:muia_ind_pbCheckForActiveIndicator)
  def pbCheckForActiveIndicator
    ret = muia_ind_pbCheckForActiveIndicator
    return ret if ret
    return MuiaIndicatori.per(self)
  end
end

class Scene_Map
  alias muia_ind_update update unless method_defined?(:muia_ind_update)
  def update(*args)
    muia_ind_update(*args)
    MuiaIndicatori.controla
  end
end

#-------------------------------------------------------------------------------
# Caricamento svelto: al cambio de mapa no se disegna gnente subito.
# I segni va in coda e se li costruissi uno par frame, solo quando el
# zogador xe vizin (i fumeti lontani no i se disegna proprio).
#-------------------------------------------------------------------------------
EventHandlers.remove(:on_new_spriteset_map, :add_event_indicators)
EventHandlers.add(:on_new_spriteset_map, :muia_indicatori_coda,
  proc do |spriteset, _viewport|
    map = spriteset.map
    map.events.each_value { |ev| spriteset.refreshEventIndicator(ev) }
  end
)

class Spriteset_Map
  def muia_coda;   @muia_coda ||= {};   end
  def muia_fatti;  @muia_fatti ||= {};  end

  def refreshEventIndicator(event)
    return if !@map || event.map_id != @map.map_id
    params = event.pbCheckForActiveIndicator
    vecio = @event_indicator_sprites[event.id]
    if params
      return if vecio && !vecio.disposed? && muia_fatti[event.id] == params
      muia_coda[event.id] = [event, params]
    else
      muia_coda.delete(event.id)
      muia_fatti.delete(event.id)
      vecio.dispose if vecio && !vecio.disposed?
    end
  end

  alias muia_coda_update update unless method_defined?(:muia_coda_update)
  def update
    muia_coda_update
    muia_costruissi
  end

  def muia_costruissi
    return if muia_coda.empty? || !$game_player
    @muia_tic = (@muia_tic || 0) + 1
    return if @muia_tic % 2 != 0
    if Settings::EVENT_INDICATOR_ALLOW_HIDE_OPTION && $PokemonSystem.showeventindicators == 1
      muia_coda.clear
      return
    end
    px, py = $game_player.x, $game_player.y
    miglior = nil
    muia_coda.each do |id, (ev, params)|
      d = (ev.x - px).abs + (ev.y - py).abs
      dati = Settings::EVENT_INDICATORS[params[0][0]]
      if !dati
        miglior = [id, ev, params, -1]
        break
      end
      lim = dati[:min_distance] ? dati[:min_distance] + 3 : 99
      next if d > lim                       # lontan: se disegna quando te te vizini
      miglior = [id, ev, params, d] if !miglior || d < miglior[3]
    end
    return if !miglior
    id, ev, params = miglior
    muia_coda.delete(id)
    return if !Settings::EVENT_INDICATORS[params[0][0]]
    nuovo = EventIndicator.new([params[0].dup, params[1].to_s.dup], ev, @@viewport1, @map)
    if addEventIndicator(nuovo, true)
      muia_fatti[id] = params
    else
      nuovo.dispose
    end
  end
end
