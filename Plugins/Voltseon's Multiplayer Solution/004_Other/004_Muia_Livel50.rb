#===============================================================================
# Muia - Lote online a livel 50 (1.69)
#
# In ogni lota online (anca quela a quatro) tuti i Pokémon sielti, i tui e
# quei dei altri, va in campo al livel 50 e coi PS pieni, cussì la lota xe
# sempre giusta, anca se un ga Pokémon al 10 e l'altro al 90.
# Se dopra una COPIA: dopo la lota i Pokémon veri resta come i iera
# (livel, PS, oggetti). Tuti i zogadori fa la stessa roba sule stesse
# squadre, quindi le lote resta sincronizade.
#===============================================================================
module VMS
  LIVEL_LOTE_ONLINE = 50

  def self.muia_livel50(party)
    return party unless party.is_a?(Array)
    return party.map do |pk|
      next pk unless pk.is_a?(Pokemon)
      c = Marshal.load(Marshal.dump(pk))
      next c if c.egg?
      c.level = LIVEL_LOTE_ONLINE
      c.calc_stats
      c.heal
      c
    end
  end
end
