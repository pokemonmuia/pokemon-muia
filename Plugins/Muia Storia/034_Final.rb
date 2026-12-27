#===============================================================================
# Muia - Storia: el final (dopo batù el sindaco, sul Delfin Verde)
#
#   1. Molo dei Bersaglieri: tuti te saluda, Tubo monta in barca con ti.
#   2. In golfo, al tramonto: Tubo te conta cossa che el ga capì.
#   3. Davanti a Trieste, de note: "Chi smonta?" Nissun. Sul Castel i lumini
#      dele oto compagnie scrivi TORNA CASA, e el Delfin gira indrio.
#   4. De novo al molo: la riga nova in te el registro del'Anagrafe.
#   5. Titoli, e dopo i titoli Punta Molo de note: le luci de Trieste se distuda.
#
# Le figure xe Graphics/Pictures/final_*.png (512x384, zontade una sora l'altra).
# Dopo el final Tubo e Argo resta sul molo. Eventi 1765-1769 e 1773-1779, mapa 22.
#===============================================================================
class MuiaFinal
  FIG = "Graphics/Pictures/final_"
  BARCA_Y = 186
  # posto dei passegeri sula barca (x, y dal canton de sora)
  POSTI = { argo: [0, -6], tubo: [26, 2], zogador: [58, 2] }
  COLORI = [[255, 214, 90], [255, 96, 96], [120, 230, 140], [130, 190, 255], [255, 150, 230], [255, 255, 255]]

  def initialize
    @vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @vp.z = 99_990
    @fig = {}
    @mossi = []     # robe che se movi: [sprite, atributo, de, a, inizio, durata]
    @scintile = []
    @prossimo_fogo = nil
    @seno = 0.0
    @onda = 0.0
    @va = 0         # quanto cori el mar (la barca par che la vadi)
    @prima = System.uptime
    colora(:nero, Color.new(0, 0, 0), 900)
  end

  # Quanto cori el mar: la barca par che la vadi
  def corente=(n); @va = n; end

  def [](k); return @fig[k]; end

  # Tute le figure fora che el nero
  def ciavi; return @fig.keys - [:nero]; end

  def bitmap(nome)
    @bitmap ||= {}
    return @bitmap[nome] ||= RPG::Cache.load_bitmap("Graphics/Pictures/", "final_#{nome}")
  end

  # Mete una figura (o la cambia, se la ghe xe za)
  def figura(k, nome, x, y, z, op = 255)
    s = (@fig[k] ||= Sprite.new(@vp))
    s.bitmap = nome.is_a?(Bitmap) ? nome : bitmap(nome)
    s.x = x
    s.y = y
    s.z = z
    s.opacity = op
    return s
  end

  def colora(k, colore, z, op = 255)
    b = Bitmap.new(Graphics.width, Graphics.height)
    b.fill_rect(0, 0, b.width, b.height, colore)
    return figura(k, b, 0, 0, z, op)
  end

  def cava(*ciavi)
    ciavi.each { |k| @fig.delete(k)&.dispose }
  end

  def mar(nome)
    2.times { |i| figura(:"mar#{i}", nome, i * 512, 224, 30) }
  end

  #-----------------------------------------------------------------------------
  # Barca e passegeri
  #-----------------------------------------------------------------------------
  def barca(x, passegeri = true)
    @barca_x = x
    figura(:barca, "delfin", x, BARCA_Y, 40)
    if passegeri
      passegero(:tubo, MuiaStoria::TUBO_GRAFICA)
      passegero(:zogador, $game_player.character_name)
      passegero(:argo, "Muia Growlithe")
    end
    figura(:sponda, "delfin_davanti", x, BARCA_Y, 44)
    volta(false)
  end

  def passegero(k, grafica)
    foio = RPG::Cache.load_bitmap("Graphics/Characters/", grafica)
    s = (@fig[k] ||= Sprite.new(@vp))
    s.bitmap = foio
    s.z = 42
    varda(k, 6)
  end

  # dir: 2 verso de ti, 4 sinistra, 6 destra, 8 verso el fondo
  def varda(k, dir)
    s = @fig[k]
    return if !s
    l, a = s.bitmap.width / 4, s.bitmap.height / 4
    s.src_rect.set(0, ((dir / 2) - 1) * a, l, a)
  end

  # Gira la barca: indrio = verso Muia
  def volta(indrio)
    @indrio = indrio
    [:barca, :sponda].each { |k| @fig[k].mirror = indrio if @fig[k] }
    POSTI.each_key { |k| varda(k, indrio ? 4 : 6) }
  end

  def cambia_x(x, durata)
    @viagio = [@barca_x, x, System.uptime, durata]
  end

  #-----------------------------------------------------------------------------
  # Tempo
  #-----------------------------------------------------------------------------
  def movi(k, atributo, a, durata)
    s = @fig[k]
    return if !s
    @mossi.delete_if { |m| m[0] == s && m[1] == atributo }
    @mossi.push([s, atributo, s.send(atributo), a, System.uptime, durata])
  end

  def agiorna
    ora = System.uptime
    dt = [ora - @prima, 0.1].min
    @prima = ora
    @seno += dt
    @onda = (@onda + (@va * dt)) % 512
    2.times { |i| @fig[:"mar#{i}"].x = (i * 512) - @onda.to_i if @fig[:"mar#{i}"] }
    @mossi.delete_if do |s, atributo, de, a, inizio, durata|
      next true if s.disposed?
      t = durata <= 0 ? 1.0 : [(ora - inizio) / durata, 1.0].min
      s.send("#{atributo}=", (de + ((a - de) * t)).round)
      t >= 1.0
    end
    agiorna_barca(ora)
    agiorna_foghi(ora, dt)
    if @tremo
      @vp.ox = ora < @tremo[1] ? rand(-@tremo[0]..@tremo[0]) : 0
      @tremo = nil if ora >= @tremo[1]
    end
    @vp.update
  end

  def agiorna_barca(ora)
    return if !@fig[:barca]
    if @viagio
      de, a, inizio, durata = @viagio
      t = [(ora - inizio) / durata, 1.0].min
      @barca_x = de + ((a - de) * t * t * (3 - (2 * t)))
      @viagio = nil if t >= 1.0
    end
    y = BARCA_Y + (Math.sin(@seno * 1.7) * 3).round
    [:barca, :sponda].each { |k| @fig[k].x = @barca_x.to_i; @fig[k].y = y }
    POSTI.each do |k, (px, py)|
      s = @fig[k]
      next if !s
      px = 248 - px - s.src_rect.width if @indrio
      s.x = @barca_x.to_i + px
      s.y = y + py + 52 - s.src_rect.height
    end
  end

  def trema(forza, durata)
    @tremo = [forza, System.uptime + durata]
  end

  def speta(secondi)
    fin = System.uptime + secondi
    while System.uptime < fin
      Graphics.update
      Input.update
      agiorna
    end
  end

  def nero(si, durata = 1.0)
    movi(:nero, :opacity, si ? 255 : 0, durata)
    speta(durata + 0.05)
  end

  def di(nome, testo)
    testo = _INTL(testo).gsub("{NOME}", $player.name)
    nome = nome.gsub("{NOME}", $player.name.upcase) if nome
    pbMessage(nome ? _INTL("{1}: {2}", nome, testo) : testo) { agiorna }
  end

  def scegli(testo, risposte)
    return pbMessage(_INTL(testo), risposte.map { |r| _INTL(r) }, 0) { agiorna }
  end

  def son(nome, volume = 80, pitch = 100)
    pbSEPlay(nome, volume, pitch) rescue nil
  end

  def musica(nome, volume = 100)
    nome ? pbBGMPlay(nome, volume) : pbBGMFade(1.5)
  rescue StandardError
    nil
  end

  #-----------------------------------------------------------------------------
  # Foghi artificiai
  #-----------------------------------------------------------------------------
  def foghi(si)
    @prossimo_fogo = si ? System.uptime : nil
  end

  def agiorna_foghi(ora, dt)
    if @prossimo_fogo && ora >= @prossimo_fogo
      sbara(rand(50..460), rand(24..100))
      @prossimo_fogo = ora + (rand(35..90) / 100.0)
    end
    @scintile.each do |f|
      next if !f[:viva]
      f[:eta] += dt
      if f[:eta] > f[:vita]
        f[:viva] = false
        f[:s].visible = false
        next
      end
      f[:vy] += 46 * dt
      f[:x] += f[:vx] * dt
      f[:y] += f[:vy] * dt
      f[:s].x = f[:x].to_i & ~1
      f[:s].y = f[:y].to_i & ~1
      f[:s].opacity = 255 * (1 - (f[:eta] / f[:vita]))
    end
  end

  # Un s'ciopo: 22 scintile in cercio. I sprite se dopra de novo.
  def sbara(x, y)
    colore = COLORI.sample
    @bitmap_scintile ||= {}
    b = (@bitmap_scintile[colore] ||= Bitmap.new(4, 4).tap { |bm| bm.fill_rect(0, 0, 4, 4, Color.new(*colore)) })
    22.times do |i|
      f = @scintile.find { |q| !q[:viva] }
      if !f
        break if @scintile.length >= 110
        f = { s: Sprite.new(@vp) }
        f[:s].z = 12
        @scintile.push(f)
      end
      ang = i * Math::PI * 2 / 22
      forza = (i.even? ? 74 : 46) + rand(10)
      f.merge!(viva: true, eta: 0.0, vita: 1.0 + (rand(5) / 10.0), x: x, y: y,
               vx: Math.cos(ang) * forza, vy: (Math.sin(ang) * forza) - 14)
      f[:s].bitmap = b
      f[:s].visible = true
    end
    son("Anim/Explosion1", 26, rand(120..150))
  end

  def dispose
    @scintile.each { |f| f[:s].dispose }
    @fig.each_value(&:dispose)
    @fig.clear
    @vp.dispose
  end
end

module MuiaStoria
  EV_FINAL_TUBO = 1765
  EV_FINAL_ARGO = 1766
  # Chi che te speta al molo: ID, x, y, grafica, direzion
  FESTA = [[1767, 62, 11, "NPC 24", 6], [1768, 63, 9, "trainer_POLIDORI", 2], [1769, 65, 9, "trainer_ELITEFOUR_Agatha", 2],
           [1773, 61, 9, "trainer_LEADER_BORA", 6], [1774, 60, 11, "trainer_LEADER_BELLEZZE", 6],
           [1775, 67, 9, "trainer_LEADER_BULLI", 4], [1776, 68, 10, "trainer_LEADER_ONGIA", 4],
           [1777, 68, 12, "trainer_LEADER_LAMPO", 4], [1778, 61, 12, "trainer_LEADER_MANDRIOI", 6],
           [1779, 67, 11, "trainer_LEADER_TROTTOLA", 4]]

  class << self
    alias muia_final_zonta_mission zonta_mission unless method_defined?(:muia_final_zonta_mission)
    def zonta_mission(map_id, map)
      muia_final_zonta_mission(map_id, map)
      return if map_id != MAPA_MOLO
      # Dopo el final Tubo e Argo xe sul molo, tacai ala bita
      metti(map, evento(EV_FINAL_TUBO, 60, 10, [
        { through: true },
        { sw: SW_FINAL, gfx: TUBO_GRAFICA, dir: 2, cmd: "MuiaStoria.tubo_amigo" }
      ], "Tubo dopo el final"))
      metti(map, evento(EV_FINAL_ARGO, 59, 10, [
        { through: true },
        { sw: SW_FINAL, gfx: "Muia Growlithe", dir: 2, cmd: "MuiaStoria.argo_amigo" }
      ], "Argo dopo el final"))
      FESTA.each { |id, x, y, _gfx, _dir| metti(map, evento(id, x, y, [{ through: true }], "Festa del final")) }
    end
  end

  def self.tubo_amigo
    frasi = [
      "Ciao, foresto. Cioè... amigo. Me scampa ancora, scusime.",
      "Vardo Trieste, sì. Ma desso la vardo come che se varda una cartolina.",
      "Ogi go fato una multa sola. A mi stesso: Argo iera senza guinzaglio.",
      "Mia nona disi che el Libreto pol restar cussì: foresto fora, muiesan drento."
    ]
    dì("TUBO", _INTL(frasi.sample))
  end

  def self.argo_amigo
    GameData::Species.play_cry(:GROWLITHE) rescue nil
    pbMessage(_INTL("Argo te lica la man. El sa de jota."))
  end

  #-----------------------------------------------------------------------------
  # El final
  #-----------------------------------------------------------------------------
  def self.finale
    pbBGMFade(1.0) rescue nil
    final_ordinanza if !$game_switches[SW_FINAL]
    final_saludi
    f = nil
    pbFadeOutIn { f = MuiaFinal.new }
    begin
      final_golfo(f)
      final_trieste(f)
      final_ritorno(f)
      # Soto el nero se prepara el molo pien de gente
      final_mete_festa
      f.nero(true, 0.1)
      f.cava(*f.ciavi)
      f.movi(:nero, :opacity, 0, 1.0)
      f.speta(1.0)
      final_festa
      f.nero(true, 1.5)
      $game_switches[SW_FINAL] = true   # de qua in avanti el final xe visto
      final_titoli(f)
      final_dopo_titoli(f)
      final_cava_festa
      f.nero(true, 0.1)
      f.nero(false, 1.0)
    ensure
      f.dispose
    end
    aggiorna
    $game_map.autoplay rescue nil
  end

  def self.final_ordinanza
    if scena_fata?(:tavolada)
      pbMessage(_INTL("Prima de partir te firmi el primo ato de sindaco: l'ordinanza sui foresti xe cavada. In fondo al folio: \"A Muia semo tuti foresti. Qualchedun xe solo rivà prima.\""))
    else
      # Chi che iera za sindaco prima dela storia dela Copa: la conta in do righe
      pbMessage(_INTL("(Intanto che te bativi capipalestra e Super 4, a Muia xe nate anca altre robe: la Copa sparida e ritrovada, Tubo scoverto foresto anca lu, nato a Trieste, e el suo can Argo perso e trovà.)"))
      pbMessage(_INTL("Prima de partir te firmi el primo ato de sindaco: l'ordinanza sui foresti xe cavada."))
    end
  end

  def self.final_saludi
    pbMessage(_INTL("Su la passerela, una vose conossuda..."))
    dì("DEI IAN", _INTL("Speta! SPETA! Te va via cussì, senza saludar?"))
    dì("DEI IAN", _INTL("Te son rivà foresto e te va via sindaco. A Muia no se la dismentigherà più nissun."))
    dì("SINDACO POCHIBORI", _INTL("Ricordite: el Delfin Verde va e vien. E a Muia un caffè per ti se trova sempre."))
    dì("SINDACO POCHIBORI", _INTL("...Ma paghilo, eh."))
    dì("CONTROLOR", _INTL("Ultima ciamada per Trieste! Se parti!"))
    pbSEPlay("Exclaim") rescue nil
    dì("TUBO", _INTL("FERMI TUTI! Polizia Locale!"))
    tubo = ev(EV_FINAL_TUBO)
    argo = ev(EV_FINAL_ARGO)
    if tubo && argo
      grafica(argo, "Muia Growlithe", 4)
      tubo.moveto(73, 11)
      argo.moveto(74, 11)
      grafica(tubo, TUBO_GRAFICA, 4)
      pbMoveRoute(argo, [PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 4] + ([PBMoveRoute::LEFT] * 8))
      pbMoveRoute(tubo, [PBMoveRoute::THROUGH_ON, PBMoveRoute::CHANGE_SPEED, 4] + ([PBMoveRoute::LEFT] * 8))
      aspetta(tubo, argo)
      gira_zogador_verso(tubo)
    end
    dì("TUBO", _INTL("Uff... Tranquilo, no xe una multa. Varda: go fato el biglieto. Per mi e per Argo."))
    dì("TUBO", _INTL("Te compagno. Cussì son sicuro che te va via sul serio."))
    dì("TUBO", _INTL("...Va ben, no xe vero. No me andava de lassarte andar solo."))
  end

  #-----------------------------------------------------------------------------
  # In golfo, al tramonto
  #-----------------------------------------------------------------------------
  def self.final_golfo(f)
    f.figura(:ciel, "ciel_sera", 0, 0, 1)
    f.figura(:ciel2, "ciel_note", 0, 0, 2, 0)
    f.figura(:tera, "muia_sera", 0, 0, 20)
    f.mar("mar_sera")
    f.barca(-20)
    f.corente = 26
    f.musica("Radio - Lullaby", 90)
    f.cambia_x(132, 6)
    f.nero(false, 1.5)
    f.son("Cries/WAILORD", 45, 60)
    f.speta(2.5)
    f.di(nil, "TUUUUUT! El Delfin Verde se stacca dal molo. Muia resta indrio, col Castel in alto e le case in fila.")
    f.di("TUBO", "Sa che xe vintido ani che controlo sta barca? Biglieti, valise, foresti. E no son mai montà su.")
    f.varda(:tubo, 8)
    f.di("TUBO", "Ogni sera andavo in fondo a Punta Molo a vardar le luci de Trieste. E pensavo: se i me scovri, me toca tornar là.")
    f.varda(:tubo, 6)
    f.di("TUBO", "Po' i me ga scoverto. Davanti a tuti. E la sera, in fondo a quel molo, iero solo come un can. Pezo: senza gnanca el can.")
    f.varda(:zogador, 4)
    f.di("TUBO", "E chi xe che xe vignù a zercarme? Un foresto. Quel che gavevo multà el primo giorno.")
    if scene["difeso"]
      f.di("TUBO", "E in piazza, co i me zigava 'ladro', ti te me ga difeso. Mi no lo gavessi fato, savè. Quela volta no.")
    end
    f.di(nil, "Argo te poza el muso sula scarpa.")
    f.di("TUBO", "Te me ga riportà Argo. Ma no xe solo el can che te ga trovà, quela sera.")
    risposta = f.scegli("TUBO: E ti? Cossa te va a far, a Trieste?",
                        ["Torno a casa mia", "No lo so gnanca mi", "A dormir una setimana"])
    f.di("TUBO", ["Casa tua. Eh. Bela parola, casa.",
                  "Eco. Vintido ani che fazo domande, e questa xe la prima risposta onesta.",
                  "Te ga ragion. A Muia no se dormi mai, con tuti quei che te telefona."][risposta] || "Eh.")
    f.di(nil, "El sol va soto. Nissun parla più. Se senti solo el mar.")
  end

  #-----------------------------------------------------------------------------
  # Trieste: chi smonta?
  #-----------------------------------------------------------------------------
  def self.final_trieste(f)
    f.nero(true, 1.5)
    f.figura(:ciel, "ciel_note", 0, 0, 1)
    f.figura(:tera, "trieste", 0, 0, 20)
    (1..6).each { |i| f.figura(:"luci#{i}", "trieste_luci#{i}", 0, 0, 21) }
    f.mar("mar_note")
    f.corente = 0
    f.nero(false, 1.5)
    f.speta(1.0)
    f.di(nil, "Mezora dopo. El Faro, San Giusto, le luci de Piazza Unità.")
    f.di("MARINAIO", "TRIESTE! Se riva! Chi smonta?")
    f.varda(:tubo, 8)
    f.di("TUBO", "Eco. Là son nato. Tre ore son stà. E sa cossa me ricordo? Niente.")
    f.di("TUBO", "De Muia inveze me ricordo tuto. El primo baso, in Caliterna. Mia nona col rabarbaro. El primo giorno cola divisa, che la me iera granda de do taglie.")
    f.varda(:tubo, 6)
    f.di("TUBO", "Go passà la vita a zercar chi che iera foresto, per no dir che iero mi. Che mona.")
    f.di("MARINAIO", "Alora?! Chi smonta? Go la cena che se sfreda!")
    risposta = f.scegli("La passerela xe zo. Trieste xe là, a do passi.", ["Smonto", "Resto"])
    if risposta == 0
      f.di(nil, "Te fa un passo. Argo te ciapa la manega coi denti, pian, e nol mola.")
      f.di("TUBO", "Va ben. No te fermo. Però prima vardite indrio. Una volta sola, e po' te va.")
    else
      f.di(nil, "Te lo ga dito cussì pian che no te son gnanca sicuro de gaverlo dito.")
      f.di("TUBO", "...Come? Speta, no sta dirlo per mi. Prima vardite indrio.")
    end
    # Muia de note, dal'altra parte del golfo
    f.musica(nil)
    f.nero(true, 1.0)
    f.cava(*(1..6).map { |i| :"luci#{i}" }, :barca, :sponda, :tubo, :zogador, :argo)
    f.figura(:tera, "muia_note", 0, 0, 20)
    f.figura(:luci, "muia_luci", 0, 0, 21, 0)
    f.figura(:scrita, "scrita", 0, 112, 25, 0)
    f.nero(false, 1.5)
    f.di(nil, "De l'altra parte del golfo, Muia xe tuta scura.")
    f.speta(0.8)
    f.son("GUI sel decision", 60, 80)
    f.movi(:luci, :opacity, 255, 4.0)
    f.speta(1.5)
    f.di(nil, "Po' se impiza una luce. Po' diese. Po' tute.")
    f.di(nil, "Sora le mure del Castel xe le oto compagnie, tute in fila, ognuna coi suoi lumini. I sta scrivendo una roba.")
    f.musica("Hall of Fame", 90)
    f.movi(:luci, :opacity, 130, 3.0)
    f[:tera].tone = Tone.new(-40, -40, -30)   # cussì la scrita se lezi meio
    f.movi(:scrita, :opacity, 255, 3.0)
    f.speta(4.5)
    f.di("TUBO", "...")
    f.di("TUBO", "Xe la bora. Me xe andada la bora in te i oci. No sta dir niente.")
    f.di("TUBO", "Sa cossa go capì, {NOME}? De dove che te son no xe dove che te nassi.")
    f.di("TUBO", "Xe dove che, se te manchi, i te tien la carega.")
    f.speta(0.6)
    f.di("TUBO", "Mi no smonto. Mi a Muia stago ben. E la tua carega xe in mezo tra la mia e quela de mia nona. La go messa mi. A man.")
    f.di("MARINAIO", "INSOMA! CHI SMONTA?!")
    f.speta(0.8)
    f.di("TUBO E {NOME}", "NISSUN!")
  end

  #-----------------------------------------------------------------------------
  # Se torna
  #-----------------------------------------------------------------------------
  def self.final_ritorno(f)
    f.barca(300)
    f.volta(true)
    f.corente = -60
    f.cambia_x(120, 7)
    f.foghi(true)
    f.son("Cries/WAILORD", 45, 60)
    f.di("MARINAIO", "Mati. A Muia xe tuti mati. ...E vira, dai, vira!")
    f.di(nil, "TUUUUUT! E per la prima volta in vita sua el Delfin Verde torna indrio senza gaver fato smontar nissun.")
    f.varda(:tubo, 6)
    f.di("TUBO", "Sa che xe la prima volta che torno a Muia? Prima no gavevo mai avù el coragio de andar via.")
    f.varda(:tubo, 4)
    f.speta(3.0)
    f.nero(true, 1.5)
    f.foghi(false)
  end

  #-----------------------------------------------------------------------------
  # La festa al molo
  #-----------------------------------------------------------------------------
  def self.final_mete_festa
    $game_player.moveto(64, 11)
    $game_player.center(64, 11)
    $game_player.turn_up
    FESTA.each do |id, x, y, gfx, dir|
      e = ev(id)
      next if !e
      e.moveto(x, y)
      grafica(e, gfx, dir)
    end
    [[EV_FINAL_TUBO, 65, 11, TUBO_GRAFICA], [EV_FINAL_ARGO, 66, 11, "Muia Growlithe"]].each do |id, x, y, gfx|
      e = ev(id)
      next if !e
      e.moveto(x, y)
      grafica(e, gfx, 8)
    end
    $game_map.update
  end

  def self.final_festa
    ornella = ev(1767)
    sindaco = ev(1768)
    nona    = ev(1769)
    bepi    = ev(1773)
    pina    = ev(1775)
    tubo    = ev(EV_FINAL_TUBO)
    pbMEPlay("Key item get") rescue nil
    ciacole([
      [bepi,    "BEPI",  "I TORNA! I TORNA TUTI E DO!"],
      [pina,    "PINA",  "Lo savevo. Go vinto diese euro. TONI! FORA I BORI!"],
      [ornella, "SIORA ORNELLA", "Fermi là, voi do. Go portà el registro del'Anagrafe. La pagina strazada la go tacada col scotch."],
      [ornella, "SIORA ORNELLA", "E go scrito do righe nove. Lezi ti, Tubo, che mi no go i ociai. ...Va ben, li go. Ma lezi ti."],
      [tubo,    "TUBO",  "\"Tubo. Nato a Trieste. De Muia.\""],
      [tubo,    "TUBO",  "\"{NOME}. Vien de Trieste. De Muia.\""],
      [nil, nil, "Nissun disi niente. Anca la bora se ferma un momento a scoltar."],
      [sindaco, "SINDACO POCHIBORI", "Go controlà. Xe tuto in regola. Purtropo xe anca bel."],
      [nona,    "NONA GIGIA", "Foresti se riva, picio. De Muia se diventa. E desso tuti a tavola, che la jota no speta nissun!"],
      [tubo,    "TUBO",  "Alora... benvignù a casa, foresto."],
      [tubo,    "TUBO",  "No. Speta. Go zercà un'altra parola per tuta la storia, e la iera cussì curta."],
      [tubo,    "TUBO",  "Amigo."]
    ])
    pbMEPlay("Pkmn healing") rescue nil
    $player.heal_party
  end

  def self.final_cava_festa
    FESTA.each do |id, x, y, _gfx, _dir|
      e = ev(id)
      next if !e
      grafica(e, "", 2)
      e.moveto(x, y)
      e.through = true
    end
    [[EV_FINAL_TUBO, 60, 10], [EV_FINAL_ARGO, 59, 10]].each { |id, x, y| ev(id)&.moveto(x, y) }
    $game_player.moveto(64, 12)
    $game_player.center(64, 12)
    $game_player.turn_down
  end

  #-----------------------------------------------------------------------------
  # Titoli
  #-----------------------------------------------------------------------------
  TITOLI = [["POKÉMON MUIA", true], nil, ["Un zogo dela", false], ["CYPRESS HILL CREW", true], nil,
            ["Fato a Muia, con", false], ["bora, spritz e jota", true], nil,
            ["Grazie ale oto compagnie", false], ["e a chi che le tien vive", false], nil,
            ["Nissun foresto xe stà multà", false], ["per far sto zogo.", false], ["Va ben, do.", false], nil, nil,
            ["De dove che te son", false], ["no xe dove che te nassi.", false], nil,
            ["Xe dove che, se te manchi,", false], ["i te tien la carega.", true]]

  def self.final_titoli(f)
    f.figura(:ciel, "ciel_note", 0, 0, 1)
    f.figura(:tera, "muia_note", 0, 0, 20)
    f.figura(:luci, "muia_luci", 0, 0, 21)
    f.corente = 10
    f.mar("mar_note")
    b = Bitmap.new(Graphics.width, (TITOLI.length * 34) + 8)
    pbSetSystemFont(b)
    TITOLI.each_with_index do |riga, i|
      next if !riga
      colore = riga[1] ? Color.new(255, 222, 120) : Color.new(248, 248, 248)
      pbDrawTextPositions(b, [[_INTL(riga[0]), b.width / 2, i * 34, :center, colore, Color.new(16, 16, 48), :outline]])
    end
    f.colora(:ombra_titoli, Color.new(4, 6, 24), 50, 120)
    f.figura(:titoli, b, 0, Graphics.height, 60)
    f.musica("Credits", 100)
    f.foghi(true)
    f.nero(false, 1.5)
    f.movi(:titoli, :y, -b.height, 34.0)
    fin = System.uptime + 34
    # tignindo fracà "indrio" se salta i titoli
    while System.uptime < fin
      f.speta(0.05)
      break if Input.press?(Input::BACK)
    end
    f.foghi(false)
    f.nero(true, 1.5)
    f.cava(:titoli, :ombra_titoli, :tera, :luci, :mar0, :mar1)
    titolo = RPG::Cache.load_bitmap("Graphics/Titles/", "title")
    f.figura(:ciel, titolo, 0, 0, 1)
    f.nero(false, 1.5)
    f.speta(2.0)
    f.di(nil, "FIN.")
    f.musica(nil)
    f.nero(true, 2.0)
    f.speta(1.5)
  end

  #-----------------------------------------------------------------------------
  # Dopo i titoli: Punta Molo, quela note
  #-----------------------------------------------------------------------------
  def self.final_dopo_titoli(f)
    f.figura(:ciel, "ciel_note", 0, 0, 1)
    f.figura(:lei, "ombra", 0, 150, 10)
    f.figura(:oci, "oci", 0, -14, 11, 0)
    f.figura(:tera, "trieste", 0, 0, 20)
    (1..6).each { |i| f.figura(:"luci#{i}", "trieste_luci#{i}", 0, 0, 21) }
    f.corente = 0
    f.mar("mar_note")
    f.figura(:molo, "molo", 0, 200, 40)
    { tubo: [236, 6], nona: [190, 6], argo: [274, 6] }.each do |k, (x, dir)|
      f.passegero(k, { tubo: TUBO_GRAFICA, nona: "trainer_ELITEFOUR_Agatha", argo: "Muia Growlithe" }[k])
      f.varda(k, dir)
      f[k].x = x
      f[k].y = 220 - f[k].src_rect.height
    end
    f.nero(false, 2.0)
    f.di(nil, "Quela note, co la festa xe finida...")
    f.varda(:tubo, 4)
    f.di("NONA GIGIA", "Picio. In te el baseto dela Copa xe un fondo dopio. Drento xe un bilieto del '54. No te lo go mai dito.")
    f.di("TUBO", "Nona. Basta segreti. Go una certa età.")
    f.di("NONA GIGIA", "Lezi.")
    f.di("TUBO", "\"Le Cope xe do. Una la tien Muia. Una la tien Trieste.\"")
    f.di("TUBO", "\"Fin che le xe tute e do al suo posto... LEI dormi.\"")
    f.di("TUBO", "...Lei chi?")
    GameData::Species.play_cry(:GROWLITHE, 90, 80) rescue nil
    f.di(nil, "Argo ringa verso el mar.")
    f.varda(:tubo, 6)
    f.son("Anim/PRSFX- Ominous Wind", 80, 80)
    f.speta(1.2)
    # Trieste se distuda, un toco ala volta
    [6, 1, 5, 2, 4, 3].each_with_index do |n, i|
      f.son("Battle ball drop", 90, 60 - (i * 3))
      f.cava(:"luci#{n}")
      buio = (i + 1) * 20
      f[:tera].tone = Tone.new(-buio, -buio, -buio)
      f.speta(i < 4 ? 0.7 : 1.1)
    end
    f.di("TUBO", "Trieste... se ga distudà.")
    f.di("NONA GIGIA", "I ga ciolto la seconda.")
    f.son("Anim/Earth3", 100, 70)
    f.trema(4, 3.5)
    f.movi(:lei, :y, -14, 3.5)
    f.speta(3.8)
    f.movi(:oci, :opacity, 255, 0.25)
    GameData::Species.play_cry(:LUGIA, 100, 50) rescue nil
    f.speta(2.2)
    f.varda(:tubo, 2)
    f.di("TUBO", "{NOME}...")
    f.di("TUBO", "...el Delfin Verde, a che ora parti?")
    f.son("Vs flash", 100, 80)
    f[:nero].opacity = 255
    f.speta(1.5)
    f.cava(*f.ciavi)
    b = Bitmap.new(Graphics.width, 80)
    pbSetSystemFont(b)
    pbDrawTextPositions(b, [[_INTL("La storia continua"), b.width / 2, 4, :center, Color.new(248, 248, 248), Color.new(60, 60, 90)],
                            [_INTL("DE L'ALTRA PARTE DEL GOLFO"), b.width / 2, 40, :center, Color.new(255, 222, 120), Color.new(90, 60, 20)]])
    f.figura(:fin, b, 0, 150, 950, 0)
    f.musica("Title", 90)
    f.movi(:fin, :opacity, 255, 1.5)
    f.speta(6.0)
    f.movi(:fin, :opacity, 0, 1.5)
    f.musica(nil)
    f.speta(1.8)
  end
end
