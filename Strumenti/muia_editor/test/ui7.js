const fs=require('fs');require('./ui.js')(async pg=>{const ok=(n,c)=>console.log(c?'ok  ':'NO  ',n),W=t=>pg.waitForTimeout(t),ev=(f,a)=>pg.evaluate(f,a);
const menu=async id=>{await ev(i=>$(`.node[data-id="${i}"]`).scrollIntoView({block:'nearest'}),id);await pg.locator(`.node[data-id="${id}"]`).click({button:'right'});await pg.locator('.menu button',{hasText:'Elimina mappa'}).click();await pg.waitForSelector('#dlg[open]')};
const all=()=>ev(async()=>{const o={};for(const [k,b] of await P.pending())o[k]=b&&b.length;return o});
await menu(3);ok('casa protetta: '+(await pg.innerText('#dlg')).replace(/\n+/g,' '),await pg.locator('#dlg button').count()===1);await pg.click('#dlg button');
// mappa nuova mai salvata
await ev(async()=>{window.nid=P.newMap({name:'Sbaglio',w:30,h:30,ts:1,parent:111,like:86,meta:{name:'Sbaglio',outdoor:true,area:true,bike:true,pos:[0,1,1]}});P.layoutNew(nid);await openMap(nid)});const nid=await ev(()=>nid);
await menu(nid);await pg.screenshot({path:'/tmp/d1.png'});await pg.click('#dlg .pri');await W(300);ok('nuova eliminata, niente da salvare',Object.keys(await all()).length===0&&await ev(()=>!P.maps.has(nid)&&st.map.id!==nid));
await pg.keyboard.press('Control+z');await W(300);ok('torna con annulla',await ev(()=>P.maps.has(nid)&&st.map.id===nid&&P.dirty.has('map:'+nid)&&P.pos.has(nid)));
await menu(nid);await pg.click('#dlg .pri');await W(200);
// annulla su mappa vera: tutto identico
await menu(130);await pg.screenshot({path:'/tmp/d2.png'});console.log(await pg.innerText('#dlg'));await pg.click('#dlg .btn[value=no]');ok('annulla nella finestra',await ev(()=>P.maps.has(130)));
await menu(130);await pg.click('#dlg .pri');await W(300);await pg.keyboard.press('Control+z');await W(300);ok('ripristino identico '+JSON.stringify(await all()),Object.keys(await all()).length===0);
// piano: elimina dopo uno spostamento, poi annulla lo spostamento
await ev(()=>{worldMark();const q=P.pos.get(130);P.pos.set(130,[q[0]-1,q[1]]);P.relink(130);W.undo.length});
await menu(130);await pg.click('#dlg .pri');await W(200);await pg.keyboard.press('F4');await W(600);await ev(()=>{st.treeUndo=null;undo(true)});await W(300);ok('piano senza mappa fantasma',await ev(()=>!P.pos.has(130)&&!P.conns.some(c=>c.includes(130)&&(c[0]===130||c[3]===130))));await pg.screenshot({path:'/tmp/d3.png'});
await pg.keyboard.press('F4');
// una mappa con figli
const kids=await ev(()=>P.children(42));const up=await ev(()=>P.parent(42));await menu(42);console.log(await pg.innerText('#dlg'));await pg.click('#dlg .pri');await W(300);ok('figli salgono '+kids,await ev(([k,u])=>k.every(i=>P.maps.has(i)&&P.parent(i)===u),[kids,up]));
console.log(await all());await pg.keyboard.press('Control+s');await W(1500);console.log(await pg.innerText('#toast'));
ok('file tolti e copie',await ev(async()=>{const l=await P.disk.list('Data');const c=await P.disk.dir(['Copie_Editor']);const n=[];for await(const [k,h] of c.entries())for await(const [m] of h.entries())n.push(m);return !l.includes('Map130.rxdata')&&!l.includes('Map042.rxdata')&&n.includes('Map130.rxdata.bak')&&n.includes('Map042.rxdata.bak')}));
const out='/tmp/del/';fs.rmSync(out,{recursive:true,force:true});for(const p of ['Data/MapInfos.rxdata','Data/map_connections.dat','Data/map_metadata.dat','Data/encounters.dat','PBS/map_connections.txt','PBS/map_metadata.txt','PBS/encounters.txt']){fs.mkdirSync(out+p.split('/')[0],{recursive:true});fs.writeFileSync(out+p,Buffer.from(await ev(async p=>Array.from(await P.disk.read(p)),p)))}
await ev(()=>start(P.disk.root));await W(1500);ok('riapre senza mancanti',await ev(()=>!P.missing.length&&!P.maps.has(130)&&P.maps.size>40));
ok('numero non riusato',await ev(()=>{const m=Math.max(...P.maps.keys());return P.newMap({name:'x',w:20,h:20,ts:1,like:86})>m}));
});
