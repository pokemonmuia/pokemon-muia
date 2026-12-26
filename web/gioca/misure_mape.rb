# Versione web: misure (larghezza, altezza) de tute le mape in un file solo.
# Senza, apena parti la partita el zogo ga de verzer tute le mape colegade (44)
# solo per saver quanto grande che le xe. Fato a ogni publicazion, quindi xe
# sempre giusto; su Game.exe el file no ghe xe e va come prima.
#
#   ruby web/gioca/misure_mape.rb <cartela Data del pacheto>
class Table; def self._load(_s); return new; end; end
class Color; def self._load(_s); return new; end; end
class Tone;  def self._load(_s); return new; end; end

# Le classi RPG::... no servi: se le inventa vode man man che le vien fora
def carica(file)
  Marshal.load(File.binread(file))
rescue ArgumentError => e
  raise if e.message !~ /undefined class\/module (\S+)/
  qua = Object
  $1.split("::").each do |n|
    qua.const_set(n, Class.new) if !qua.const_defined?(n, false)
    qua = qua.const_get(n)
  end
  retry
end

data = ARGV[0] or abort "uso: misure_mape.rb <Data>"
misure = {}
Dir[File.join(data, "Map[0-9][0-9][0-9].rxdata")].sort.each do |f|
  m = carica(f)
  misure[f[/Map(\d+)/, 1].to_i] = [m.instance_variable_get(:@width), m.instance_variable_get(:@height)]
end
File.binwrite(File.join(data, "MisureMape_web.dat"), Marshal.dump(misure))
puts "Misure de #{misure.length} mape"
