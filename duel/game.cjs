const gu={
隐鳞蛊:[1,4,2,'闪避月刃及狼咬','隐匿',4],
定身蛊:[1,4,2,'相邻则下息禁移','控制',5],
青藤蛊:[1,4,3,'中点空时拉敌入中','牵引',3],
星念蛊:[1,3,3,'下息多2念','念头',7],
飞骨盾蛊:[1,3,12,'每段最多挡4伤','护体',1],
雷翼蛊:[1,5,2,'避雷啸、牵引、地雷','飞行',4],
蓝鸟冰棺蛊:[2,7,2,'下息追击7伤并定身','追踪',0],
地听肉耳草:[1,2,3,'本息扫除敌方陷阱','侦察',3],
调息:[2,0,0,'停步停攻，回6元','常驻',7],

月光蛊:[1,5,6,'月刃8伤，移动擦伤3','直射',0],
玉皮蛊:[1,4,16,'挡8伤，实挡才磨损','护体',1],
雷啸蛊:[2,7,3,'相邻9伤，破防打断','震击',2],
疾步蛊:[1,3,3,'跃至任一空位，含移动','身法',4],
生机叶:[1,0,1,'回复7血','治疗',3],
焦雷土豆蛊:[1,4,2,'指定空位埋雷，踏入9伤','陷阱',2],
驭狼蛊:[1,4,3,'唤狼追咬3伤，持续两息','召唤',3],
螺旋骨枪蛊:[2,6,4,'必中6伤，穿透护身','穿刺',5],
双月回澜:[2,10,0,'下息追击18伤，反噬6','杀招',5],
汲取元石:[1,0,0,'静止回12，受创回4','常驻',7],
散招:[0,0,0,'主动中止，反噬6血','常驻',7]
}
const kits={游刃:'焦雷土豆蛊 青藤蛊',御兽:'驭狼蛊 定身蛊',破甲:'螺旋骨枪蛊 星念蛊',凌空:'雷翼蛊 蓝鸟冰棺蛊',潜行:'隐鳞蛊 地听肉耳草',固守:'飞骨盾蛊 星念蛊'}
const cards={
落雷:[1,'升空时雷啸全场可及','飞行',8],
缠绕:[1,'拉至中点时附加定身','牵引',6],
凝冰:[1,'本息冰棺命中多4伤','追踪',7],

灵光一现:[0,'本息临时获得2念','',8],凝神:[0,'放弃移动，本息加1念','',7],
留力:[1,'下息多2念','',6],轻身:[0,'普通移动免费','',6],
借势:[0,'挡伤后下息多1念','护体',7],截念:[1,'月刃破防可打断','@月光蛊',8],
蓄锐:[1,'不移动，月刃加4伤','直射',6],月痕:[1,'月刃不再被闪避','@月光蛊',8],
卸力:[1,'本息减免4点普通伤害','',7],收势:[0,'散招只反噬1血','杀招',6],
驱策:[1,'本息狼咬额外3伤','召唤',8],引爆:[1,'主动炸最早雷，邻格3伤','陷阱',6],
贯骨:[1,'本息骨枪额外4伤','@螺旋骨枪蛊',8],
顺流:[0,'本息汲取多回4元','元石',7],雷鸣:[1,'本息雷啸可及全场','震击',8],
惜蛊:[1,'首只攻击蛊免磨损','直射|震击|穿刺',7],
破釜沉舟:[0,'耗3血换6真元','',6],守拙:[0,'放弃攻击，护身加4','护体',7],
}
const names=['青','赤'],dist=(a,b)=>a===b?0:a===7||b===7||[1,5].includes(Math.abs(a-b))?1:2
function player(i,kit){let inv=['月光蛊','玉皮蛊','雷啸蛊','疾步蛊','生机叶',...kits[kit].split(" ")]
return {seed:Math.floor(Math.random()*4294967296),kit,pos:i?2:5,hp:40,qi:36,m:3,stones:2,d:Object.fromEntries(inv.map(n=>[n,gu[n][2]])),hand:[],deck:[],discard:[],combo:0,wolf:0,mines:[],bonus:0}}
function allow(p,n){
 if(n==='破釜沉舟'&&(p.qi===36||p.hp<=3)||n==='轻身'&&p.root)return false;if(n==='凝冰')return !!p.ice;if(n==='引爆')return !!p.mines.length;if(n==='收势')return !!p.combo;const rule=cards[n][2];if(!rule)return true
 return rule.split('|').some(r=> r==='元石'?p.stones>0:r==='杀招'?p.combo||p.d.月光蛊&&p.d.雷啸蛊:r.startsWith('@')?p.d[r.slice(1)]>0:Object.keys(p.d).some(k=>p.d[k]&&gu[k][4]===r)||r==='召唤'&&p.wolf)
}
function deal(p){
 if(p.usedLight)p.spent=true
 p.usedLight=false
 const eligible=Object.keys(cards).filter(n=>allow(p,n)&&!(n==='灵光一现'&&p.spent))
 p.deck=p.deck.filter(n=>eligible.includes(n))
 if(p.deck.length<3){
 let a=eligible.filter(n=>!p.deck.includes(n))
 for(let j=a.length-1;j>0;j--){p.seed=(Math.imul(1664525,p.seed)+1013904223)>>>0;let i=Math.floor(p.seed/4294967296*(j+1));[a[i],a[j]]=[a[j],a[i]]}
 p.deck.push(...a)
 }
 for(const [flag,n] of [[p.combo,'收势'],[p.ice,'凝冰'],[p.mines.length,'引爆']])if(flag&&!p.deck.includes(n))p.deck.unshift(n)
 p.hand=p.deck.splice(0,3)
}
function start(k=['游刃','御兽']){let ps=k.map((x,i)=>player(i,x));ps.forEach(deal);return {ps,t:1,log:[],win:''}}
function plan(g,i,list){
 let p=structuredClone(g.ps[i]),e=g.ps[1-i],a={p,used:[],move:0,mine:0,armor:0,attack:false}
 const has=n=>a.used.includes(n),ok=(b,s)=>{if(!b)throw Error(s)}
 ok(Array.isArray(list)&&list.length<=10,'动作已满')
 for(let x of list){
 ok(typeof x==='string'&&/^(?:(?:走|疾步蛊|焦雷土豆蛊):[1-7]|[一-龥]{2,10})$/.test(x),'无效')
 let [n,v]=x.split(':'),z=Number(v),move=n==='走'||n==='疾步蛊',card=p.hand.includes(n)
 ok(!has(n),'本息已用')
 if(n==='调息')ok(p.qi<36&&!a.attack&&!a.move&&!p.combo&&!has('汲取元石'),'调息需停步停攻，不能同时汲取')
 if(has('调息'))ok(!move&&n!=='汲取元石','正在调息')
 if(n==='蓝鸟冰棺蛊')ok(!p.ice,'冰鸟已在途')
 if(n==='星念蛊')p.bonus+=2
 if(n==='飞骨盾蛊'||n==='玉皮蛊')ok(!has('飞骨盾蛊')&&!has('玉皮蛊'),'只能维持一种护身')

 if(move||n==='焦雷土豆蛊')ok(Number.isInteger(z)&&z>=1&&z<=7&&z!==e.pos&&z!==p.pos,'请选择空位')
 if(move){ok(!p.root,'被定身');ok(!a.move&&!has('凝神')&&!has('蓄锐')&&!has('汲取元石'),'不能移动');ok(n!=='走'||dist(z,p.pos)===1,'只能走到相邻点');a.move=z}
 let [m,q]=n==='走'?[has('轻身')?0:1,0]:card?[cards[n][0],0]:Object.hasOwn(gu,n)?gu[n]:[99,99]
 ok(p.m>=m&&p.qi>=q,'念头或真元不足')
 if(!card&&n!=='走'&&!['双月回澜','汲取元石','散招'].includes(n))ok(p.d[n]>0,'蛊虫已耗尽')
 if(['月光蛊','雷啸蛊','双月回澜'].includes(n))ok(!p.combo&&!has('双月回澜'),'核心蛊占用中')
 if(n==='双月回澜')ok(!has('月光蛊')&&!has('雷啸蛊')&&p.d.月光蛊&&p.d.雷啸蛊,'需两只空闲核心蛊')
 if(['蓝鸟冰棺蛊','月光蛊','雷啸蛊','双月回澜','螺旋骨枪蛊','驭狼蛊','焦雷土豆蛊'].includes(n)){ok(!has('守拙')&&!has('调息'),'守拙或调息中');a.attack=true}
 if(n==='守拙')ok(!a.attack&&!p.combo,'已在进攻')
 if(n==='汲取元石'){ok(p.stones>0&&p.qi<36&&!a.move,'需缺元、静止且有元石');p.stones--}
 if(n==='散招'){ok(p.combo,'未在蓄势');p.combo=0;p.hp-=has('收势')?1:6}
 if(n==='收势')ok(p.combo,'未在蓄势')
 if(n==='生机叶'){ok(p.hp<40,'气血已满');p.hp=Math.min(40,p.hp+7)}
 if(n==='凝神'||n==='蓄锐'||n==='轻身')ok(!a.move,'已经移动')
 if(n==='焦雷土豆蛊'){ok(!p.mines.includes(z),'已有陷阱');a.mine=z}
 if(n==='驭狼蛊')ok(!p.wolf,'狼仍在场')
 if(n==='破釜沉舟'){ok(p.hp>3&&p.qi<36,'气血不足或满元');p.hp-=3;p.qi=Math.min(36,p.qi+6)}
 if(n==='灵光一现'){p.m+=2;p.usedLight=true}
 if(n==='凝神')p.m++
 if(n==='留力')p.bonus+=2
 if(n==='双月回澜'){p.combo=2;p.d.月光蛊--;p.d.雷啸蛊--}
 if(p.d[n]&&!['玉皮蛊','飞骨盾蛊'].includes(n)){
 if(has('惜蛊')&&!a.saved&&['月光蛊','雷啸蛊','螺旋骨枪蛊'].includes(n))a.saved=true
 else p.d[n]--
 }
 p.m=Math.min(6,p.m-m);p.qi-=q;a.used.push(n)
 }
 ok(p.hp>0,'主动散招会致死')
 a.armor=has('玉皮蛊')?Math.min(8+(has('守拙')?4:0),p.d.玉皮蛊):0
 return a
}
function resolve(g,lists){
 const a=lists.map((l,i)=>plan(g,i,l)),ps=a.map(x=>x.p),has=(i,n)=>a[i].used.includes(n),log=[]
 const out=(i,t)=>log.push(names[i]+t)
 if(a[0].move&&a[0].move===a[1].move){a[0].move=a[1].move=0;log.push('争位相撞，均留原地')}
 ps.forEach((p,i)=>{
 if(a[i].move)p.pos=a[i].move
 if(a[i].mine)p.mines.push(a[i].mine)
 if(has(i,'驭狼蛊'))p.wolf=2
 out(i,' '+(lists[i].map(x=>x.startsWith('焦雷土豆蛊')?'埋雷':x).join('、')||'静候'))
 })
 ps.forEach((p,i)=>{
 p.root=false
 if(has(i,'地听肉耳草'))ps[1-i].mines=[]
 if(has(i,'调息'))p.qi+=6
})
const flying=i=>has(i,'雷翼蛊')
for(let i=0;i<2;i++){
 const j=1-i
 if(has(i,'青藤蛊')&&!has(j,'青藤蛊')&&!flying(j)&&ps[i].pos!==7&&ps[j].pos!==7){
 ps[j].pos=7;out(j,'被拉入中心');if(has(i,'缠绕'))ps[j].root=true
 }
}
let hits=[[],[]]
 ps.forEach((p,i)=>{
 let j=1-i,e=ps[j],hit=(name,d,cut=false,pierce=false)=>hits[j].push({name,d,cut,pierce})
 if(p.ice){hit('冰棺',has(i,'凝冰')?11:7);e.root=true}
 p.ice=has(i,'蓝鸟冰棺蛊')
 if(has(i,'定身蛊')&&!flying(j)&&dist(p.pos,e.pos)<=1)e.root=true
 if(has(i,'引爆')&&p.mines.length){let z=p.mines.shift();if(!flying(j)&&dist(z,e.pos)<=1)hit('引爆',z===e.pos?9:3)}
 if(!flying(j)&&p.mines.includes(e.pos)){hit('踩雷',9);p.mines=p.mines.filter(z=>z!==e.pos)}
 if(has(i,'月光蛊')&&!has(j,'隐鳞蛊'))hit('月刃',(a[j].move&&!has(i,'月痕')?3:8)+(has(i,'蓄锐')?4:0),has(i,'截念'))
 if(has(i,'雷啸蛊')){if(!flying(j)&&(dist(p.pos,e.pos)<=1||has(i,'雷鸣')||flying(i)&&has(i,'落雷')))hit('雷啸',9,true);else out(i,'雷啸落空')}
 if(has(i,'螺旋骨枪蛊'))hit('骨枪',6+(has(i,'贯骨')?4:0),false,true)
 if(p.wolf){if(!has(j,'隐鳞蛊'))hit('狼咬',has(i,'驱策')?6:3);p.wolf--}
 })
 function apply(i){
 let p=ps[i],b=a[i]
 for(let h of hits[i]){
 let d=h.d,block=0
 if(!h.pierce){
 let free=Math.min(d,b.free);d-=free;b.free-=free
 if(has(i,'飞骨盾蛊')){block=Math.min(d,has(i,'守拙')?6:4,p.d.飞骨盾蛊);p.d.飞骨盾蛊-=block}
 else{block=Math.min(d,b.armor);b.armor-=block;p.d.玉皮蛊-=block}d-=block;b.block+=block
 }
 p.hp-=d;b.loss+=d;out(i,h.name+' −'+d+(d<h.d?' 挡'+(h.d-d):''))
 if(d&&h.cut&&p.combo){p.combo=0;p.hp-=6;out(i,'断招反噬 −6')}
 }
 hits[i]=[]
 }
 a.forEach((b,i)=>{b.loss=b.block=0;b.free=has(i,'卸力')?4:0;apply(i)})
 ps.forEach((p,i)=>{if(p.combo&&!--p.combo)hits[1-i].push({name:'双月',d:18})})
 ps.forEach((p,i)=>{
 apply(i)
 if(has(i,'汲取元石')){if(a[i].loss){p.qi+=4;out(i,'汲取受阻 +4元')}else {p.qi+=has(i,'顺流')?16:12;out(i,'汲取成功')}}
 if(g.t>=10){p.hp-=g.t-9;out(i,'战场侵蚀 −'+(g.t-9))}
 p.hp=Math.max(0,p.hp);p.qi=Math.min(36,p.qi+(p.pos===7?2:1))
 p.m=Math.min(6,3+p.bonus+(has(i,'借势')&&a[i].block?1:0)-(p.combo?1:0));p.bonus=0
 deal(p)
 })
 g.log.unshift('第'+g.t+'息 · '+log.join(' ｜ '));g.ps=ps;g.t++
 if(ps.some(p=>p.hp<=0))g.win=ps.every(p=>p.hp<=0)?'同归于尽':names[ps[0].hp>0?0:1]+'方胜'
}
module.exports={gu,cards,kits,plan,start,resolve,dist,allow}
