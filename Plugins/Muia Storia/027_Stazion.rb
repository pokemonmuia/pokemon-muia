#===============================================================================
# Muia - Storia: Stazion dele coriere (mapa 134)
#
# Se entra e se vien fora come in un edificio: schermo nero e via, senza rumori
# né porte. De Piazzale Foschiatti (102) se riva in alto, de Piazzale Curriel
# (103) se riva in basso. Per tornar indrio basta andar contro el bordo dela
# mapa, sula strada: cussì no te torni fora per sbaglio co te son pena rivà.
#===============================================================================
module MuiaStoria
  MAPA_STAZION = 134

  # Entrade: mapa => [[x, y dela casela, mapa de rivo, x, y, direzion], ...]
  PASSAGI = {
    102 => [[7, 8, 134, 7, 0, 2], [8, 8, 134, 7, 0, 2], [11, 8, 134, 12, 0, 2]],
    103 => [[8, 2, 134, 6, 19, 8]]
  }

  # Uscide dela Stazion: [x, y, direzion contro el bordo] => [mapa, x, y, direzion]
  USCIDE_STAZION = {}
  [5, 6, 7].each    { |x| USCIDE_STAZION[[x, 0, 8]] = [102, 7, 7, 8] }
  [11, 12, 13].each { |x| USCIDE_STAZION[[x, 0, 8]] = [102, 11, 7, 8] }
  [5, 6, 7, 11, 12, 13].each { |x| USCIDE_STAZION[[x, 19, 2]] = [103, 8, 3, 2] }

  def self.zonta_passagi(map_id, map)
    (PASSAGI[map_id] || []).each_with_index do |(x, y, dest, dx, dy, dir), i|
      metti(map, evento(1451 + i, x, y,
                        [{ trig: 1, through: true,
                           cmd: "MuiaStoria.trasferisci(#{dest}, #{dx}, #{dy}, #{dir}, false)" }], "Passagio stazion"))
    end
  end
end

EventHandlers.add(:on_game_map_setup, :muia_stazion,
  proc { |map_id, map, _tileset|
    MuiaStoria.zonta_passagi(map_id, map)
  }
)

class Game_Player
  alias muia_stazion_trigger_touch check_event_trigger_touch unless method_defined?(:muia_stazion_trigger_touch)

  # El motor ciama sto metodo co el zogador sbati contro qualcossa (anca el bordo)
  def check_event_trigger_touch(dir)
    if $game_map.map_id == MuiaStoria::MAPA_STAZION && !$game_system.map_interpreter.running?
      rivo = MuiaStoria::USCIDE_STAZION[[@x, @y, dir]]
      if rivo
        MuiaStoria.trasferisci(*rivo, false)
        return true
      end
    end
    return muia_stazion_trigger_touch(dir)
  end
end

class Sprite_Reflection
  alias muia_stazion_update update unless method_defined?(:muia_stazion_update)

  # Torno dela Stazion xe tuto nero: senza questo se vederia el riflesso
  def update
    muia_stazion_update
    return if disposed? || !@sprite || !event
    @sprite.visible = false if event.map_id == MuiaStoria::MAPA_STAZION
  end
end
