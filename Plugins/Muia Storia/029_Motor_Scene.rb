#===============================================================================
# Muia - Storia: motor dele scene in giro per Muia
#
# Una scena xe un grumo de gente che compar in te una mapa quando la storia xe
# rivada al punto giusto. La parti parlando con qualchedun del grumo o, se la
# ga una zona, passandoghe vizin. Finida la scena la gente va via e no la torna.
#
#   SCENE[:ciave] = {
#     sw: interutor dela scena (lo gestissi el motor, uno per scena),
#     mapa:, bolli: minimo, dopo: ciave dela scena che ga de esser za finida,
#     se: proc con un'altra condizion (facoltativa),
#     zona: [x, y, distanza] (facoltativa: la parti da sola),
#     gente: [[ID, x, y, grafica, direzion], ...],   el primo ga el "!" de sora
#     indizio: cossa che disi Dei ian per mandarte là (solo capitoli) }
# El codice dela scena xe el metodo MuiaStoria.scena_<ciave>: se el torna true
# la scena xe finida, se no (lota persa, "no" a una domanda) la resta là.
# ID dei eventi 1640-1799, interutori 91-129, variabile 33 (Hash).
#===============================================================================
module MuiaStoria
  VAR_SCENE = 33
  SCENE = {}

  # Quel che xe za successo: { ciave => true, altre robe dela storia }
  def self.scene
    return {} if !$game_variables
    $game_variables[VAR_SCENE] = {} if !$game_variables[VAR_SCENE].is_a?(Hash)
    return $game_variables[VAR_SCENE]
  end

  def self.scena_fata?(ciave)
    return scene[ciave] == true
  end

  def self.scena_da_far?(ciave)
    d = SCENE[ciave]
    return false if !d || trama < 7 || medaje < d[:bolli] || scena_fata?(ciave)
    return false if d[:dopo] && !scena_fata?(d[:dopo])
    return false if sindaco_batù?            # finida la storia no se torna indrio
    return d[:se] ? d[:se].call : true
  end

  def self.aggiorna_scene
    return if !$game_switches
    SCENE.each { |ciave, d| $game_switches[d[:sw]] = scena_da_far?(ciave) }
  end

  class << self
    alias muia_scene_aggiorna aggiorna unless method_defined?(:muia_scene_aggiorna)
    def aggiorna(refresh = true)
      aggiorna_scene
      muia_scene_aggiorna(refresh)
    end

    alias muia_scene_zonta zonta unless method_defined?(:muia_scene_zonta)
    def zonta(map_id, map)
      muia_scene_zonta(map_id, map)
      zonta_scene(map_id, map)
      zonta_scout(map_id, map)
      zonta_mission(map_id, map)
    end
  end

  def self.zonta_scene(map_id, map)
    SCENE.each do |ciave, d|
      next if d[:mapa] != map_id
      d[:gente].each_with_index do |(id, x, y, gfx, dir), i|
        metti(map, evento(id, x, y, [
          { through: true },
          { sw: d[:sw], gfx: gfx, dir: dir, through: gfx == "", cmd: "MuiaStoria.scena(:#{ciave})" }
        ], i == 0 ? "Scena #{ciave} (!)" : "Scena #{ciave}"))
      end
    end
  end

  def self.scena(ciave)
    return if !scena_da_far?(ciave)
    d = SCENE[ciave]
    return if send("scena_#{ciave}") != true
    fin = proc do
      scene[ciave] = true
      d[:gente].each { |g| ev(g[0])&.erase }
      aggiorna
    end
    d[:svelta] ? fin.call : pbFadeOutIn(&fin)   # svelta: niente schermo nero
  end

  # I personagi dela scena, in ordine. Chi che manca (la scena xe stada copiada in
  # te n'altra mapa) ga un segnaposto che no se vedi: cussì la scena va avanti.
  def self.gente(ciave)
    return SCENE[ciave][:gente].map do |id, _x, _y, _gfx, dir|
      ev(id) || ($game_map.events[id] = Game_Event.new($game_map.map_id,
        evento(id, $game_player.x, $game_player.y, [{ through: true, dir: dir }], "Segnaposto"), $game_map))
    end
  end

  # Un dialogo intiero: [[personagio o nil, "NOME", "frase"], ...]
  # Chi che parla se gira verso de ti e ti verso de lu.
  def self.ciacole(righe)
    righe.each do |chi, nome, testo|
      if chi
        gira_verso_zogador(chi)
        gira_zogador_verso(chi)
      end
      testo = _INTL(testo).gsub("{NOME}", $player.name)
      nome ? pbMessage(_INTL("{1}: {2}", nome, testo)) : pbMessage(testo)
    end
  end

  # Dà un ogeto una volta sola; torna true se el xe in saccoccia
  def self.dai_ogeto(ogeto, quanti = 1)
    return true if $bag.has?(ogeto) && GameData::Item.get(ogeto).is_important?
    return pbReceiveItem(ogeto, quanti)
  end

  # Fa rivar un personagio invisibile ala so casela, caminando de (x0, y0)
  def self.riva(personagio, grafica_nova, x0, y0, x, y, corri: true)
    return if !personagio
    personagio.moveto(x0, y0)
    grafica(personagio, grafica_nova, 2)
    camina(personagio, x, y, corri: corri)
    gira_verso_zogador(personagio)
  end

  # El prossimo capitolo che te speta: el so indizio, o nil
  def self.indizio_storia
    ciave, d = SCENE.find { |k, s| s[:indizio] && scena_da_far?(k) }
    return ciave ? d[:indizio] : nil
  end
end

# Essentials no varda i interutori senza nome in RPG Maker (là i riva fin a 100):
# quei dela storia, de 91 a 129, li leze direto.
class Game_Event
  if method_defined?(:switchIsOn?) && !method_defined?(:muia_scene_switchIsOn?)
    alias muia_scene_switchIsOn? switchIsOn?
  end
  def switchIsOn?(id)
    return $game_switches[id] if id.between?(91, 129)
    return muia_scene_switchIsOn?(id)
  end
end

# Le scene cola zona parti da sole quando te ghe passi vizin
EventHandlers.add(:on_player_step_taken, :muia_scene,
  proc {
    next if !$game_map || $game_temp.in_menu || pbMapInterpreterRunning?
    MuiaStoria::SCENE.each do |ciave, d|
      next if !d[:zona] || d[:mapa] != $game_map.map_id || !$game_switches[d[:sw]]
      x, y, dist = d[:zona]
      dx, dy = MuiaPersonagi.mosso(d[:mapa], *d[:gente][0][0, 3])   # spostada col editor
      x += dx
      y += dy
      # tuta_mapa: la parti pena che te entri in mapa (a pìe, no nodando o svolando)
      if d[:tuta_mapa]
        next if $PokemonGlobal.surfing || (defined?(MuiaVolo) && MuiaVolo.in_volo?)
      elsif ($game_player.x - x).abs > dist || ($game_player.y - y).abs > dist
        next
      end
      primo = MuiaStoria.ev(d[:gente][0][0])
      next if !primo || !MuiaStoria.scena_da_far?(ciave)
      primo.refresh if primo.list.nil?       # mapa vizina za cargada prima che la scena se verzi
      next if primo.list.nil?
      primo.start
      break
    end
  }
)
