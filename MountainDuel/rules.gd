extends RefCounted
const CARDS={
 "月光蛊":[1,5,"月刃造成 8 伤害，移动可避 5 点"],
 "玉皮蛊":[1,3,"抵挡 10 伤；每挡 2 点再耗 1 元"],
 "白豕蛊":[0,0,"战前增力，贴身拳击从 4 提至 10"],
 "出拳":[1,0,"相邻时命中，造成 4 点基础伤害"],
 "汲取":[1,0,"静止耗一石，回 12 元，受伤只回 4"],
 "灵光一现":[0,0,"本息多 2 念，本场一次"],
 "轻身":[0,0,"本息普通移动免念"],
 "守势":[1,0,"本息减伤 4，可与护体叠加"],
 "留力":[1,0,"下一息多 2 念"],
 "预判":[1,0,"本息月刃追踪移动的目标"],
 "截脉":[1,0,"月刃穿防则封敌方下息月刃"],
 "蓄锐":[1,0,"停步，本息月刃增加 4 伤"],
 "侧闪":[1,0,"移动时完全躲开普通月刃"],
 "破架":[1,0,"贴身出拳无视玉皮的前 5 点防御"],
 "借势":[0,0,"本息玉皮挡伤后下息加 1 念"],
 "反击":[1,0,"玉皮挡下近身拳后反震 5 血"],
 "调息":[2,0,"停步且不攻击，回复 6 元"]
}
var ps=[]
var logs=[]
var turn=1
var win=""
var rng=RandomNumberGenerator.new()
func init(old=[]):
 rng.randomize()
 ps=[]
 logs=[]
 turn=1
 win=""
 for i in 2:
  var d=[120,600]
  if old.size()==2:d=old[i].wear.duplicate()
  var p={"pos":4 if i==0 else 1,"hp":40,"qi":32 if i==0 else 40,"cap":32 if i==0 else 40,"mind":3,"stone":2,"wear":d,"hand":[],"pool":[],"spent":false,"seal":false}
  ps.append(p)
  draw(i)
func draw(i):
 var p=ps[i]
 var options=["守势","留力","侧闪","轻身"]
 if not p.spent:options.append("灵光一现")
 if p.wear[0]>0 and not p.seal:options+=["蓄锐","预判","截脉"]
 if i==0:options.append("破架")
 elif p.wear[1]>0:options+=["借势","反击"]
 p.hand=[]
 p.pool=p.pool.filter(func(n):return n in options)
 if p.pool.size()<3:
  var rest=options.filter(func(n):return n not in p.pool)
  rest.shuffle()
  p.pool+=rest
 for k in 3:p.hand.append(p.pool.pop_front())
func near(a,b):
 return a!=b and (6 in [a,b] or abs(a-b) in [1,5])
func preview(i,acts):
 var p=ps[i].duplicate(true)
 var old=p.pos
 var used=[]
 var fee=0
 if acts.size()>9:return "动作过多"
 for name in acts:
  if name in used:return "已安排"
  if typeof(name)==TYPE_INT:
   if name<0 or name>6 or name==ps[1-i].pos or not near(old,name) or p.pos!=old:return "只能移动到相邻空位"
   if "汲取" in used or "调息" in used or "蓄锐" in used:return "需要原地维持"
   if "轻身" not in used:p.mind-=1
   p.pos=name
  elif typeof(name)==TYPE_STRING:
   if name not in ["出拳","汲取","调息","月光蛊","玉皮蛊"] and name not in p.hand:return "此牌不在手中"
   if name=="月光蛊" and (p.seal or not p.wear[0]):return "月光蛊已被封或耐久耗尽"
   if name=="玉皮蛊" and (i==0 or not p.wear[1]):return "玉皮蛊不可用"
   if name in ["汲取","调息","蓄锐","轻身"] and old!=p.pos:return "本息已经移动"
   if name=="汲取" and (p.stone<=0 or p.qi>=p.cap):return "没有元石或真元已满"
   if name=="调息" and (p.qi==p.cap or "月光蛊" in used or "出拳" in used or "汲取" in used):return "调息需要停攻，不能同时汲取"
   if name in ["出拳","月光蛊","汲取"] and "调息" in used:return "调息中"
   p.mind-=CARDS[name][0]
   p.qi-=CARDS[name][1]
   if name=="月光蛊":p.wear[0]-=1
   if name=="汲取":p.stone-=1
   if name=="灵光一现":
    p.mind+=2
    p.spent=true
  else:return "无效"
  if p.mind<0 or p.qi<0:return "念头或真元不足"
  used.append(name)
 return p
func resolve(orders):
 var old=ps
 var to=[preview(0,orders[0]),preview(1,orders[1])]
 var report=[]
 var loss=[0,0]
 if to[0].pos==to[1].pos:
  for i in 2:to[i].pos=ps[i].pos
  report.append("争位相撞，双方留在原位")
 for p in to:p.seal=false
 for i in 2:
  var j=1-i
  var a=orders[i]
  var b=orders[j]
  var e=to[j]
  var moved=old[j].pos!=e.pos
  var slash=0
  if "月光蛊" in a:
   slash=8+(4 if "蓄锐" in a else 0)
   if moved and "预判" not in a:slash=0 if "侧闪" in b else slash-5
  var fist=0
  if "出拳" in a and near(to[i].pos,e.pos):fist=10 if i==0 else 4
  var guard=4 if "守势" in b else 0
  var jade=0
  if "玉皮蛊" in b:
   jade=mini(mini(e.wear[1],e.qi*2),10)
   if fist and "破架" in a:jade=maxi(0,jade-5)
   jade=mini(jade,maxi(0,slash+fist-guard))
   e.qi-=ceili(jade*0.5)
   e.wear[1]-=jade
   if jade>slash-guard and jade>0 and fist and "反击" in b:loss[i]+=5
  if slash>jade+guard and "截脉" in a:e.seal=true
  loss[j]+=maxi(0,slash+fist-guard-jade)
  e.mind=3+(2 if "留力" in b else 0)+(1 if jade and "借势" in b else 0)
  var effects=[]
  for x in a:effects.append(str(x+1)+"号位" if typeof(x)==TYPE_INT else x)
  report.append(["墨","玉"][i]+" · "+("静候" if not effects else " ".join(effects))+("  被挡 %d"%jade if jade else ""))
 for i in 2:
  var p=to[i]
  var add=2 if p.pos==6 else 1
  if "汲取" in orders[i]:add+=4 if loss[i] else 12
  if "调息" in orders[i]:add+=6
  p.qi=mini(p.cap,p.qi+add)
  loss[i]+=maxi(0,turn-12)
  p.hp=maxi(0,p.hp-loss[i])
 ps=to
 logs.push_front("第 %d 息　墨 −%d　玉 −%d\n%s"%[turn,loss[0],loss[1],"\n".join(report)])
 if not ps[0].hp or not ps[1].hp:
  win="平局" if ps[0].hp==ps[1].hp else ("墨方胜" if ps[0].hp else "玉方胜")
 turn+=1
 for i in 2:draw(i)
 return loss
func ai(i):
 var a=[]
 var p=ps[i]
 var e=ps[1-i]
 var close=near(p.pos,e.pos)
 var candidates=[]
 for j in 7:
  if j!=e.pos and near(p.pos,j):candidates.append(j)
 candidates.shuffle()
 candidates.sort_custom(func(x,y):return int(near(x,e.pos))>int(near(y,e.pos)) if i==0 else int(near(x,e.pos))<int(near(y,e.pos)))
 var take=func(x):
  if x in CARDS or typeof(x)==TYPE_INT:
   if preview(i,a+[x]) is Dictionary:a.append(x)
 take.call("灵光一现")
 if p.qi<9:
  if p.stone:take.call("汲取")
  else:take.call("调息")
 if i==1 and (close or rng.randf()<0.53):take.call("玉皮蛊")
 if not close or rng.randf()<0.5:
  take.call("轻身")
  take.call(candidates[0])
 if i==0 and near(preview(i,a).pos,e.pos):take.call("出拳")
 take.call("月光蛊")
 if "月光蛊" in a:
  for n in ["预判","截脉","蓄锐"]:take.call(n)
 if "玉皮蛊" in a:
  take.call("借势")
  take.call("反击")
 if close:take.call("出拳")
 for n in ["守势","留力"]:take.call(n)
 return a

