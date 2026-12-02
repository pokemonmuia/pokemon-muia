# Pokémon Muia - Mapa del Pokégear, passo 2 de 2.
# Disegna tuta Muia (le mape colegade) in Graphics/UI/Muia Mapa/mondo.png e
# scrive Plugins/Muia Pokegear/002_Dati_Mapa.rb con dove che xe ogni mapa.
# Uso: python3 Strumenti/mapa_mondo/disegna.py /tmp/mondo.json
# Dopo: ruby Strumenti/compila_plugin.rb
import json, os, sys
from PIL import Image

RADICE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
G = os.path.join(RADICE, "Graphics")
PX = 8  # pixel per casela nela mapa del Pokégear

# Autotile de RPG Maker XP: per ognuna dele 48 forme, i 4 quarti (16x16)
# presi dal foglio 96x128 (6 colone de quarti, numerai da 1)
AUTOTILE = [
    [27, 28, 33, 34], [5, 28, 33, 34], [27, 6, 33, 34], [5, 6, 33, 34],
    [27, 28, 33, 12], [5, 28, 33, 12], [27, 6, 33, 12], [5, 6, 33, 12],
    [27, 28, 11, 34], [5, 28, 11, 34], [27, 6, 11, 34], [5, 6, 11, 34],
    [27, 28, 11, 12], [5, 28, 11, 12], [27, 6, 11, 12], [5, 6, 11, 12],
    [25, 26, 31, 32], [25, 6, 31, 32], [25, 26, 31, 12], [25, 6, 31, 12],
    [15, 16, 21, 22], [15, 16, 21, 12], [15, 16, 11, 22], [15, 16, 11, 12],
    [29, 30, 35, 36], [29, 30, 11, 36], [5, 30, 35, 36], [5, 30, 11, 36],
    [39, 40, 45, 46], [5, 40, 45, 46], [39, 6, 45, 46], [5, 6, 45, 46],
    [25, 30, 31, 36], [15, 16, 45, 46], [13, 14, 19, 20], [13, 14, 19, 12],
    [17, 18, 23, 24], [17, 18, 11, 24], [41, 42, 47, 48], [5, 42, 47, 48],
    [37, 38, 43, 44], [37, 6, 43, 44], [13, 18, 19, 24], [13, 14, 43, 44],
    [37, 42, 43, 48], [17, 18, 47, 48], [13, 18, 43, 48], [1, 2, 7, 8],
]

cache = {}
def img(p):
    if p not in cache:
        cache[p] = Image.open(p).convert("RGBA") if os.path.exists(p) else None
    return cache[p]

tile_cache = {}
def tile(m, tid):
    chiave = (m["tileset"], tuple(m["autotiles"]), tid)
    if chiave in tile_cache:
        return tile_cache[chiave]
    out = None
    if 48 <= tid < 384:
        nome = m["autotiles"][tid // 48 - 1]
        a = img(os.path.join(G, "Autotiles", nome + ".png")) if nome else None
        if a is not None:
            if a.height < 128:          # autotile de una casela sola
                out = a.crop((0, 0, 32, 32))
            else:
                out = Image.new("RGBA", (32, 32))
                for i, q in enumerate(AUTOTILE[tid % 48]):
                    q -= 1
                    pezzo = a.crop(((q % 6) * 16, (q // 6) * 16, (q % 6) * 16 + 16, (q // 6) * 16 + 16))
                    out.paste(pezzo, ((i % 2) * 16, (i // 2) * 16))
    elif tid >= 384:
        t = img(os.path.join(G, "Tilesets", m["tileset"] + ".png"))
        if t is not None:
            i = tid - 384
            x, y = (i % 8) * 32, (i // 8) * 32
            if y + 32 <= t.height:
                out = t.crop((x, y, x + 32, y + 32))
    tile_cache[chiave] = out
    return out

def disegna_mapa(m):
    w, h = m["w"], m["h"]
    im = Image.new("RGBA", (w * 32, h * 32), (0, 0, 0, 255))
    data = m["data"]
    for z in range(3):
        for y in range(h):
            for x in range(w):
                tid = data[x + y * w + z * w * h]
                if tid == 0:
                    continue
                t = tile(m, tid)
                if t is not None:
                    im.alpha_composite(t, (x * 32, y * 32))
    for x, y, tid in m["eventi_tile"]:
        t = tile(m, tid)
        if t is not None and 0 <= x < w and 0 <= y < h:
            im.alpha_composite(t, (x * 32, y * 32))
    return im.resize((w * PX, h * PX), Image.BOX)

def main():
    d = json.load(open(sys.argv[1]))
    minx = min(m["x"] for m in d.values())
    miny = min(m["y"] for m in d.values())
    maxx = max(m["x"] + m["w"] for m in d.values())
    maxy = max(m["y"] + m["h"] for m in d.values())
    W, H = (maxx - minx) * PX, (maxy - miny) * PX
    mondo = Image.new("RGBA", (W, H), (24, 40, 56, 255))
    righe = []
    for mid, m in sorted(d.items(), key=lambda kv: int(kv[0])):
        mondo.alpha_composite(disegna_mapa(m), ((m["x"] - minx) * PX, (m["y"] - miny) * PX))
        nome = m["nome"].replace("\\", "\\\\").replace('"', '\\"')
        righe.append('    %s => [%d, %d, %d, %d, "%s"],' % (mid, m["x"] - minx, m["y"] - miny, m["w"], m["h"], nome))
    cartela = os.path.join(G, "UI", "Muia Mapa")
    os.makedirs(cartela, exist_ok=True)
    mondo.convert("RGB").save(os.path.join(cartela, "mondo.png"), optimize=True)
    rb = os.path.join(RADICE, "Plugins", "Muia Pokegear", "002_Dati_Mapa.rb")
    os.makedirs(os.path.dirname(rb), exist_ok=True)
    with open(rb, "w", encoding="utf-8") as f:
        f.write("# Generà da Strumenti/mapa_mondo (no modificar a man: rifà el file).\n")
        f.write("module MuiaPokegear\n")
        f.write("  MAPA_PX = %d\n" % PX)
        f.write("  MAPA_LARGHEZZA = %d\n  MAPA_ALTEZZA = %d\n" % (W, H))
        f.write("  # id => [x, y, larghezza, altezza (in casele), nome]\n")
        f.write("  MAPE_MONDO = {\n" + "\n".join(righe) + "\n  }\nend\n")
    print("mondo.png %dx%d, %d mape" % (W, H, len(d)))

main()
