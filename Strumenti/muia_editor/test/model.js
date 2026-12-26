global.RM=require('../src/marshal.js');const {Project,isAuto,autoBase}=require('../src/model.js');const fs=require('fs');global.sameBytes=()=>0;const R='/home/user/pokemon-muia/';
const written={};const disk={async read(p){return written[p]||new Uint8Array(fs.readFileSync(R+p))},async tryRead(p){try{return await this.read(p)}catch{return null}},async write(p,b){written[p]=b}};
(async()=>{const p=new Project(disk);await p.open();
const eq=(a,b)=>Buffer.compare(Buffer.from(a),Buffer.from(b))===0;
for(const m of p.maps.values())p.dirty.add('map:'+m.id);['infos','conns','meta'].forEach(x=>p.dirty.add(x));
console.log('riscritti senza modifiche, file diversi:',[...p.pending().keys()]);
console.log('conflitti',p.conflicts,'pos',p.pos.size,'conns',p.conns.length);
let ov=new Set();for(const id of p.pos.keys())for(const t of p.touching(id))if(t.overlap)ov.add([id,t.id].sort().join('-'));console.log('sovrapposte',[...ov]);
let tot=0,ok=0,per={};for(const m of p.maps.values())for(let l=0;l<3;l++)for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const v=m.at(x,y,l);if(!isAuto(v))continue;const b=autoBase(v)/48;per[b]||=[0,0];per[b][1]++;tot++;if(m.shape(x,y,l)===v%48){ok++;per[b][0]++}}
console.log('autotile uguali a RPG Maker',ok,tot,per);
p.dirty.clear();const id=p.newMap({name:'Cimitero di Muggia',w:40,h:30,ts:1,parent:111,like:86,meta:{name:'Cimitero',outdoor:true,area:true,bike:true,pos:[0,13,5]},pos:[p.pos.get(104)[0]-40,p.pos.get(104)[1]]});
console.log('nuova',id,p.touching(id),p.conns.filter(c=>c.includes(id)));p.setMeta(86,{...p.metaInfo(86),name:'Via Roma X',bike:false});
const g=p.maps.get(86);g.resize(40,16,1,1);p.dirty.add('map:86');console.log('transfers',p.transfersTo(42));
console.log(await p.save(async()=>true));fs.mkdirSync('/tmp/out/Data',{recursive:true});fs.mkdirSync('/tmp/out/PBS',{recursive:true});for(const k in written)if(!k.startsWith('Copie'))fs.writeFileSync('/tmp/out/'+k,written[k]);
})()
