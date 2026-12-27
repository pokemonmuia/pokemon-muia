#===============================================================================
# Musica par ogni mapa, senza tocar i file .rxdata dele mape.
# Mape vizine = stessa musica, cussì passando de una a l'altra no la se ferma.
# Cambia solo tra fora e dentro, o vizin al mar.
# Par cambiar: cambia el nome del brano (file in Audio/BGM, senza estension).
#===============================================================================
module MuiaMusica
  VOLUME = 80

  # zona => [musica de zorno, musica de note (nil = la stessa)]
  ZONE = {
    :mar     => ["Lerucean Town", "Radio - Lullaby"],
    :zentro  => ["Cedolan City",  "Lappet Town"],
    :fora    => ["Route 1",       "Lappet Town"],
    :castel  => ["Tiall",         nil],
    :vecia   => ["Natural Park",  "Lappet Town"],
    :casa    => ["Lappet Town",   nil],
    :bar     => ["Safari Zone",   nil],
    :comun   => ["Lab",           nil],
    :palestra => ["Gym",          nil],
    :isole   => ["Islands",       nil],
    :centro  => ["Poke Center",   nil],
    :market  => ["Poke Mart",     nil]
  }

  # numero mapa => zona
  MAPE = {
    # Mar, moli e porto
    22 => :mar, 48 => :mar, 76 => :mar, 43 => :mar, 77 => :mar, 79 => :mar,
    78 => :mar, 81 => :mar, 82 => :mar, 83 => :mar, 87 => :mar, 128 => :mar,
    # Zentro storico
    42 => :zentro, 32 => :zentro, 84 => :zentro, 85 => :zentro, 86 => :zentro,
    92 => :zentro, 89 => :zentro, 90 => :zentro, 91 => :zentro, 93 => :zentro,
    113 => :zentro, 130 => :zentro, 132 => :zentro, 133 => :zentro,
    # Strade fora del zentro
    88 => :fora, 94 => :fora, 95 => :fora, 96 => :fora, 97 => :fora,
    98 => :fora, 99 => :fora, 100 => :fora, 101 => :fora, 102 => :fora,
    103 => :fora, 104 => :fora, 105 => :fora, 106 => :fora, 107 => :fora,
    108 => :fora, 109 => :fora, 110 => :fora, 134 => :fora,
    # Posti speciali
    131 => :castel, 129 => :vecia,
    # Dentro
    3 => :casa, 123 => :casa, 124 => :casa, 125 => :casa,
    80 => :bar, 126 => :bar, 127 => :bar,
    4 => :comun, 115 => :palestra
  }

  # Isole dele palestre (028_Isole.rb): isola, palestra, Centro e Market
  (135..141).each { |m| MAPE[m] = :isole }
  (163..181).each { |m| MAPE[m] = :isole }   # el mar in mezo
  (142..148).each { |m| MAPE[m] = :palestra }
  (149..155).each { |m| MAPE[m] = :centro }
  (156..162).each { |m| MAPE[m] = :market }

  def self.zona(map_id)
    z = MAPE[map_id]
    z ? ZONE[z] : nil
  end
end

# Note: el motor cambia musica de note da solo
MuiaMusica::MAPE.each do |map_id, z|
  day, night = MuiaMusica::ZONE[z]
  next if night.nil? || night == day
  DynamicMusic::DAY_NIGHT_MAPS[map_id] = { day: day, night: night }
end

class Game_Map
  alias muia_musica_setup setup unless method_defined?(:muia_musica_setup)

  def setup(map_id)
    muia_musica_setup(map_id)
    z = MuiaMusica.zona(map_id)
    return if z.nil? || @map.nil?
    @map.autoplay_bgm = true
    @map.bgm = RPG::AudioFile.new(z[0], MuiaMusica::VOLUME, 100)
  end
end
