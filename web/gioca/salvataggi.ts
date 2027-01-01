// Pokémon Muia: salvataggi in memoria, con copia in OPFS (2.00)
//
// Prima el motor scriveva e lexeva i salvataggi direttamente in OPFS (la
// memoria permanente del browser). El problema: mkxp-z monta la cartela dei
// salvataggi SOPRA i file del zogo, quindi par ogni file del zogo (sprite,
// musica, mape: più de 12.000) el motor domandava prima a OPFS "ghe xe sto
// file qua?". Ogni domanda a OPFS passa par un altro thread e su un telefono
// costa tanto: all'avvio ("Indicizzo i file del gioco…") e ogni volta che el
// zogo verzi un file.
//
// Adesso:
//  1. prima de partir, i salvataggi vien copiai da OPFS in memoria (MEMFS);
//  2. el motor lavora solo in memoria (svelto);
//  3. ogni secondo la pagina controla se un file xe cambià e lo copia in OPFS
//     (anca quando la pagina va in background o se sera).
//
// I file del ponte (muia_*.bin, vedi ponte.ts) no se copia: i xe messagi che
// dura un atimo. Par el ponte ghe xe "cartellaMemoria", che se comporta come
// una cartela OPFS ma lavora in memoria.

/* eslint-disable @typescript-eslint/no-explicit-any */
type FsEmscripten = any; // FS de Emscripten (WasmFS)
type CartellaOpfs = any; // FileSystemDirectoryHandle

const TIPO = 0o170000;
const CARTELA = 0o040000;
const xeCartela = (mode: number) => (mode & TIPO) === CARTELA;

/** File del ponte: messagi temporanei, mai copiai in OPFS */
const xeDelPonte = (nome: string) => /^muia_.*\.bin$/.test(nome);

const nomi = (fs: FsEmscripten, dir: string): string[] =>
  (fs.readdir(dir) as string[]).filter((n) => n !== "." && n !== "..");

const statOpz = (fs: FsEmscripten, percorso: string): any | null => {
  try {
    return fs.stat(percorso);
  } catch (err) {
    return null;
  }
};

/** Crea tute le cartele del percorso (come mkdir -p) */
export const creaCartele = (fs: FsEmscripten, percorso: string) => {
  let adesso = "";
  for (const parte of percorso.split("/").filter((p) => p.length > 0)) {
    adesso += "/" + parte;
    const st = statOpz(fs, adesso);
    if (st === null) {
      fs.mkdir(adesso);
    } else if (!xeCartela(st.mode)) {
      throw new Error(adesso + " no xe una cartela");
    }
  }
};

/**
 * Scrive un file grando (el zogo, le risorse) in memoria a tochi, senza
 * tegnir tuto el file anca in JavaScript. Se no va, lo scrive in un colpo.
 */
export const scriviFileGrando = async (fs: FsEmscripten, percorso: string, blob: Blob) => {
  creaCartele(fs, percorso.slice(0, percorso.lastIndexOf("/")));
  // 2.02: tochi picoli e file za grando giusto (truncate): la memoria del
  // motor no la deve mai cresser de colpo (sul telefono la pol finir)
  const TOCO = 2 * 1024 * 1024;
  try {
    fs.writeFile(percorso, new Uint8Array(0));
    fs.truncate(percorso, blob.size);
    const stream = fs.open(percorso, "r+");
    try {
      for (let da = 0; da < blob.size; da += TOCO) {
        const dati = new Uint8Array(await blob.slice(da, da + TOCO).arrayBuffer());
        let scriti = 0;
        while (scriti < dati.length) {
          const n = fs.write(stream, dati, scriti, dati.length - scriti, da + scriti);
          if (!(n > 0)) {
            throw new Error("scrittura ferma a " + (da + scriti));
          }
          scriti += n;
        }
      }
    } finally {
      fs.close(stream);
    }
    if (statOpz(fs, percorso)?.size === blob.size) {
      return;
    }
    console.warn("scriviFileGrando: dimension sbaliada, riscrivo in un colpo", percorso);
  } catch (err) {
    console.warn("scriviFileGrando: a tochi no va, riscrivo in un colpo", percorso, err);
  }
  fs.writeFile(percorso, new Uint8Array(await blob.arrayBuffer()));
};

/** "Firma" de un file: se la cambia, el file xe stà riscrito */
const firma = (fs: FsEmscripten, percorso: string, st: any): string => {
  const m = st.mtime;
  const t = typeof m === "number" ? m : m instanceof Date ? m.getTime() : Number(m);
  if (Number.isFinite(t)) {
    return st.size + ":" + t;
  }
  // senza data de modifica: un riassunto del contenuto (i file xe picoli)
  const dati: Uint8Array = fs.readFile(percorso);
  let h = 0x811c9dc5;
  for (let i = 0; i < dati.length; i++) {
    h = Math.imul(h ^ dati[i], 0x01000193);
  }
  return st.size + "#" + (h >>> 0).toString(16);
};

/** Tuti i file (no del ponte) sotto "radice", con percorso relativo */
const elencaMemoria = (fs: FsEmscripten, radice: string) => {
  const trovati = new Map<string, any>();
  const visita = (dir: string, rel: string) => {
    for (const nome of nomi(fs, dir)) {
      const percorso = dir + "/" + nome;
      const st = statOpz(fs, percorso);
      if (st === null) {
        continue;
      }
      if (xeCartela(st.mode)) {
        visita(percorso, rel + nome + "/");
      } else if (!xeDelPonte(nome)) {
        trovati.set(rel + nome, st);
      }
    }
  };
  if (statOpz(fs, radice) !== null) {
    visita(radice, "");
  }
  return trovati;
};

const cartelaOpfs = async (radice: CartellaOpfs, parti: string[], crea: boolean) => {
  let dir = radice;
  for (const parte of parti) {
    dir = await dir.getDirectoryHandle(parte, { create: crea });
  }
  return dir;
};

/** Sto browser pol scriver file in OPFS dala pagina? (Safari vecio no) */
export const opfsScrivibile = async (opfs: CartellaOpfs): Promise<boolean> => {
  try {
    const dir = await opfs.getDirectoryHandle("muia-prova-scrittura", { create: true });
    const fh = await dir.getFileHandle("prova.bin", { create: true });
    if (typeof fh.createWritable !== "function") {
      return false;
    }
    const w = await fh.createWritable();
    await w.write(new Uint8Array([1, 2, 3]));
    await w.close();
    const letto = new Uint8Array(await (await fh.getFile()).arrayBuffer());
    await opfs.removeEntry("muia-prova-scrittura", { recursive: true }).catch(() => {});
    return letto.length === 3 && letto[2] === 3;
  } catch (err) {
    console.warn("OPFS no scrivibile dala pagina", err);
    return false;
  }
};

export interface Specchio {
  /** Copia subito in OPFS tuto quel che xe cambià */
  salvaTuto: () => Promise<void>;
}

/**
 * Copia la cartela OPFS "nomeRadice" in memoria (in "radiceMemoria"), poi
 * tien OPFS ala pari con la memoria.
 */
export const avviaSpecchio = async (
  fs: FsEmscripten,
  opfs: CartellaOpfs,
  nomeRadice: string,
  radiceMemoria: string,
): Promise<Specchio> => {
  // 1. OPFS -> memoria
  const noti = new Map<string, string>(); // file uguali in OPFS e in memoria -> firma
  creaCartele(fs, radiceMemoria);
  let radiceOpfs: CartellaOpfs;
  try {
    radiceOpfs = await opfs.getDirectoryHandle(nomeRadice);
  } catch (err) {
    radiceOpfs = null; // ancora nissun salvataggio
  }
  let copiai = 0;
  if (radiceOpfs !== null) {
    const copia = async (dir: CartellaOpfs, rel: string) => {
      for await (const [nome, handle] of dir.entries()) {
        if (handle.kind === "directory") {
          creaCartele(fs, radiceMemoria + "/" + rel + nome);
          await copia(handle, rel + nome + "/");
        } else if (!xeDelPonte(nome)) {
          const dati = new Uint8Array(await (await handle.getFile()).arrayBuffer());
          const percorso = radiceMemoria + "/" + rel + nome;
          fs.writeFile(percorso, dati);
          noti.set(rel + nome, firma(fs, percorso, fs.stat(percorso)));
          copiai++;
        }
      }
    };
    await copia(radiceOpfs, "");
  }
  console.log("Salvataggi in memoria: " + copiai + " file copiai da OPFS");

  // 2. memoria -> OPFS
  const candidati = new Map<string, string>(); // cambiai, in attesa che i se fermi
  const spariti = new Set<string>();
  let occupato: Promise<void> | null = null;

  const scriviInOpfs = async (rel: string) => {
    const parti = rel.split("/");
    const dir = await cartelaOpfs(opfs, [nomeRadice, ...parti.slice(0, -1)], true);
    const dati: Uint8Array = fs.readFile(radiceMemoria + "/" + rel);
    const fh = await dir.getFileHandle(parti[parti.length - 1], { create: true });
    const w = await fh.createWritable();
    await w.write(dati);
    await w.close();
    // par chi ga l'account: main.ts manda la partida anca online
    window.dispatchEvent(new CustomEvent("muia-salvato", { detail: rel }));
  };

  const togliDaOpfs = async (rel: string) => {
    const parti = rel.split("/");
    try {
      const dir = await cartelaOpfs(opfs, [nomeRadice, ...parti.slice(0, -1)], false);
      await dir.removeEntry(parti[parti.length - 1]);
    } catch (err) {
      if ((err as DOMException)?.name !== "NotFoundError") {
        throw err;
      }
    }
  };

  // forza = false: un file vien copià solo se no'l xe cambià dal giro prima
  // (cussì no se copia un file che el motor sta ancora scrivendo)
  const giro = async (forza: boolean) => {
    const adesso = elencaMemoria(fs, radiceMemoria);
    for (const [rel, st] of adesso) {
      let f: string;
      try {
        f = firma(fs, radiceMemoria + "/" + rel, st);
      } catch (err) {
        continue; // tolto intanto
      }
      if (noti.get(rel) === f) {
        candidati.delete(rel);
        continue;
      }
      if (forza || candidati.get(rel) === f) {
        try {
          await scriviInOpfs(rel);
          noti.set(rel, f);
          candidati.delete(rel);
        } catch (err) {
          console.error("Salvataggio no copià in OPFS", rel, err);
        }
      } else {
        candidati.set(rel, f);
      }
    }
    for (const rel of [...noti.keys()]) {
      if (adesso.has(rel)) {
        spariti.delete(rel);
        continue;
      }
      if (forza || spariti.has(rel)) {
        try {
          await togliDaOpfs(rel);
          noti.delete(rel);
          spariti.delete(rel);
        } catch (err) {
          console.error("Salvataggio no tolto da OPFS", rel, err);
        }
      } else {
        spariti.add(rel);
      }
    }
    for (const rel of [...candidati.keys()]) {
      if (!adesso.has(rel)) {
        candidati.delete(rel);
      }
    }
  };

  const esegui = (forza: boolean): Promise<void> => {
    const prima = occupato ?? Promise.resolve();
    const questo = prima
      .then(() => giro(forza))
      .catch((err) => console.error("Specchio salvataggi", err))
      .finally(() => {
        if (occupato === questo) {
          occupato = null;
        }
      });
    occupato = questo;
    return questo;
  };

  setInterval(() => {
    if (occupato === null) {
      void esegui(false);
    }
  }, 1000);
  const salvaTuto = () => esegui(true);
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "hidden") {
      void salvaTuto();
    }
  });
  window.addEventListener("pagehide", () => void salvaTuto());

  return { salvaTuto };
};

// ---------------------------------------------------------------------------
// Cartela in memoria che se comporta come una cartela OPFS (solo quel che usa
// ponte.ts: entries, getFileHandle, getDirectoryHandle, removeEntry; i file:
// getFile, createWritable).
// ---------------------------------------------------------------------------
const noTrovà = (nome: string) => new DOMException(nome + " no trovà", "NotFoundError");

const fileMemoria = (fs: FsEmscripten, percorso: string, nome: string) => ({
  kind: "file" as const,
  name: nome,
  async getFile(): Promise<File> {
    const st = statOpz(fs, percorso);
    if (st === null) {
      throw noTrovà(nome);
    }
    const dati: Uint8Array = fs.readFile(percorso);
    return new File([dati as BlobPart], nome);
  },
  async createWritable() {
    const pezzi: Uint8Array[] = [];
    return {
      async write(dati: Uint8Array | ArrayBuffer | Blob | string) {
        if (typeof dati === "string") {
          pezzi.push(new TextEncoder().encode(dati));
        } else if (dati instanceof Blob) {
          pezzi.push(new Uint8Array(await dati.arrayBuffer()));
        } else if (dati instanceof ArrayBuffer) {
          pezzi.push(new Uint8Array(dati));
        } else {
          pezzi.push(new Uint8Array(dati.buffer, dati.byteOffset, dati.byteLength).slice());
        }
      },
      async close() {
        const tot = pezzi.reduce((n, p) => n + p.length, 0);
        const tutto = new Uint8Array(tot);
        let i = 0;
        for (const p of pezzi) {
          tutto.set(p, i);
          i += p.length;
        }
        fs.writeFile(percorso, tutto);
      },
    };
  },
});

export const cartellaMemoria = (fs: FsEmscripten, percorso: string, nome = ""): CartellaOpfs => ({
  kind: "directory" as const,
  name: nome,
  async *entries() {
    let elenco: string[];
    try {
      elenco = nomi(fs, percorso);
    } catch (err) {
      return;
    }
    for (const n of elenco) {
      const p = percorso + "/" + n;
      const st = statOpz(fs, p);
      if (st === null) {
        continue;
      }
      yield [n, xeCartela(st.mode) ? cartellaMemoria(fs, p, n) : fileMemoria(fs, p, n)] as const;
    }
  },
  async getDirectoryHandle(n: string, opz?: { create?: boolean }) {
    const p = percorso + "/" + n;
    const st = statOpz(fs, p);
    if (st === null) {
      if (!opz?.create) {
        throw noTrovà(n);
      }
      fs.mkdir(p);
    } else if (!xeCartela(st.mode)) {
      throw new DOMException(n + " xe un file", "TypeMismatchError");
    }
    return cartellaMemoria(fs, p, n);
  },
  async getFileHandle(n: string, opz?: { create?: boolean }) {
    const p = percorso + "/" + n;
    const st = statOpz(fs, p);
    if (st === null) {
      if (!opz?.create) {
        throw noTrovà(n);
      }
      fs.writeFile(p, new Uint8Array(0));
    } else if (xeCartela(st.mode)) {
      throw new DOMException(n + " xe una cartela", "TypeMismatchError");
    }
    return fileMemoria(fs, p, n);
  },
  async removeEntry(n: string) {
    const p = percorso + "/" + n;
    const st = statOpz(fs, p);
    if (st === null) {
      throw noTrovà(n);
    }
    if (xeCartela(st.mode)) {
      fs.rmdir(p);
    } else {
      fs.unlink(p);
    }
  },
});
