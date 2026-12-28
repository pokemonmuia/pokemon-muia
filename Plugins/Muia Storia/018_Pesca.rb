#===============================================================================
# Muia - Pesca (1.75): ami regalai e pessi più rari con l'amo più bon
#
# - MAURETTO (Mandracchio, mapa 76, evento 1) dopo che te ghe parli el te
#   regala la Cana Vecia (Old Rod). La riga vien zontada a l'evento quando la
#   mapa se carica: el file Map076.rxdata no vien tocà.
# - Do marinai sui moli (eventi zontai come quei de Muia Mondo, ID novi):
#     973 Marinaio Tonin, Molo dei Bersaglieri: Cana Bona (Good Rod), 3 bolli
#     974 Capitan Bortolo, Punta Molo C. Colombo: Super Amo (Super Rod), 6 bolli
# - Rarità: più bon xe l'amo, più rari xe i Pokémon che abbocca (vedi PESCA).
# - Magikarp shiny: con el Super Amo xe molto più facile (SHINY_MAGIKARP).
# - Dove che manca la tabela del Super Amo (o de la Cana Bona) in
#   PBS/encounters.txt, se usa quela de l'amo de soto.
#===============================================================================
module MuiaPesca
  CANE = [:OLDROD, :GOODROD, :SUPERROD]

  # Se una mapa no ga la tabela de 'sto amo, se usa quela de l'altro
  RISERVA = { :SuperRod => :GoodRod, :GoodRod => :OldRod }

  # Par ogni amo:
  #   cambio    = su 100 pessi, quanti vien dala lista grande de Pokémon d'acqua
  #               (i altri xe quei dela tabela dela mapa)
  #   catch_min = solo specie con catch rate >= de questo (più alto = più comuni)
  #   peso      = :comuni (i comuni esce de più), :pari (tuti uguali),
  #               :rari (i rari esce de più)
  PESCA = {
    :OldRod   => { cambio: 20, catch_min: 190, peso: :comuni },
    :GoodRod  => { cambio: 35, catch_min: 75,  peso: :pari },
    :SuperRod => { cambio: 50, catch_min: 0,   peso: :rari }
  }

  # Magikarp shiny: 1 su N (normal Essentials xe 1 su 4096)
  SHINY_MAGIKARP = { :OldRod => 300, :GoodRod => 100, :SuperRod => 16 }

  # Regali sui moli: [ID, mapa, x, y, direzion, amo, bolli minimi, nome]
  MARINAI = [
    [973, 22, 33, 11, 4, :GOODROD,  3, "Marinaio Tonin"],
    [974, 78, 52,  5, 2, :SUPERROD, 6, "Capitan Bortolo"]
  ]

  MAURETTO_MAPA   = 76
  MAURETTO_EVENTO = 1
  MAURETTO_COMANDO = "MuiaPesca.mauretto"

  module_function

  # Amo che se sta usando adesso (nil se no se pesca)
  def canna
    t = $game_temp&.encounter_type
    return PESCA.key?(t) ? t : nil
  end

  #-----------------------------------------------------------------------------
  # Rarità del pesse (ciamà da MuiaStoria.cambia_selvadego)
  #-----------------------------------------------------------------------------
  def pesca(encounter, amo)
    regole = PESCA[amo]
    return if !regole || !encounter || !encounter[0]
    return if rand(100) >= regole[:cambio]
    lista = MuiaStoria::SELVADEGHI_PESCA.select do |s|
      d = GameData::Species.try_get(s)
      d && d.catch_rate >= regole[:catch_min] && !MuiaStoria::LEGGENDARI_SELVADEGHI.include?(s)
    end
    return if lista.empty?
    pesi = lista.map do |s|
      cr = GameData::Species.get(s).catch_rate
      case regole[:peso]
      when :comuni then [cr, 3].max
      when :rari   then [256 - cr, 3].max
      else              10
      end
    end
    r = rand(pesi.sum)
    sp = lista.last
    lista.each_with_index do |s, i|
      r -= pesi[i]
      if r < 0
        sp = s
        break
      end
    end
    encounter[0] = MuiaStoria.specie_selvadega(sp, encounter[1] || 5)
  end

  def pokemon_pescado(pkmn)
    amo = canna
    return if !amo || !pkmn || pkmn.species != :MAGIKARP
    n = SHINY_MAGIKARP[amo]
    pkmn.shiny = true if n && rand(n) == 0
  end

  #-----------------------------------------------------------------------------
  # Regali
  #-----------------------------------------------------------------------------
  def regalai
    return {} if !$PokemonGlobal
    $PokemonGlobal.muia_cane_regalade ||= {}
    return $PokemonGlobal.muia_cane_regalade
  end

  # Dà un amo. Se el zogador lo ga za, ghe dà dele Rete Ball. Torna true se
  # el zogador ga ciolto qualcossa.
  def dona(amo)
    return false if !GameData::Item.exists?(amo)
    if $bag.has?(amo)
      pbMessage(_INTL("Ah, ma ti te ga za questa! Alora ciol queste, che le xe bone per i Pokémon d'acqua."))
      return pbReceiveItem(GameData::Item.exists?(:NETBALL) ? :NETBALL : :POKEBALL, 3)
    end
    return pbReceiveItem(amo)
  end

  def mauretto
    return if regalai[:mauretto]
    pbMessage(_INTL("\\bMAURETTO: Senza barca no posso gnanca pescar in mar verto..."))
    pbMessage(_INTL("\\bMAURETTO: Sa cossa? Ciol ti la mia cana vecia. Dal molo qualcossa abbocca sempre, de solito un Magikarp."))
    regalai[:mauretto] = true if dona(:OLDROD)
    pbMessage(_INTL("\\bMAURETTO: Coi ami più boni vien su pessi più rari. I marinai sui moli ghe ne ga, ma i li dà solo a chi che ga bolli!"))
  end

  def marinaio(id)
    dati = MARINAI.find { |m| m[0] == id }
    return if !dati
    _id, _m, _x, _y, _d, amo, bolli, nome = dati
    evento = pbMapInterpreter&.get_self
    evento.turn_toward_player if evento
    if regalai[id]
      if amo == :SUPERROD
        pbMessage(_INTL("{1}: I Magikarp dorai se fa veder più spesso a chi che ga el Super Amo. Pazienza, mulo!", nome))
      else
        pbMessage(_INTL("{1}: Più bon xe l'amo, più rara xe la roba che vien su. Prova anca sul Lungomare Venezia!", nome))
      end
      return
    end
    if $player.badge_count < bolli
      if amo == :SUPERROD
        pbMessage(_INTL("{1}: Go navigà per tuti i mari, mulo. Qua soto ghe xe pessi che ti no te se insogni gnanca.", nome))
      else
        pbMessage(_INTL("{1}: Ocio a no cascar in acqua dal molo! Con la cana vecia te ciapi solo Magikarp, eh.", nome))
      end
      pbMessage(_INTL("{1}: Torna quando te ga {2} bolli: alora te dago una roba che te servirà.", nome, bolli))
      return
    end
    if amo == :SUPERROD
      pbMessage(_INTL("{1}: {2} bolli! Te meriti el Super Amo, el mio de quando iero giovine.", nome, $player.badge_count))
    else
      pbMessage(_INTL("{1}: Vedo che te ga i bolli giusti. Ciol 'sta Cana Bona: con questa abbocca pessi più rari!", nome))
    end
    regalai[id] = true if dona(amo)
    if amo == :SUPERROD
      pbMessage(_INTL("{1}: Con questo te tiri su anca i pessi che i veci conta in ostaria... e se te son fortunà, un Magikarp dorà!", nome))
    end
  end

  #-----------------------------------------------------------------------------
  # Eventi zontai ala mapa quando la se carica
  #-----------------------------------------------------------------------------
  def zonta(map_id, map)
    MARINAI.each do |id, m, x, y, dir, *_resto|
      next if m != map_id
      grafica = MuiaMondo.grafica_alenador(:SAILOR)
      MuiaMondo.metti(map, MuiaMondo.evento(id, x, y, grafica, "MuiaPesca.marinaio(#{id})", dir))
    end
    zonta_mauretto(map) if map_id == MAURETTO_MAPA
  end

  def zonta_mauretto(map)
    ev = map.events[MAURETTO_EVENTO]
    return if !ev || ev.name.to_s.upcase != "MAURETTO"
    ev.pages.each do |pagina|
      lista = pagina.list
      next if !lista || lista.empty?
      next if lista.any? { |c| c.code == 355 && c.parameters[0] == MAURETTO_COMANDO }
      fin = lista.rindex { |c| c.code == 0 && c.indent == 0 } || lista.length
      lista.insert(fin, RPG::EventCommand.new(355, 0, [MAURETTO_COMANDO]))
    end
  end
end

class PokemonGlobalMetadata
  attr_accessor :muia_cane_regalade
end

# Se la mapa no ga la tabela de 'sto amo, se usa quela de l'amo de soto
class PokemonEncounters
  if !method_defined?(:muia_pesca_has_encounter_type?)
    alias muia_pesca_has_encounter_type? has_encounter_type?
    alias muia_pesca_choose_wild_pokemon choose_wild_pokemon
  end

  def has_encounter_type?(enc_type)
    return true if muia_pesca_has_encounter_type?(enc_type)
    riserva = MuiaPesca::RISERVA[enc_type]
    return riserva ? has_encounter_type?(riserva) : false
  end

  def choose_wild_pokemon(enc_type, chance_rolls = 1)
    if !muia_pesca_has_encounter_type?(enc_type)
      riserva = MuiaPesca::RISERVA[enc_type]
      return choose_wild_pokemon(riserva, chance_rolls) if riserva && has_encounter_type?(riserva)
    end
    return muia_pesca_choose_wild_pokemon(enc_type, chance_rolls)
  end
end

EventHandlers.add(:on_game_map_setup, :muia_pesca,
  proc { |map_id, map, _tileset|
    begin
      MuiaPesca.zonta(map_id, map)
    rescue StandardError
    end
  }
)

EventHandlers.add(:on_wild_pokemon_created, :muia_pesca,
  proc { |pkmn|
    begin
      MuiaPesca.pokemon_pescado(pkmn)
    rescue StandardError
    end
  }
)
