// ===========================================================================
// Pokémon Muia: controller (Bluetooth o USB) su PC, Mac e telefono
//
// La pagina lexe el controller col Gamepad API e schicia i stessi botoni
// virtuali dei tasti a schermo. El motore (RetroArch) gaveria el suo modo de
// lezerlo, cole azion in altri posti: se ghe lo scondi, se no ogni boton
// contaria do volte.
//
//   Croce / leveta sinistra  -> camina        A (Croce sula PlayStation) -> conferma
//   B (Cerchio)              -> indrio, corer X (Quadrato)               -> funzion
//   Y (Triangolo) / SELECT   -> menu rapido   START                      -> menu / esci
//
// Sti tasti se cambia nel sito (Impostazioni -> Joystick, docs/sito/sito.js) e
// nel zogo ("Conza el zogo" -> Joystick, mostraJoystick qua soto): tuti do
// scrivi in localStorage "muia-joystick" la stessa mapa, una par ogni modelo.
//
// El browser mostra el controller solo dopo che se schicia un boton.
// ===========================================================================
import {
  type BotonPad,
  bloccaTasti,
  bottone,
  bottoneMenu,
  creaFinestra,
  finestraConController,
  segnaFinestra,
} from "./ponte";

type Azion = BotonPad | "menu";

const leziControllerVeri: () => (Gamepad | null)[] =
  typeof navigator.getGamepads === "function"
    ? navigator.getGamepads.bind(navigator)
    : () => [];

let cambiai: ((ev: GamepadEvent) => void) | null = null;
if (typeof navigator.getGamepads === "function") {
  try {
    Object.defineProperty(navigator, "getGamepads", {
      configurable: true,
      value: () => [],
    });
  } catch (err) {
    console.warn("controller: no riesco a sconderlo al motore", err);
  }
  for (const tipo of ["gamepadconnected", "gamepaddisconnected"] as const) {
    window.addEventListener(
      tipo,
      (ev) => {
        ev.stopImmediatePropagation();
        cambiai?.(ev);
      },
      true,
    );
  }
}

// Sui controller Nintendo A e B xe scambiai de posto: conta quel che xe scrito
// sora el boton, cussì A conferma sempre.
const xeNintendo = (id: string) => /057e|nintendo|joy-?con|switch/i.test(id);

// Mapa scelta dal zogador: comando del sito -> tasti (numero del boton, o "4+" /
// "4-" par una leveta). Stesso formato e stessi tasti de partenza in sito.js.
type Tasto = number | string;
const AZION_DE: Record<string, Azion> = {
  a: "a", b: "b", x: "x", select: "r3", start: "menu",
  su: "up", giu: "down", sx: "left", dx: "right",
};
let mape: Record<string, Record<string, Tasto[]>> = {};
const leziMape = () => {
  try {
    mape = JSON.parse(localStorage.getItem("muia-joystick") ?? "{}") ?? {};
  } catch (err) {
    mape = {};
  }
};
leziMape();
// el sito la cambia col zogo za verto nel riquadro
window.addEventListener("storage", (ev) => {
  if (ev.key === "muia-joystick" || ev.key === null) {
    leziMape();
  }
});

const mapaDe = (pad: Gamepad): Record<string, Tasto[]> => {
  const n = xeNintendo(pad.id);
  const base: Record<string, Tasto[]> = {
    a: [n ? 1 : 0], b: [n ? 0 : 1], x: [n ? 3 : 2], select: [8, n ? 2 : 3], start: [9],
  };
  if (pad.mapping === "standard") {
    Object.assign(base, { su: [12], giu: [13], sx: [14], dx: [15] });
  }
  const sue = mape[pad.id];
  return Object.fromEntries(
    Object.keys(AZION_DE).map((k) => [k, Array.isArray(sue?.[k]) ? [...sue[k]] : (base[k] ?? [])]),
  );
};
const tastiDe = (pad: Gamepad): [Tasto, Azion][] =>
  Object.entries(mapaDe(pad)).flatMap(([k, tasti]) =>
    tasti.map((t): [Tasto, Azion] => [t, AZION_DE[k]]),
  );
const tignudo = (pad: Gamepad, t: Tasto) =>
  typeof t === "number"
    ? pad.buttons[t]?.pressed === true
    : (pad.axes[parseInt(t, 10)] ?? 0) * (t.endsWith("-") ? -1 : 1) > 0.5;

const ACENDI = 0.5;
const STUA = 0.35;

/** Direzion dela leveta: una sola, senza tremar tra una e l'altra */
const direzionLeveta = (x: number, y: number, prima: BotonPad | null): BotonPad | null => {
  const ax = Math.abs(x);
  const ay = Math.abs(y);
  if (Math.max(ax, ay) < (prima === null ? ACENDI : STUA)) {
    return null;
  }
  const primaOriz = prima === "left" || prima === "right";
  const oriz = prima === null ? ax > ay : primaOriz ? ax * 1.25 >= ay : ax > ay * 1.25;
  return oriz ? (x > 0 ? "right" : "left") : y > 0 ? "down" : "up";
};

/** Croce dei controller fora standard: un asse solo, de -1 (su) in senso orario */
const direzioniCroce = (v: number | undefined): BotonPad[] => {
  if (v === undefined || v < -1.05 || v > 1.05) {
    return [];
  }
  const giro: BotonPad[][] = [
    ["up"], ["up", "right"], ["right"], ["down", "right"],
    ["down"], ["down", "left"], ["left"], ["up", "left"],
  ];
  const i = ((v + 1) * 7) / 2;
  // a riposo certi controller segna 0, che no xe nissuna direzion
  return Math.abs(i - Math.round(i)) < 0.15 ? giro[Math.round(i)] : [];
};

type Botoni = {
  press: (b: BotonPad) => unknown;
  release: (b: BotonPad) => unknown;
};

// ---- finestra "Joystick" (dal zogo: "Conza el zogo" -> Joystick) --------
// Se sceglie un comando, po' se schicia el tasto novo. Se el tasto iera za de
// un altro comando, i do se scambia (come nel sito).
const NOMI_COMANDI: [string, string][] = [
  ["a", "Conferma (A)"], ["b", "Indrio / Corer (B)"], ["x", "Funzion"],
  ["select", "Menu rapido"], ["start", "Menu / Esci"],
  ["su", "Su"], ["giu", "Zo"], ["sx", "Sinistra"], ["dx", "Destra"],
];
const SPETA_MS = 9000;
let ultimoPad = "";
const padDoprado = (): Gamepad | undefined => {
  const pads = [...leziControllerVeri()].filter((p): p is Gamepad => p?.connected === true);
  return pads.find((p) => p.id === ultimoPad) ?? pads[0];
};
let scolta: { k: string; fin: number; libero: boolean; assi: number[] } | null = null;
let zito = false; // el tasto apena sielto no ga de far anca qualcossa
let ridisegna: (() => void) | null = null;

const nomeTasto = (pad: Gamepad, t: Tasto): Node => {
  if (typeof t === "number" && pad.mapping === "standard") {
    if (t < 4) {
      // ogni marca ghe scrivi letere diverse: se disegna el posto
      const r = document.createElement("span");
      r.className = "muia-rombo";
      r.setAttribute("role", "img");
      r.setAttribute("aria-label", ["zo", "destra", "sinistra", "su"][t]);
      for (let i = 0; i < 4; i++) {
        r.appendChild(document.createElement("i")).classList.toggle("si", i === t);
      }
      return r;
    }
    const nomi = ["L1", "R1", "L2", "R2", "Select", "Start", "L3", "R3",
      "Crose su", "Crose zo", "Crose sx", "Crose dx", "Home"];
    return new Text(nomi[t - 4] ?? `Tasto ${t + 1}`);
  }
  return new Text(typeof t === "number" ? `Tasto ${t + 1}` : `Leveta ${t}`);
};

/** Un giro de scolto: speta che se moli tuto, po' el primo tasto xe quel novo */
const scoltaTasto = () => {
  const pad = padDoprado();
  if (scolta === null) {
    return;
  }
  if (pad === undefined || performance.now() > scolta.fin) {
    scolta = null;
    ridisegna?.();
    return;
  }
  const premudo = pad.buttons.findIndex((b) => b.pressed);
  if (!scolta.libero) {
    if (premudo < 0) {
      scolta.libero = true;
      scolta.assi = [...pad.axes];
    }
    return;
  }
  const prima = scolta.assi;
  const n = pad.axes.findIndex(
    (v, i) => i > 1 && Math.abs(prima[i]) <= 1 && Math.abs(v) <= 1 && Math.abs(v) > 0.6 && Math.abs(v - prima[i]) > 0.6,
  );
  const t: Tasto | null = premudo >= 0 ? premudo : n >= 0 ? `${n}${pad.axes[n] > 0 ? "+" : "-"}` : null;
  if (t === null) {
    return;
  }
  const m = mapaDe(pad);
  const { k } = scolta;
  const veci = m[k];
  for (const q of Object.keys(m)) {
    if (q !== k && m[q].includes(t)) {
      m[q] = m[q].filter((z) => z !== t);
      if (m[q].length === 0) {
        m[q] = veci.filter((z) => z !== t).slice(0, 1);
      }
    }
  }
  m[k] = [t];
  mape[pad.id] = m;
  salvaMape();
  scolta = null;
  zito = true;
  ridisegna?.();
};
const salvaMape = () => {
  try {
    localStorage.setItem("muia-joystick", JSON.stringify(mape));
  } catch (err) {
    // niente memoria del browser: val fin che la pagina xe verta
  }
};

export const mostraJoystick = (): Promise<string> =>
  new Promise((resolve) => {
    leziMape();
    const { fondo, panel } = creaFinestra("Tasti del joystick");
    fondo.firstElementChild?.classList.add("muia-larga");
    panel.classList.add("muia-pad");
    const lista = document.createElement("div");
    lista.className = "muia-joy";
    const nota = document.createElement("p");
    nota.className = "muia-nota";
    const righe = document.createElement("div");
    righe.className = "muia-righe";
    const rimeti = bottone("Rimeti come prima");
    const fato = bottone("Fato", "submit");
    righe.append(rimeti, fato);
    const comandi = NOMI_COMANDI.map(([k, nome]) => {
      const b = bottone("");
      const n = document.createElement("span");
      n.textContent = nome;
      const v = document.createElement("b");
      b.append(n, v);
      b.addEventListener("click", () => {
        if (padDoprado() !== undefined) {
          scolta = { k, fin: performance.now() + SPETA_MS, libero: false, assi: [] };
          ridisegna?.();
        }
      });
      lista.appendChild(b);
      return { k, b, v };
    });
    panel.append(nota, lista, righe);
    nota.style.margin = "0 0 8px";
    const tuti = [...comandi.map((c) => c.b), rimeti, fato];
    let qui = 0;
    const va = (i: number) => {
      qui = (i + tuti.length) % tuti.length;
      tuti[qui].focus({ focusVisible: true } as FocusOptions);
      tuti[qui].scrollIntoView({ block: "nearest" });
    };
    tuti.forEach((b, i) => {
      b.addEventListener("focus", () => (qui = i));
      // col mouse el cursor ghe va drio
      b.addEventListener("pointermove", (ev) => {
        if (ev.pointerType === "mouse" && scolta === null && qui !== i) {
          b.focus();
        }
      });
    });

    ridisegna = () => {
      const pad = padDoprado();
      const m = pad === undefined ? null : mapaDe(pad);
      nota.textContent =
        pad === undefined
          ? "No vedo nissun joystick: tàchilo e schicia un suo tasto."
          : scolta !== null
            ? "Schicia el tasto novo sul joystick."
            : "Scegli un comando, po' schicia el tasto novo.";
      for (const { k, b, v } of comandi) {
        const speta = scolta?.k === k;
        b.classList.toggle("speta", speta);
        b.disabled = pad === undefined;
        v.replaceChildren(
          ...(speta
            ? [new Text("...")]
            : pad === undefined || m === null || m[k].length === 0
              ? [new Text("-")]
              : m[k].map((t) => nomeTasto(pad, t))),
        );
      }
      lista.style.display = pad === undefined ? "none" : "";   // cussì se lexi el messagio anca sul telefono
      rimeti.disabled = pad === undefined;
      if (tuti[qui].disabled) {
        va(tuti.length - 1);
      }
    };
    const fine = () => {
      scolta = null;
      ridisegna = null;
      sblocca();
      fondo.remove();
      segnaFinestra(false);
      resolve("ok");
    };
    const comando = (a: Azion) => {
      if (scolta !== null) {
        // coi tasti dela console se pol lassar perder
        if (a === "b" || a === "menu") {
          scolta = null;
          ridisegna?.();
        }
      } else if (a === "up" || a === "down") {
        let i = qui;
        do {
          i = (i + (a === "up" ? -1 : 1) + tuti.length) % tuti.length;
        } while (tuti[i].disabled && i !== qui);
        va(i);
      } else if (a === "a") {
        tuti[qui].click();
      } else if (a === "b" || a === "menu") {
        fine();
      }
    };
    segnaFinestra(true, comando);
    const sblocca = bloccaTasti((ev) => {
      const a = ({ ArrowUp: "up", ArrowDown: "down", Escape: "b" } as Record<string, Azion>)[ev.key];
      if (a !== undefined) {
        ev.preventDefault();
        comando(a);
      }
    });
    rimeti.addEventListener("click", () => {
      const pad = padDoprado();
      if (pad !== undefined) {
        delete mape[pad.id];
        salvaMape();
        ridisegna?.();
      }
    });
    panel.addEventListener("submit", (ev) => {
      ev.preventDefault();
      if (scolta === null) {
        fine();
      }
    });
    ridisegna();
    if (!comandi[0].b.disabled) {
      va(0);
    }
  });

/** Tasti de un controller (vero, o quel dela console del sito) */
export const creaTasti = (opz: Botoni) => {
  // Azion schiciada -> boton del zogo che la ga fato partir (el menu cambia
  // boton secondo dove che se xe: se mola sempre quel giusto)
  const tignudi = new Map<Azion, BotonPad | null>();
  const schicia = (a: Azion) => {
    if (tignudi.has(a)) {
      return;
    }
    if (finestraConController(a)) {
      tignudi.set(a, null);
      return;
    }
    const b = a === "menu" ? bottoneMenu() : a;
    tignudi.set(a, b);
    if ([...tignudi.values()].filter((x) => x === b).length === 1) {
      opz.press(b);
    }
  };
  const mola = (a: Azion) => {
    const b = tignudi.get(a) ?? null;
    tignudi.delete(a);
    if (b !== null && ![...tignudi.values()].includes(b)) {
      opz.release(b);
    }
  };
  return { tignudi, schicia, mola };
};

const CONESSO = "Controller conesso. I tasti se cambia in \"Conza el zogo\" → Joystick.";

export const avviaController = (opz: Botoni & { aviso: (testo: string) => void }) => {
  const { tignudi, schicia: schiciaTasto, mola } = creaTasti(opz);
  const levete = new Map<number, BotonPad | null>();
  let schermoSveio: { release: () => Promise<void> } | null = null;
  let domandaSveia = false;

  // Zogando col controller no se toca el schermo, e el telefono se stuaria
  const tienSveio = async () => {
    const wl = (navigator as any).wakeLock;
    if (wl === undefined || schermoSveio !== null || domandaSveia || document.hidden) {
      return;
    }
    domandaSveia = true;
    try {
      const s = await wl.request("screen");
      s.addEventListener("release", () => (schermoSveio = null));
      schermoSveio = s;
    } catch (err) {
      // pazienza (bateria bassa, browser vecio)
    }
    // no se riprova a ogni boton se el browser disi de no
    setTimeout(() => (domandaSveia = false), 10000);
  };

  const schicia = (a: Azion) => {
    document.body.classList.add("con-controller");
    void tienSveio();
    schiciaTasto(a);
  };

  const leziTuto = () => {
    const desso = new Set<Azion>();
    if (document.hidden) {
      return desso;
    }
    for (const pad of leziControllerVeri()) {
      if (!pad?.connected) {
        continue;
      }
      if (pad.buttons.some((b) => b.pressed) && pad.id !== ultimoPad) {
        ultimoPad = pad.id;
        if (scolta === null) {
          ridisegna?.();
        }
      }
      for (const [t, a] of tastiDe(pad)) {
        if (tignudo(pad, t)) {
          desso.add(a);
        }
      }
      const d = direzionLeveta(pad.axes[0] ?? 0, pad.axes[1] ?? 0, levete.get(pad.index) ?? null);
      levete.set(pad.index, d);
      if (d !== null) {
        desso.add(d);
      }
      if (pad.mapping !== "standard") {
        direzioniCroce(pad.axes[9]).forEach((x) => desso.add(x));
      }
    }
    return desso;
  };

  const agiorna = () => {
    if (scolta !== null) {
      [...tignudi.keys()].forEach(mola);
      scoltaTasto();
      return;
    }
    const desso = leziTuto();
    if (zito) {
      zito = desso.size > 0 || leziControllerVeri().some((p) => p?.buttons.some((b) => b.pressed));
      return;
    }
    for (const a of [...tignudi.keys()]) {
      if (!desso.has(a)) {
        mola(a);
      }
    }
    for (const a of desso) {
      if (!tignudi.has(a)) {
        schicia(a);
      }
    }
  };
  const giro = () => {
    try {
      agiorna();
    } catch (err) {
      console.warn("controller:", err);
    }
    requestAnimationFrame(giro);
  };
  requestAnimationFrame(giro);
  // Pagina sconta: i fotogrammi se ferma, i botoni no ga de restar schiciai
  document.addEventListener("visibilitychange", agiorna);

  // Se se torna a tocar el schermo, torna fora i tasti
  window.addEventListener(
    "pointerdown",
    (ev) => {
      if (ev.pointerType === "touch") {
        document.body.classList.remove("con-controller");
      }
    },
    true,
  );

  cambiai = (ev) => {
    if (ev.type === "gamepadconnected") {
      opz.aviso(CONESSO);
      ridisegna?.();
      return;
    }
    ridisegna?.();
    levete.delete(ev.gamepad.index);
    agiorna();
    document.body.classList.remove("con-controller");
    void schermoSveio?.release().catch(() => {});
    opz.aviso("El controller no xe più conesso.");
  };
  // za tacà prima de "Gioca"
  if ([...leziControllerVeri()].some((p) => p?.connected)) {
    opz.aviso(CONESSO);
  }
};
