const fs=require('fs'),RM=require('../src/marshal.js');const d='/home/user/pokemon-muia/Data/';let ok=0,bad=0;
for(const f of fs.readdirSync(d)){ if(!/\.(rxdata|dat)$/.test(f))continue;const b=new Uint8Array(fs.readFileSync(d+f));try{const o=RM.dump(RM.parse(b));if(Buffer.compare(Buffer.from(o),Buffer.from(b))){bad++;let i=0;while(o[i]===b[i])i++;console.log('DIFF',f,i,b.length,o.length)}else ok++;}catch(e){bad++;console.log('ERR',f,e.message)}}
console.log({ok,bad});
