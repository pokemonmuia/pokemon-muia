// schermata iniziale: finestra bloccata, permesso negato, cartella sparita, trascinamento vero di una cartella
const {chromium}=require('/opt/node-tools/node_modules/playwright');const {execSync:x}=require('child_process');
(async()=>{x('rm -rf /tmp/gx && mkdir -p /tmp/gx/pokemon-muia /tmp/gx/vuota && cd /home/user/pokemon-muia && cp -r Data PBS /tmp/gx/pokemon-muia/ && mkdir /tmp/gx/pokemon-muia/Graphics && cp -r Graphics/Tilesets Graphics/Autotiles Graphics/Characters /tmp/gx/pokemon-muia/Graphics/');
const b=await chromium.launch({executablePath:'/usr/bin/google-chrome'}).catch(()=>chromium.launch());const p=await b.newPage({viewport:{width:1300,height:800}});p.on('pageerror',e=>console.log('ERR',e.message));
const U='file:///home/user/editor/Muia%20Editor.html',ok=(n,c)=>console.log(c?'ok  ':'NO  ',n),W=t=>p.waitForTimeout(t),msg=()=>p.innerText('#smsg'),btn=t=>p.locator('#sbtn .btn',{hasText:t}).click();
await p.goto(U);await W(400);ok('primo avvio: '+await msg(),1);
await p.evaluate(()=>{window.showDirectoryPicker=async()=>{throw new DOMException("Failed to execute 'showDirectoryPicker' on 'Window': File picker already active.",'NotAllowedError')}});await btn('Scegli');await W(200);ok('bloccata: '+await msg(),await p.locator('#unlock').count()===1);
await btn('Sblocca');await W(500);ok('sblocca ricarica',await p.locator('#unlock').count()===0);
await p.evaluate(()=>{window.showDirectoryPicker=()=>new Promise(()=>{})});await btn('Scegli');await btn('Scegli');await W(200);ok('secondo clic spiega',await p.locator('#unlock').count()===1);await p.reload();await W(300);
const H=(o)=>p.evaluate(o=>{const h={name:'pokemon-muia',kind:'directory',requestPermission:async()=>{if(o==='gone')throw new DOMException('x','NotFoundError');if(o==='hang')return new Promise(()=>{});return o}};openRoot(h)},o);
for(const o of ['denied','prompt','gone']){await H(o);await W(200);ok(o+': '+await msg(),!/Chrome chiede/.test(await msg()))}
await H('hang');await W(12500);ok('attesa lunga',await p.locator('#unlock').count()===1);await p.reload();await W(300);
const c=await p.context().newCDPSession(p),drop=async f=>{for(const type of ['dragEnter','dragOver','drop'])await c.send('Input.dispatchDragEvent',{type,x:600,y:400,data:{items:[],files:[f],dragOperationsMask:1}});await W(1500)};
await drop('/tmp/gx/vuota');ok('cartella sbagliata: '+await msg(),/non c'è il gioco/.test(await msg()));
await drop('/tmp/gx/pokemon-muia');console.log('trascinata:',await p.evaluate(()=>[$('#start').hidden,$('#smsg').textContent,typeof P,!!(window.P||P)]));
if(!await p.evaluate(()=>$('#start').hidden)){await p.screenshot({path:'/tmp/w1.png'});await btn('Riapri');await W(3000);console.log('dopo Riapri:',await p.evaluate(()=>[$('#start').hidden,$('#smsg').textContent,P&&P.maps.size]))}
await b.close()})();
