#===============================================================================
# Muia - Lota Viva: le lote più vive, solo la parte che se vedi
#
# Idee ciolte da Elite Battle DX, ma fate de novo e lizere (gnente file novi,
# gnente sprite novi: tuto disegnà dal codice), cussì anche sul telefono la
# lota va svelta come prima:
#
#   002 Respiro  -> i Pokémon in campo "respira" pian pian; quei che svola
#                   (tipo Volante o sprite in aria) ondeza su e zo
#   003 Camera   -> prima de ogni mossa la "telecamera" se avizina a chi
#                   ataca; quando un colpo riva el campo trema (de più se xe
#                   superefficace)
#   004 Entrada  -> quando un Pokémon entra in campo: lampo del color del suo
#                   tipo, anel de energia per tera e sintile che va su
#   005 VS       -> prima de una lota con un allenador: schermata "VS" con le
#                   bande, l'allenador in ombra che se ilumina e el VS che
#                   sbati. Per i allenadori che ga zà el VS suo (HGSS ecc.)
#                   resta quel.
#
# I comandi dela lota no i cambia: xe tuto solo grafica.
# Con "Animazioni lota" spente (opzioni) resta solo el respiro e el VS.
# Lote online: niente numeri a caso del zogo (dopremo un Random nostro), quindi
# le lote resta sincronizade.
#===============================================================================
module MuiaLotaViva
  W = Settings::SCREEN_WIDTH
  H = Settings::SCREEN_HEIGHT

  # Interuttori (per spegner una parte se la dà fastidio)
  RESPIRO = true
  CAMERA  = true
  ENTRADA = true
  VS      = true

  # Colori dei tipi (per lampo e sintile del'entrada)
  COLORI_TIPO = {
    :NORMAL   => [220, 220, 200], :FIRE     => [255, 120,  40],
    :WATER    => [ 70, 150, 255], :ELECTRIC => [255, 220,  40],
    :GRASS    => [100, 220,  80], :ICE      => [140, 230, 255],
    :FIGHTING => [220,  70,  50], :POISON   => [190,  80, 220],
    :GROUND   => [225, 190, 100], :FLYING   => [170, 180, 255],
    :PSYCHIC  => [255,  90, 160], :BUG      => [170, 210,  40],
    :ROCK     => [190, 160,  80], :GHOST    => [130,  90, 200],
    :DRAGON   => [120,  80, 255], :DARK     => [120,  90,  80],
    :STEEL    => [190, 190, 220], :FAIRY    => [255, 160, 220]
  }

  @ultimo  = 0.0   # ultima volta che una animazion de Essentials se moveva
  @blocchi = 0     # >0 = le nostre animazion xe in corso
  @rng     = nil
  @bitmaps = {}

  module_function

  # Numeri a caso SOLO per la grafica (no toca quei dela lota)
  def rng
    @rng ||= Random.new
    return @rng
  end

  def segna!
    @ultimo = System.uptime
  end

  # Xe in corso una animazion? (alora el respiro se ferma)
  def occupato?
    return true if @blocchi > 0
    return System.uptime - @ultimo < 0.12
  end

  def blocca
    @blocchi += 1
    begin
      yield
    ensure
      @blocchi -= 1 if @blocchi > 0
      segna!
    end
  end

  def colore_tipo(pkmn)
    tipo = nil
    begin
      tipo = pkmn.types[0] if pkmn
    rescue
      tipo = nil
    end
    c = COLORI_TIPO[tipo] || [255, 255, 255]
    return Color.new(c[0], c[1], c[2])
  end

  def facile(t)    # parti svelto e frena
    t = t.clamp(0.0, 1.0)
    return 1 - ((1 - t)**3)
  end

  def dolce(t)     # parti piano, va, frena
    t = t.clamp(0.0, 1.0)
    return t * t * (3 - (2 * t))
  end

  #-----------------------------------------------------------------------------
  # Bitmap disegnade una volta sola e tegnude (bianche: el color lo dà la sprite)
  #-----------------------------------------------------------------------------
  def bitmap(nome)
    b = @bitmaps[nome]
    return b if b && !b.disposed?
    b = case nome
        when :punto then crea_luse(12)
        when :luse  then crea_luse(48)
        when :anel  then crea_anel(48, 4)
        end
    @bitmaps[nome] = b
    return b
  end

  # Cerchio de luse sfumà (pien in mezo, trasparente sul bordo)
  def crea_luse(d)
    b = Bitmap.new(d, d)
    r = d / 2.0
    d.times do |y|
      d.times do |x|
        dist = Math.sqrt(((x + 0.5 - r)**2) + ((y + 0.5 - r)**2)) / r
        next if dist >= 1
        a = ((1 - dist)**1.6) * 255
        b.set_pixel(x, y, Color.new(255, 255, 255, a.to_i))
      end
    end
    return b
  end

  # Anel: tanti punti de luse in cerchio (blt xe svelto anche nel browser)
  def crea_anel(r, spessor)
    punto = bitmap(:punto)
    d = (r * 2) + punto.width
    b = Bitmap.new(d, d)
    c = d / 2.0
    n = 72
    n.times do |i|
      ang = i * 2 * Math::PI / n
      x = c + (Math.cos(ang) * r) - (punto.width / 2.0)
      y = c + (Math.sin(ang) * r) - (punto.height / 2.0)
      b.blt(x.round, y.round, punto, punto.rect)
    end
    return b
  end
end

#===============================================================================
# Le animazion de Essentials (entrade, KO, mosse...) segna che le xe in corso
#===============================================================================
class Battle::Scene::Animation
  alias muia_viva_update update unless method_defined?(:muia_viva_update)
  def update
    MuiaLotaViva.segna! if !@animDone
    muia_viva_update
  end
end

class PBAnimationPlayerX
  alias muia_viva_update update unless method_defined?(:muia_viva_update)
  def update
    MuiaLotaViva.segna!
    muia_viva_update
  end
end
