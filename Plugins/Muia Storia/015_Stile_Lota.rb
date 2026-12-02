#===============================================================================
# Muia - Stile lota "Fisso" de base (1.71)
#
# Quando el Pokémon del'avversario va KO, el zogo NO te domanda più se te vol
# cambiar Pokémon prima che l'avversario mandi fora el prossimo: te lo cambi
# dopo, come nei zoghi veri. Vale par i alenadori, le palestre e i capipalestra.
# (Le lote online za le funzionava cussì.)
# Chi vol la domanda come prima, la torna a meter in Opzioni > Stile lotta >
# Scambia. Par i salvataggi veci la conversion xe in Muia Aggiornamenti.
#===============================================================================
class PokemonSystem
  alias muia_stile_initialize initialize unless private_method_defined?(:muia_stile_initialize)

  def initialize
    muia_stile_initialize
    @battlestyle = 1   # 0 = Scambia, 1 = Fisso
  end
end
