import { primaryInput } from "detect-it";
import { Dexie, type EntityTable } from "dexie";
import fetchProgress from "fetch-progress";
import { toBase64 } from "js-base64";
import { Nostalgist } from "nostalgist";
import { avviaController, creaTasti, mostraJoystick } from "./controller";
import { avviaPonte, bottonePerTasto, finestraConClic, nomeTasto } from "./ponte";
import {
  avviaSpecchio,
  cartellaMemoria,
  creaCartele,
  opfsScrivibile,
  scriviFileGrando,
  type Specchio,
} from "./salvataggi";

const CORE_NAME = "mkxp-z";

// Drento la console del sito (vedi in cima a index.html); null se la pagina xe
// verta da sola
type TastoConsole = "su" | "giu" | "sx" | "dx" | "a" | "b" | "select" | "start";
interface Cornice {
  tasto(k: TastoConsole, schiciado: boolean): void;
  intiero(): void;
}
const cornice =
  (window as unknown as { muiaCornice?: Cornice | null }).muiaCornice ?? null;
// Quel che la console pol domandar al zogo, anca prima che el parti
const muiaGioco = {
  schicia: (_k: TastoConsole) => {},
  mola: (_k: TastoConsole) => {},
  volume: (v: number) =>
    (window as unknown as { muiaVolume?: (v: number) => void }).muiaVolume?.(v),
  ferma: () => {},
  riprendi: () => {},
};
(window as unknown as { muiaGioco: typeof muiaGioco }).muiaGioco = muiaGioco;

// Log completi del motore solo con ?debug nell'indirizzo
const DEBUG = new URLSearchParams(location.search).has("debug");

// True if RetroArch was built with OPFS support by passing
// `HAVE_THREADS=1 PROXY_TO_PTHREAD=1 HAVE_AUDIOWORKLET=1 HAVE_RWEBAUDIO=0 HAVE_AL=0 HAVE_WASMFS=1 HAVE_EXTRA_WASMFS=1`
// when building RetroArch and building the core with `-pthread`, otherwise false.
// It's highly recommended to build with OPFS support because it allows loading downloaded games/RTPs directly from the disk instead of loading the entire game/RTP into memory.
const HAVE_OPFS =
  typeof import.meta.env.VITE_HAVE_OPFS !== "string" ||
  import.meta.env.VITE_HAVE_OPFS !== "false";

const REQUIRE_OPFS =
  HAVE_OPFS &&
  (typeof import.meta.env.VITE_REQUIRE_OPFS !== "string" ||
    import.meta.env.VITE_REQUIRE_OPFS !== "false");

const CORE_JS_PATH = new URL(
  import.meta.env.VITE_CORE_JS_PATH,
  location.href,
).toString();
const CORE_WASM_PATH = new URL(
  import.meta.env.VITE_CORE_WASM_PATH,
  location.href,
).toString();
const GAME_PATH =
  typeof import.meta.env.VITE_GAME_PATH === "string"
    ? new URL(import.meta.env.VITE_GAME_PATH, location.href).toString()
    : null;
const RTP_PATH =
  typeof import.meta.env.VITE_RTP_PATH === "string"
    ? new URL(import.meta.env.VITE_RTP_PATH, location.href).toString()
    : null;

const CORE_JS_SIZE = parseInt(import.meta.env.VITE_CORE_JS_SIZE);
const CORE_WASM_SIZE = parseInt(import.meta.env.VITE_CORE_WASM_SIZE);
const GAME_SIZE = parseInt(import.meta.env.VITE_GAME_SIZE);
const RTP_SIZE = parseInt(import.meta.env.VITE_RTP_SIZE);

const CORE_JS_HASH =
  typeof import.meta.env.VITE_CORE_JS_HASH === "string"
    ? import.meta.env.VITE_CORE_JS_HASH
    : "";
const CORE_WASM_HASH =
  typeof import.meta.env.VITE_CORE_WASM_HASH === "string"
    ? import.meta.env.VITE_CORE_WASM_HASH
    : "";
const GAME_HASH =
  typeof import.meta.env.VITE_GAME_HASH === "string"
    ? import.meta.env.VITE_GAME_HASH
    : "";
const RTP_HASH =
  typeof import.meta.env.VITE_RTP_HASH === "string"
    ? import.meta.env.VITE_RTP_HASH
    : "";


const GAME_NAME =
  typeof import.meta.env.VITE_GAME_NAME === "string"
    ? import.meta.env.VITE_GAME_NAME
    : null;

// This can be arbitrary but needs to have at least two path elements when using OPFS
const PERSISTENT_DIRECTORY = "/nostalgist/persistent";

// Versione de prova (es. VITE_PROVA=volo, pagina /gioca-volo/): salvataggi e
// copia del zogo a parte, cussì no la toca quei dela versione normale.
const PROVA =
  typeof import.meta.env.VITE_PROVA === "string" ? import.meta.env.VITE_PROVA.trim() : "";
const SUFFISSO_PROVA = PROVA === "" ? "" : "-" + PROVA;

// 2.02: "modo sicuro". Se el motor no parte con le novità dela 2.00 (zogo
// scrito in memoria a tochi, salvataggi in memoria), la pagina se ricarica da
// sola e la torna a far come prima (fin ala version dopo). Anca con ?sicuro.
const VERSIONE_PAGINA = String(import.meta.env.VITE_VERSIONE ?? "");
const CHIAVE_SICURO = "muia-modo-sicuro" + SUFFISSO_PROVA;
const MODO_SICURO = (() => {
  if (new URLSearchParams(location.search).has("sicuro")) {
    return true;
  }
  try {
    return localStorage.getItem(CHIAVE_SICURO) === VERSIONE_PAGINA;
  } catch {
    return false;
  }
})();
if (MODO_SICURO) {
  let ultimo = "";
  try {
    ultimo = localStorage.getItem(CHIAVE_SICURO + "-errore") ?? "";
  } catch {
    // niente
  }
  console.warn("Modo sicuro (come la 1.99). Ultimo eror: " + ultimo);
}

// These can be arbitrary subdirectories of the persistent directory
// Cartela dei salvataggi in OPFS (2.00: dichiarada qua, prima la vegniva
// doprada dala copia dela versione de prova prima de esser definida)
const SALVATAGGI_RADICE = "saves" + SUFFISSO_PROVA;
const SAVE_DIRECTORY = PERSISTENT_DIRECTORY + "/saves" + SUFFISSO_PROVA + "/" + CORE_NAME;
const STATE_DIRECTORY = PERSISTENT_DIRECTORY + "/states" + SUFFISSO_PROVA + "/" + CORE_NAME;
const OPFS_SYSTEM_DIRECTORY = PERSISTENT_DIRECTORY + "/system/" + CORE_NAME;

const RTP_OPFS_PATH =
  RTP_PATH === null
    ? null
    : OPFS_SYSTEM_DIRECTORY.slice(PERSISTENT_DIRECTORY.length) +
      "/mkxp-z/RTP/" +
      RTP_PATH.split("/").slice(-1)[0];

if (GAME_NAME !== null) {
  document.title = GAME_NAME;
}

// Barra di avanzamento (scaricamento e poi avvio del gioco)
const barEl = document.getElementById("bar");
const barFill = document.getElementById("bar-fill");
const barLabel = document.getElementById("bar-label");
const barIcon = document.getElementById("bar-icon");
const setBar = (fraction: number, label: string) => {
  const f = Math.max(0, Math.min(1, fraction));
  if (barEl !== null) {
    barEl.style.display = "block";
  }
  if (barFill !== null) {
    barFill.style.width = (f * 100).toFixed(1) + "%";
  }
  // el Wingull vola drio la bara
  if (barIcon !== null) {
    barIcon.style.left = (f * 100).toFixed(1) + "%";
  }
  if (barLabel !== null) {
    barLabel.textContent = label;
  }
  // el sfondo animado passa dala matina ala note col caricamento
  const w = window as unknown as {
    muiaProgresso?: number;
    muiaSfondo?: { progresso(f: number): void };
  };
  w.muiaProgresso = f;
  w.muiaSfondo?.progresso(f);
};
const hideBar = () => {
  if (barEl !== null) {
    barEl.style.display = "none";
    barEl.classList.remove("in-zogo");
  }
};
setBar(0, "Preparazione…");

let currentBytes = 0;
let totalBytes = 0;

const updateBar = () => {
  const f =
    isNaN(totalBytes) || !isFinite(totalBytes) || totalBytes === 0
      ? 0
      : currentBytes / totalBytes;
  const mb = (n: number) => Math.round(n / 1048576);
  setBar(
    f,
    "Carico il gioco… " +
      Math.round(f * 100) +
      "% (" +
      mb(currentBytes) +
      " / " +
      mb(totalBytes) +
      " MB)",
  );
};

// Disable bfcache because it may undo the loading of the game (e.g. when the user refreshes the page in Chromium after the game successfully loads)
window.addEventListener("pageshow", (ev) => {
  if (ev.persisted) {
    location.reload();
  }
});

// Multithreaded WebAssembly requires a secure context
if (!window.isSecureContext) {
  alert("This site only works if served over HTTPS.");
  throw "Not a secure context";
}

// Wait for coi-serviceworker.js to load
if (!window.crossOriginIsolated) {
  if (!("serviceWorker" in navigator)) {
    alert(
      "Your browser does not support service workers in private browsing mode. Either exit private browsing mode or try private browsing mode in a different browser.",
    );
    throw "Service workers are not available";
  }
  if (navigator.serviceWorker.controller === null) {
    throw "coi-serviceworker.js is not ready yet";
  }
}
const sessionStorageKey =
  "nostalgist status for " + CORE_NAME + " @ " + location.href;
// 2.00: se la pagina xe za isolada (el nostro sw.js funziona) no serve
// ricaricarla: prima ogni avvio del'app la caricava do volte.
if (!window.crossOriginIsolated && window.sessionStorage.getItem(sessionStorageKey) !== "ready") {
  window.sessionStorage.setItem(sessionStorageKey, "ready");
  location.reload();
  throw "Reloading once to make coi-serviceworker.js less flaky";
}
if (!window.crossOriginIsolated) {
  console.error(
    "Cross-origin isolation is not enabled; reloading to enable it",
  );
  location.reload();
  throw "Reloading to enable cross-origin isolation";
}

const opfs = !HAVE_OPFS
  ? null
  : await (async () => {
      try {
        return await navigator.storage.getDirectory();
      } catch (err) {
        if (REQUIRE_OPFS) {
          alert(
            "Your browser does not support OPFS in private browsing mode. Either exit private browsing mode or try private browsing mode in a different browser.",
          );
          throw err;
        } else {
          // Fall back to not using OPFS
          console.error(err);
          return null;
        }
      }
    })();

// Una copia salvata nel browser (IndexedDB/OPFS) può risultare rovinata, per
// esempio sul telefono quando il browser libera spazio: il motore allora dice
// "Failed to initialize the mkxp-z game engine: unsupported". Prima di usarla
// controllo che abbia la dimensione giusta e che inizio e fine si leggano.
const copiaSana = async (blob: Blob, size: number): Promise<boolean> => {
  try {
    if (blob.size !== size || size === 0) {
      return false;
    }
    const inizio = new Uint8Array(await blob.slice(0, 4).arrayBuffer());
    const fine = new Uint8Array(await blob.slice(Math.max(0, size - 4)).arrayBuffer());
    return inizio.length === Math.min(4, size) && fine.length === Math.min(4, size);
  } catch (err) {
    console.error("copia rovinata", err);
    return false;
  }
};

// Cancella le copie del gioco salvate nel browser (non i salvataggi)
const cancellaCopie = async () => {
  try {
    await Dexie.delete("nostalgist cache for " + CORE_NAME + SUFFISSO_PROVA);
  } catch (err) {
    console.error(err);
  }
  if (opfs !== null && RTP_OPFS_PATH !== null) {
    try {
      let directory = opfs;
      const elements = RTP_OPFS_PATH.split("/").filter((e) => e.length !== 0);
      for (const element of elements.slice(0, -1)) {
        directory = await directory.getDirectoryHandle(element);
      }
      await directory.removeEntry(elements.slice(-1)[0]);
    } catch (err) {
      // non c'era
    }
  }
};

const fetchWithCache = async (
  size: number,
  hash: string,
  path: string,
  opfsPath?: string,
) => {
  totalBytes += size;
  updateBar();

  let blob: Blob | undefined = undefined;
  let blobSource: "fetch" | "indexeddb" | "opfs" = "fetch";

  const db = new Dexie("nostalgist cache for " + CORE_NAME + SUFFISSO_PROVA) as Dexie & {
    cache: EntityTable<
      {
        path: string;
        blob: Blob | null;
        hash: string;
      },
      "path"
    >;
  };
  db.version(2).stores({
    cache: "path",
  });

  try {
    // Try restoring the blob from IndexedDB and OPFS
    try {
      const result = await db.cache.get(path);
      if (result !== undefined && result.hash === hash) {
        if (result.blob !== null) {
          blobSource = "indexeddb";
          blob = result.blob;
        } else if (opfs !== null && opfsPath !== undefined) {
          let directory = opfs;
          const elements = opfsPath
            .split("/")
            .filter((element) => element.length !== 0);
          if (elements.length > 0) {
            for (const element of elements.slice(0, -1)) {
              directory = await directory.getDirectoryHandle(element, {
                create: true,
              });
            }
            const fileHandle = await directory.getFileHandle(
              elements.slice(-1)[0],
            );
            const fileBlob = await fileHandle.getFile();
            if (fileBlob.size === size) {
              blobSource = "opfs";
              blob = fileBlob;
            }
          }
        }
      }
    } catch (err) {
      console.error(err);
    }
    if (blob !== undefined && !(await copiaSana(blob, size))) {
      blob = undefined; // copia rovinata: la riscarico
      blobSource = "fetch";
    }

    // If the blob is not cached, fetch it instead
    if (blob === undefined) {
      let fetchedBytes = 0;

      // ?v=...: el browser podeva darne la copia vecia (GitHub Pages la tien
      // 10 minuti) anca se el file xe cambià
      const response = await fetch(hash === "" ? path : path + "?v=" + hash.slice(0, 16)).then(
        fetchProgress({
          onProgress: (progress) => {
            currentBytes += progress.transferred - fetchedBytes;
            fetchedBytes = progress.transferred;
            updateBar();
          },
        }),
      );

      blob = await response.blob();
    } else {
      currentBytes += size;
      updateBar();
    }

    // Store the blob into IndexedDB and OPFS if needed
    if (
      blobSource !==
      (opfs !== null && opfsPath !== undefined ? "opfs" : "indexeddb")
    ) {
      try {
        await db.cache.put({
          path,
          blob: opfs !== null && opfsPath !== undefined ? null : blob,
          hash,
        });
      } catch (err) {
        console.error(err);
      }

      if (opfs !== null && opfsPath !== undefined) {
        try {
          let directory = opfs;
          const elements = opfsPath
            .split("/")
            .filter((element) => element.length !== 0);
          if (elements.length > 0) {
            for (const element of elements.slice(0, -1)) {
              directory = await directory.getDirectoryHandle(element, {
                create: true,
              });
            }
            const fileHandle = await directory.getFileHandle(
              elements.slice(-1)[0],
              { create: true },
            );
            const fileStream = await fileHandle.createWritable();
            await fileStream.write(blob);
            await fileStream.close();
            blob = await fileHandle.getFile();
          }
        } catch (err) {
          console.error(err);
        }
      }
    }

    return blob;
  } finally {
    db.close();
  }
};

const [coreJsBlob, coreWasmBlob, gameBlob, rtpBlob] = await Promise.all([
  fetchWithCache(CORE_JS_SIZE, CORE_JS_HASH, CORE_JS_PATH),
  fetchWithCache(CORE_WASM_SIZE, CORE_WASM_HASH, CORE_WASM_PATH),
  GAME_PATH === null
    ? null
    : fetchWithCache(
        GAME_SIZE,
        GAME_HASH,
        GAME_PATH,
        undefined, // il gioco resta in memoria, non su OPFS (molto più veloce)
      ),
  // Le risorse (Graphics, Audio, Movies: web/gioca/risorse.txt) xe un pacheto
  // a parte, che cambia poco: a ogni versione nova se riscarica solo el
  // pacheto picolo del zogo (Data, Plugins...), no più tuti i 90 MB.
  RTP_PATH === null
    ? null
    : fetchWithCache(RTP_SIZE, RTP_HASH, RTP_PATH, undefined),
]);

// Dove sta i file in memoria (MEMFS) dentro el motor
const SISTEMA_MEMORIA = "/home/web_user/retroarch/userdata/system";
const MEMORIA_RADICE = "/home/web_user/muia";
const NOME_ROM = GAME_PATH === null ? "" : toBase64(GAME_PATH, true) + ".mkxpz";

// 2.00: salvataggi in memoria, copiai in OPFS dala pagina (vedi salvataggi.ts).
// Con ?salvataggi=opfs nel'indirizzo se torna al modo vecio (el motor lavora
// direttamente su OPFS). Anca se el browser no lassa scriver OPFS dala pagina.
const SALVATAGGI_IN_MEMORIA =
  opfs !== null &&
  !MODO_SICURO &&
  new URLSearchParams(location.search).get("salvataggi") !== "opfs" &&
  (await opfsScrivibile(opfs));
const SAVE_DIRECTORY_MOTORE = SALVATAGGI_IN_MEMORIA
  ? MEMORIA_RADICE + SAVE_DIRECTORY.slice(PERSISTENT_DIRECTORY.length)
  : SAVE_DIRECTORY;
console.log("Salvataggi: " + (SALVATAGGI_IN_MEMORIA ? "in memoria + OPFS" : "OPFS diretto"));

const nostalgist = await Nostalgist.prepare({
  core: {
    name: CORE_NAME,
    js: coreJsBlob,
    wasm: coreWasmBlob,
  },
  // 2.00: Nostalgist ga solo un file finto col nome giusto. Quel vero lo
  // scrivemo nualtri subito dopo, a tochi: Nostalgist lo copiava tre volte e
  // lo tigniva in memoria par tuta la partida (90 MB in più sul telefono).
  // In modo sicuro come prima: Nostalgist scrive zogo e risorse.
  rom:
    GAME_PATH === null || gameBlob === null
      ? undefined
      : {
          fileName: NOME_ROM,
          fileContent: MODO_SICURO ? gameBlob : new Blob([new Uint8Array(1)]),
        },
  bios:
    MODO_SICURO && rtpBlob !== null
      ? {
          fileName: "RTP.mkxpz",
          fileContent: rtpBlob,
        }
      : undefined,
  emscriptenModule: {
    preRun: [
      (module) => {
        // 2.02: coi salvataggi in memoria el motor no ga bisogno de OPFS. Se lo
        // montava lo stesso, e ogni tanto el motor se blocava lì all'avvio
        // (4 volte su 10 nele prove; sul telefono "ASM_CONSTS... not a function").
        if (opfs !== null && !SALVATAGGI_IN_MEMORIA) {
          // Indicate to RetroArch that we want to enable OPFS support if it's supported
          module.ENV.OPFS_MOUNT = PERSISTENT_DIRECTORY;
        }
      },
    ],
  },
  element: "#nostalgist-canvas",
  retroarchConfig: {
    savefile_directory: SAVE_DIRECTORY_MOTORE,
    savestate_directory: SALVATAGGI_IN_MEMORIA
      ? MEMORIA_RADICE + STATE_DIRECTORY.slice(PERSISTENT_DIRECTORY.length)
      : STATE_DIRECTORY,
    // 2.00: sempre in memoria (le risorse xe qua, e OPFS xe lento)
    system_directory: SISTEMA_MEMORIA,
    log_verbosity: true,
    libretro_log_level: DEBUG ? 0 : 1,
    frontend_log_level: DEBUG ? 0 : 2,
    // La tastiera arriva al gioco direttamente (Z/Invio/Spazio, X/Esc,
    // Shift, D, frecce): tolgo le scorciatoie di RetroArch che si
    // sovrapporrebbero (per esempio Spazio = avanti veloce).
    // I tasti a schermo usano K/J/I/U, che il gioco non usa per altro:
    // A = conferma, B = annulla, START = menu, SELECT = menu rapido.
    input_toggle_fast_forward: "nul",
    input_hold_fast_forward: "nul",
    input_toggle_slowmotion: "nul",
    input_hold_slowmotion: "nul",
    input_menu_toggle: "nul",
    input_menu_toggle_gamepad_combo: "0",
    input_save_state: "nul",
    input_load_state: "nul",
    input_state_slot_decrease: "nul",
    input_state_slot_increase: "nul",
    input_screenshot: "nul",
    // La pausa dela console del sito (muiaGioco.ferma): nostalgist.pause() va
    // in eror con sto motore, che disegna in un altro filo. El tasto Pause xe
    // el modo sicuro; se lo schicia col boton A del zogador 2, che no esisti.
    input_pause_toggle: cornice === null ? "nul" : "pause",
    input_player2_a: cornice === null ? "nul" : "pause",
    input_exit_emulator: "nul",
    input_reset: "nul",
    input_toggle_fullscreen: "nul",
    input_fps_toggle: "nul",
    // ATTENZIONE: nostalgist.pressDown() non preme il pulsante direttamente,
    // simula il tasto associato qui. Ogni pulsante usato dalla pagina (a, b,
    // x, r3, frecce) DEVE avere un tasto, altrimenti non fa niente (1.19:
    // frecce a "nul" = frecce e croce del telefono morte). Le frecce restano
    // quelle di base: la pagina le traduce (ponte.ts) e le preme da qui.
    input_player1_up: "up",
    input_player1_down: "down",
    input_player1_left: "left",
    input_player1_right: "right",
    input_player1_a: "k",
    input_player1_b: "j",
    input_player1_x: "i",
    input_player1_y: "nul",
    input_player1_l3: "nul",
    input_player1_r3: "u",
    input_player1_l: "nul",
    input_player1_r: "nul",
    input_player1_l2: "nul",
    input_player1_r2: "nul",
    input_player1_start: "nul",
    input_player1_select: "nul",
  },
  retroarchCoreConfig: {
    "mkxp-z_saveStateSize": "256",
  },
});

// Versione de prova, la prima volta: se copia i salvataggi dela versione
// normale (solo copia: quei originali no se toca mai).
if (opfs !== null && PROVA !== "") {
  try {
    let esiste = true;
    try {
      await opfs.getDirectoryHandle(SALVATAGGI_RADICE);
    } catch (err) {
      esiste = false;
    }
    if (!esiste) {
      let origine: CartellaOpfs | null = null;
      try {
        origine = await opfs.getDirectoryHandle("saves");
      } catch (err) {
        origine = null;
      }
      const destinazione = await opfs.getDirectoryHandle(SALVATAGGI_RADICE, { create: true });
      const copia = async (da: CartellaOpfs, a: CartellaOpfs) => {
        for await (const [nome, handle] of da.entries()) {
          if (handle.kind === "directory") {
            await copia(handle, await a.getDirectoryHandle(nome, { create: true }));
          } else if (!nome.startsWith("muia_")) {
            const dati = await (await handle.getFile()).arrayBuffer();
            const w = await (await a.getFileHandle(nome, { create: true })).createWritable();
            await w.write(dati);
            await w.close();
          }
        }
      };
      if (origine !== null) {
        await copia(origine, destinazione);
        console.log("Prova " + PROVA + ": salvataggi copiai dala versione normale");
      }
    }
  } catch (err) {
    console.warn("Prova: salvataggi no copiai", err);
  }
}

if (opfs !== null) {
  // Create the save, state and system directories
  for (const directoryPath of [SAVE_DIRECTORY, STATE_DIRECTORY]) {
    let directory = opfs;
    for (const element of directoryPath
      .slice(PERSISTENT_DIRECTORY.length)
      .split("/")
      .filter((element) => element.length !== 0)) {
      directory = await directory.getDirectoryHandle(element, {
        create: true,
      });
    }
  }

} else {
  const fs: typeof FS & {
    filesystems?: {
      MEMFS: Emscripten.FileSystemType;
      IDBFS?: Emscripten.FileSystemType;
    };
  } = nostalgist.getEmscriptenFS();

  // If RetroArch was not built with OPFS support but was built with IDBFS support,
  // persist saves and save states to IndexedDB so that the user doesn't lose all of their saves and save states whenever the page is reloaded or closed
  if (fs.filesystems?.IDBFS !== undefined) {
    fs.mkdirTree(SAVE_DIRECTORY);
    fs.mkdirTree(STATE_DIRECTORY);
    fs.mount(fs.filesystems.IDBFS, { autoPersist: true }, SAVE_DIRECTORY);
    fs.mount(fs.filesystems.IDBFS, { autoPersist: true }, STATE_DIRECTORY);
    await new Promise<void>((resolve, reject) => {
      fs.syncfs(true, (err: Error | null) => {
        if (err === null) {
          resolve();
        } else {
          reject(err);
        }
      });
    });
  }
}

// 2.00: el zogo e le risorse direttamente in memoria (MEMFS) dentro el motor
// (vedi el "rom" finto più in su). Le risorse va dove mkxp-z cerca i RTP
// dichiarai in mkxp.json ("RTP": ["muia-risorse.mkxpz"], lo zonta pages.yml).
{
  const fsMotore = nostalgist.getEmscriptenFS();
  setBar(1, "Preparo il gioco…");
  if (MODO_SICURO) {
    if (RTP_PATH !== null && rtpBlob !== null) {
      creaCartele(fsMotore, SISTEMA_MEMORIA + "/mkxp-z/RTP");
      fsMotore.rename(
        SISTEMA_MEMORIA + "/RTP.mkxpz",
        SISTEMA_MEMORIA + "/mkxp-z/RTP/" + RTP_PATH.split("/").slice(-1)[0],
      );
    }
  } else if (GAME_PATH !== null && gameBlob !== null) {
    await scriviFileGrando(fsMotore, "/home/web_user/retroarch/userdata/content/" + NOME_ROM, gameBlob);
  }
  if (RTP_PATH !== null && rtpBlob !== null) {
    await scriviFileGrando(
      fsMotore,
      SISTEMA_MEMORIA + "/mkxp-z/RTP/" + RTP_PATH.split("/").slice(-1)[0],
      rtpBlob,
    );
  }
  creaCartele(fsMotore, SISTEMA_MEMORIA + "/mkxp-z");
}

hideBar();

// ---------------------------------------------------------------------------
// Pokémon Muia: schermata di avvio, controlli touch e orientamento
// ---------------------------------------------------------------------------

const isTouch =
  primaryInput === "touch" ||
  window.matchMedia("(pointer: coarse)").matches ||
  navigator.maxTouchPoints > 0;
if (isTouch) {
  document.body.classList.add("touch");
}

const statusEl = document.getElementById("status");
const setStatus = (text: string | null) => {
  if (statusEl === null) {
    return;
  }
  if (text === null) {
    statusEl.style.display = "none";
  } else {
    statusEl.textContent = text;
    statusEl.style.display = "block";
  }
};

// ---------------------------------------------------------------------------
// Copia dei salvataggi: scarica un file coi salvataggi e li ricarica da quel
// file. Si fa dalla schermata "Gioca", prima che parta il motore, così nessun
// file è in uso. I salvataggi stanno in OPFS: saves/mkxp-z/.../Saves/<gioco>/
// ---------------------------------------------------------------------------
// (SALVATAGGI_RADICE xe più in su, vizin a SAVE_DIRECTORY)
// Dove il motore mette i salvataggi (usato solo se la cartella non c'è ancora)
const SALVATAGGI_PERCORSO = ["mkxp-z", "mkxp-z", "mkxp-z", "Saves"];
const COPIA_FORMATO = "pokemon-muia-salvataggi";
const COPIA_MAX_BYTE = 200 * 1024 * 1024;
const COPIA_ESTENSIONE_VECCHIO = ".prima.bak";

type CartellaOpfs = any; // FileSystemDirectoryHandle (tipi non sempre presenti)

const saveToolsEl = document.getElementById("save-tools");
const saveMsgEl = document.getElementById("save-msg");
const saveMsg = (testo: string, errore = false) => {
  if (saveMsgEl !== null) {
    saveMsgEl.textContent = testo;
    saveMsgEl.classList.toggle("error", errore);
  }
};

const bytesInB64 = (bytes: Uint8Array) => {
  let s = "";
  for (let i = 0; i < bytes.length; i += 0x8000) {
    s += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(s);
};
const b64InBytes = (b64: string) => Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));

// Tutti i file dentro una cartella "Saves": percorso relativo a "Saves"
const elencaSalvataggi = async () => {
  const trovati: { percorso: string; handle: any }[] = [];
  if (opfs === null) {
    return trovati;
  }
  let radice: CartellaOpfs;
  try {
    radice = await opfs.getDirectoryHandle(SALVATAGGI_RADICE);
  } catch (err) {
    return trovati; // ancora nessun salvataggio
  }
  const visita = async (dir: CartellaOpfs, parti: string[]) => {
    for await (const [nome, handle] of dir.entries()) {
      if (handle.kind === "directory") {
        await visita(handle, [...parti, nome]);
      } else {
        const i = parti.indexOf("Saves");
        if (i >= 0 && !nome.endsWith(COPIA_ESTENSIONE_VECCHIO)) {
          trovati.push({ percorso: [...parti.slice(i + 1), nome].join("/"), handle });
        }
      }
    }
  };
  await visita(radice, []);
  return trovati;
};

const trovaCartellaSaves = async (): Promise<CartellaOpfs> => {
  const radice: CartellaOpfs = await opfs!.getDirectoryHandle(SALVATAGGI_RADICE, {
    create: true,
  });
  const cerca = async (dir: CartellaOpfs, livello: number): Promise<CartellaOpfs | null> => {
    for await (const [nome, handle] of dir.entries()) {
      if (handle.kind !== "directory") {
        continue;
      }
      if (nome === "Saves") {
        return handle;
      }
      if (livello < 6) {
        const trovata = await cerca(handle, livello + 1);
        if (trovata !== null) {
          return trovata;
        }
      }
    }
    return null;
  };
  const esistente = await cerca(radice, 0);
  if (esistente !== null) {
    return esistente;
  }
  let dir = radice;
  for (const nome of SALVATAGGI_PERCORSO) {
    dir = await dir.getDirectoryHandle(nome, { create: true });
  }
  return dir;
};

const scriviFile = async (dir: CartellaOpfs, nome: string, dati: Uint8Array) => {
  const handle = await dir.getFileHandle(nome, { create: true });
  if (typeof handle.createWritable !== "function") {
    throw new Error("Sto browser no lassa scriver i salvataggi");
  }
  const w = await handle.createWritable();
  await w.write(dati);
  await w.close();
};

const esportaSalvataggi = async () => {
  const files = await elencaSalvataggi();
  if (files.length === 0) {
    saveMsg("In sto browser no ghe xe ancora nissun salvataggio.", true);
    return;
  }
  const voci: { percorso: string; dati: string }[] = [];
  for (const f of files) {
    const file: File = await f.handle.getFile();
    voci.push({
      percorso: f.percorso,
      dati: bytesInB64(new Uint8Array(await file.arrayBuffer())),
    });
  }
  const contenuto = JSON.stringify({
    formato: COPIA_FORMATO,
    versione: 1,
    creato: new Date().toISOString(),
    file: voci,
  });
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([contenuto], { type: "application/json" }));
  link.download = "pokemon-muia-salvataggi-" + new Date().toISOString().slice(0, 10) + ".json";
  document.body.appendChild(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(link.href), 60_000);
  saveMsg(
    "Copia fata (" + files.length + (files.length === 1 ? " file" : " file") +
      "). La trovi nei file scaricai.",
  );
};

const percorsoValido = (p: unknown): p is string =>
  typeof p === "string" &&
  p.length > 0 &&
  !p.includes("\\") &&
  !p.includes("\0") &&
  p.split("/").every((x) => x.length > 0 && x !== "." && x !== "..");

// File de "Salva File" (plugin Muia File): no se scrive gnente adesso, el
// zogo lo domanda appena el parti (vedi ponte.ts, "chiedifile") e el decidi
// lu se doprar el salvataggio intiero o, se el xe massa vecio, el riassunto.
const FILE_FORMATO = "pokemon-muia-file";
let fileDaCaricare: Uint8Array | null = null;

// "Carica salvataggio" dal menu del zogo (1.60): lexe un file de Salva File
// e torna i dati per el zogo, o un messagio se no va.
const leggiFileSalvataggio = async (file: File): Promise<Uint8Array | string> => {
  if (file.size > COPIA_MAX_BYTE) {
    return "Sto file xe massa grando per esser un salvataggio.";
  }
  let dati: any;
  try {
    dati = JSON.parse(await file.text());
  } catch (err) {
    return "Sto file no xe un salvataggio de Pokémon Muia.";
  }
  if (dati?.formato === COPIA_FORMATO) {
    return "Sto xe un backup completo dei salvataggi: caricalo dala pagina iniziale (prima de Gioca).";
  }
  if (dati?.formato !== FILE_FORMATO || typeof dati.dati !== "string" || dati.dati.length === 0) {
    return "Sto file no xe un salvataggio de Pokémon Muia.";
  }
  try {
    return b64InBytes(dati.dati);
  } catch (err) {
    return "Sto file de salvataggio xe rovinà.";
  }
};

const importaSalvataggi = async (file: File) => {
  if (file.size > COPIA_MAX_BYTE) {
    saveMsg("Sto file xe massa grando per esser un salvataggio.", true);
    return;
  }
  let dati: any;
  try {
    dati = JSON.parse(await file.text());
  } catch (err) {
    dati = null;
  }
  if (dati !== null && dati.formato === FILE_FORMATO) {
    if (typeof dati.dati !== "string" || dati.dati.length === 0) {
      saveMsg("Sto file de salvataggio xe rovinà.", true);
      return;
    }
    try {
      fileDaCaricare = b64InBytes(dati.dati);
    } catch (err) {
      saveMsg("Sto file de salvataggio xe rovinà.", true);
      return;
    }
    const chi = typeof dati.nome === "string" && dati.nome !== "" ? dati.nome : "?";
    const dove = typeof dati.luogo === "string" && dati.luogo !== "" ? ", " + dati.luogo : "";
    const ver = typeof dati.gioco === "string" ? " (v" + dati.gioco + dove + ")" : "";
    saveMsg("File de " + chi + ver + " pronto. Adesso premi Gioca: el zogo te lo verzi.");
    return;
  }
  if (
    dati === null ||
    dati.formato !== COPIA_FORMATO ||
    !Array.isArray(dati.file) ||
    dati.file.length === 0 ||
    !dati.file.every((v: any) => percorsoValido(v?.percorso) && typeof v?.dati === "string")
  ) {
    saveMsg("Sto file no xe un salvataggio de Pokémon Muia.", true);
    return;
  }
  const esistenti = await elencaSalvataggi();
  if (
    esistenti.length > 0 &&
    !confirm(
      "In sto browser ghe xe za dei salvataggi. Se continuo, quei con lo stesso nome " +
        "vien sostituidi (ghe resta una copia vecia con " + COPIA_ESTENSIONE_VECCHIO +
        "). Continuo?",
    )
  ) {
    saveMsg("Gnente cambià.");
    return;
  }
  const saves = await trovaCartellaSaves();
  for (const voce of dati.file as { percorso: string; dati: string }[]) {
    const parti = voce.percorso.split("/");
    let dir = saves;
    for (const parte of parti.slice(0, -1)) {
      dir = await dir.getDirectoryHandle(parte, { create: true });
    }
    const nome = parti[parti.length - 1];
    try {
      const vecchio: File = await (await dir.getFileHandle(nome)).getFile();
      await scriviFile(dir, nome + COPIA_ESTENSIONE_VECCHIO, new Uint8Array(await vecchio.arrayBuffer()));
    } catch (err) {
      if ((err as DOMException)?.name !== "NotFoundError") {
        throw err;
      }
    }
    await scriviFile(dir, nome, b64InBytes(voce.dati));
  }
  saveMsg("Salvataggi caricai (" + dati.file.length + " file). Adesso premi Gioca.");
};

if (saveToolsEl !== null) {
  const btnExport = document.getElementById("save-export") as HTMLButtonElement;
  const btnImport = document.getElementById("save-import") as HTMLButtonElement;
  const inputFile = document.getElementById("save-file") as HTMLInputElement;
  const protetto = async (azione: () => Promise<void>) => {
    btnExport.disabled = btnImport.disabled = true;
    try {
      await azione();
    } catch (err) {
      console.error(err);
      saveMsg("No son riussì: " + ((err as Error)?.message ?? err), true);
    } finally {
      btnExport.disabled = btnImport.disabled = false;
    }
  };
  btnExport.addEventListener("click", () => protetto(esportaSalvataggi));
  btnImport.addEventListener("click", () => inputFile.click());
  inputFile.addEventListener("change", () => {
    const file = inputFile.files?.[0];
    inputFile.value = "";
    if (file !== undefined) {
      void protetto(() => importaSalvataggi(file));
    }
  });
  if (opfs === null) {
    saveToolsEl.querySelector(".row")?.setAttribute("hidden", "");
    btnImport.setAttribute("hidden", "");
  }
}

// Schermata "Gioca": serve un tocco/clic per l'audio e per lo schermo intero.
// Dentro la console del sito no: "Gioca" xe za stà schiciado nel menu.
const startButton = document.getElementById("start-button");
setStatus(null);
if (startButton !== null && cornice === null) {
  startButton.style.display = "flex";
  if (saveToolsEl !== null) {
    saveToolsEl.style.display = "flex";
  }
  await new Promise<void>((resolve) => {
    const go = (ev: Event) => {
      // el messagio dei salvataggi xe dentro la schermata: no el fa partir el zogo
      if ((ev.target as HTMLElement | null)?.closest?.("#save-import, #save-msg")) {
        return;
      }
      ev.preventDefault();
      startButton.removeEventListener("click", go);
      document.removeEventListener("keydown", onKey);
      resolve();
    };
    const onKey = (ev: KeyboardEvent) => {
      // Invio/Spazio su un bottone delle copie non deve far partire il gioco
      if ((ev.target as HTMLElement | null)?.closest?.("#save-tools, #save-import")) {
        return;
      }
      if (ev.key === "Enter" || ev.key === " " || ev.key === "c") {
        go(ev);
      }
    };
    startButton.addEventListener("click", go);
    document.addEventListener("keydown", onKey);
  });
  startButton.style.display = "none";
  if (saveToolsEl !== null) {
    saveToolsEl.style.display = "none";
  }
}

// Sul telefono: schermo intero (se zoga sia in verticale che in orizzontale)
if (isTouch && cornice === null) {
  try {
    const el = document.documentElement;
    if (document.fullscreenElement === null && el.requestFullscreen) {
      await el.requestFullscreen({ navigationUI: "hide" });
    }
  } catch (err) {
    console.warn(err);
  }
}

// ---------------------------------------------------------------------------
// Barra di avvio: il motore non dice quanto manca, quindi stimo
// l'avanzamento dalle tappe che scrive nel log e dai tempi dell'ultimo avvio
// su questo dispositivo (la prima volta uso tempi prudenti).
// ---------------------------------------------------------------------------
const STAGES = [
  // [testo nel log, frazione della barra raggiunta, nome della fase]
  ["Mounted game save directory", 0.05, "Apro i file del gioco…"],
  ["Loading path cache", 0.08, "Indicizzo i file del gioco…"],
  ["Path cache completed", 0.8, "Avvio il motore…"],
  ["[mkxp-z stdout] ruby", 0.86, "Carico la musica…"],
  ["Using threaded audio driver", 0.9, "Carico gli script del gioco…"],
] as const;
const DEFAULT_DURATIONS = [3, 2, 40, 3, 3, 8]; // secondi, una per fase
let durations = DEFAULT_DURATIONS;
try {
  const saved = JSON.parse(localStorage.getItem("muia-avvio") ?? "null");
  if (Array.isArray(saved) && saved.length === DEFAULT_DURATIONS.length) {
    durations = saved.map((x: number) => Math.max(0.5, x * 1.1));
  }
} catch {
  // localStorage non disponibile: tempi predefiniti
}
let stage = 0; // numero di tappe raggiunte
let stageStart = performance.now();
const measured: number[] = [];
let stageLabel = "Avvio del gioco…";
const fractionAt = (i: number) => (i === 0 ? 0 : STAGES[i - 1][1]);
const nextFraction = (i: number) => (i < STAGES.length ? STAGES[i][1] : 1);

let booted = false;
// true solo quando el motor xe partì davvero (showError mete booted ma no questo)
let motorePartio = false;
const bootTimer = setInterval(() => {
  if (booted) {
    return;
  }
  const t = (performance.now() - stageStart) / 1000;
  const d = durations[stage] ?? 5;
  // avanza verso la tappa successiva senza mai raggiungerla da sola
  const progress = 1 - Math.exp((-1.6 * t) / d);
  const f = fractionAt(stage) + (nextFraction(stage) - fractionAt(stage)) * progress * 0.97;
  setBar(f, stageLabel + " " + Math.floor(f * 100) + "%");
}, 200);
setBar(0, stageLabel + " 0%");

const reachStage = (i: number) => {
  if (i < stage) {
    return;
  }
  const now = performance.now();
  // le fasi saltate contano zero
  while (stage <= i) {
    measured[stage] = stage === i ? (now - stageStart) / 1000 : 0;
    stage++;
  }
  stageStart = now;
  stageLabel = STAGES[i][2];
};

const showError = (text: string) => {
  // 2.02: el motor no xe partì con le novità: riprovo una volta in modo sicuro
  if (!motorePartio && !MODO_SICURO && !booted) {
    booted = true;
    clearInterval(bootTimer);
    try {
      localStorage.setItem(CHIAVE_SICURO, VERSIONE_PAGINA);
      localStorage.setItem(CHIAVE_SICURO + "-errore", text.slice(0, 300));
    } catch {
      // niente
    }
    console.error("Avvio fallì (" + text + "): riprovo in modo sicuro");
    setStatus("Un momento, riprovo in un altro modo…");
    setTimeout(() => location.reload(), 1500);
    return;
  }
  booted = true;
  clearInterval(bootTimer);
  hideBar();
  setStatus("Errore: " + text + " — prova a ricaricare la pagina.");
  if (statusEl !== null) {
    statusEl.classList.add("error");
  }
};

const markBooted = () => {
  if (booted) {
    return;
  }
  booted = true;
  motorePartio = true;
  if (voiFermo) {
    // intanto che el se caricava xe stà verto el menu dela console
    setTimeout(() => void cambiaPausa(voiFermo), 500);
  }
  clearInterval(bootTimer);
  measured[stage] = (performance.now() - stageStart) / 1000;
  while (measured.length < DEFAULT_DURATIONS.length) {
    measured.push(0);
  }
  try {
    localStorage.setItem("muia-avvio", JSON.stringify(measured));
    sessionStorage.removeItem("muia-riparo");
  } catch {
    // niente
  }
  if (caricamento === null) {
    setBar(1, "Pronto! 100%");
    setTimeout(() => {
      if (caricamento === null) {
        hideBar();
      }
    }, 1200);
  }
  nascondiSplash();
};

// La schermata animada resta fin che el motor no xe partì, dopo la sparissi
const nascondiSplash = () => {
  for (const id of ["sfondi", "splash-caption"]) {
    const el = document.getElementById(id);
    if (el === null) {
      continue;
    }
    el.classList.add("via");
    setTimeout(() => {
      el.style.display = "none";
    }, 900);
  }
};

for (const method of ["log", "info", "warn", "error"] as const) {
  const original = console[method].bind(console);
  console[method] = (...args: unknown[]) => {
    if (!booted) {
      const text = args.map((a) => String(a)).join(" ");
      STAGES.forEach(([needle], i) => {
        if (text.includes(needle)) {
          reachStage(i);
        }
      });
      if (text.includes("[mkxp-z stdout]") && !text.includes("ruby ")) {
        markBooted();
      } else if (/Failed to initialize the mkxp-z game engine|Failed to load content/i.test(text)) {
        void riparaAvvio(text);
      } else if (/Game threw an exception|RuntimeError|Aborted\(|out of memory/i.test(text)) {
        showError(text.replace(/^.*\] ?/, "").slice(0, 160));
      } else if (/worker sent an error/i.test(text)) {
        // Emscripten lo scrive appena prima di rilanciare l'errore del worker
        showError(text.replace(/^.*worker sent an error!? ?/i, "worker: ").slice(0, 200));
      }
    } else if (/Game threw an exception|Aborted\(|out of memory|worker sent an error/i.test(args.map((a) => String(a)).join(" "))) {
      // dopo l'avvio: el motor se ga fermà
      const text = args.map((a) => String(a)).join(" ");
      setTimeout(() => erorDopoAvvio(text.replace(/^.*\] ?/, "").slice(0, 600)), 0);
    }
    original(...args);
  };
}
// Il motore non riesce ad aprire il gioco (di solito per una copia salvata
// rovinata): cancello le copie e ricarico la pagina, una volta sola.
let riparando = false;
const riparaAvvio = async (testo: string) => {
  if (riparando) {
    return;
  }
  riparando = true;
  let giaProvato = false;
  try {
    giaProvato = sessionStorage.getItem("muia-riparo") === "1";
    sessionStorage.setItem("muia-riparo", "1");
  } catch {
    // niente
  }
  if (giaProvato) {
    showError("il gioco non si apre (" + testo.replace(/^.*\] ?/, "").slice(0, 80) + ")");
    return;
  }
  setBar(0, "Riparo la copia del gioco e la riscarico…");
  await cancellaCopie();
  location.reload();
};

// Testo leggibile di un errore. Quando si rompe un "worker" del motore,
// Emscripten rilancia l'ErrorEvent stesso: Firefox mostra solo
// "uncaught exception: [object ErrorEvent]" e il motivo vero si perde.
const testoErrore = (x: unknown, riserva = ""): string => {
  if (typeof ErrorEvent !== "undefined" && x instanceof ErrorEvent) {
    const file = (x.filename || "").split("/").pop() || "worker";
    return `worker: ${x.message || "errore senza messaggio"} (${file}:${x.lineno})`;
  }
  if (x instanceof Error) {
    return `${x.name}: ${x.message}`;
  }
  return riserva !== "" ? riserva : String(x);
};
window.addEventListener("error", (ev) => {
  if (!booted && !String(ev.message).includes("ResizeObserver")) {
    const testo = testoErrore(ev.error, String(ev.message || ev.error));
    console.error("[muia] errore all'avvio:", testo, ev.error);
    showError(testo);
  }
});
window.addEventListener("unhandledrejection", (ev) => {
  // Il motore chiede di tenere acceso lo schermo (Wake Lock): se il browser
  // dice di no non è un errore del gioco, quindi non lo mostro.
  if (!booted && !/wake ?lock/i.test(String(ev.reason))) {
    const testo = testoErrore(ev.reason);
    console.error("[muia] errore all'avvio:", testo, ev.reason);
    showError(testo);
  }
});

// ---------------------------------------------------------------------------
// Bara de caricamento anca drento el zogo (1.79): avvio, Nuova partita prima
// del professor, Continua, cambio de mapa. El zogo dixi quando el taca e
// quando el xe de novo fluido (plugin Muia Caricamento, via ponte); la bara
// col Wingull va avanti stimando el tempo (l'ultima volta su sto dispositivo).
// Se dura poco no se vedi gnente.
// ---------------------------------------------------------------------------
const FASI: Record<string, { frase: string; secondi: number; ritardo: number; da: number }> = {
  avvio: { frase: "Verzo el zogo…", secondi: 8, ritardo: 0, da: 0.9 },
  nova: { frase: "Preparo la partida nova…", secondi: 6, ritardo: 500, da: 0 },
  continua: { frase: "Carico el salvataggio…", secondi: 6, ritardo: 500, da: 0 },
  mapa: { frase: "Cambio posto…", secondi: 3, ritardo: 700, da: 0 },
  // 1.83: dopo el titolo, intanto che el zogo prepara el menu (Continua / Nuova partita)
  menu: { frase: "Preparo el menu…", secondi: 4, ritardo: 300, da: 0 },
};
let caricamento: { fase: string; t0: number; visibile: boolean } | null = null;
let timerCaricamento: ReturnType<typeof setInterval> | null = null;
const tempiFasi = (): Record<string, number> => {
  try {
    return JSON.parse(localStorage.getItem("muia-fasi") ?? "{}") ?? {};
  } catch {
    return {};
  }
};
const aggiornaCaricamento = () => {
  if (caricamento === null) {
    return;
  }
  // fin che la pagina no ga finì el so caricamento, la bara xe sua
  if (!booted) {
    return;
  }
  const fase = FASI[caricamento.fase] ?? FASI.mapa;
  const ms = performance.now() - caricamento.t0;
  if (!caricamento.visibile) {
    if (ms < fase.ritardo || crashMostrado) {
      return;
    }
    caricamento.visibile = true;
  }
  // avvio (schermo nero prima dei titoli): in basso; dopo, in alto
  if (motorePartio && caricamento.fase !== "avvio") {
    barEl?.classList.add("in-zogo");
  }
  if (crashMostrado) {
    hideBar();
    return;
  }
  const d = Math.max(1, (tempiFasi()[caricamento.fase] ?? fase.secondi) * 1.1);
  const t = ms / 1000;
  const f = fase.da + (1 - fase.da) * 0.97 * (1 - Math.exp((-1.6 * t) / d));
  let frase = fase.frase;
  if (t > Math.max(60, d * 6)) {
    frase = "Xe tanto che no se movi gnente: se la bara xe ferma, ricarica la pagina…";
  } else if (t > d * 3) {
    frase = "Ghe vol più del solito, ma el zogo xe drio: speta un atimo…";
  }
  setBar(f, frase + " " + Math.floor(f * 100) + "%");
};
const caricamentoGioco = (fase: string | null) => {
  if (fase !== null) {
    if (caricamento === null || caricamento.fase !== fase) {
      caricamento = { fase, t0: performance.now(), visibile: false };
    }
    if (timerCaricamento === null) {
      timerCaricamento = setInterval(aggiornaCaricamento, 150);
    }
    aggiornaCaricamento();
    return;
  }
  if (caricamento === null) {
    return;
  }
  const finito = caricamento;
  caricamento = null;
  if (timerCaricamento !== null) {
    clearInterval(timerCaricamento);
    timerCaricamento = null;
  }
  // tempo vero (senza i 3/4 de secondo de controlo), per la prossima stima
  const secondi = Math.max(0.5, (performance.now() - finito.t0) / 1000 - 0.75);
  try {
    const tempi = tempiFasi();
    const prima = tempi[finito.fase];
    tempi[finito.fase] = typeof prima === "number" ? prima * 0.5 + secondi * 0.5 : secondi;
    localStorage.setItem("muia-fasi", JSON.stringify(tempi));
  } catch {
    // niente
  }
  if (finito.visibile && !crashMostrado) {
    setBar(1, "Fato! 100%");
    setTimeout(() => {
      if (caricamento === null) {
        hideBar();
      }
    }, 400);
  } else if (booted && !crashMostrado) {
    hideBar();
  }
};

// ---------------------------------------------------------------------------
// Finestra "Qualcossa no va" (1.79): quando el zogo se rompi dopo l'avvio,
// invece del schermo fermo se dixi el motivo e cossa far.
//  - "tuo": problema del browser/telefono/rete -> ricarica, sera schede...
//  - "nostro": eror nel zogo -> manda el messagio a chi fa el zogo
// ---------------------------------------------------------------------------
type ChiDeveFar = "tuo" | "nostro";
interface Crash {
  titolo: string;
  spiega: string;
  chi: ChiDeveFar;
  dettagli?: string;
  grave?: boolean;
}
let crashMostrado = false;
const versioneZogo = (): string => String(import.meta.env.VITE_VERSIONE ?? "");
const mostraCrash = (c: Crash) => {
  // un eror grave copre uno leger; uno leger no copre niente
  const vecchio = document.getElementById("muia-crash");
  if (vecchio !== null) {
    if (!c.grave || vecchio.dataset.grave === "1") {
      return;
    }
    vecchio.remove();
  }
  crashMostrado = true;
  if (!document.getElementById("muia-crash-css")) {
    const css = document.createElement("style");
    css.id = "muia-crash-css";
    css.textContent = `
#muia-crash { position: fixed; inset: 0; z-index: 99999; display: flex; align-items: center;
  justify-content: center; background: rgba(16,16,24,.72); padding: 16px; box-sizing: border-box;
  font-family: system-ui, sans-serif; }
#muia-crash .box { background: #f8f8f0; color: #303038; border: 4px solid #e83820; border-radius: 12px;
  max-width: 520px; width: 100%; max-height: 90vh; overflow: auto; padding: 18px 18px 14px; box-sizing: border-box; }
#muia-crash h2 { margin: 0 0 8px; font-size: 1.2rem; color: #e83820; }
#muia-crash p { margin: 0 0 10px; line-height: 1.4; }
#muia-crash .chi { display: inline-block; font-size: .8rem; font-weight: 700; padding: 2px 8px;
  border-radius: 99px; margin-bottom: 10px; color: #fff; }
#muia-crash .chi.tuo { background: #2878d0; } #muia-crash .chi.nostro { background: #e83820; }
#muia-crash pre { white-space: pre-wrap; word-break: break-word; font-size: .72rem; background: #e8e8e0;
  padding: 8px; border-radius: 6px; max-height: 30vh; overflow: auto; margin: 0 0 12px; }
#muia-crash .bottoni { display: flex; gap: 8px; flex-wrap: wrap; justify-content: flex-end; }
#muia-crash button { font: inherit; font-weight: 700; padding: 10px 14px; border-radius: 8px;
  border: 2px solid #303038; background: #fff; color: #303038; cursor: pointer; }
#muia-crash button.primo { background: #e83820; border-color: #e83820; color: #fff; }`;
    document.head.appendChild(css);
  }
  const fondo = document.createElement("div");
  fondo.id = "muia-crash";
  fondo.dataset.grave = c.grave ? "1" : "0";
  const box = document.createElement("div");
  box.className = "box";
  const chi = document.createElement("span");
  chi.className = "chi " + c.chi;
  chi.textContent = c.chi === "tuo"
    ? "Problema del browser o dela rete: se sistema da ti"
    : "Problema del zogo: ghe pensa chi fa el zogo";
  const h = document.createElement("h2");
  h.textContent = c.titolo;
  const p = document.createElement("p");
  p.textContent = c.spiega;
  box.append(h, chi, p);
  const info = [
    c.dettagli ?? "",
    `Versione: ${versioneZogo() || "?"} · ${navigator.userAgent}`,
    `Ora: ${new Date().toLocaleString("it-IT")}`,
  ].filter((x) => x !== "").join("\n\n");
  const pre = document.createElement("pre");
  pre.textContent = info;
  box.appendChild(pre);
  const bottoni = document.createElement("div");
  bottoni.className = "bottoni";
  const copia = document.createElement("button");
  copia.textContent = "Copia el messagio";
  copia.addEventListener("click", () => {
    const testo = `${c.titolo}\n${c.spiega}\n\n${info}`;
    void navigator.clipboard?.writeText(testo).then(
      () => (copia.textContent = "Copià!"),
      () => (copia.textContent = "No se pol copiar: fa una foto"),
    );
  });
  bottoni.appendChild(copia);
  if (!c.grave) {
    const avanti = document.createElement("button");
    avanti.textContent = "Va avanti";
    avanti.addEventListener("click", () => fondo.remove());
    bottoni.appendChild(avanti);
  }
  const ricarica = document.createElement("button");
  ricarica.className = "primo";
  ricarica.textContent = "Ricarica la pagina";
  ricarica.addEventListener("click", () => location.reload());
  bottoni.appendChild(ricarica);
  box.appendChild(bottoni);
  fondo.appendChild(box);
  document.body.appendChild(fondo);
};

// Da un testo de eror del motor/browser a una spiegazion
const spiegaErore = (testo: string, grave: boolean): Crash => {
  if (/out of memory|Cannot enlarge memory|OOM|RangeError: (Array buffer|WebAssembly\.Memory)/i.test(testo)) {
    return {
      titolo: "El telefono (o el computer) xe restà senza memoria",
      spiega: "Sera le altre schede e app, dopo ricarica la pagina. Te ripartirà dal ultimo salvataggio.",
      chi: "tuo", dettagli: testo, grave: true,
    };
  }
  if (/Failed to fetch|NetworkError|network|Load failed|ERR_|offline/i.test(testo)) {
    return {
      titolo: "Un toco del zogo no se ga scaricà",
      spiega: "Probabilmente la rete ga tremà un atimo. Controla la conession e ricarica la pagina.",
      chi: "tuo", dettagli: testo, grave,
    };
  }
  if (/No such file|not found|ENOENT/i.test(testo)) {
    return {
      titolo: "Manca un file del zogo",
      spiega: "Ricarica la pagina: se el problema torna nel stesso posto, manda sto messagio a chi fa el zogo.",
      chi: "nostro", dettagli: testo, grave,
    };
  }
  return {
    titolo: grave ? "El zogo se ga fermà" : "El zogo ga avù un eror",
    spiega: grave
      ? "Ricarica la pagina: te ripartirà dal ultimo salvataggio. Se torna a capitar nel stesso posto, manda sto messagio a chi fa el zogo."
      : "Te pol andar avanti, ma se qualcossa no va ricarica la pagina. Manda sto messagio a chi fa el zogo, cussì i lo sistema.",
    chi: "nostro", dettagli: testo, grave,
  };
};

// Erori dopo l'avvio: dal motor (console), dal browser e dal zogo (ponte)
const erorDopoAvvio = (testo: string) => {
  if (!motorePartio || /ResizeObserver|wake ?lock/i.test(testo)) {
    return;
  }
  mostraCrash(spiegaErore(testo, true));
};
window.addEventListener("error", (ev) => {
  erorDopoAvvio(testoErrore(ev.error, String(ev.message || ev.error)));
});
window.addEventListener("unhandledrejection", (ev) => {
  const testo = testoErrore(ev.reason);
  // promesse rifiutade de poco conto (permessi, clipboard...) no ferma el zogo
  if (/AbortError|NotAllowedError|wake ?lock/i.test(testo)) {
    return;
  }
  if (motorePartio) {
    console.warn("[muia] promessa rifiutada:", testo);
  }
});
window.addEventListener("offline", () => {
  if (motorePartio && !crashMostrado) {
    mostraAviso("Senza rete: el zogo va avanti, ma lote online e aggiornamenti no funziona fin che no torna.");
  }
});
const mostraAviso = (testo: string) => {
  const el = document.createElement("div");
  el.textContent = testo;
  el.style.cssText = "position:fixed;left:50%;top:12px;transform:translateX(-50%);z-index:99998;" +
    "background:#303038;color:#fff;padding:10px 14px;border-radius:8px;font:14px system-ui,sans-serif;" +
    "max-width:90vw;box-shadow:0 2px 8px rgba(0,0,0,.4)";
  document.body.appendChild(el);
  setTimeout(() => el.remove(), 6000);
};

// Se dopo 4 minuti non è arrivato nulla, lo dico invece di lasciare il nero
setTimeout(() => {
  if (!booted) {
    showError("l'avvio sta impiegando troppo (più di 4 minuti)");
  }
}, 240000);

// ---------------------------------------------------------------------------
// Tasti a schermo: croce direzionale, A, B, START, SELECT
//   A      -> conferma (C)           B      -> annulla / corri (X)
//   START  -> menu (Z)               SELECT -> menu rapido (D)
// ---------------------------------------------------------------------------
type PadButton = "a" | "b" | "x" | "r3" | "up" | "down" | "left" | "right";

let voiFermo = false;
// col menu dela console davanti (zogo fermo) i tasti no va al zogo
const press = (button: PadButton) => {
  if (!voiFermo) {
    nostalgist.pressDown({ button });
  }
};
const release = (button: PadButton) => nostalgist.pressUp({ button });

// Tasti dela console del sito: i stessi del controller (START verzi el menu, e
// torna indrio se xe za verto)
if (cornice !== null) {
  const AZION = {
    su: "up", giu: "down", sx: "left", dx: "right",
    a: "a", b: "b", select: "r3", start: "menu",
  } as const;
  const tasti = creaTasti({ press, release });
  // Un toco sveltissimo, molà prima che el motor lezi el tasto, andaria perso:
  // ogni tasto resta schiciado almeno par un per de fotogrammi.
  const MINIMO_MS = 70;
  const quando = new Map<TastoConsole, number>();
  const drioMolar = new Map<TastoConsole, ReturnType<typeof setTimeout>>();
  const molaSubito = (k: TastoConsole) => {
    clearTimeout(drioMolar.get(k));
    drioMolar.delete(k);
    tasti.mola(AZION[k]);
  };
  // I tasti dela console i xe clic veri: A pol confermar anca le finestre che
  // verzi un file. Se fa co' se mola, che col dito xe là che el clic conta.
  let conClic: HTMLFormElement | null = null;
  muiaGioco.schicia = (k) => {
    if (k === "a") {
      conClic = finestraConClic();
    }
    if (drioMolar.has(k)) {
      molaSubito(k);
    }
    quando.set(k, performance.now());
    tasti.schicia(AZION[k]);
  };
  muiaGioco.mola = (k) => {
    if (k === "a" && conClic !== null) {
      const finestra = conClic;
      conClic = null;
      const si = finestra.querySelector<HTMLButtonElement>("[type=submit]:enabled");
      if (si !== null && finestra === finestraConClic() && navigator.userActivation?.isActive) {
        finestra.requestSubmit(si);
      }
    }
    const resta = MINIMO_MS - (performance.now() - (quando.get(k) ?? 0));
    if (resta <= 0) {
      molaSubito(k);
    } else {
      drioMolar.set(k, setTimeout(() => molaSubito(k), resta));
    }
  };
}
// Boton del zogo -> tasto dela console, par farlo veder schiciado
const TASTO_CONSOLE: Partial<Record<PadButton, TastoConsole>> = {
  up: "su", down: "giu", left: "sx", right: "dx", a: "a", b: "b", r3: "select", x: "start",
};
const mostraTasto = (button: PadButton, schiciado: boolean) => {
  const k = TASTO_CONSOLE[button];
  if (k !== undefined) {
    cornice?.tasto(k, schiciado);
  }
};

if (isTouch && cornice === null) {
  const controls = document.getElementById("controls");
  if (controls !== null) {
    controls.style.display = "block";
  }

  // Pulsanti singoli
  for (const el of document.querySelectorAll<HTMLElement>("[data-button]")) {
    const button = el.dataset.button as PadButton;
    let active = false;
    const down = (ev: PointerEvent) => {
      ev.preventDefault();
      el.setPointerCapture(ev.pointerId);
      if (!active) {
        active = true;
        el.classList.add("pressed");
        press(button);
        navigator.vibrate?.(10);
      }
    };
    const up = (ev: PointerEvent) => {
      ev.preventDefault();
      if (active) {
        active = false;
        el.classList.remove("pressed");
        release(button);
      }
    };
    el.addEventListener("pointerdown", down);
    el.addEventListener("pointerup", up);
    el.addEventListener("pointercancel", up);
    el.addEventListener("lostpointercapture", up);
    el.addEventListener("contextmenu", (ev) => ev.preventDefault());
  }

  // Croce direzionale: si può strisciare il dito da una direzione all'altra
  const dpad = document.getElementById("dpad");
  if (dpad !== null) {
    let current: PadButton | null = null;
    const set = (dir: PadButton | null) => {
      if (dir === current) {
        return;
      }
      if (current !== null) {
        release(current);
        dpad.querySelector(`[data-dir="${current}"]`)?.classList.remove("pressed");
      }
      current = dir;
      if (dir !== null) {
        press(dir);
        dpad.querySelector(`[data-dir="${dir}"]`)?.classList.add("pressed");
        navigator.vibrate?.(5);
      }
    };
    const fromEvent = (ev: PointerEvent): PadButton | null => {
      const rect = dpad.getBoundingClientRect();
      const dx = ev.clientX - (rect.left + rect.width / 2);
      const dy = ev.clientY - (rect.top + rect.height / 2);
      if (Math.hypot(dx, dy) < rect.width * 0.12) {
        return current; // zona morta al centro
      }
      if (Math.abs(dx) > Math.abs(dy)) {
        return dx > 0 ? "right" : "left";
      }
      return dy > 0 ? "down" : "up";
    };
    dpad.addEventListener("pointerdown", (ev) => {
      ev.preventDefault();
      dpad.setPointerCapture(ev.pointerId);
      set(fromEvent(ev));
    });
    dpad.addEventListener("pointermove", (ev) => {
      if (current !== null) {
        ev.preventDefault();
        set(fromEvent(ev));
      }
    });
    const end = (ev: PointerEvent) => {
      ev.preventDefault();
      set(null);
    };
    dpad.addEventListener("pointerup", end);
    dpad.addEventListener("pointercancel", end);
    dpad.addEventListener("lostpointercapture", end);
    dpad.addEventListener("contextmenu", (ev) => ev.preventDefault());
  }
}

// ---------------------------------------------------------------------------
// Tastiera da PC: la tastiera non arriva al gioco direttamente, quindi la
// traduco io negli stessi tasti virtuali usati dai pulsanti a schermo.
// Di base: Z / Spazio / Invio -> A (conferma)   X / Backspace -> B (indietro, corsa)
//   Esc -> menu sulla mappa, indietro nei menu  Shift -> funzione (menu, ordina...)
//   D -> menu rapido (SELECT)                   Frecce -> movimento
// ---------------------------------------------------------------------------
// I tasti se pol cambiar dal zogo ("Conza el zogo" → "Tasti"): la tabella
// la tien ponte.ts (bottonePerTasto). Se ricorda quale boton ga fato partir
// ogni tasto, cussì quando el se mola se mola el boton giusto.
const keyHeld = new Map<string, PadButton>();
document.addEventListener(
  "keydown",
  (ev) => {
    if (!ev.isTrusted || ev.ctrlKey || ev.metaKey || ev.altKey) {
      return;
    }
    const k = nomeTasto(ev);
    if (k === "Pause") {
      ev.stopImmediatePropagation(); // el ferma el motor (vedi cambiaPausa)
      return;
    }
    const held = keyHeld.get(k);
    const button = held ?? bottonePerTasto(k);
    if (button === undefined) {
      // Una freccia tolta dalla tabella dei tasti non deve muovere lo stesso
      if (k.startsWith("Arrow")) {
        ev.preventDefault();
        ev.stopImmediatePropagation();
      } else if (k === "f" && !ev.repeat) {
        cornice?.intiero();
      }
      return;
    }
    ev.preventDefault();
    ev.stopImmediatePropagation();
    if (held === undefined) {
      keyHeld.set(k, button);
      press(button);
      mostraTasto(button, true);
    }
  },
  true,
);
document.addEventListener(
  "keyup",
  (ev) => {
    if (!ev.isTrusted) {
      return;
    }
    const k = nomeTasto(ev);
    const button = keyHeld.get(k);
    if (button === undefined) {
      return;
    }
    ev.preventDefault();
    ev.stopImmediatePropagation();
    keyHeld.delete(k);
    release(button);
    mostraTasto(button, false);
  },
  true,
);
window.addEventListener("blur", () => {
  for (const button of keyHeld.values()) {
    release(button);
    mostraTasto(button, false);
  }
  keyHeld.clear();
});

// Controller (Bluetooth o USB): vedi controller.ts
avviaController({
  press: (b) => {
    press(b);
    mostraTasto(b, true);
  },
  release: (b) => {
    release(b);
    mostraTasto(b, false);
  },
  aviso: mostraAviso,
});

// ---------------------------------------------------------------------------
// Multiplayer online: el zogo (che nel browser no gà socket) parla col server
// tramite file nella cartela dei salvataggi; la pagina li inoltra via WebSocket.
// Vedi ponte.ts. Se la pagina xe verta da localhost se pol dar un server de
// prova con ?server=localhost:8088 (senza https).
// ---------------------------------------------------------------------------
// Account del sito (docs/sito/account.js): drento la console se dopra quel dela
// pagina, che ga za meso a posto la partida prima de verzer el zogo; verti da
// soli se carga el stesso file. Se no'l xe impizà o no ghe xe rete, gnente.
interface Conto {
  attivo: boolean;
  allinea(doc: Document): Promise<string>;
  salvata(): Promise<string | null>;
  gioca(): void;
  smetti(): void;
}
const contoDe = (w: Window) => (w as unknown as { MuiaAccount?: Conto }).MuiaAccount;
const cargaConto = async (): Promise<Conto | null> => {
  if (SUFFISSO_PROVA !== "") {
    return null; // le version de prova ga i sui salvataggi
  }
  if (cornice === null) {
    await new Promise<void>((resolve) => {
      const s = document.createElement("script");
      s.src = new URL("../sito/account.js", location.href).href;
      s.onload = s.onerror = () => resolve();
      setTimeout(resolve, 4000);
      document.head.append(s);
    });
  }
  const c = contoDe(cornice === null ? window : window.parent);
  return c?.attivo ? c : null;
};
const conto = await cargaConto().catch(() => null);
if (conto !== null && cornice === null) {
  await conto.allinea(document);
}
if (conto !== null) {
  let contoDetto = "";
  const mandaPartida = async () => {
    const esito = await conto.salvata();
    if (esito === "mandata") {
      mostraAviso("Partida salvada anca sul tuo account.");
    } else if ((esito === "altrove" || esito === "fuori") && contoDetto !== esito) {
      contoDetto = esito;
      mostraAviso(
        esito === "fuori"
          ? "Te son fora del tuo account: la partida resta solo su sto dispositivo. Torna entrar dal menu Account."
          : "Sul tuo account xe una partida più nova, de un altro dispositivo. Quala tignir te lo sceglierà la prossima volta che te verzi el zogo.",
      );
    }
  };
  let fraPoco: ReturnType<typeof setTimeout> | undefined;
  window.addEventListener("muia-salvato", (ev) => {
    if (/(^|\/)Game\.rxdata$/.test((ev as CustomEvent<string>).detail)) {
      clearTimeout(fraPoco);
      fraPoco = setTimeout(() => void mandaPartida(), 800);
    }
  });
  // in modo sicuro el motor scrive per conto suo: se controla ogni tanto
  setInterval(() => void mandaPartida(), 60_000);
}

// 2.00: salvataggi in memoria. Se fa adesso (dopo "Gioca"), cussì un
// salvataggio caricà dala pagina iniziale xe za in OPFS.
let specchio: Specchio | null = null;
if (SALVATAGGI_IN_MEMORIA && opfs !== null) {
  const fsMotore = nostalgist.getEmscriptenFS();
  try {
    specchio = await avviaSpecchio(
      fsMotore,
      opfs,
      SALVATAGGI_RADICE,
      MEMORIA_RADICE + "/" + SALVATAGGI_RADICE,
    );
    creaCartele(fsMotore, SAVE_DIRECTORY_MOTORE);
    // par provar dala console: await muiaSalvataggi.salvaTuto()
    (window as unknown as { muiaSalvataggi?: Specchio }).muiaSalvataggi = specchio;
  } catch (err) {
    // Senza la copia el zogo partiria senza salvataggi: meio fermarse.
    console.error(err);
    showError(
      "no riesco a lezer i salvataggi (" + String((err as Error)?.message ?? err).slice(0, 80) +
        "). Prova a ricaricar, o verzi la pagina con ?salvataggi=opfs",
    );
    throw err;
  }
}
// El ponte cerca la cartela "Saves" dove la xe adesso (memoria o OPFS)
const trovaCartellaPonte = async () => {
  if (!SALVATAGGI_IN_MEMORIA) {
    return trovaCartellaSaves();
  }
  const fsMotore = nostalgist.getEmscriptenFS();
  const radice = MEMORIA_RADICE + "/" + SALVATAGGI_RADICE;
  creaCartele(fsMotore, radice);
  const r = cartellaMemoria(fsMotore, radice, SALVATAGGI_RADICE);
  const cerca = async (dir: any, livello: number): Promise<any> => {
    for await (const [nome, handle] of dir.entries()) {
      if (handle.kind !== "directory") {
        continue;
      }
      if (nome === "Saves") {
        return handle;
      }
      if (livello < 6) {
        const trovata = await cerca(handle, livello + 1);
        if (trovata !== null) {
          return trovata;
        }
      }
    }
    return null;
  };
  const esistente = await cerca(r, 0);
  if (esistente !== null) {
    return esistente;
  }
  let dir = r;
  for (const nome of SALVATAGGI_PERCORSO) {
    dir = await dir.getDirectoryHandle(nome, { create: true });
  }
  return dir;
};

// Classifica dei tempi: stesso archivio del diario del sito (docs/SUPABASE.md).
// La chiave xe publica (docs/_data/guestbook.yml): la sicureza sta nel database.
const CLASSIFICA_URL = "https://ellahsesuazpqfjcwqyr.supabase.co/rest/v1/rpc/manda_tempo";
const CLASSIFICA_CHIAVE = "sb_publishable_BHeU64bQJB5X8jXLKALP7g_1elUDjR5";

const SERVER_MULTIPLAYER = "pokemon-muia-server-eu.onrender.com";
if (opfs !== null && opfs !== undefined) {
  const locale = ["localhost", "127.0.0.1"].includes(location.hostname);
  const prova = locale ? new URLSearchParams(location.search).get("server") : null;
  const host = prova ?? SERVER_MULTIPLAYER;
  const sicuro = prova === null;
  avviaPonte({
    trovaCartella: trovaCartellaPonte,
    urlWebSocket: (sicuro ? "wss://" : "ws://") + host + "/ws",
    urlSveglia: (sicuro ? "https://" : "http://") + host + "/",
    log: (...args) => console.log(...args),
    fileDaCaricare: () => {
      const f = fileDaCaricare;
      fileDaCaricare = null;
      return f;
    },
    leggiFileSalvataggio: leggiFileSalvataggio,
    mostraJoystick,
    caricamento: caricamentoGioco,
    mandaTempo: async (json) => {
      const r = await fetch(CLASSIFICA_URL, {
        method: "POST",
        headers: { "Content-Type": "application/json", apikey: CLASSIFICA_CHIAVE },
        body: json,
        signal: AbortSignal.timeout(15000),
      });
      if (!r.ok) {
        throw new Error(`classifica: ${r.status}`);
      }
      return Number(await r.json());
    },
    erore: (e) => {
      const dettagli = `${e.tipo} (mapa ${e.mapa}, versione ${e.versione})\n${e.messagio}`;
      const c = spiegaErore(dettagli, e.grave);
      // un eror del zogo xe sempre "nostro", anca se el testo parla de file
      if (!/memoria/.test(c.titolo)) {
        c.chi = "nostro";
      }
      mostraCrash(c);
    },
  });
}

await nostalgist.start();
conto?.gioca(); // quanti che zoga: solo un numero, senza nomi

// Dal menu dela console el zogo resta verto ma fermo, e dopo el va avanti de
// dove che el iera. Se ferma col tasto Pause (vedi input_pause_toggle), che el
// motor lexe solo tra un fotograma e l'altro: per quel se spetta che el gabi finì
// de caricar. Per ripartir ghe xe un comando sicuro, che va ben anca se no
// el iera fermo: cussì no pol mai restar incantà.
const speta = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
let motorFermo = false;
let drioCambiar = false;
const cambiaPausa = async (fermo: boolean) => {
  voiFermo = fermo;
  if (drioCambiar || !motorePartio) {
    return;
  }
  drioCambiar = true;
  while (motorFermo !== voiFermo) {
    if (!voiFermo) {
      (nostalgist.getEmscriptenModule() as unknown as { _cmd_unpause(): void })._cmd_unpause();
      motorFermo = false;
    } else if (caricamento !== null) {
      await speta(300);
    } else {
      motorFermo = true;
      nostalgist.pressDown({ button: "a", player: 2 });
      await speta(150);
      nostalgist.pressUp({ button: "a", player: 2 });
      await speta(150);
    }
  }
  drioCambiar = false;
};
muiaGioco.ferma = () => {
  conto?.smetti();
  void cambiaPausa(true);
};
muiaGioco.riprendi = () => {
  conto?.gioca();
  void cambiaPausa(false);
};
