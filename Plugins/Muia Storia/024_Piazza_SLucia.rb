#===============================================================================
# Muia - Storia: Piazza S. Lucia (mapa 132)
#
# Quel che no sta za in altre liste:
#   - porte e bar:              005_Porte.rb (PORTE_VERTE) e 006_Bar.rb
#   - muli del rion:            004_Barriere.rb (RIONE)
#   - alenadori e siora che cura: Muia Mondo
#   - megapietra:               Muia Componenti/005_Mega.rb
#   - pokemon nel'erba:         PBS/encounters.txt [132]
# Qua: Poké Ball per tera e pokemon selvadeghi che se vedi in giro.
#===============================================================================
module MuiaStoria
  MAPA_SLUCIA = 132

  # [ID, x, y, ogeto]
  OGETI_SLUCIA = [
    [1455, 13, 27, :ETHER],
    [1456, 15, 15, :GREATBALL],
    [1457,  7, 32, :SUPERPOTION],
    [1458,  3,  6, :RARECANDY]     # nela strada drio i muli del rion
  ]

  # Pokemon che se vedi in piazza: solo de vardar, no i fa lota.
  # Grafica: i fogli "Pokemon 01-12" ga quatro pokemon diversi, un per colona, e
  # caminando i se cambia. Qua servi un foglio col stesso pokemon in tute le colone.
  # [ID, x, y, specie, grafica, unico?, bolli minimi, se movi?, frase]
  BESTIE_SLUCIA = [
    [1460,  5, 21, :PIDGEY,  "Muia Pidgey", false, 0, true,
     "Un Pidgey beca le fregole soto i ombreloni. El te varda storto, ma el resta là."],
    [1461, 12, 25, :PIDGEY,  "Muia Pidgey", false, 0, true,
     "Un Pidgey ga puntà el tuo panin. Meio tignirlo streto."],
    [1462,  4,  3, :PIKACHU, "Muia Pikachu", true, 0, false,
     "Un Pikachu! El rosiga i fili dela luce del rion. El te ga visto e el fa finta de gnente."],
    [1463,  3, 31, :SNORLAX, "Muia Snorlax", true, 3, false,
     "Un Snorlax dormi in cale, pien de jota e de spritz. Gnanca la bora lo sveia."]
  ]

  # El giorno de ogi (el dopra anca 037_Squadre.rb per i compagni)
  def self.ogi
    return pbGetTimeNow.strftime("%Y%m%d")
  end

  def self.bestia(id)
    dati = BESTIE_SLUCIA.find { |b| b[0] == id }
    return if !dati
    _id, _x, _y, specie, _gfx, unico, _bolli, _movi, frase = dati
    lota_bestia(id, specie, frase, unico)
  end

  # Anca per i Pokémon del mar (035_Mar.rb) e dela cità (042_Zente.rb).
  # Se li varda e basta: i Pokémon che se vedi in giro no parti mai in lota.
  def self.lota_bestia(id, specie, frase, _unico = false)
    evento_bestia = $game_map.events[id]
    evento_bestia&.lock
    GameData::Species.play_cry(specie) rescue nil
    pbMessage(_INTL("{1}", _INTL(frase)))
    evento_bestia&.unlock
  end

  def self.zonta_slucia(map)
    OGETI_SLUCIA.each do |id, x, y, ogeto|
      metti(map, evento(id, x, y, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(#{id}, :#{ogeto})", fix: true },
                                   { self: "A", through: true }]))
    end
    BESTIE_SLUCIA.each do |id, x, y, specie, gfx, _unico, bolli, movi, _frase|
      pagina_bestia = { gfx: gfx, cmd: "MuiaStoria.bestia(#{id})", move: movi ? 1 : 0, step: true }
      pagina_bestia[:var] = [VAR_MEDAJE, bolli] if bolli > 0
      metti(map, evento(id, x, y, [pagina_bestia], "#{specie.to_s.capitalize} selvadego"))
    end
  end
end
