# Usato da .github/workflows/pages.yml solo par la version web.
#
# Data/PkmnAnimations.rxdata (animazion dele mosse, Gen 9) xe grando: cargandolo
# intiero el zogo tien in memoria più de 200.000 ogeti par tuta la partida, e
# nel browser ogni pulizia dela memoria (GC) diventa lunga = el zogo scati anca
# fora dele lote. Qua lo dividemo: un elenco dei nomi + ogni animazion come
# stringa Marshal a parte. El plugin "Muia Storia/026_Animazioni_Lizere.rb"
# carga solo l'animazion che serve, quando la serve.
#
#   ruby web/gioca/dividi_animazioni.rb Data/PkmnAnimations.rxdata Data/PkmnAnimations_web.dat
#
# Le classi qua soto xe finte: servi solo a lezer e riscriver i dati uguai.
class PBAnimations < Array; end
class PBAnimation < Array; attr_reader :name; end
class PBAnimTiming; end
class Color; def self._load(s); o = allocate; o.instance_variable_set(:@d, s); o; end; def _dump(_l); @d; end; end
class Tone;  def self._load(s); o = allocate; o.instance_variable_set(:@d, s); o; end; def _dump(_l); @d; end; end
class Table; def self._load(s); o = allocate; o.instance_variable_set(:@d, s); o; end; def _dump(_l); @d; end; end
module RPG; class AudioFile; end; class SE < AudioFile; end; end

src, dst = ARGV
anims = File.open(src, "rb") { |f| Marshal.load(f) }
list = anims.instance_variable_get(:@array) || anims.to_a
names = list.map { |a| a ? a.name.to_s : nil }
blobs = list.map { |a| a ? Marshal.dump(a) : nil }
File.binwrite(dst, Marshal.dump([names, blobs]))
warn "Animazion divise: #{names.compact.size} (#{File.size(src)} -> #{File.size(dst)} byte)"
