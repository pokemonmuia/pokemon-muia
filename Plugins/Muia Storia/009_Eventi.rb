#===============================================================================
# Muia - Storia: quali personaggi va in quala mapa
#===============================================================================
module MuiaStoria
  # Castello di Muggia: i personagi che iera sula vecia mapa Castel de Muia (114).
  # I Super 4 e el sindaco xe in Muia Mondo.
  def self.zonta_castel(map)
    metti(map, evento(1440, 23, 3, [{}, { var: [VAR_MEDAJE, 4], gfx: "trainer_LEADER_MANDRIOI", cmd: "MuiaStoria.gigi_in_giro" },
                                    { sw: 69 }], "Capopalestra Gigi (in giro)"))
    metti(map, evento(1441, 20, 2, [{ cmd: "MuiaStoria.porton_castel" }], "Porton castel"))
    metti(map, evento(1442, 22, 2, [{ cmd: "MuiaStoria.targa_castel" }], "Targa castel"))
    metti(map, evento(1443, 15, 13, [{ cmd: "MuiaStoria.panorama_castel" }], "Panchina punto panoramico"))
    metti(map, evento(1444, 18, 13, [{ cmd: "MuiaStoria.panorama_castel" }], "Panchina punto panoramico"))
    metti(map, evento(1445, 24, 12, [{ gfx: "NPC 11", cmd: "MuiaStoria.turista_castel" }], "Turista"))
    metti(map, evento(1446, 28, 2, [{ gfx: "NPC 13", cmd: "MuiaStoria.parla_casa(:castel_custode, 0)" }], "Custode del Castel"))
  end

  def self.gigi_in_giro
    dì("GIGI", _INTL("Uuuh! Te go fato paura? Va ben, va ben, torno in palestra."))
    pbFadeOutIn do
      $game_switches[69] = true
      $game_map.need_refresh = true
    end
  end

  def self.porton_castel
    pbMessage(_INTL("El portòn del castel xe serà col luchetto. De là dentro se senti qualchedun che bati sul marmo..."))
  end

  def self.targa_castel
    pbMessage(_INTL("CASTEL DE MUIA. Tirà su nel 1374 dal patriarca Marquardo de Randeck. Visite solo su prenotazion."))
  end

  def self.panorama_castel
    pbMessage(_INTL("PUNTO PANORAMICO. De qua se vedi tuto el golfo: el Mandracchio, el molo e, in fondo, Trieste."))
  end

  def self.turista_castel
    dì("TURISTA", _INTL("Che vista, ah? Me xe passà tuta la fadiga dele scale. Dicono che drento el castel ghe sia un che fa statue..."))
  end

  def self.zonta(map_id, map)
    aggiorna(false)
    case map_id
    when MAPA_PIAZZA
      # Regista dela scena (invisibile, parti da solo quando te esci dal Comun)
      metti(map, evento(1001, 0, 0, [{}, { var: [VAR_TRAMA, 3], trig: 3, cmd: "MuiaStoria.scena_piazza" },
                                     { var: [VAR_TRAMA, 4] }]))
      FOLLA.each do |id, x, y, gfx, dir|
        metti(map, evento(id, x, y, [{}, { var: [VAR_TRAMA, 3], gfx: gfx, dir: dir, through: true },
                                     { var: [VAR_TRAMA, 4] }]))
      end
      # Tubo (compar solo durante la scena)
      metti(map, evento(1010, 34, 9, [{}, { var: [VAR_TRAMA, 3], through: true }, { var: [VAR_TRAMA, 5] }]))
      # La mama coi scarponcini (compar solo durante la scena)
      metti(map, evento(1011, 20, 12, [{}, { var: [VAR_TRAMA, 3], through: true }, { var: [VAR_TRAMA, 5] }]))
    when MAPA_ZUPPO
      metti(map, evento(1020, 7, 4, [{ gfx: "NPC 24", dir: 2, cmd: "MuiaStoria.ornella" }], "Siora Ornella"))
    when MAPA_BLOCO
      # Una casela dentro Via Roma_2 (riga 13): ala riga 14 el zogador riva da
      # Calle Puccini Alta, che xe n'altra mapa, e no se podeva parlarghe (1.53)
      metti(map, evento(1080, 53, 13, [{}, { sw: SW_SFILATA, gfx: TUBO_GRAFICA, dir: 2,
                                             cmd: "MuiaStoria.posto_de_bloco" }], "Tubo (posto de bloco)"))
      metti(map, evento(1081, 54, 13, [{}, { sw: SW_SFILATA, tile: 559, cmd: "MuiaStoria.posto_de_bloco" }]))
    when MAPA_CASTEL
      zonta_castel(map)
    when MAPA_MOLO
      metti(map, evento(1085, 64, 13, [{ gfx: "trainer_SAILOR", dir: 8, cmd: "MuiaStoria.controlor" }],
                        "Controlor del Delfin Verde"))
    # 1.54: la mama no dà più la mapa (tuti sa come che xe fata Muia).
    # L'evento 1095 e lo switch 87 (SW_MAPA) resta liberi: no riusarli.
    end
    if imboscada_da_far(map_id)
      metti(map, evento(1090, 0, 0, [{ trig: 3, through: true, cmd: "MuiaStoria.imboscada" }], "Tubo (imboscada)"))
    end
    zonta_blochi(map_id, map)
    zonta_porte(map_id, map) if respond_to?(:zonta_porte)
    zonta_bar(map_id, map) if respond_to?(:zonta_bar)
    zonta_slucia(map) if map_id == MAPA_SLUCIA
    zonta_frazioni(map_id, map) if respond_to?(:zonta_frazioni)
    zonta_palestra(map_id, map) if respond_to?(:zonta_palestra)
  end
end

EventHandlers.add(:on_game_map_setup, :muia_storia,
  proc { |map_id, map, _tileset|
    MuiaStoria.zonta(map_id, map)
  }
)
