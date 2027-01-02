# Versione web: avvio del zogo più svelto.
#
# Prima de partir el zogo ga de compilar tuti i script de Essentials e dei plugin
# (sora 500 file, 7 MB). Co quei pronti el titolo riva do secondi prima. Ma el
# risultato xe sempre quel, quindi se lo prepara una volta sola col motore vero
# (Strumenti/precompila_script.py) e qua se lo mete nel pacheto.
#
#   ruby web/gioca/script_pronti.rb <cartela Data del pacheto> <cartela web/motore>
#
# Ogni script pronto xe ligà al suo sorgente (impronta SHA): se qualchedun cambia
# un plugin e no rifà la preparazion, quel plugin vien compilà all'avvio come
# prima. Se cambia el motore, no se dopra gnente de pronto. I sorgenti resta nel
# pacheto, e se un script pronto no se carica se torna a quei.
require "zlib"
require "digest"

data, motore = ARGV
abort "uso: script_pronti.rb <Data> <web/motore>" if !motore
scripts = File.join(data, "Scripts.rxdata")
plugins = File.join(data, "PluginScripts.rxdata")

lista = Marshal.load(File.binread(scripts))
abort "Script za preparai: no toco gnente" if lista.length < 10

impronta_motore = File.read(File.join(motore, "SHA256SUMS"))[/(\h{64})\s+\S*\.wasm\s*$/, 1]
deposito = {}
ruby = nil
%w[script_essentials.dat script_plugin.dat].each do |nome|
  file = File.join(motore, nome)
  next if !File.exist?(file)
  roba = Marshal.load(Zlib::Inflate.inflate(File.binread(file)))
  if roba[:motore] != impronta_motore
    puts "#{nome}: fato per un altro motore, no lo dopro (rifalo con Strumenti/precompila_script.py)"
    next
  end
  ruby = roba[:ruby]
  deposito.update(roba[:script])
end
if deposito.empty?
  puts "Gnente script pronti: el zogo parti come prima"
  exit
end

def ciave(nome, codice)
  return Digest::SHA256.hexdigest(nome.b + "\0".b + codice.b)
end

pronti = {}
lista.each_with_index do |s, i|
  nome = format("%03d:%s", i, s[1].dup.force_encoding("UTF-8"))
  bin = deposito[ciave(nome, Zlib::Inflate.inflate(s[2]))]
  pronti[nome] = bin if bin
end
puts "Essentials: #{pronti.length} script pronti su #{lista.length}"

# I plugin: al posto del codice una riga che dopra quel pronto
orig = File.binread(plugins)
tuti = fati = 0
elenco = Marshal.load(orig)
elenco.each_with_index do |plugin, n|
  plugin[2].each_with_index do |scr, i|
    tuti += 1
    codice = Zlib::Inflate.inflate(scr[1]).force_encoding(Encoding::UTF_8).gsub("\t", "  ")
    nome = "[#{plugin[0]}] #{scr[0].gsub("\\", '/').split('/')[-1]}"
    bin = deposito[ciave(nome, codice)]
    next if !bin
    fati += 1
    pronti[[n, i]] = bin
    scr[1] = Zlib::Deflate.deflate("MuiaPronti.plugin(#{n}, #{i})")
  end
end
puts "Plugin: #{fati} script pronti su #{tuti}"

CARICA = <<'RUBY'
# Fato de web/gioca/script_pronti.rb
# Memoria: el zogo ga bisogno de 160 MB par i script. Se la cressi a tochi, el
# motor ogni volta la copia in un posto novo e quel vecio resta svodo (200 MB
# butai). Domandandola tuta subito la cressi una volta sola.
begin
  GC.disable
  riserva = String.new(capacity: 100 * 1024 * 1024)
  riserva.clear
rescue NoMemoryError, StandardError
ensure
  GC.enable
end
riserva = nil
module MuiaPronti
  @roba = begin
    r = Marshal.load(Zlib::Inflate.inflate(load_data("Data/ScriptPronti.dat")))
    (r[:ruby] == "#{RUBY_VERSION} #{RUBY_PLATFORM}") ? r[:script] : {}
  rescue StandardError
    {}
  end

  def self.cava(ciave)
    bin = @roba.delete(ciave)
    return bin && RubyVM::InstructionSequence.load_from_binary(bin)
  rescue StandardError
    return nil
  end

  def self.plugin(n, i)
    is = cava([n, i])
    return is.eval if is
    @plugin ||= load_data("Data/PluginWeb.rxdata")
    pl = @plugin[n]
    codice = Zlib::Inflate.inflate(pl[2][i][1]).force_encoding(Encoding::UTF_8).gsub("\t", "  ")
    eval(codice, TOPLEVEL_BINDING, "[#{pl[0]}] #{pl[2][i][0].gsub("\\", '/').split('/')[-1]}")
  end
end
$RGSS_SCRIPTS = load_data("Data/ScriptWeb.rxdata")
$RGSS_SCRIPTS.each_with_index do |s, i|
  nome = format("%03d:%s", i, s[1].dup.force_encoding(Encoding::UTF_8))
  is = MuiaPronti.cava(nome)
  if is
    is.eval
  else
    eval(Zlib::Inflate.inflate(s[2]).force_encoding(Encoding::UTF_8), TOPLEVEL_BINDING.dup, nome, 1)
  end
end
RUBY

File.binwrite(File.join(data, "ScriptWeb.rxdata"), File.binread(scripts))
File.binwrite(File.join(data, "PluginWeb.rxdata"), orig)
File.binwrite(File.join(data, "ScriptPronti.dat"),
              Marshal.dump(Zlib::Deflate.deflate(Marshal.dump({ ruby: ruby, script: pronti }), 9)))
File.binwrite(plugins, Marshal.dump(elenco))
File.binwrite(scripts, Marshal.dump([[1, "Carica", Zlib::Deflate.deflate(CARICA)]]))
