# Pokémon Muia - Mapa del Pokégear, passo 1 de 2.
# Mete insieme tute le mape de fora seguendo PBS/map_connections.txt (come el
# debug "mape colegade") e scrive un JSON con posizion e tile de ognuna.
# Uso (dala cartela del progetto): ruby Strumenti/mapa_mondo/esporta.rb > /tmp/mondo.json
# Po': python3 Strumenti/mapa_mondo/disegna.py /tmp/mondo.json
require_relative "rpg_stub"
require "json"
Dir.chdir(File.expand_path("../..", __dir__))
righe = File.readlines("PBS/map_connections.txt", encoding: "bom|utf-8")
            .reject { |l| l.start_with?("#") || l.strip.empty? }
conns = righe.map { |l| a = l.strip.split(","); [a[0].to_i, a[1].strip, a[2].to_i, a[3].to_i, a[4].strip, a[5].to_i] }
BORDI = (182..193).to_a   # mape de chiusura: no se ghe va, sula mapa del Pokégear no le servi
conns.reject! { |c| BORDI.include?(c[0]) || BORDI.include?(c[3]) }
mape = {}
carica_mapa = ->(id) { mape[id] ||= carica(format("Data/Map%03d.rxdata", id)) }
partenza = 22   # Molo dei Bersaglieri
pos = { partenza => [0, 0] }
coda = [partenza]
until coda.empty?
  a = coda.shift
  conns.each do |c|
    m1, e1, p1, m2, e2, p2 = c
    [[m1, e1, p1, m2, p2], [m2, e2, p2, m1, p1]].each do |x1, ed1, q1, x2, q2|
      next unless x1 == a
      next unless File.exist?(format("Data/Map%03d.rxdata", x2))
      w1 = carica_mapa.(x1).width; h1 = carica_mapa.(x1).height
      w2 = carica_mapa.(x2).width; h2 = carica_mapa.(x2).height
      ax, ay = pos[x1]
      np = case ed1[0].upcase
           when "N" then [ax + q1 - q2, ay - h2]
           when "S" then [ax + q1 - q2, ay + h1]
           when "E" then [ax + w1, ay + q1 - q2]
           when "W" then [ax - w2, ay + q1 - q2]
           end
      next if pos[x2]
      pos[x2] = np
      coda << x2
    end
  end
end
ts = carica("Data/Tilesets.rxdata")
infos = carica("Data/MapInfos.rxdata")
out = {}
pos.each do |id, (x, y)|
  m = carica_mapa.(id)
  t = ts[m.tileset_id]
  ev_tile = m.events.values.map { |e| g = e.pages[0].graphic; g.tile_id > 0 ? [e.x, e.y, g.tile_id] : nil }.compact
  out[id] = { nome: infos[id]&.name.to_s, x: x, y: y, w: m.width, h: m.height,
              tileset: t.tileset_name, autotiles: t.autotile_names, data: m.data.data,
              priorities: t.priorities.data, eventi_tile: ev_tile }
end
puts JSON.dump(out)
