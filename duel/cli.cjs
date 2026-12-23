const fs=require('fs'),path=require('path'),[side,op='state',...args]=process.argv.slice(2)
const file=path.join(require('os').tmpdir(),'gu-seat-'+side+'.json')
;(async()=>{
let init=['create','join'].includes(op)
let data=init?{kit:args[0]||'游刃',room:args[1]}:JSON.parse(fs.readFileSync(file))
let r=await (await fetch('http://127.0.0.1:'+(process.env.GUPORT||6198)+'/api',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...data,rev:data.rev||0,back:+args[1],op,t:+args[0],list:args.slice(1)})})).json()
if(r.error||r.waiting||op==='preview')return console.log(r)
if(init){fs.writeFileSync(file,JSON.stringify(r));return console.log(r.room,r.i)}
fs.writeFileSync(file,JSON.stringify({...data,rev:r.rev}));let f=p=>[p.pos,p.hp,p.qi,p.m,p.stones,p.combo,p.wolf,p.root,p.ice,p.kit,Object.values(p.d).join('/')].join(' ')
console.log(r.t,r.win,r.locked,r.other,'我',f(r.me),r.me.hand.join(' '),'雷',r.me.mines,'敌',f(r.e),r.log[0]||'')
})()

