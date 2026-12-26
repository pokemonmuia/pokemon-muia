const fs=require('fs');require('./ui.js')(async pg=>{
const ev=(f,a)=>pg.evaluate(f,a),ok=(n,c)=>console.log(c?'ok  ':'NO  ',n),K=k=>pg.keyboard.press(k),W=t=>pg.waitForTimeout(t);
const xy=(x,y)=>ev(([x,y])=>{const r=scr.getBoundingClientRect(),[a,b]=origin(),k=32*st.scale;return[r.left+a+(x+.5)*k,r.top+b+(y+.5)*k]},[x,y]);
const drag=async(a,b,o={})=>{const p=await xy(...a),q=await xy(...b);await pg.mouse.move(...p);await pg.mouse.down(o);await pg.mouse.move(...q,{steps:6});await pg.mouse.up(o)};
const at=(x,y,l)=>ev(([x,y,l])=>st.map.at(x,y,l),[x,y,l]);
await ev(()=>{openMap(82)});await W(500);
const pb=await pg.locator('#pal').boundingBox();
// tileset normale 2x2 trascinando la tavolozza
await pg.mouse.move(pb.x+16,pb.y+80);await pg.mouse.down();await pg.mouse.move(pb.x+48,pb.y+112);await pg.mouse.up();
ok('tavolozza 2x2',await ev(()=>st.brush.w===2&&st.brush.h===2&&st.brush.c[0]===384+8));
const p0=await ev(()=>Array.from(st.map.a));await drag([5,5],[5,5]);ok('matita 2x2',await at(5,5,0)===392&&await at(6,6,0)===401);
await K('Control+z');ok('annulla',await ev(p=>p.every((v,i)=>v===st.map.a[i]),p0));await K('Control+Shift+Z');ok('ripeti',await at(6,6,0)===401);await K('Control+z');
// autotile mare: rettangolo sul livello 2
await K('F6');await pg.mouse.click(pb.x+48,pb.y+16);await K('r');await drag([20,3],[24,7]);
ok('autotile bordi',await at(22,5,1)===48&&await at(20,3,1)===48+34&&await at(24,7,1)===48+38&&await ev(()=>st.layer===1));
await pg.screenshot({path:'/tmp/t1.png'});
await K('e');await drag([26,3],[32,9]);ok('ellisse angolo vuoto',await at(26,3,1)===p0[await ev(()=>26+st.map.w*(3+st.map.h))]&&await at(29,6,1)>=48);
await K('s');await drag([20,3],[24,7]);await K('Control+c');await K('Control+v');let q=await xy(10,12);await pg.mouse.click(...q);await K('Escape');ok('copia/incolla',await at(10,12,1)===48+34);
await K('Control+z');await drag([20,3],[22,5]);await K('Delete');ok('cancella',await at(20,3,1)===0);
await K('F5');await K('g');await pg.mouse.click(pb.x+16,pb.y+48);const e0=await at(1,20,0);q=await xy(1,20);await pg.mouse.click(...q);ok('riempi',await at(1,20,0)===384&&e0!==384);await K('Control+z');
q=await xy(30,5);await pg.mouse.click(...q,{button:'right'});ok('contagocce',await ev(()=>st.brush.c[0])===await at(30,5,0)&&await ev(()=>st.tool==='fill'));
await K('F8');const e=await ev(()=>{const e=st.map.events[0];return[e.x,e.y,e.id]});await ev(([x,y])=>{scr.scrollLeft=(x-3)*32;scr.scrollTop=(y-3)*32},e);await W(100);const free=await ev(([x,y])=>{for(const[a,b]of[[1,0],[0,1],[-1,0],[0,-1],[2,0]])if(st.map.inside(x+a,y+b)&&!st.map.eventAt(x+a,y+b))return[x+a,y+b]},e);
await drag([e[0],e[1]],free);ok('sposta evento',await ev(([i,x,y])=>{const e=st.map.events.find(q=>q.id===i);return e.x===x&&e.y===y},[e[2],...free]));
q=await xy(...free);await pg.mouse.dblclick(...q);await W(200);await pg.screenshot({path:'/tmp/t2.png'});await pg.keyboard.press('Escape');
// mappa nuova dal piano, a sinistra di Via Bembo (108)
await K('F4');await W(800);await pg.click('#wn');const r=await ev(()=>{const r=P.rect(108),b=wc.getBoundingClientRect();return[b.left+W.x+r.x*W.s,b.top+W.y+r.y*W.s,W.s]});
await pg.mouse.move(r[0]-1,r[1]+1);await pg.mouse.down();await pg.mouse.move(r[0]-40*r[2],r[1]+30*r[2],{steps:5});await W(100);await pg.screenshot({path:'/tmp/t3.png'});await pg.mouse.up();await W(500);
await pg.fill('[name=name]','Cimitero di Muggia');await pg.screenshot({path:'/tmp/t4.png'});await pg.click('.btn.pri');await W(700);
console.log(await ev(()=>({id:st.map.id,w:st.map.w,h:st.map.h,pos:P.pos.get(130),conn:P.conns.filter(c=>c[0]===130||c[3]===130),world:st.world})));await pg.screenshot({path:'/tmp/t5.png'});
// proprietà: allarga a sinistra una mappa
await ev(()=>{setWorld(false);openMap(130);mapDialog(130);0});await W(400);await pg.fill('[name=w]','45');await pg.selectOption('[name=sx]','1');await pg.fill('[name=gname]','El Zimitero');await pg.click('.btn.pri');await W(400);
console.log(await ev(()=>({w:st.map.w,conn:P.conns.filter(c=>c[0]===130||c[3]===130),dirty:[...P.dirty]})));
await K('Control+s');await W(1500);await pg.screenshot({path:'/tmp/t6.png'});ok('salvato',await ev(()=>P.dirty.size===0));
const out=await ev(async()=>{const o={};for(const p of [...P.orig.keys()])if(p!=='x'){const b=await P.disk.read(p);let s='';b.forEach(c=>s+=String.fromCharCode(c));o[p]=btoa(s)}const c=await P.disk.dir(['Copie_Editor']);const l=[];for await(const n of c.keys())for await(const f of (await c.getDirectoryHandle(n)).keys())l.push(n+'/'+f);o._l=l;return o});
console.log(out._l);delete out._l;for(const k in out){fs.mkdirSync('/tmp/out2/'+k.split('/')[0],{recursive:true});fs.writeFileSync('/tmp/out2/'+k,Buffer.from(out[k],'base64'))}
});
