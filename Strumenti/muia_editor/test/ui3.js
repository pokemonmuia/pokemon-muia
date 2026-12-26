const {chromium}=require('/opt/node-tools/node_modules/playwright');
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome'});const p=await b.newPage();await p.goto('file:///home/user/editor/Muia%20Editor.html');await p.waitForTimeout(500);
console.log('file://',await p.evaluate(async()=>({sec:isSecureContext,pick:typeof showDirectoryPicker,idb:(await idb('set',{name:'x'}),(await idb('get')).name),msg:document.querySelector('#start').innerText})));await b.close();
require('./ui.js')(async pg=>{const K=k=>pg.keyboard.press(k);
await pg.evaluate(async()=>{openMap(82);await new Promise(r=>setTimeout(r,300));st.brush={w:1,h:1,c:[400]};const b=st.map.snap();paint([[1,1]],[1,1]);commit(b);const x=await P.disk.read('Data/Map082.rxdata');x[x.length-1]^=0;const y=new Uint8Array(x.length+1);y.set(x);await P.disk.write('Data/Map082.rxdata',y)});
await K('Control+s');await pg.waitForTimeout(500);console.log(await pg.innerText('#dlg'));await pg.click('#dlg .btn:not(.pri)');await pg.waitForTimeout(200);console.log('non salvato, ancora da salvare:',await pg.evaluate(()=>P.dirty.size===1));
await K('Control+s');await pg.waitForTimeout(400);await pg.click('#dlg .btn.pri');await pg.waitForTimeout(600);console.log('salvato',await pg.evaluate(()=>P.dirty.size===0));
await pg.evaluate(()=>{mapDialog(42);0});await pg.waitForTimeout(300);await pg.fill('[name=w]','60');await pg.selectOption('[name=sx]','1');await pg.click('#dlg .btn.pri');await pg.waitForTimeout(200);console.log(await pg.innerText('#toast'));await pg.click('#dlg .btn.pri');await pg.waitForTimeout(400);console.log(await pg.evaluate(()=>[P.maps.get(42).w,$('#toast').innerText,overlaps().length]));
})})()
