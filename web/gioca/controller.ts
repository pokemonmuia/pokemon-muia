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

const azioniBotoni = (pad: Gamepad): [number, Azion][] => {
  const n = xeNintendo(pad.id);
  const azioni: [number, Azion][] = [
    [0, n ? "b" : "a"],
    [1, n ? "a" : "b"],
    [2, n ? "r3" : "x"],
    [3, n ? "x" : "r3"],
    [8, "r3"],
    [9, "menu"],
  ];
  if (pad.mapping === "standard") {
    azioni.push([12, "up"], [13, "down"], [14, "left"], [15, "right"]);
  }
  return azioni;
};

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
      for (const [i, a] of azioniBotoni(pad)) {
        if (pad.buttons[i]?.pressed) {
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
      opz.aviso("Controller conesso: A conferma, B indrio e corer, START menu.");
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
    opz.aviso("Controller conesso: A conferma, B indrio e corer, START menu.");
  }
};
