#===============================================================================
# Muia - Personagi: posti e testi cambiai a man
#
# I personagi de Muia Mondo, Muia Storia e Muia Pesca nassi dai plugin. Qua se
# ghe cambia posto, direzion, grafica e parole senza tocar i plugin: le
# modifiche sta in Data/personagi.rxdata, un Hash cussì:
#
#   "posti"  => { "42/902" => { "x" => 46, "y" => 6, "d" => 2, "g" => "NPC 14" } }
#               (mapa/ID; dentro le case mapa/ID/casa, es. "124/1291/piazza_nona";
#               x, y, d e g xe tuti facoltativi)
#   "testi"  => { "frase del plugin" => "frase nova" }            per tuti
#   "propri" => { "frase del plugin" => { "42/902" => "frase" } }  solo per un
#
#   "tolti"  => { "42/902" => true }        cancelai (quei dela storia resta ma no se
#               vedi più: la scena parti pestando la so casela, cussì la storia no se ferma)
#   "copie"  => { "128/5001" => { "da" => "42/902", "x" => 3, "y" => 4, "d" => 2, "g" => "NPC 14" } }
#               copia de un personagio o de una porta (anca de n'altra mapa); ID de 5001 in su
#   Le porte dele cali ga come ID "pX_Y", la casela dove le nassi: "89/p2_9".
#
# Chi che xe tolto de una mapa e copià in te n'altra se porta drio quel che el
# sa: se te lo ga za batù, el resta batù (vedi stato_de).
#
# Se una frase cambia nel plugin, la modifica vecia no fa più gnente.
# La lista de tuti i personagi xe in Strumenti/personagi.json.
#===============================================================================
module MuiaPersonagi
  FILE = "Data/personagi.rxdata"

  PRIMA_COPIA = 5001

  @posti  = {}
  @testi  = {}
  @propri = {}

  def self.carga(dati)
    dati = {} if !dati.is_a?(Hash)
    @posti  = dati["posti"]  || {}
    @testi  = dati["testi"]  || {}
    @propri = dati["propri"] || {}
    @tolti  = dati["tolti"]  || {}
    @copie  = Hash.new { |_h, _k| [] }   # mapa => [[ID, casa, ID vecio, dati], ...]
    @fioi   = {}                         # ciave de chi xe tolto => ciave dela so copia
    @vera   = {}                         # [mapa, ID dela copia] => [mapa, ID vero]
    @stati  = {}                         # [mapa, ID] => [mapa, ID] dove sta el so interutor
    (dati["copie"] || {}).each do |k, c|
      m, id, casa = k.split("/")
      sm, sid, _sc = c["da"].split("/")
      m, id, sm = m.to_i, id.to_i, sm.to_i
      @copie[m] = [] if !@copie.key?(m)
      @copie[m].push([id, casa, c])
      @fioi[c["da"]] ||= k if @tolti[c["da"]]
      next if sid.start_with?("p")
      sid = sid.to_i
      @vera[[m, id]]   = [sm, sid]
      @stati[[m, id]]  = [sm, sid]
      # i comandi scrivi [mapa dove te son, ID vero]
      @stati[[m, sid]] ||= [sm, sid] if m != sm && !sid.between?(1290, 1399) && !sid.between?(1800, 1999)
    end
    @gnente = @testi.empty? && @propri.empty?
  end

  def self.gnente?; return @gnente; end

  def self.ciave(map_id, id)
    ret = "#{map_id}/#{id}"
    casa = (id >= 1200 && id < 1290) || id > 1290 ? casa_de(map_id) : nil
    return casa ? "#{ret}/#{casa}" : ret
  end

  # Le porte ga la ciave in tel nome ("Porta p8_20")
  def self.ciave_ev(map_id, ev)
    return "#{map_id}/#{$1}" if ev.name.to_s =~ /\APorta (p\d+_\d+)\z/
    return ciave(map_id, ev.id)
  end

  def self.casa_de(map_id)
    return nil if !MuiaStoria::INTERNI[map_id]
    return MuiaStoria.casa_atual
  end

  #--- quando la mapa se carica -------------------------------------------------
  # solo: lista de ID, per chi che riva dopo (vedi 041_Isoloto.rb)
  def self.sposta(map_id, map, solo = nil)
    return if @drento
    nove = solo ? [] : fa_copie(map_id, map)   # prima, cussì le copia chi che no xe ancora spostà
    map.events.values.each do |ev|
      next if ev.id < 900 || (solo && !solo.include?(ev.id))
      k = ciave_ev(map_id, ev)
      if @tolti[k]
        storia?(map_id, ev.id) ? scondi(ev, @fioi[k]) : map.events.delete(ev.id)
      elsif (p = @posti[k])
        meti(ev, map_id, map, p, k)
        sera_soto(map, ev)
      end
    end
    nove.each do |ev|
      map.events[ev.id] = ev
      sera_soto(map, ev)
    end
  end

  def self.meti(ev, map_id, map, p, k)
    ev.x = p["x"].clamp(0, map.width - 1) if p["x"]
    ev.y = p["y"].clamp(0, map.height - 1) if p["y"]
    ev.pages.each do |pag|
      # una porta porta drento (e fora) dela casela dove che la xe desso
      (pag.list || []).each do |c|
        next if c.code != 355 || !c.parameters[0].is_a?(String)
        c.parameters = [c.parameters[0].sub(/(MuiaStoria\.entra\(:\w+), \d+, \d+, \d+/) { "#{$1}, #{map_id}, #{ev.x}, #{ev.y}, \"#{k}\"" }]
      end
      g = pag.graphic
      next if g.character_name.to_s == ""
      g.direction      = p["d"] if p["d"]
      g.character_name = p["g"] if p["g"]
    end
  end

  # Una porta messa a man sora una serada: resta solo quela messa a man
  def self.sera_soto(map, ev)
    return if ev.name !~ /\APorta/
    map.events.delete_if do |_id, e|
      e != ev && e.x == ev.x && e.y == ev.y && e.name =~ /\APorta p(\d+)_(\d+)\z/ &&
        $1.to_i == e.x && $2.to_i == e.y && e.pages[0].list.any? { |c| c.parameters[0].to_s.include?("porta_serada") }
    end
  end

  # Chi che ghe servi ala storia: scene, regìe, chi te porta in barca, la Lega
  def self.storia?(map_id, id)
    return false if id.between?(1001, 1018) && map_id != MuiaStoria::MAPA_PIAZZA   # là le xe megapietre
    @storia ||= ((1001..1011).to_a + [1080, 1081, 1085, 1090, 1420, 1802] + (2201..2219).to_a +
                 (2231..2249).to_a + [2255] + MuiaMondo::LEGA.map { |d| d[0] } + [MuiaMondo::SINDACO[0]] +
                 MuiaStoria::SCENE.values.flat_map { |d| d[:gente].map { |g| g[0] } }).to_h { |i| [i, true] }
    return @storia[id]
  end

  # No se lo vedi e no el ocupa posto. Se el xe andà in te n'altra mapa el resta
  # solo come segnaposto, se no la so scena parti co te ghe passi sora.
  def self.scondi(ev, andà_via)
    scena = MuiaStoria::SCENE.values.find { |d| d[:gente].any? { |g| g[0] == ev.id } }
    # se qualchedun dela scena se vedi ancora, se ghe parla a lu
    soli = !scena || scena[:gente].all? { |g| @tolti["#{scena[:mapa]}/#{g[0]}"] }
    ev.pages.each do |pag|
      next if pag.trigger == 3 || pag.trigger == 4
      pag.graphic.character_name = ""
      pag.graphic.tile_id = 0
      pag.through = true
      if andà_via
        pag.list = [RPG::EventCommand.new(0, 0, [])]
      elsif (pag.list || []).length > 1 && soli
        pag.trigger = 1
      end
    end
  end

  #--- copie ----------------------------------------------------------------------
  def self.copia_profonda(ev) = Marshal.load(Marshal.dump(ev))

  def self.fa_copie(map_id, map)
    return [] if !@copie.key?(map_id)
    casa  = casa_de(map_id)&.to_s
    mape  = {}
    return @copie[map_id].filter_map do |id, casa_mia, c|
      next if casa_mia && casa_mia != casa
      sm, sid, casa_sua = c["da"].split("/")
      sm = sm.to_i
      begin
        if sid =~ /\Ap(\d+)_(\d+)\z/
          ev = MuiaStoria.porta_evento(sm, $1.to_i, $2.to_i, id)
          ev.name = "Porta copia"
        else
          eventi = (sm == map_id && casa_sua == casa_mia) ? map.events : (mape[[sm, casa_sua]] ||= origine(sm, casa_sua))
          ev = eventi[sid.to_i]
          next if !ev                  # la storia no xe rivada (o xe za passada) là
          ev = copia_profonda(ev)
          # un ogeto copià (no spostà) se pol ciorlo do volte
          if !@tolti[c["da"]]
            ev.pages.each { |pag| (pag.list || []).each { |cm| cm.parameters = [cm.parameters[0].sub("MuiaStoria.ogeto(#{sid},") { @stati.delete([map_id, id]); "MuiaStoria.ogeto(#{id}," }] if cm.code == 355 && cm.parameters[0].is_a?(String) } }
          end
        end
        ev.id = id
        ev.x = c["x"]
        ev.y = c["y"]
        meti(ev, map_id, map, c, casa_mia ? "#{map_id}/#{id}/#{casa_mia}" : "#{map_id}/#{id}")
        ev
      rescue StandardError
        nil                            # una copia sbagliada no ga de fermar el zogo
      end
    end
  end

  # I eventi de n'altra mapa, come che i saria se te ghe entrassi desso
  def self.origine(map_id, casa)
    porta = $game_variables[MuiaStoria::VAR_PORTA]
    @drento = true
    $game_variables[MuiaStoria::VAR_PORTA] = [0, 0, 0, casa.to_sym] if casa
    map = load_data(sprintf("Data/Map%03d.rxdata", map_id))
    EventHandlers.trigger(:on_game_map_setup, map_id, map, $data_tilesets[map.tileset_id])
    return map.events
  ensure
    $game_variables[MuiaStoria::VAR_PORTA] = porta if casa
    @drento = false
  end

  #--- intanto che se zoga ----------------------------------------------------------
  # Dove sta el interutor de [mapa, ID]: le copie ga quel del vero
  def self.stato_de(map_id, id)
    return @stati[[map_id, id]]
  end

  def self.evento_atual
    return pbMapInterpreter&.get_self
  rescue StandardError
    return nil
  end

  # El personagio cola matricola del plugin: quel che parla desso se el xe una
  # so copia, se no quel vero, se no la so copia in 'sta mapa
  def self.ev(id)
    veri = $game_map.events[id]
    return veri if @vera.empty?
    m = $game_map.map_id
    qua = evento_atual
    return qua if qua && @vera[[m, qua.id]]&.at(1) == id
    return veri if veri
    copia = @vera.find { |(cm, cid), (_sm, sid)| cm == m && sid == id && $game_map.events[cid] }
    return copia ? $game_map.events[copia[0][1]] : nil
  end

  # La mapa de dove che vien el personagio che parla (le tabele xe per mapa)
  def self.mapa_vera
    m = $game_map.map_id
    return m if @vera.empty?
    qua = evento_atual
    return (qua && @vera[[m, qua.id]]&.at(0)) || m
  end

  # Dove xe desso una porta: [mapa, x, y], o nil se nissun la ga mossa
  def self.porta_desso(k)
    d = @posti[k]
    m, id, casa = k.split("/")
    if id.to_i >= PRIMA_COPIA && @copie.key?(m.to_i)
      d = @copie[m.to_i].find { |i, c, _d| i == id.to_i && c == casa }&.at(2)
    end
    return nil if !d
    x0, y0 = (id =~ /\Ap(\d+)_(\d+)\z/) ? [$1.to_i, $2.to_i] : [nil, nil]
    x = d["x"] || x0
    y = d["y"] || y0
    return (x && y) ? [m.to_i, x, y] : nil
  end

  # Le porte spostade a man de 'sta mapa: [[x, y], ...] dela casela dove le nassi
  def self.porte_mosse(map_id)
    return @posti.keys.filter_map { |k| [$1.to_i, $2.to_i] if k =~ /\A#{map_id}\/p(\d+)_(\d+)\z/ }
  end

  # De quanto xe stà spostà un personagio, per le zone dele scene
  def self.mosso(map_id, id, x, y)
    d = @posti["#{map_id}/#{id}"]
    return d ? [(d["x"] || x) - x, (d["y"] || y) - y] : [0, 0]
  end

  def self.testo(t)
    if (soli = @propri[t]) && $game_map && $game_system
      ev = pbMapInterpreter&.get_self
      novo = ev && soli[ciave_ev($game_map.map_id, ev)]
      return novo if novo
    end
    return @testi[t] || t
  rescue StandardError
    return t
  end

  begin
    carga(load_data(FILE))
  rescue StandardError
    carga({})
  end
end

alias muia_personagi_INTL _INTL unless defined?(muia_personagi_INTL)
def _INTL(*arg)
  return muia_personagi_INTL(*arg) if MuiaPersonagi.gnente?
  return muia_personagi_INTL(*arg.map { |a| a.is_a?(String) ? MuiaPersonagi.testo(a) : a })
end

# Dopo che tuti i altri plugin ga messo i sui personagi
EventHandlers.add(:on_game_map_setup, :muia_personagi,
  proc { |map_id, map, _tileset|
    MuiaPersonagi.sposta(map_id, map)
  }
)

# Una copia ga el stesso interutor del vero (batù, ciolto...)
class Game_SelfSwitches
  if !method_defined?(:muia_personagi_leggi)
    alias muia_personagi_leggi []
    alias muia_personagi_scrivi []=
  end

  def [](k)
    v = MuiaPersonagi.stato_de(k[0], k[1])
    return muia_personagi_leggi(v ? [v[0], v[1], k[2]] : k)
  end

  def []=(k, valor)
    v = MuiaPersonagi.stato_de(k[0], k[1])
    muia_personagi_scrivi(v ? [v[0], v[1], k[2]] : k, valor)
  end
end
