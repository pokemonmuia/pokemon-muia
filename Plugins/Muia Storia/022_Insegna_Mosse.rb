#===============================================================================
# Muia - Insegnar le mosse (MT dala saccoccia e insegnanti), 1.87
#
# Manuel: insegnando Lanciafiamme (MT de Toni) dala saccoccia el zogo se
# piantava apena sielto el Pokémon. In Essentials tuto quel che vien dopo la
# sielta (messagi, "vol dimenticar una mossa?", la schermata dele mosse con un
# altro pbFadeOutIn drento) gira SOPRA la schermata dela squadra ancora verta,
# e nel browser xe quel el punto che se ferma.
#
# Desso la squadra se sera prima: se siegli el Pokémon, la schermata se
# chiude, e i messagi e la schermata dele mosse vien dopo, da soli (come
# quando un Pokémon impara una mossa salendo de livel). Se el Pokémon no pol
# imparar la mossa, se torna ala squadra par sieglierne un altro.
# Se qualcossa se rompi, invece de restar fermi se mostra l'eror e se torna
# ala saccoccia (la MT no se perde).
#===============================================================================
module MuiaInsegna
  module_function

  # La squadra, con ABLE/NOT ABLE/LEARNED: torna l'indice sielto o -1
  def sieglie(move, movelist, ultimo)
    chosen = -1
    pbFadeOutIn do
      scene = PokemonParty_Scene.new
      screen = PokemonPartyScreen.new(scene, $player.party)
      screen.pbStartScene(_INTL("Teach which Pokémon?"), false, pbMoveTutorAnnotations(move, movelist))
      scene.pbSelect(ultimo) if ultimo >= 0 && scene.respond_to?(:pbSelect)
      chosen = screen.pbChoosePokemon
      screen.pbEndScene
    end
    return chosen
  end

  # Motivo par cui el Pokémon no pol imparar la mossa (nil se el pol)
  def no_pol(pokemon, move, movelist)
    movename = GameData::Move.get(move).name
    return _INTL("Eggs can't be taught any moves.") if pokemon.egg?
    return _INTL("Shadow Pokémon can't be taught any moves.") if pokemon.shadowPokemon?
    if movelist && movelist.none? { |j| j == pokemon.species }
      return _INTL("{1} can't learn {2}.", pokemon.name, movename)
    end
    return _INTL("{1} can't learn {2}.", pokemon.name, movename) if !pokemon.compatible_with_move?(move)
    return nil
  end
end

def pbMoveTutorChoose(move, movelist = nil, bymachine = false, oneusemachine = false)
  ret = false
  move = GameData::Move.get(move).id
  movelist.map! { |m| GameData::Move.get(m).id } if movelist.is_a?(Array)
  ultimo = -1
  loop do
    chosen = MuiaInsegna.sieglie(move, movelist, ultimo)
    break if chosen.nil? || chosen < 0
    ultimo = chosen
    pokemon = $player.party[chosen]
    break if !pokemon
    motivo = MuiaInsegna.no_pol(pokemon, move, movelist)
    if motivo
      pbMessage(motivo)
      next   # se torna ala squadra
    end
    imparada = false
    begin
      imparada = pbLearnMove(pokemon, move, false, bymachine)
    rescue StandardError => e
      pbPrintException(e) rescue nil
      pbMessage(_INTL("Qualcossa no xe andà: {1} no ga imparà la mossa. La MT te resta.", pokemon.name)) rescue nil
      break
    end
    next if !imparada   # come in Essentials: se torna ala squadra
    $stats.moves_taught_by_item += 1 if bymachine && $stats
    $stats.moves_taught_by_tutor += 1 if !bymachine && $stats
    pokemon.add_first_move(move) if oneusemachine
    ret = true
    break
  end
  return ret   # se la mossa xe stada imparada
end
