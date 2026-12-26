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
# Se una frase cambia nel plugin, la modifica vecia no fa più gnente.
# La lista de tuti i personagi xe in Strumenti/personagi.json.
#===============================================================================
module MuiaPersonagi
  FILE = "Data/personagi.rxdata"

  @posti  = {}
  @testi  = {}
  @propri = {}

  def self.carga(dati)
    dati = {} if !dati.is_a?(Hash)
    @posti  = dati["posti"]  || {}
    @testi  = dati["testi"]  || {}
    @propri = dati["propri"] || {}
    @gnente = @testi.empty? && @propri.empty?
  end

  def self.gnente?; return @gnente; end

  def self.ciave(map_id, id)
    ret = "#{map_id}/#{id}"
    casa = (id >= 1200 && id < 1290) || id > 1290 ? casa_de(map_id) : nil
    return casa ? "#{ret}/#{casa}" : ret
  end

  def self.casa_de(map_id)
    return nil if !MuiaStoria::INTERNI[map_id]
    return MuiaStoria.casa_atual
  end

  def self.sposta(map_id, map)
    return if @posti.empty?
    map.events.each do |id, ev|
      next if id < 900
      p = @posti[ciave(map_id, id)]
      next if !p
      ev.x = p["x"].clamp(0, map.width - 1) if p["x"]
      ev.y = p["y"].clamp(0, map.height - 1) if p["y"]
      ev.pages.each do |pag|
        g = pag.graphic
        next if g.character_name.to_s == ""
        g.direction      = p["d"] if p["d"]
        g.character_name = p["g"] if p["g"]
      end
    end
  end

  def self.testo(t)
    if (soli = @propri[t]) && $game_map && $game_system
      ev = pbMapInterpreter&.get_self
      novo = ev && soli[ciave($game_map.map_id, ev.id)]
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
