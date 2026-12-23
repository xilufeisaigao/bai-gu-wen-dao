const fs=require('fs'),http=require('http'),crypto=require('crypto'),{gu,cards,kits,plan,start,resolve}=require('./game.cjs')
const rooms=new Map(),id=()=>crypto.randomBytes(14).toString('hex')
function api(o){
 if(o.op==='create'){
 let room=id().slice(0,8);rooms.set(room,{keys:[],ks:[],orders:[null,null],votes:[false,false],rev:0,past:[],spent:[false,false]});o.room=room;o.op='join'
 }
 let r=rooms.get(o.room);if(!r)throw Error('房间不存在，请新建')
 if(o.op==='join'){
 if(r.keys.length>=2||!Object.hasOwn(kits,o.kit))throw Error('已满或流派无效')
 let key=id();r.keys.push(key);r.ks.push(o.kit)
 if(r.keys.length===2)r.g=start(r.ks)
 return {key,room:o.room,i:r.keys.length-1}
 }
 let i=r.keys.indexOf(o.key),j=1-i;if(i<0)throw Error('席位无效')
 let g=r.g;if(!g)return {waiting:true}
 if(o.op==='again'&&g.win){
 r.votes[i]=true;if(r.votes.every(Boolean)){r.g=g=start(r.ks);r.votes=[false,false];r.past=[];r.spent=[false,false];r.rev++}
 }
 if(o.op==='rewind'){
 if(o.rev!==r.rev||g.t!==o.t||r.spent[i]||r.orders[i]||g.win||!Number.isInteger(o.back)||o.back<1||o.back>3||o.back>r.past.length)throw Error('不能回溯')
 r.spent[i]=true;r.rev++;r.g=g=r.past.splice(-o.back)[0];r.orders=[null,null]
 g.log.unshift('春秋蝉 · '+(i?'赤':'青')+'方回到第'+g.t+'息')
}
if(o.op==='lock'||o.op==='preview'){
 if(o.rev!==r.rev||g.win||g.t!==o.t||r.orders[i])throw Error('状态变化，请刷新')
 let b=plan(g,i,o.list)
 if(o.op==='preview'){delete b.p.seed;delete b.p.deck;delete b.p.discard;return b}
 r.orders[i]=o.list
 if(r.orders.every(Boolean)){r.past.push(structuredClone(g));resolve(g,r.orders);r.orders=[null,null]}
 }
 let e=structuredClone(g.ps[j]);for(let k of ['seed','deck','discard','mines','hand'])delete e[k]
 const {seed,deck,discard,...me}=g.ps[i]
 return {i,rev:r.rev,back:r.spent[i]?0:Math.min(3,r.past.length),spent:r.spent,t:g.t,me,e,log:g.log,win:g.win,locked:r.orders[i],other:!!r.orders[j],again:r.votes[i],gu,cards}
}
const port=+process.argv[2]||6198
http.createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store')
 try{
 let file={'/':'index.html','/art.png':'art.png'}[req.url]
 if(typeof file==='string'){res.setHeader('Content-Type',file.endsWith('png')?'image/png':'text/html; charset=utf-8');return res.end(fs.readFileSync(__dirname+'/'+file))}
 if(req.url!=='/api'||req.method!=='POST'||req.headers['content-type']!=='application/json')throw Error('无效请求')
 let s='';req.setEncoding('utf8');for await(let b of req){s+=b;if(s.length>4096)throw Error('过长')}
 res.setHeader('Content-Type','application/json');res.end(JSON.stringify(api(JSON.parse(s))))
 }catch(e){res.end(JSON.stringify({error:e.message}))}
}).listen(port,process.argv.includes('--lan')?'0.0.0.0':'127.0.0.1',()=>console.log('http://127.0.0.1:'+port))

