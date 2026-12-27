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

  # Pokemon che se vedi in piazza: te ghe parli e parti la lota.
  # Se te li ciapi o te li bati i torna el giorno dopo; quei "unici", una volta
  # ciapai, no i torna più.
  # Grafica: i fogli "Pokemon 01-12" ga quatro pokemon diversi, un per colona, e
  # caminando i se cambia. Qua servi un foglio col stesso pokemon in tute le colone.
  # [ID, x, y, specie, grafica, unico?, bolli minimi, se movi?, frase]
  BESTIE_SLUCIA = [
    [1460,  5, 21, :PIDGEY,  "Muia Pidgey", false, 0, true,
     "Un Pidgey beca le fregole soto i ombreloni. El te varda storto!"],
    [1461, 12, 25, :PIDGEY,  "Muia Pidgey", false, 0, true,
     "Un Pidgey ga puntà el tuo panin. El riva!"],
    [1462,  4,  3, :PIKACHU, "Muia Pikachu", true, 0, false,
     "Un Pikachu! El rosiga i fili dela luce del rion. El te ga visto!"],
    [1463,  3, 31, :SNORLAX, "Muia Snorlax", true, 3, false,
     "Un Snorlax dormi in cale, pien de jota e de spritz. Te lo ga sveià!"]
  ]

  def self.bestie_viste
    return {} if !$PokemonGlobal
    if !$PokemonGlobal.instance_variable_get(:@muia_bestie)
      $PokemonGlobal.instance_variable_set(:@muia_bestie, {})
    end
    return $PokemonGlobal.instance_variable_get(:@muia_bestie)
  end

  def self.ogi
    return pbGetTimeNow.strftime("%Y%m%d")
  end

  def self.bestia_in_giro?(id)
    quando = bestie_viste[id]
    return true if !quando
    return quando != :ciapa && quando != ogi
  end

  def self.bestia(id)
    dati = BESTIE_SLUCIA.find { |b| b[0] == id }
    return if !dati
    _id, _x, _y, specie, _gfx, unico, _bolli, _movi, frase = dati
    lota_bestia(id, specie, frase, unico)
  end

  # Anca per i Pokémon del mar (035_Mar.rb)
  def self.lota_bestia(id, specie, frase, unico)
    evento_bestia = $game_map.events[id]
    pbMessage(_INTL("{1}", _INTL(frase)))
    GameData::Species.play_cry(specie) rescue nil
    livel = MuiaLivelliSelvatici.livello || 5
    return if !WildBattle.start(specie, livel)
    esito = $game_variables[1]   # 1 = batù, 4 = ciapà, el resto = scampai
    return if ![1, 4].include?(esito)
    bestie_viste[id] = (unico && esito == 4) ? :ciapa : ogi
    evento_bestia&.erase
  end

  def self.zonta_slucia(map)
    OGETI_SLUCIA.each do |id, x, y, ogeto|
      metti(map, evento(id, x, y, [{ gfx: "Object ball", cmd: "MuiaStoria.ogeto(#{id}, :#{ogeto})", fix: true },
                                   { self: "A", through: true }]))
    end
    BESTIE_SLUCIA.each do |id, x, y, specie, gfx, _unico, bolli, movi, _frase|
      next if !bestia_in_giro?(id)
      pagina_bestia = { gfx: gfx, cmd: "MuiaStoria.bestia(#{id})", move: movi ? 1 : 0, step: true }
      pagina_bestia[:var] = [VAR_MEDAJE, bolli] if bolli > 0
      metti(map, evento(id, x, y, [pagina_bestia], "#{specie.to_s.capitalize} selvadego"))
    end
  end
end
