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
// Sti tasti se cambia nel sito: Impostazioni -> Joystick (docs/sito/sito.js),
// che scrivi in localStorage "muia-joystick" una mapa par ogni modelo.
//
// El browser mostra el controller solo dopo che se schicia un boton.
// ===========================================================================
import { type BotonPad, bottoneMenu, finestraConController } from "./ponte";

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

const tastiDe = (pad: Gamepad): [Tasto, Azion][] => {
  const n = xeNintendo(pad.id);
  const base: Record<string, Tasto[]> = {
    a: [n ? 1 : 0], b: [n ? 0 : 1], x: [n ? 3 : 2], select: [8, n ? 2 : 3], start: [9],
  };
  if (pad.mapping === "standard") {
    Object.assign(base, { su: [12], giu: [13], sx: [14], dx: [15] });
  }
  const sue = mape[pad.id];
  return Object.entries(AZION_DE).flatMap(([k, a]) => {
    const tasti = Array.isArray(sue?.[k]) ? sue[k] : (base[k] ?? []);
    return tasti.map((t): [Tasto, Azion] => [t, a]);
  });
};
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

const CONESSO = "Controller conesso. I tasti se cambia nele Impostazioni del sito.";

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
    const desso = leziTuto();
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
      return;
    }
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
