#===============================================================================
# Muia - Storia: posti de zente, ogeti e Pokémon nel mar (mape 163-181)
# [ID, mapa, x, y, chi o cossa]. I testi xe in 035_Mar.rb.
#===============================================================================
module MuiaMar
  ZENTE = [
    [2062, 178, 11, 22, :molie_memo],
    [2063, 178, 17, 23, :cartel_memo],
    [2064, 173, 14, 12, :bagnin],
    [2065, 173, 9, 14, :bagnante],
    [2066, 177, 15, 11, :inventor],
    [2069, 165, 13, 16, :osmizer],
    [2070, 165, 17, 19, :vecio_briscola],
    [2071, 165, 14, 19, :vecio_briscola2],
    [2073, 165, 15, 42, :mulo_sabia],
    [2074, 164, 22, 9, :pirata],
    [2077, 166, 14, 17, :pescador_fora],
    [2078, 166, 11, 40, :siora_mar],
    [2081, 163, 15, 59, :naufrago],
    [2083, 163, 14, 101, :vecio_tartaruga],
    [2084, 167, 23, 8, :siora_erbe],
    [2087, 168, 19, 16, :sienziato_neve],
    [2088, 168, 18, 47, :mulo_pupazi],
    [2060, 169, 27, 25, :guardian_faro],
    [2094, 169, 44, 12, :esplorator],
    [2095, 169, 47, 12, :esploratora],
    [2097, 170, 10, 12, :medium],
    [2100, 172, 18, 8, :contadin],
    [2102, 175, 21, 12, :vulcanologo],
    [2105, 174, 9, 12, :maga],
    [2109, 174, 8, 76, :dragonier],
    [2110, 179, 21, 14, :eremita],
    [2114, 180, 6, 65, :fotografa]
  ]

  OGETI = [
    [2067, 177, 20, 8, :THUNDERSTONE],
    [2072, 165, 17, 39, :HEARTSCALE],
    [2079, 166, 14, 40, :PEARLSTRING],
    [2082, 163, 15, 99, :BIGPEARL],
    [2085, 167, 27, 7, :BALMMUSHROOM],
    [2089, 168, 22, 46, :NEVERMELTICE],
    [2090, 168, 17, 83, :ICESTONE],
    [2092, 169, 22, 22, :RARECANDY],
    [2093, 169, 36, 26, :BIGNUGGET],
    [2098, 170, 14, 49, :WATERSTONE],
    [2107, 174, 13, 41, :PPUP],
    [2111, 179, 17, 13, :BLACKBELT],
    [2113, 180, 5, 63, :MAXREVIVE],
    [2115, 181, 28, 9, :STARPIECE],
    [2116, 178, 6, 35, :MYSTICWATER]
  ]

  MEGA = [
    [2080, 163, 14, 12, :LATIASITE],
    [2086, 168, 19, 12, :GLALITITE],
    [2096, 169, 10, 38, :LATIOSITE],
    [2099, 171, 10, 27, :MEWTWONITEX],
    [2101, 175, 24, 12, :CHARIZARDITEX],
    [2103, 176, 28, 6, :BLAZIKENITE],
    [2104, 174, 9, 9, :ALAKAZITE],
    [2108, 174, 9, 74, :CHARIZARDITEY],
    [2112, 180, 5, 27, :MEWTWONITEY]
  ]

  PORTE = [
    [2061, 178, 15, 20, :ricordamosse],
    [2068, 165, 8, 15, :osmiza],
    [2076, 166, 9, 15, :pescador_mar],
    [2091, 169, 35, 23, :casa_faro],
    [2106, 174, 8, 40, :zia_mar]
  ]

  BAULI = [
    [2075, 164, 28, 10, :baul_pirata]
  ]

  BESTIE = [
    [2024, 163, 13, 110, :MAGIKARP, 0],
    [2025, 163, 18, 92, :STARYU, 0],
    [2026, 165, 4, 42, :HORSEA, 0],
    [2027, 165, 3, 5, :WINGULL, 0],
    [2028, 166, 23, 19, :TENTACOOL, 0],
    [2029, 166, 18, 51, :MAGIKARP, 0],
    [2030, 164, 12, 1, :HORSEA, 0],
    [2031, 167, 32, 2, :TENTACOOL, 0],
    [2032, 168, 27, 95, :SEEL, 0],
    [2033, 168, 12, 100, :SPHEAL, 0],
    [2034, 168, 31, 44, :WAILMER, 0],
    [2035, 169, 1, 39, :SPHEAL, 0],
    [2036, 169, 11, 21, :MAGIKARP, 0],
    [2037, 169, 33, 38, :LAPRAS, 5],
    [2038, 170, 7, 52, :CHINCHOU, 0],
    [2039, 170, 8, 22, :MAGIKARP, 0],
    [2040, 171, 1, 19, :CHINCHOU, 0],
    [2041, 171, 2, 6, :HORSEA, 0],
    [2042, 172, 6, 13, :MANTYKE, 0],
    [2043, 173, 5, 9, :GOLDEEN, 0],
    [2044, 173, 24, 2, :WINGULL, 0],
    [2045, 174, 17, 56, :CARVANHA, 0],
    [2046, 174, 18, 99, :LUVDISC, 0],
    [2047, 174, 17, 77, :WAILMER, 0],
    [2048, 175, 7, 10, :CHINCHOU, 0],
    [2049, 176, 15, 10, :MAGIKARP, 0],
    [2050, 177, 38, 2, :BUIZEL, 0],
    [2051, 177, 51, 12, :REMORAID, 0],
    [2052, 178, 2, 30, :GOLDEEN, 0],
    [2053, 178, 20, 3, :WINGULL, 0],
    [2054, 179, 7, 4, :LUVDISC, 0],
    [2055, 180, 2, 19, :WINGULL, 0],
    [2056, 180, 5, 52, :CARVANHA, 0],
    [2057, 180, 3, 93, :WAILMER, 0],
    [2058, 181, 39, 10, :LUVDISC, 0],
    [2059, 181, 33, 14, :REMORAID, 0]
  ]
end
