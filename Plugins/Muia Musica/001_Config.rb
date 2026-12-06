#===============================================================================
# Muia Musica: la musica che cambia col momento.
# Motor (002_Motor.rb) = "Dynamic Music" 1.1.2 de Nononever (eeveeexpo.com,
# resources/1960), copià senza cambiarlo. Qua le nostre impostazioni.
# Le musiche par ogni mapa le xe in 004_Mape.rb.
#===============================================================================
module DynamicMusic
  ENABLED = true
  DEBUG_MODE = false

  # In lota: el tuo ultimo Pokémon col 25% de vita o meno
  LOW_HP_ENABLED = true
  LOW_HP_THRESHOLD = 0.25
  LOW_HP_BGM = "Battle roaming"

  # In lota con un alenador: el ga butà fora l'ultimo Pokémon
  LAST_POKEMON_ENABLED = true
  LAST_POKEMON_BGM = "Battle Champion"

  # Fasi dei capi (per ora gnente): { :LEADER_X => [{ threshold: 0.5, bgm: "..." }] }
  BOSS_PHASES = {}

  # Zorno e note: impienì da 004_Mape.rb (mapa => { day: "...", night: "..." })
  DAY_NIGHT_ENABLED = true
  DAY_NIGHT_MAPS = {}
  NIGHT_START_HOUR = 20
  NIGHT_END_HOUR = 6

  # Meteo sula mapa (per ora gnente): { :Rain => "..." }
  WEATHER_MUSIC_ENABLED = true
  WEATHER_BGM = {}

  # Musica dela storia: { numero_switch => "..." } (per ora gnente)
  STORY_SWITCH_BGM = {}

  FADE_DURATION = 800
  VOLUME_NORMAL = 80

  def self.on?
    ENABLED && ($PokemonSystem.nil? || $PokemonSystem.dynamic_music == 0)
  end
end
