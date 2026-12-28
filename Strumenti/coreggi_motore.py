#!/usr/bin/env python3
"""Corregge nel motore web (mkxp-z_libretro.wasm) il blocco totale della pagina.

Uso: python3 Strumenti/coreggi_motore.py mkxp-z_libretro.wasm

Quando un filo del motore (per esempio l'audio) chiede un lavoro al filo
principale, aspetta su un blocco di dati che sta nel suo stack. La funzione di
Emscripten emscripten_proxy_finish segna "fatto", LASCIA il mutex e solo dopo
manda il segnale: se in quell'attimo chi aspetta si sveglia da solo, riparte e
riscrive lo stack, e il filo principale resta fermo per sempre su un lucchetto
che non esiste più. Il gioco si blocca senza nessun errore.

Qui si scambiano le due istruzioni: prima il segnale, poi il mutex. Chi aspetta
non può ripartire finché il mutex è occupato. Il file resta lungo uguale.
Lo script cerca la funzione dalla forma, non dalla posizione, e se non trova
esattamente un punto si ferma con errore.
"""
import re
import sys

LEB = rb"[\x80-\xff]{0,4}[\x00-\x7f]"
STATO = rb"\x20\x00\x41\x01\x36\x02\x0c\x20\x00\x10" + LEB  # state = DONE; remove_active_ctx(ctx)
LASSA = rb"\x20\x02\x10" + LEB + rb"\x1a"                   # pthread_mutex_unlock(&mutex)
SEGNAL = rb"\x20\x00\x41\x28\x6a\x10" + LEB                 # pthread_cond_signal(&cond)
FIN = rb"\x0c\x01\x0b"

PRIMA = re.compile(b"(" + STATO + b")(" + LASSA + b")(" + SEGNAL + b")(" + FIN + b")", re.S)
DOPO = re.compile(b"(" + STATO + b")(" + SEGNAL + b")(" + LASSA + b")(" + FIN + b")", re.S)


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    percorso = sys.argv[1]
    with open(percorso, "rb") as f:
        dati = f.read()
    da_fare = len(PRIMA.findall(dati))
    fatti = len(DOPO.findall(dati))
    if da_fare == 0 and fatti == 1:
        print("Motore già corretto.")
        return 0
    if da_fare != 1 or fatti != 0:
        print(f"ERRORE: punti da correggere {da_fare}, già corretti {fatti}. "
              "Controllare emscripten_proxy_finish a mano.", file=sys.stderr)
        return 1
    nuovi = PRIMA.sub(lambda m: m[1] + m[3] + m[2] + m[4], dati)
    assert len(nuovi) == len(dati)
    with open(percorso, "wb") as f:
        f.write(nuovi)
    print("Motore corretto.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
