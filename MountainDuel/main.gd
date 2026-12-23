extends Node3D
const Rules=preload("res://rules.gd")
const Stage=preload("res://world.gd")
const PORT=28640
var stage=Stage.new()
var game=Rules.new()
var ui=Control.new()
var font=SystemFont.new()
var title_font=SystemFont.new()
var side=0
var mode="solo"
var queue=[]
var locked=false
var anim=false
var remote_order=null
var message=""
var link:ENetMultiplayerPeer
var partner=0
var latest=""
var test=""
var games_played=0
var seq=0
var pop=null
const INK="0d202be9"
const GOLD="f2d299"
const PALE="e5eee9"
const TEAL="73e3d7"
func _ready():
 Engine.max_fps=60
 font.font_names=["Microsoft YaHei","Noto Sans CJK SC","PingFang SC"]
 title_font.font_names=["KaiTi","STKaiti","Microsoft YaHei"]
 add_child(stage)
 stage.build()
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 multiplayer.peer_connected.connect(on_peer)
 multiplayer.peer_disconnected.connect(disconnected)
 multiplayer.connection_failed.connect(failed)
 multiplayer.server_disconnected.connect(failed)
 game.init()
 layout()
 var args=OS.get_cmdline_user_args()
 if "--action" in args:
  await get_tree().create_timer(.5).timeout
  advance([["月光蛊"],["玉皮蛊"]])
  await get_tree().create_timer(.72).timeout
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../action.png"))
  await get_tree().create_timer(1).timeout
  get_tree().quit()
  return
 if "--shot" in args:
  await get_tree().create_timer(1.1).timeout
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../preview.png"))
  get_tree().quit()
 if "--host" in args or "--guest" in args:
  test="host" if "--host" in args else "guest"
  connect_room(test,"127.0.0.1")
 if "--smoke" in args:
  for i in 5:
   choose("月光蛊")
   lock()
   await get_tree().create_timer(1.65).timeout
   if game.win!="":break
  print("SOLO_OK ",game.turn,game.logs)
  get_tree().quit()
func plate(bg,border="00000000",radius=9):
 var style=StyleBoxFlat.new()
 style.bg_color=Color(bg)
 style.border_color=Color(border)
 style.set_border_width_all(1)
 style.set_corner_radius_all(radius)
 return style
func place(o,x,y,w,h,parent=ui):
 parent.add_child(o)
 o.position=Vector2(x,y)
 o.size=Vector2(w,h)
 o.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return o
func panel(x,y,w,h,bg=INK,border="c5b08677",parent=ui):
 var o=place(Panel.new(),x,y,w,h,parent)
 o.add_theme_stylebox_override("panel",plate(bg,border))
 return o
func label(t,x,y,w,h,sz=20,color=PALE,center=true,calligraphy=false,parent=ui):
 var l=place(Label.new(),x,y,w,h,parent)
 l.text=t
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_color_override("font_color",Color(color))
 l.add_theme_font_override("font",title_font if calligraphy else font)
 l.add_theme_font_size_override("font_size",sz)
 return l
func button(t,x,y,w,h,action,active=false,off=false,parent=ui):
 var b=place(Button.new(),x,y,w,h,parent)
 b.text=t
 b.mouse_filter=Control.MOUSE_FILTER_STOP
 b.focus_mode=Control.FOCUS_NONE
 b.add_theme_stylebox_override("normal",plate("d6ad6c" if active else "132c37ef","ffda91" if active else "ac926b"))
 b.add_theme_stylebox_override("hover",plate("eed196" if active else "24505b","ffd890"))
 b.add_theme_stylebox_override("pressed",plate("b78445","f6dbab"))
 b.add_theme_stylebox_override("disabled",plate("17272fdf","68634d"))
 for prop in ["font_color","font_hover_color","font_pressed_color"]:
  b.add_theme_color_override(prop,Color("18242a" if active else PALE))
 b.add_theme_font_override("font",font)
 b.add_theme_font_size_override("font_size",19)
 b.disabled=off
 b.pressed.connect(action)
 return b
func status(i,p):
 var x=28 if i==0 else 1194
 var color=TEAL if i==0 else "ff9d7e"
 panel(x,22,378,118)
 label(("墨衣  ·  力道" if i==0 else "玉衣  ·  护体")+("　我方" if i==side else ""),x+17,30,272,31,25,color,false,true)
 label("封脉" if p.seal else "元石 × "+str(p.stone),x+274,33,96,23,16,GOLD)
 for k in 2:
  var y=69+30*k
  var v=p.hp if k==0 else p.qi
  var cap=40 if k==0 else p.cap
  label("气血" if k==0 else "真元",x+18,y-3,45,25,16,PALE,false)
  panel(x+68,y+6,208,8,"07131d","00000000")
  if v:panel(x+68,y+6,208.0*v/cap,8,color if not k else "7aacf1","00000000")
  label("%d / %d"%[v,cap],x+280,y-3,84,24,16)
func card(n,x,y,w,h,p,angle=0):
 var def=Rules.CARDS[n]
 var selected=n in queue
 var passive=n=="白豕蛊"
 var dis=locked or passive or selected or game.win!=""
 var gu=n in ["月光蛊","白豕蛊","玉皮蛊"]
 var b=button("",x,y,w,h,choose.bind(n),false,dis)
 b.pivot_offset=Vector2(w/2,h)
 b.rotation_degrees=angle
 var paper="eadcc1" if not gu else "122e39"
 var fg="282d2d" if not gu else "dfebdf"
 if selected:paper="194f4d";fg=TEAL
 b.add_theme_stylebox_override("normal",plate(paper,"dfb880",13))
 b.add_theme_stylebox_override("hover",plate("fff1cf" if not gu else "235262","ffde9c",13))
 b.add_theme_stylebox_override("disabled",plate(paper,"5ce4c6" if selected else "927753",13))
 if not dis:
  b.mouse_entered.connect(func():b.position.y=y-12;b.z_index=3)
  b.mouse_exited.connect(func():b.position.y=y;b.z_index=0)
 label("已编排" if selected else ("被动" if passive else str(def[0])+" 念"+("   "+str(def[1])+" 元" if def[1] else "")),0,8,w,21,15,fg,true,false,b)
 label(n,0,31,w,37,29,GOLD if gu else fg,true,true,b)
 panel(20,71,w-40,1,"b6935a","00000000",b)
 var l=label(def[2],9,75,w-18,52,16,fg,true,false,b)
 l.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
 if gu:
  var durability="战前修炼" if passive else ("已封脉" if n=="月光蛊" and p.seal else "耐久 %d%%"%ceili(100.0*p.wear[0 if n=="月光蛊" else 1]/(120 if n=="月光蛊" else 600)))
  label(durability,0,h-32,w,23,15,TEAL,true,false,b)
func layout():
 if anim:return
 for o in ui.get_children():
  ui.remove_child(o)
  o.queue_free()
 pop=null
 var p=game.preview(side,queue)
 if not p is Dictionary:
  queue=[]
  p=game.ps[side]
 for i in 2:
  var shown=p if i==side else game.ps[i]
  stage.actors[i].position=stage.nodes[shown.pos]
  status(i,shown)
 stage.face()
 var stopped=locked or game.win!="" or mode=="waiting"
 for j in 7:
  var marker=stage.marks[j]
  marker.visible=not stopped and game.preview(side,queue+[j]) is Dictionary
  if marker.visible:
   var xy=stage.cam.unproject_position(stage.nodes[j])
   label(str(j+1),xy.x-16,xy.y-16,32,32,21,TEAL)
 panel(635,16,330,83)
 label("古 月 山 寨   ·   演 武 场",635,20,330,30,19,GOLD,true,true)
 label("第 %d 息"%game.turn if not game.win else game.win,635,48,330,44,29,PALE,true,true)
 panel(24,473,282,167)
 label("上息战况",42,480,240,34,22,GOLD,false,true)
 var line=label(game.logs[0] if game.logs else "双方暗排，同时出招。\n先选青色落点或直接出牌。\n中点每息多回 1 真元。",42,514,248,115,16,PALE,false)
 line.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
 line.clip_text=true
 panel(1294,473,282,167)
 label("念头   "+("◆".repeat(p.mind) if p.mind>0 else "已用尽"),1308,483,260,34,22,TEAL,false)
 var strq=[]
 for n in queue:strq.append(str(n+1)+"号位" if typeof(n)==TYPE_INT else n)
 var q=label("尚未编排" if not strq else " · ".join(strq),1311,521,248,58,16,PALE,false)
 q.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
 button("撤回",1310,586,115,40,undo,false,stopped or queue.is_empty())
 button("清空",1440,586,117,40,clear_orders,false,stopped or queue.is_empty())
 panel(0,728,1600,183,"091a24f8","938162")
 for i in 3:card(p.hand[i],565+i*158,701+abs(i-1)*11,155,143,p,(i-1)*6)
 card("月光蛊",26,738,178,152,p)
 card("白豕蛊" if side==0 else "玉皮蛊",215,738,178,152,p)
 button("出拳 · 1念",406,741,134,43,choose.bind("出拳"),false,stopped)
 button("汲取 · 1念",406,793,134,43,choose.bind("汲取"),false,stopped or not p.stone)
 button("调息 · 2念",406,845,134,43,choose.bind("调息"),false,stopped)
 label("功 能 牌    /    息 末 更 换",580,858,439,32,15,GOLD)
 button("规则",1074,750,93,48,help)
 button("联机",1176,750,93,48,network_menu)
 button("战报",1074,813,93,48,history)
 button("换边",1176,813,93,48,swap_side,false,mode!="solo" or locked)
 button(("再战" if not locked else "等待对手") if game.win else ("已锁定" if locked else ("锁定本息" if queue else "静候一息")),1295,751,275,83,lock,true,locked or mode=="waiting")
 label({"solo":"单人试炼","host":"双人 · 房主","guest":"双人 · 客方","waiting":"等待连接"}[mode],1295,840,275,40,16,GOLD)
 var hint=message if message else ("相距 %d 格    ·    "%(1 if game.near(p.pos,game.ps[1-side].pos) else 2))+("对手已锁定" if remote_order!=null else "点击青圈移动，锁定后结算")
 panel(512,634,576,43,"0b202de6")
 label(hint,514,635,572,40,18,GOLD if message else PALE)
func choose(n):
 if locked or anim or game.win or mode=="waiting":return
 var next=game.preview(side,queue+[n])
 if next is Dictionary:
  queue.append(n)
  message=""
 else:message=next
 layout()
func undo():
 if queue:queue.pop_back()
 message=""
 layout()
func clear_orders():
 queue=[]
 message=""
 layout()
func swap_side():
 if mode!="solo" or anim:return
 side=1-side
 game.init()
 clear_orders()
func _unhandled_input(event):
 if pop or anim or locked:return
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_RIGHT:undo()
  elif event.button_index==MOUSE_BUTTON_LEFT:
   for j in 7:
    var d=event.position-stage.cam.unproject_position(stage.nodes[j])
    if Vector2(d.x,d.y*1.9).length()<65:
     choose(j)
     return
func dialog(head,txt):
 pop=panel(0,0,1600,900,"061019b9","00000000")
 pop.mouse_filter=Control.MOUSE_FILTER_STOP
 panel(410,193,780,507,"0e2632ff","c09559",pop)
 label(head,451,217,690,55,34,GOLD,false,true,pop)
 var l=label(txt,451,279,690,315,19,PALE,false,false,pop)
 l.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
 button("返回",979,622,157,51,layout,false,false,pop)
func help():
 dialog("学堂年考  ·  试锋","每息基础 3 念，点青圈花 1 念移动一次。两人争同一点都不动。\n月刃自动瞄准，移动减伤。出拳看最终距离，墨方 10 伤、玉方 4 伤。\n玉皮先支付 3 元，再用剩余真元抵伤。只按实挡磨损，普通攻击按出手磨损。再战保留耐久，换边重新开局。\n静止汲取耗 1 元石回 12 真元，受伤只回 4。调息需停步停攻。\n中点每息回 2 元，外围回 1。第 13 息起双方每息额外损失 1、2、3…血。先清空对方气血获胜。\n换边会重新开局。联机时双方都锁定才会出招。")
func history():
 dialog("最近三息","\n\n".join(game.logs.slice(0,3)) if game.logs else "尚未出招")

func network_menu():
 dialog("双人试锋","房主执墨，加入方执玉。\n同机第二个窗口使用 127.0.0.1。局域网填房主的 IPv4 地址。\n仅用于可信局域网，UDP 28640。开始联机会重置当前单人局。\n\n\n\n")
 if mode!="solo":
  button("退出联机",451,523,213,55,failed,true,false,pop)
  return
 var ip=place(LineEdit.new(),451,452,340,54,pop)
 ip.mouse_filter=Control.MOUSE_FILTER_STOP
 ip.text="127.0.0.1"
 ip.add_theme_font_size_override("font_size",22)
 button("创建房间",451,530,181,55,connect_room.bind("host",""),true,false,pop)
 button("加入对局",818,452,181,54,func():connect_room("guest",ip.text.strip_edges()),false,false,pop)
func connect_room(role,ip):
 link=ENetMultiplayerPeer.new()
 var err=link.create_server(PORT,1) if role=="host" else link.create_client(ip,PORT)
 if err!=OK:
  message="连接失败，请检查地址或端口"
  layout()
  return
 multiplayer.multiplayer_peer=link
 side=0 if role=="host" else 1
 mode="waiting"
 locked=true
 game.init()
 queue=[]
 message="等待对手加入 · UDP 28640" if side==0 else "正在连接房主…"
 layout()
func disconnected(_id):failed()
func failed():
 if mode=="solo":return
 seq+=1
 anim=false
 if link:link.close()
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 mode="solo"
 partner=0
 remote_order=null
 locked=false
 game.init()
 side=0
 queue=[]
 message="连接已结束，返回单人"
 layout()
func on_peer(id):
 if not multiplayer.is_server():return
 partner=id
 mode="host"
 locked=false
 message="对方已加入"
 send_state([],[])
 layout()
 auto_test()
func send_state(orders,loss):
 var safe=game.ps.duplicate(true)
 for p in safe:p.pool=[]
 safe[0].hand=[]
 receive.rpc_id(partner,safe,game.turn,game.logs,game.win,orders,loss)
@rpc("authority","call_remote","reliable")
func receive(ps,t,logs,win,orders,loss):
 if side!=1:return
 mode="guest"
 var old=game.ps
 game.ps=ps
 game.turn=t
 game.logs=logs
 game.win=win
 message=""
 if orders:
  play(old,orders,loss)
 else:
  locked=false
  queue=[]
  layout()
  auto_test()
@rpc("any_peer","call_remote","reliable")
func submit(t,acts):
 if mode!="host" or multiplayer.get_remote_sender_id()!=partner or t!=game.turn or remote_order!=null:return
 if not acts is Array or not game.preview(1,acts) is Dictionary:return
 remote_order=acts
 if not anim and locked:advance([queue,remote_order])
 elif not anim and not pop:layout()
func lock():
 if anim or locked:return
 locked=true
 message="等待对方锁定"
 layout()
 if mode=="guest":submit.rpc_id(1,game.turn,queue)
 elif mode=="host":
  if remote_order!=null:advance([queue,remote_order])
 else:
  var orders=[[],[]]
  orders[side]=queue
  orders[1-side]=game.ai(1-side)
  advance(orders)
func advance(orders):
 remote_order=null
 if game.win:
  game.init(game.ps)
  locked=false
  clear_orders()
  if mode=="host":send_state([],[])
  auto_test()
  return
 var old=game.ps
 var loss=game.resolve(orders)
 if mode=="host":send_state(orders,loss)
 play(old,orders,loss)
func play(old,orders,loss):
 seq+=1
 var version=seq
 anim=true
 message=""
 queue=[]
 for o in ui.get_children():o.queue_free()
 for m in stage.marks:m.visible=false
 panel(579,32,442,60)
 label("第 %d 息    ·    揭 招"%(game.turn-1),580,32,440,60,30,GOLD,true,true)
 var effects=Node3D.new()
 stage.add_child(effects)
 var blades=[null,null]
 var shields=[null,null]
 for i in 2:
  if "月光蛊" in orders[i]:
   var blade=Node3D.new()
   effects.add_child(blade)
   blades[i]=blade
   for k in range(-13,14):
    var a=k*.13
    stage.make("orb","+62cfff" if k%2 else "+bcfaff",Vector3(sin(a)*.83,k*.024,cos(a)*.83),Vector3(.21,.11*(1.2-abs(k)*.08),.14*(1.2-abs(k)*.08)),Vector3(0,a,0),blade)
  if "玉皮蛊" in orders[i]:
   var shield=Node3D.new()
   shields[i]=shield
   effects.add_child(shield)
   for h in range(4):
    stage.make("loop","+35d894",Vector3.UP*(.45+h*.34),Vector3(1.5,h+1,1.5),Vector3(.16,h*.8,.19),shield)
 var labels=[]
 for i in 2:
  if shields[i]:
   var glow=OmniLight3D.new()
   shields[i].add_child(glow)
   glow.position.y=1.35
   glow.light_color=Color("58ffb1")
   glow.light_energy=2
   glow.omni_range=2.9
  if blades[i]:
   var light=OmniLight3D.new()
   blades[i].add_child(light)
   light.light_color=Color("60c6ff")
   light.light_energy=8
   light.omni_range=3.8
  labels.append(label("−"+str(loss[i]) if loss[i] else "无伤",0,0,142,62,39,"ff9271" if loss[i] else TEAL,true,true))
  labels[i].add_theme_constant_override("outline_size",6)
 var start=Time.get_ticks_msec()
 while seq==version:
  var t=(Time.get_ticks_msec()-start)/1000.0
  if t>=1.42:break
  for i in 2:
   var actor=stage.actors[i]
   var goal=stage.nodes[game.ps[i].pos]
   var origin=stage.nodes[old[i].pos]
   var foe=stage.nodes[game.ps[1-i].pos]
   var dir=goal.direction_to(foe)
   actor.position=origin.lerp(goal,smoothstep(0,.48,t))
   if origin!=goal:actor.position.y+=sin(PI*clamp(t/.48,0,1))*.48
   if "出拳" in orders[i]:actor.position+=dir*minf(1.68,goal.distance_to(foe)*.37)*sin(PI*clamp((t-.55)/.55,0,1))
   if loss[i]:actor.position-=dir*.38*sin(PI*clamp((t-.91)/.34,0,1))
   if shields[i]:
    shields[i].position=actor.position
    shields[i].rotate_y(.04)
   if blades[i]:
    var b=blades[i]
    b.visible=t>.44 and t<.99
    b.position=goal.lerp(foe,smoothstep(.44,1.02,t))+Vector3.UP*1.16
    b.rotation.y=atan2(dir.x,dir.z)
   labels[i].visible=t>.88
   labels[i].position=stage.cam.unproject_position(goal+Vector3.UP*(2.3+t-.9))-Vector2(71,25)
  stage.face()
  await get_tree().process_frame
 effects.queue_free()
 if version!=seq:return
 anim=false
 locked=false
 layout()
 auto_test()
func auto_test():
 if not test:return
 if game.turn==1 and games_played>0:
  assert(game.ps[0].wear[0]==115)
  assert(game.ps[1].wear[0]==115)
  print("NET_OK ",test," rematch ",game.ps[0].wear)
  await get_tree().create_timer(.55).timeout
  get_tree().quit()
  return
 await get_tree().create_timer(.08).timeout
 if game.win:
  assert(game.win=="平局")
  games_played+=1
  print("RESULT ",test," ",game.win," ",game.turn)
 else:choose("月光蛊")
 lock()
