# Fa la lista dei personagi che i plugin meti sule mape (no i xe nei file
# Data/MapXXX.rxdata): dove i xe, che grafica i ga e cossa i disi.
#
#   ruby Strumenti/personagi.rb      -> Strumenti/personagi.json
#
# Parti da solo in fondo a Strumenti/compila_plugin.rb. Le modifiche ai posti
# e ai testi sta in Data/personagi.rxdata (plugin "Muia Personagi").
# Dopra i plugin veri con un finto RPG Maker intorno, senza verzer el zogo.
require "json"
require "set"
RAD = File.expand_path("..", __dir__)

#--- finto RPG Maker ----------------------------------------------------------
class Table
  attr_reader :x, :y, :z
  def self._load(s) = allocate.tap { |t| t.carica(s) }
  def carica(s)
    @x, @y, @z = s.unpack("l<5")[1..3]
    @d = s[20..].unpack("s<*")
  end
  def [](x, y = 0, z = 0) = @d[x + @x * (y + @y * z)]
end
class Color; def self._load(_s) = allocate; end
class Tone; def self._load(_s) = allocate; end
module RPG
  class Map; attr_accessor :events, :data, :width, :height, :tileset_id; end
  %w[MapInfo AudioFile].each { |c| const_set(c, Class.new) }
  class MoveRoute; attr_accessor :repeat, :skippable, :list; end
  class MoveCommand; def initialize(*) = nil; end
  class EventCommand
    attr_accessor :code, :indent, :parameters
    def initialize(c = 0, i = 0, p = []) = (@code, @indent, @parameters = c, i, p)
  end
  class Event
    attr_accessor :id, :name, :x, :y, :pages
    def initialize(x, y) = (@id, @name, @x, @y, @pages = 0, "", x, y, [Page.new])
    class Page
      attr_accessor :condition, :graphic, :move_type, :move_speed, :move_frequency, :move_route, :walk_anime,
                    :step_anime, :direction_fix, :through, :always_on_top, :trigger, :list
      def initialize = (@condition, @graphic, @list, @trigger = Condition.new, Graphic.new, [], 0)
      class Condition
        attr_accessor :switch1_valid, :switch2_valid, :variable_valid, :self_switch_valid, :switch1_id, :switch2_id,
                      :variable_id, :variable_value, :self_switch_ch
      end
      class Graphic
        attr_accessor :tile_id, :character_name, :character_hue, :direction, :pattern, :opacity, :blend_type
        def initialize = (@tile_id, @character_name, @direction = 0, "", 2)
      end
    end
  end
end
module EventHandlers; def self.add(*) = nil; end
module GameData; class Species; end; end
class PokemonEncounters
  def has_encounter_type?(*) = false
  def choose_wild_pokemon(*) = nil
end
class Zogador; def badge_count = 8; def party = []; end
def _INTL(s, *a) = s.gsub(/\{(\d+)\}/) { a[$1.to_i - 1].to_s }
class Game_SelfSwitches; def [](_k) = nil; def []=(_k, v); v; end; end
def load_data(_f) = raise("no")
module MenuHandlers; def self.add(*) = nil; end
class Battle; def self.method_missing(*) = nil; end
def pbResolveBitmap(f) = File.file?(File.join(RAD, f + ".png"))
$player = Zogador.new
$game_variables = Hash.new(0)
$game_switches = {}
$game_self_switches = {}

STORIA = %w[001_Base 002_Tubo 003_Scene 004_Barriere 005_Porte 006_Bar 007_Soldi 008_Frazioni 009_Eventi 011_Campari 014_Palestra 018_Pesca 024_Piazza_SLucia 033_Dati_Palestre 028_Isole 029_Motor_Scene 030_Scout 031_Copa 032_Mission_Scenete 034_Final 035_Mar 036_Dati_Mar 037_Squadre 038_Sindaco 039_Marea 041_Isoloto 042_Zente]
FILES = ["Plugins/Muia Mondo/script.rb"] + STORIA.map { |f| "Plugins/Muia Storia/#{f}.rb" } + ["Plugins/Muia Componenti/005_Mega.rb"]
# i plugin rifà anca metodi de Essentials che qua no ghe xe: se ne meti de finti
$VERBOSE = nil
FILES.each do |f|
  load File.join(RAD, f)
rescue NameError => e
  raise if e.message !~ /undefined method [`'](\S+)' for class [`'](\S+)'/
  Object.const_get($2).define_method($1.to_sym) { |*| nil }
  retry
end
load File.join(RAD, "Plugins/Muia Personagi/001_Personagi.rb")
module MuiaMondo; def self.alenador_visibile?(_c) = true; end
module MuiaStoria
  def self.aggiorna(*) = nil
  def self.telefonada_da_far? = true
  def self.bestia_in_giro?(_id) = true
  def self.imboscada_da_far(m) = IMBOSCADE.find { |d| d[0] == m }
  # el final: tuti quei che ghe xe solo co la marea xe su e sul isoloto
  def self.marea? = false
  def self.marea_alta? = $marea ? true : false
  def self.isoloto_su?(m) = $marea && m == MAPA_MOLO
  def self.scena_fata?(c) = $marea && c == :isoloto
  def self.leggendario? = false
  def self.capi_de_ciamar? = false
  def self.squadra = "cinghio"
  def self.zonta_amici(*) = nil
end

#--- testi scriti nei metodi: { "metodo" => [[chi, testo] o :altro_metodo] } ---
METODI = {}
def testo(n) = n.is_a?(RubyVM::AbstractSyntaxTree::Node) && n.type == :STR ? n.children[0] : nil
def intl(n)
  return nil if !n.is_a?(RubyVM::AbstractSyntaxTree::Node) || n.type != :FCALL || n.children[0] != :_INTL
  testo(n.children[1]&.children&.at(0))
end
def zerca(n, out)
  return if !n.is_a?(RubyVM::AbstractSyntaxTree::Node)
  if %i[FCALL VCALL CALL].include?(n.type)
    nome, arg = n.type == :CALL ? n.children[1, 2] : n.children
    args = arg.is_a?(RubyVM::AbstractSyntaxTree::Node) ? arg.children : []
    if nome == :dì && (t = intl(args[1]))
      out << [testo(args[0]), t]
      args[1].children[1].children[1..].each { |c| zerca(c, out) }
      return
    end
    out << [nil, args[0].children[0]] if nome == :_INTL && testo(args[0])
    out << nome
  end
  n.children.each { |c| zerca(c, out) }
end
def metodi(n)
  return if !n.is_a?(RubyVM::AbstractSyntaxTree::Node)
  if %i[DEFS DEFN].include?(n.type)
    nome, corpo = n.type == :DEFS ? n.children[1, 2] : n.children
    zerca(corpo, METODI[nome] ||= [])   # un metodo rifato con alias tien le frasi vecie
  else
    n.children.each { |c| metodi(c) }
  end
end
FILES.each { |f| metodi(RubyVM::AbstractSyntaxTree.parse(File.read(File.join(RAD, f), encoding: "UTF-8"))) }
def testi_de(nome, visti = Set.new)
  return [] if !METODI[nome] || !visti.add?(nome)
  METODI[nome].flat_map { |x| x.is_a?(Symbol) ? testi_de(x, visti) : [x] }
end

# Le righe [personagio, "NOME", "frase"] dele scene (vedi 029_Motor_Scene.rb)
RIGHE = {}
def zerca_righe(n, out)
  return if !n.is_a?(RubyVM::AbstractSyntaxTree::Node)
  if %i[LIST ARRAY].include?(n.type) && n.children.compact.length == 3 && testo(n.children[2])
    out << [testo(n.children[1]), testo(n.children[2])]
  end
  n.children.each { |c| zerca_righe(c, out) }
end
def righe_metodi(n)
  return if !n.is_a?(RubyVM::AbstractSyntaxTree::Node)
  if n.type == :DEFS then zerca_righe(n.children[2], RIGHE[n.children[1]] = [])
  else n.children.each { |c| righe_metodi(c) }
  end
end
FILES.each { |f| righe_metodi(RubyVM::AbstractSyntaxTree.parse(File.read(File.join(RAD, f), encoding: "UTF-8"))) }
def testi_scena(nome) = RIGHE[nome] || []

#--- cossa che el disi, dal comando del'evento --------------------------------
MM = MuiaMondo
MS = MuiaStoria
MI = MuiaIsole
def frasi(cmd)
  return [nil, []] if !cmd || cmd !~ /\A(\w+)\.([^(\s]+)(?:\((.*)\))?\z/m
  met = $2.to_sym
  a = $3 ? eval("[#{$3}]") : []
  c = ->(chi, *t) { t.flatten.compact.map { |x| [chi, x] } }
  base = testi_de(met)
  case met
  when :vecia
    nome = MM::VECIE.find { |v| v[0] == a[0] }[4]
    [nome, base.map { |_, t| [nome, t] }]
  when :market
    tipo = MM::MARKET.find { |v| v[0] == a[0] }[4]
    [{ tabachin: "Tabachin", grande: "Magazin Grande" }[tipo] || "Botega", [base[{ tabachin: 0, grande: 1 }[tipo] || 2]]]
  when :alenador
    d = MM::ALENADORI.find { |v| v[0] == a[0] }
    [d[5], c.("prima dela lota", d[7]) + c.("dopo la lota", d[8])]
  when :lega
    d = MM::LEGA.find { |v| v[0] == a[0] }
    [d[4], c.("prima dela lota", d[6]) + c.("dopo la lota", d[7]) + base.first(2)]
  when :sindaco
    d = MM::SINDACO
    [d[4], c.("prima dela lota", d[6]) + c.("dopo la lota", d[7]) + base]
  when :banditor then ["Banditor", base + c.("consilio in base ai bolli", MM::CONSIGLI)]
  when :palestra_lota
    d = MS::PALESTRA_ALENADORI[a[0]][a[1]]
    [d[1], c.("prima dela lota", d[3]) + c.("dopo la lota", d[4])]
  when :spetador then ["Spetador dela sfilata", c.(nil, MS::FRASI_SPETADORI[a[0] % MS::FRASI_SPETADORI.length])]
  when :transenna then ["Transenna", base]
  when :porta_serada then ["Porta serada", c.(nil, MS::FRASI_PORTE[(a[0] * 31 + a[1] * 7 + a[2] * 13) % MS::FRASI_PORTE.length])]
  when :entra then ["Porta: #{a[0].to_s.tr('_', ' ')}", []]
  when :esci then ["Uscida", []]
  when :parla_casa
    return ["Memo el Ricordamosse", testi_de(:ricordamosse)] if a[0] == :ricordamosse
    d = MS::CASE[a[0]][1][a[1]]
    [nil, c.(nil, d[4])]
  when :bar_parla
    r = a[0] == :zuppo ? MS::ZUPPO[a[1]][5] : MS::BAR[a[0]][1][a[1]][4]
    case r
    when :pkmn, :pkmn_rion then ["Venditor de Pokémon", testi_de(:vendi_pokemon)]
    when :mt      then ["Professor dele machine", testi_de(:vendi_mt)]
    when :scambi  then ["Scambista", testi_de(:scambio)]
    when :barista
      i = { bar_tendarossa: 0, bar_jimmy: 1 }[a[0]] || 2
      [i == 0 ? "Henry" : "Barista", [testi_de(:barista)[i]]]
    when :campari then ["Vecio del bar", testi_de(:vecio_campari)]
    else [nil, c.(nil, r)]
    end
  when :marinaio
    d = MuiaPesca::MARINAI.find { |v| v[0] == a[0] }
    sup = d[5] == :SUPERROD
    [d[7], base.map { |_, t| [d[7], t] }]
  when :bestia
    m = MuiaMar::BESTIE.find { |v| v[0] == a[0] }   # quei del mar (035_Mar.rb)
    [nil, c.(nil, m ? MuiaMar::FRASI[m[4]] : MS::BESTIE_SLUCIA.find { |v| v[0] == a[0] }[8])]
  when :conta        # zente sule isolete del mar
    a[0] == :pirata ? ["Pirata", testi_de(:pirata)] : [nil, c.(nil, MuiaMar::TESTI[a[0]][2])]
  when :parla        # gente su le isole, nei Centri e nei Market
    [nil, c.(nil, MI::GENTE[$mapa][a[0]][4])]
  when :cartel then ["Cartel", c.(nil, MI::CARTEI[$mapa][2])]
  when :guardian then ["Guardian", c.("Guardian", MI::GUARDIANI[$mapa]) + base]
  when :zente
    d = MS::ZENTE_VIE.find { |v| v[0] == a[0] }
    chi, frase = d[5] ? [nil, d[6]] : d[6].split(": ", 2)
    [chi ? chi.capitalize : "#{d[5].to_s.capitalize} selvadego", c.(chi, frase)]
  when :cartel_sportelo then ["Sportelo", base]
  when :gasparo then ["Profesor Gasparo", base]
  when :balon then ["Megapietra per tera", []]
  when :capo_isoloto then [a[0] ? "El tuo capo (isoloto)" : "El altro capo (isoloto)", base]
  when :leggendario then ["Leggendario (isoloto)", base]
  when :ogeto then ["Ogeto: #{a[1]}", []]
  when :tomba then ["Tomba", c.(nil, MI::TOMBE[a[0]])]
  when :telefonada then ["Telefonada dopo ogni bollo", base + MS::TELEFONADE.compact.flatten(1)]
  when :imboscada
    [nil, []]
  when :scena        # capitoli e scenete: tuta la scena, uguale per tuta la gente
    ["Scena: #{a[0].to_s.tr("_", " ")}", testi_de(:"scena_#{a[0]}") + testi_scena(:"scena_#{a[0]}")]
  when :scout_lota
    d = MS::SCOUT.find { |v| v[0] == a[0] }
    ["Scout #{d[6]}", c.("prima dela lota", d[9]) + c.("dopo la lota", d[10]) + c.("indizio de Ucra e Josef", d[8])]
  else [nil, base]
  end
end

NOMI = { 1001 => "Scena in piazza (parti da sola)", 1010 => "Tubo (riva nela scena)", 1011 => "Mama (riva nela scena)",
         1020 => "Siora Ornella", 1080 => "Tubo (posto de bloco)", 1081 => "Transenna de Tubo", 1085 => "Controlor del Delfin Verde", 1802 => "Controlor del Delfin Verde",
         1090 => "Tubo (imboscada)" }
(1002..1009).each { |i| NOMI[i] = "Folla in piazza" }
[1061, 1062, 1064, 1065, 1066].each { |i| NOMI[i] = "Mulo del rion" }
NOMI[1063] = "Capo del rion"
[1171, 1174].each { |i| NOMI[i] = "Pescador sul molo" }
[1172, 1173].each { |i| NOMI[i] = "Transenna dei pescadori" }
[*1181..1183, *1431..1435].each { |i| NOMI[i] = "Corda del Castel" }
NOMI.update(1441 => "Porton del Castel", 1442 => "Targa del Castel", 1443 => "Panchina con vista",
            1444 => "Panchina con vista", 1445 => "Turista", 1446 => "Custode del Castel")
NOMI.update(2237 => "Pescador col canoto", 2243 => "Pescador col canoto (isoloto)", 2255 => "Dei ian (riva al Castel)")
(1191..1194).each { |i| NOMI[i] = "Frana per Lazzareto" }
(1411..1414).each { |i| NOMI[i] = "Bariera per Muggia Vecia" }
[1404, 1405, *1455..1458].each { |i| NOMI[i] = "Ogeto per tera" }
# no se move: i posti xe decisi dala scena, dala mapa o dal zogo
def fisso(id)
  case id
  when 1001, 1010, 1011, 1090, 1420 then "scena"
  when 2231..2239, 2243..2249, 2255 then "scena"
  when 1820..1999 then "mapa"          # i enigmi dele palestre: i funziona solo in te la sua mapa
  when 1290, 1300..1399 then "porta"
  end
end
def quando(id, ev)
  MM::ALENADORI.each do |d|
    next if d[0] != id
    r = d[-1]
    return "dopo #{r[0] >= 7 ? 'el posto de bloco de Tubo' : 'la scena in piazza'}" + (r[1] > 0 ? " e #{r[1]} boll#{r[1] == 1 ? 'o' : 'i'}" : "")
  end
  case id
  when 961..965 then "con 8 bolli"
  when 1002..1011 then "solo durante la scena in piazza"
  when 1080, 1081, 1101..1170 then "fin che no te passi Tubo"
  when 1171..1180 then "prima dela 3a medaja"
  when 1181..1183, 1431..1435 then "prima dela 4a medaja"
  when 1411..1414 then "prima del 2o bollo"
  when 1463 then "con 3 bolli, fin che no te lo ciapi"
  when 1462 then "fin che no te lo ciapi"
  when 2237 then "co la marea xe su"
  when 2243..2247 then "sul isoloto, al final"
  when 1061..1066 then "fin che no te bati el capo del rion"
  when 1601..1621 then "fin che se zoga coi scout (dopo 1 bollo)"
  when 1640..1799
    d = MS::SCENE.values.find { |v| v[:gente].any? { |g| g[0] == id } }
    "scena dela storia, dopo #{d[:bolli]} boll#{d[:bolli] == 1 ? 'o' : 'i'}" if d
  when 1500, 1501 then "prima del primo bollo"
  end
end

lista = []
zonta = lambda do |id_mapa, casa|
  map = Marshal.load(File.binread(File.join(RAD, "Data", format("Map%03d.rxdata", id_mapa))))
  veci = map.events.keys.to_set
  $mapa = id_mapa
  [MuiaMondo, MuiaStoria, MuiaPesca, MuiaIsole, MuiaMar, MuiaMega].each { |m| m.zonta(id_mapa, map) }
  $marea = true
  MuiaStoria.zonta_marea(id_mapa, map)
  MuiaStoria.zonta_isoloto(id_mapa, map)
  $marea = false
  map.events.each do |id, ev|
    next if veci.include?(id)
    # le porte serade le trova l'editor de solo, vardando el disegno dela mapa
    ciave = ev.name[/\APorta (p\d+_\d+)\z/, 1]
    next if ciave && ev.pages[0].list[0].parameters[0].include?("porta_serada")
    next if casa && id == 1290 && casa != MS::CASE.keys.concat(MS::BAR.keys).find { |k| (MS::CASE[k] || MS::BAR[k])[0] == id_mapa }
    pag = ev.pages.find { |p| p.graphic.character_name != "" || p.graphic.tile_id > 0 } || ev.pages.find { |p| p.list.length > 1 } || ev.pages[0]
    # tuti i comandi dele pagine, senza dopi
    cmds = ev.pages.flat_map { |p| p.list.select { |c| c.code == 355 }.map { |c| c.parameters[0] } }.uniq
    nome = nil
    testi = []
    cmds.each { |c| n, t = frasi(c); nome ||= n; testi.concat(t) }
    mega = ev.name.start_with?("Muia Mega")     # 976-1018: i stessi numeri dela piazza, in altre mape
    if id == 1001 && !mega then testi = testi_de(:scena_piazza) + MS::BISBIGLI
    elsif id == 1090
      d = MS::IMBOSCADE.find { |v| v[0] == id_mapa }
      testi = d[3].map { |t| ["prima dela lota", t] } + d[4].map { |t| ["dopo la lota", t] }
    end
    testi = testi.compact.reject { |_, t| t.nil? || t.empty? || t =~ /\A[\s{}\d:().\\n]*\z/ }.uniq { |_, t| t }
    nome = (NOMI[id] unless mega) || nome || (testi.map(&:first).compact.tally.max_by(&:last)&.first) || ev.name
    nome = ev.name if nome.start_with?("Muia ") && !ev.name.start_with?("Muia ")
    nome = casa.to_s.tr("_", " ").capitalize if nome.start_with?("Muia ") && casa
    r = { m: id_mapa, id: ciave || id, n: nome, x: ev.x, y: ev.y, d: pag.graphic.direction, g: pag.graphic.character_name, t: pag.graphic.tile_id, testi: testi }
    r[:casa] = casa if casa && id != 1290
    r[:q] = quando(id, ev) if !mega && quando(id, ev)
    f = (fisso(id) unless mega) || ("porta" if cmds.any? { |c| c.start_with?("MuiaStoria.entra(") })
    r[:f] = f if f
    r[:s] = 1 if MuiaPersonagi.storia?(id_mapa, id)
    lista << r
  end
end
Dir[File.join(RAD, "Data", "Map[0-9][0-9][0-9].rxdata")].sort.each do |f|
  id = f[/Map(\d+)/, 1].to_i
  case_qua = (MS::CASE.to_a + MS::BAR.to_a).select { |_, d| d[0] == id }.map(&:first)
  if MS::INTERNI[id]
    case_qua.each do |k|
      $game_variables[MS::VAR_PORTA] = [0, 0, 0, k]
      zonta.(id, k)
    end
  else
    zonta.(id, nil)
  end
end
# le porte che verzi ma che no ga più el disegno: se pol tirarle sula porta nova
MS::PORTE_VERTE.each do |(m, x, y), chi|
  next if lista.any? { |r| r[:m] == m && r[:id] == "p#{x}_#{y}" }
  lista << { m: m, id: "p#{x}_#{y}", n: "Porta: #{chi.to_s.tr('_', ' ')}", x: x, y: y, d: 2, g: "", t: 0, testi: [], f: "porta", persa: 1 }
end
# per l'editor: come trovar le porte serade e chi che ghe disi cossa
lista.unshift({ m: 0, porte: { tile: MS::TILE_PORTE, mape: MS::MAPE_FORA, frasi: MS::FRASI_PORTE }, stanze: MS::INTERNI.keys })
File.write(File.join(__dir__, "personagi.json"), "[\n" + lista.map { |r| JSON.generate(r) }.join(",\n") + "\n]\n")
lista.shift
puts "personagi.json: #{lista.length} personagi, #{lista.sum { |r| r[:testi].length }} testi"
