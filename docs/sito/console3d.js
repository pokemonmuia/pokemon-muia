// La console mentre arriva e si apre: un oggetto 3D vero (WebGL), con le stesse facce disegnate della pagina.
// Le immagini 3d-*.webp hanno quattro riquadri: parte fissa, quanto prende della scocca, dei tasti, delle scritte.
// Così i colori scelti valgono anche qui. Misure prese dalla pagina: verticale larga 400, orizzontale larga 1200.
const Console3D = (() => {
  const tela = document.querySelector('#tela3d');
  const gl = tela.getContext('webgl', { alpha: true, antialias: true, powerPreference: 'high-performance' });
  if (!gl) return { pronta: () => false };
  const FACCE = { v: ['base', 'tasti', 'fronte', 'dorso'], o: ['corpo', 'tasti'] };
  const VS = `attribute vec3 p,n;attribute vec3 t;uniform mat3 R;uniform vec3 C,O;uniform vec4 V;uniform float K;varying vec3 vn,vt;varying vec3 vp;
    void main(){vec3 q=R*((p-C)*K)+O;float P=1700.,w=(P-q.z)/P;vn=R*n;vt=t;vp=p;gl_Position=vec4((q.x-V.x)/V.x,-(q.y-V.y)/V.y,-q.z/2400.*w,w);}`;
  const FS = `precision mediump float;varying vec3 vn,vt;varying vec3 vp;uniform sampler2D f;uniform vec3 S,T,X;uniform float U;uniform vec4 B;uniform vec4 Q;
    const vec3 L=vec3(-.33,-.62,.71);
    void main(){
      if(vt.z>4.5){vec2 d=abs(vp.xy-Q.xy)-Q.zw+40.;float s=length(max(d,0.))+min(max(d.x,d.y),0.)-40.;float a=.5*(1.-smoothstep(-34.,46.,s));gl_FragColor=vec4(vec3(.012,.035,.125)*a,a);return;}
      vec3 n=normalize(vn),c;
      if(vt.z<.5){vec2 u=clamp(vt.xy,.0015,.9985)*.5;c=texture2D(f,u).rgb+S*texture2D(f,u+vec2(.5,0.)).r+T*texture2D(f,u+vec2(0.,.5)).r+X*texture2D(f,u+vec2(.5)).r;}
      else c=(vt.z<1.5||vt.z>2.5?S*.86:T*.86)*(1.-.4*smoothstep(.07,0.,abs(vt.y-.5)));
      float l=clamp(.42+.58*dot(n,L)/L.z,.3,1.1);vec3 h=normalize(L+vec3(0.,0.,1.));
      float s=max(0.,pow(max(dot(n,h),0.),34.)-pow(h.z,34.));
      float V=max(U,step(2.5,vt.z));c=c*mix(1.,l,V)+s*.13*V;
      if(B.w>0.)c*=1.-B.w*(1.-smoothstep(B.y-50.,B.y+70.,vp.y-B.x));
      gl_FragColor=vec4(c,1.);}`;
  const scia = (t, s) => { const o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o); if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) console.warn(gl.getShaderInfoLog(o)); return o; };
  const pr = gl.createProgram(); gl.attachShader(pr, scia(gl.VERTEX_SHADER, VS)); gl.attachShader(pr, scia(gl.FRAGMENT_SHADER, FS)); gl.linkProgram(pr); gl.useProgram(pr);
  const u = Object.fromEntries('R C O V K S T X U B Q'.split(' ').map(n => [n, gl.getUniformLocation(pr, n)]));
  const posti = ['p', 'n', 't'].map(n => gl.getAttribLocation(pr, n)); posti.forEach(a => gl.enableVertexAttribArray(a));
  const mobile = gl.createBuffer(), serbo = {};   // forme che non cambiano: si calcolano una volta e restano nella scheda grafica
  const usa = b => { gl.bindBuffer(gl.ARRAY_BUFFER, b); posti.forEach((a, i) => gl.vertexAttribPointer(a, 3, gl.FLOAT, false, 36, i * 12)); };
  gl.enable(gl.DEPTH_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  const facce = {}, chieste = {};
  let persa = false; tela.addEventListener('webglcontextlost', () => { persa = true; });
  function carica(o, poi) {
    if (chieste[o]) return; chieste[o] = 1; let n = 0;
    for (const f of FACCE[o]) { const im = new Image(); im.onload = () => { const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, im);
      for (const [k, v] of [[gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE], [gl.TEXTURE_MIN_FILTER, gl.LINEAR]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
      facce[o + f] = t; if (++n === FACCE[o].length) { facce[o] = 1; poi(); } }; im.src = `sito/img/3d-${o}-${f}.webp`; }
  }

  /* ---------- forme ---------- */
  const PI = Math.PI;
  function tondo(x, y, w, h, r, passi = 9) {      // rettangolo coi quattro angoli [rx, ry]: sopra sx, sopra dx, sotto dx, sotto sx
    const P = [], A = [[x + r[0][0], y + r[0][1], PI], [x + w - r[1][0], y + r[1][1], 1.5 * PI], [x + w - r[2][0], y + h - r[2][1], 0], [x + r[3][0], y + h - r[3][1], .5 * PI]];
    A.forEach(([cx, cy, a], i) => { for (let j = 0; j <= passi; j++) { const q = a + j / passi * PI / 2, c = Math.cos(q), s = Math.sin(q), nx = c * r[i][1], ny = s * r[i][0], l = Math.hypot(nx, ny) || 1; P.push([cx + c * r[i][0], cy + s * r[i][1], nx / l, ny / l]); } });
    return P;
  }
  const pari = r => [[r, r], [r, r], [r, r], [r, r]];
  function croce(x, y, w) { const a = w / 3, r = 9, P = [], K = [[1, 0, 1], [2, 0, 1], [2, 1, 0], [3, 1, 1], [3, 2, 1], [2, 2, 0], [2, 3, 1], [1, 3, 1], [1, 2, 0], [0, 2, 1], [0, 1, 1], [1, 1, 0]];
    K.forEach(([i, j, f], k) => { const p = K[(k + 11) % 12], q = K[(k + 1) % 12], d1 = [Math.sign(i - p[0]), Math.sign(j - p[1])], d2 = [Math.sign(q[0] - i), Math.sign(q[1] - j)], X = x + i * a, Y = y + j * a, n1 = [d1[1], -d1[0]], n2 = [d2[1], -d2[0]];
      if (!f) { P.push([X, Y, n1[0], n1[1]], [X, Y, n2[0], n2[1]]); return; }
      const cx = X - d1[0] * r + d2[0] * r, cy = Y - d1[1] * r + d2[1] * r; for (let j = 0; j <= 4; j++) { const t = j / 4 * PI / 2, c = Math.cos(t), s = Math.sin(t), nx = n1[0] * c + n2[0] * s, ny = n1[1] * c + n2[1] * s; P.push([cx + nx * r, cy + ny * r, nx, ny]); } });
    return P; }
  let V = [];
  const metti = (p, n, t) => V.push(p[0], p[1], p[2], n[0], n[1], n[2], t[0], t[1], t[2]);
  // piastra: faccia davanti (con immagine), bordo smussato, fianco, ed eventuale faccia dietro
  function piastra(P, z, alto, b, uv, lato, tf = (p, n) => [p, n], dietro = null) {
    const T3 = (x, y) => uv ? [...uv(x, y), 0] : [0, .25, lato], N = P.length, c = P.reduce((a, p) => [a[0] + p[0] / N, a[1] + p[1] / N], [0, 0]), G = [];
    for (let j = 0; j <= 4; j++) { const a = j / 4 * PI / 2; G.push([b * (1 - Math.sin(a)), z - b * (1 - Math.cos(a)), Math.sin(a), Math.cos(a)]); }
    const v = (p, g, m, q) => { const x = p[0] - p[2] * g[0], y = p[1] - p[3] * g[0], [a, n] = tf([x, y, g[1]], [p[2] * g[2], p[3] * g[2], g[3]]), w = m ? [0, q, m] : T3(x, y); metti(a, n, w); };
    const fascia = (g, h, m, q1, q2) => { for (let i = 0; i < N; i++) { const p = P[i], r = P[(i + 1) % N]; v(p, g, m, q1); v(r, g, m, q1); v(r, h, m, q2); v(p, g, m, q1); v(r, h, m, q2); v(p, h, m, q2); } };
    const tappo = (g, s) => { const [a, n] = tf([c[0], c[1], g[1]], [0, 0, s]); for (let i = 0; i < N; i++) { metti(a, n, T3(c[0], c[1])); v(P[i], g, 0); v(P[(i + 1) % N], g, 0); } };
    tappo(G[0], 1); for (let j = 0; j < 4; j++) fascia(G[j], G[j + 1], 0);
    const fondo = [0, z - alto + b, 1, 0]; fascia(G[4], fondo, lato, 0, 1);
    if (dietro) { uv = dietro; const D = G.map(g => [g[0], 2 * z - alto - g[1], g[2], -g[3]]); for (let j = 0; j < 4; j++) fascia(D[j], D[j + 1], 0); tappo(D[0], -1); }
  }
  function rullo(x0, x1, y, z, r, m, ombra = 0) { const K = 18; for (let i = 0; i < K; i++) { const q = j => { const a = (i + j) / K * 2 * PI; return [Math.cos(a), Math.sin(a)]; }, a = q(0), b = q(1), P = (x, s) => [x, y + s[0] * r, z + s[1] * r], n = s => [0, s[0], s[1]];
    for (const [x, s] of [[x0, a], [x1, a], [x1, b], [x0, a], [x1, b], [x0, b]]) metti(P(x, s), n(s), [0, ombra, m]);
    for (const [x, d] of [[x0, -1], [x1, 1]]) { metti([x, y, z], [d, 0, 0], [0, ombra, m]); metti(P(x, a), [d, 0, 0], [0, ombra, m]); metti(P(x, b), [d, 0, 0], [0, ombra, m]); } } }

  let M = null;
  function disegna(o) {                            // o: forma, x, y, k, W, H, gx, gy, d (apertura 0..1), viva, colori
    const dpr = Math.min(devicePixelRatio || 1, 2), w = Math.round(o.W * dpr), h = Math.round(o.H * dpr);
    if (tela.width !== w || tela.height !== h) { tela.width = w; tela.height = h; tela.style.width = o.W + 'px'; tela.style.height = o.H + 'px'; }
    gl.viewport(0, 0, w, h); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    const v = o.forma === 'v', w0 = v ? 400 : 1200, h0 = v ? 752 : 615.4, a = o.gx * PI / 180, b = o.gy * PI / 180, ca = Math.cos(a), sa = Math.sin(a), cb = Math.cos(b), sb = Math.sin(b);
    // come rotateX(a) rotateY(b) dei fogli di stile
    const R = [cb, sa * sb, -ca * sb, 0, ca, sa, sb, -sa * cb, ca * cb], C = [w0 / 2, h0 / 2, 0], O = [o.x + w0 * o.k / 2, o.y + h0 * o.k / 2, 0];
    M = { R, C, O, k: o.k, W: o.W, H: o.H };
    gl.uniformMatrix3fv(u.R, false, R); gl.uniform3fv(u.C, C); gl.uniform3fv(u.O, O); gl.uniform1f(u.K, o.k); gl.uniform4f(u.V, o.W / 2, o.H / 2, 0, 0); gl.uniform1f(u.U, o.viva);
    const col = (n, c) => gl.uniform3f(n, ...[1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16) / 255)); col(u.S, o.scocca); col(u.T, o.tasti);
    const ombra = (x = 0, y = 0, s = 0) => gl.uniform4f(u.B, x, y, 0, s);
    const via = (f, scritta) => { if (!V.length) return; if (f) gl.bindTexture(gl.TEXTURE_2D, facce[o.forma + f]); col(u.X, scritta || '#ffffff'); usa(mobile); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(V), gl.DYNAMIC_DRAW); gl.drawArrays(gl.TRIANGLES, 0, V.length / 9); V = []; };
    const ferma = (nome, fai, f, scritta) => {
      nome += o.forma; let g = serbo[nome]; const quota = Math.round(o.viva * 200);
      if (!g || g.quota !== quota) { fai(); g = serbo[nome] = { b: g ? g.b : gl.createBuffer(), n: V.length / 9, quota }; usa(g.b); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(V), gl.STATIC_DRAW); V = []; } else usa(g.b);
      if (f) gl.bindTexture(gl.TEXTURE_2D, facce[o.forma + f]); col(u.X, scritta || '#ffffff'); gl.drawArrays(gl.TRIANGLES, 0, g.n); };
    const piega = 321.1, d = o.d, y0 = v ? piega * (1 - Math.max(0, 2 * d - 1)) : 0;
    // ombra morbida sullo sfondo
    ombra(); gl.disable(gl.DEPTH_TEST); gl.uniform4f(u.Q, w0 / 2, (y0 + h0) / 2 + 26, w0 / 2, (h0 - y0) / 2);
    for (const [x, y] of [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]) metti([mix(-90, w0 + 90, x), mix(y0 - 60, h0 + 130, y), -50], [0, 0, 1], [0, 0, 5]);
    via('tasti'); gl.enable(gl.DEPTH_TEST);
    const pulsanti = (P, uv, q) => { const g = P.croce, z = 9 * q; piastra(croce(g[0], g[1], g[2]), z, z + 6, 3 * q, uv, 2);
      for (const t of [P.a, P.b]) piastra(tondo(t[0], t[1], t[2], t[2], pari(t[2] / 2)), z, z + 6, 4 * q, uv, 2);
      for (const t of [P.select, P.start]) piastra(tondo(t[0], t[1], t[2], t[3], pari(t[3] / 2)), 6 * q, 10 * q, 2.5 * q, uv, 2); };
    const q = mix(.35, 1, o.viva);                 // alla fine i rilievi si abbassano e combaciano con la pagina
    if (v) {
      const uv = (x, y) => [x / 400, (y - piega) / 430.9], r = 24;
      const th = mix(Math.acos(1 - 2 * d), PI * d, .5), ct = Math.cos(th), st = Math.sin(th), e = d * d * (3 - 2 * d), lungo = mix(430.9, piega, e), rc = mix(1.7 * r, r, e), zc = 13 * q;
      ombra(piega, Math.max(0, lungo * ct), .62 * (1 - lim(d / .62, 0, 1)) * Math.min(1, o.viva * 4));
      ferma('spalle', () => { for (const x of [-5, 333]) piastra(tondo(x, piega + 2, 72, 30, pari(12)), -8, 20, 5, null, 2); }, 'tasti');
      ferma('base', () => piastra(tondo(0, piega, 400, 430.9, [[r / 2, r / 2], [r / 2, r / 2], [1.7 * r, 1.7 * r], [1.7 * r, 1.7 * r]]), 0, 46, 7, uv, 1), 'base', o.scrittaScocca);
      ferma('tasti', () => pulsanti({ croce: [16, 419.9, 160], a: [304, 423.9, 80], b: [220, 488, 80], select: [112, 667, 72, 25.9], start: [216, 667, 72, 25.9] }, uv, q), 'tasti', o.scrittaTasti);
      ombra();
      // sportello: v va dalla cerniera al bordo libero, fuori è il lato col castello, che porta anche il fianco: arriva fino allo smusso dell'altra faccia, così lo spessore è chiuso
      const lid = (s, faccia, uvF) => { const P = tondo(0, 0, 400, lungo, [[r / 2, r / 2], [r / 2, r / 2], [rc, rc], [rc, rc]]);
        const tf = (p, n) => { const f = s * p[2] + (s > 0 ? 0 : 0), nn = s * n[2]; return [[p[0], piega + ct * p[1] - st * f, zc + st * p[1] + ct * f], [n[0], ct * n[1] - st * nn, st * n[1] + ct * nn]]; };
        piastra(P, s > 0 ? 24 : 0, s > 0 ? 24 : 12, 6, uvF, 1, tf); via(faccia, '#ffffff'); };
      lid(1, 'dorso', (x, y) => [x / 400, y / lungo]); // mentre gira, lo smusso prende la plastica e non il filo di luce che la pagina ha sul bordo (diventava una striscia bianca)
      const m = .02 * o.viva; lid(-1, 'fronte', (x, y) => [lim(x / 400, m, 1 - m), lim(1 - y / lungo, m, 1 - m)]);
      const l = mix(12, 3, o.viva);                // la cerniera arriva ai bordi, così agli angoli non si vede lo sfondo
      for (const [a0, a1] of [[l, 78], [80, 320], [322, 400 - l]]) rullo(a0, a1, piega, zc, 12, 3);
      rullo(l + 4, 396 - l, piega, zc, 11, 3, .5); via('base');   // il perno: più scuro, chiude le due fessure
    } else {
      const uv = (x, y) => [x / 1200, y / 615.4], r = 24;
      for (const [x, R1, R2] of [[3.6, 2.9, .7], [908.4, .7, 2.9]]) piastra(tondo(x, -13.5, 288, 184, [[R1 * r, (R1 > 1 ? 2 : .5) * r], [R2 * r, (R2 > 1 ? 2 : .5) * r], [6, 6], [6, 6]]), -14, 46, 8, null, 2);
      via('tasti');
      ferma('corpo', () => piastra(tondo(0, 0, 1200, 615.4, [[2.9 * r, 2 * r], [2.9 * r, 2 * r], [4.8 * r, 4.6 * r], [4.8 * r, 4.6 * r]], 16), 0, 78, 13, uv, 1), 'corpo', o.scrittaScocca);
      ferma('tasti', () => pulsanti({ croce: [39.8, 153.3, 185.6], a: [1072.8, 164.1, 90.2], b: [971.8, 238, 90.2], select: [43.5, 401.1, 79.6, 28.6], start: [142.1, 401.1, 79.6, 28.6] }, uv, q), 'tasti', o.scrittaTasti);
    }
  }
  const mix = (a, b, t) => a + (b - a) * t, lim = (v, a, b) => Math.max(a, Math.min(b, v));
  // dove cade sullo schermo un punto della console
  function dove(x, y, z = 0) { const { R, C, O, k } = M, p = [(x - C[0]) * k, (y - C[1]) * k, (z - C[2]) * k], q = [0, 1, 2].map(i => R[i] * p[0] + R[3 + i] * p[1] + R[6 + i] * p[2] + O[i]), s = 1700 / (1700 - q[2]); return [(q[0] - M.W / 2) * s + M.W / 2, (q[1] - M.H / 2) * s + M.H / 2]; }
  return { pronta: o => !persa && !!facce[o], carica, disegna, dove };
})();
