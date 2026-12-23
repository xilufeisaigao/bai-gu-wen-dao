extends Node3D
var cam:Camera3D
var mats={}
var packs={}
var meshes={}
var actors=[]
var nodes=[]
var marks=[]
var puffs=[]
var rng=RandomNumberGenerator.new()
var ground=Color("344356")
func material(hex):
 if mats.has(hex):return mats[hex]
 var m=StandardMaterial3D.new()
 var lit=hex.begins_with("+")
 var col=Color(hex.trim_prefix("+"))
 m.albedo_color=col
 m.roughness=0.63 if hex!="333e4b" else 0.32
 if lit:
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  m.emission_enabled=true
  m.emission=col
  m.emission_energy_multiplier=1.4
 mats[hex]=m
 return m
func make(kind,hex,at,sc,rot=Vector3.ZERO,parent=null):
 var key=kind+hex
 if key not in meshes:
  var mesh
  match kind:
   "box":mesh=BoxMesh.new()
   "orb":
    mesh=SphereMesh.new()
    mesh.radial_segments=12
    mesh.rings=7
   "loop":
    mesh=TorusMesh.new()
    mesh.inner_radius=0.485
    mesh.outer_radius=0.5
    mesh.rings=64
    mesh.ring_segments=6
   _:
    mesh=CylinderMesh.new()
    mesh.height=1.0
    mesh.radial_segments=96 if kind=="disk" else 12
    mesh.top_radius=0.0 if kind=="cone" else (0.27 if kind=="coat" else 0.5)
  mesh.material=material(hex)
  meshes[key]=mesh
  packs[key]=[]
 var tr=Transform3D(Basis.from_euler(rot)*Basis.from_scale(sc),at)
 if parent!=null:
  var o=MeshInstance3D.new()
  o.mesh=meshes[key]
  parent.add_child(o)
  o.transform=tr
  return o
 packs[key].append(tr)
func batch():
 for key in packs:
  var items=packs[key]
  if not items:continue
  var multi=MultiMesh.new()
  multi.transform_format=MultiMesh.TRANSFORM_3D
  multi.mesh=meshes[key]
  multi.instance_count=items.size()
  for i in items.size():multi.set_instance_transform(i,items[i])
  var mi=MultiMeshInstance3D.new()
  mi.multimesh=multi
  add_child(mi)
func circle(a,r,h=0.0):
 return Vector3(cos(a)*r,h,sin(a)*r)
func rail(a,r):
 var at=circle(a,r)
 make("box","442f29",at+Vector3.UP*0.5,Vector3(.2,1.1,.2))
 make("coat","bd9260",at+Vector3.UP*1.03,Vector3(.28,.15,.28))
 make("orb","dae6eb",at+Vector3.UP*1.13,Vector3(.28,.15,.28))
 for h in [.42,.86,.94]:
  make("box","d3dce3" if h>.9 else "523a32",circle(a+PI/36,r,h),Vector3(.13,.1,1.45),Vector3(0,-a-PI/36,0))
func lodge(at,floors):
 var wood="452f28"
 make("box",wood,at+Vector3.DOWN*2,Vector3(4.1,4,3.3))
 for f in floors:
  var b=at+Vector3.UP*f*2.48
  make("box","64463c",b+Vector3.UP*1.2,Vector3(4.25,2.4,3.55))
  for j in range(-2,3):
   make("box",wood,b+Vector3(j,1.23,1.9),Vector3(.16,2.45,.18))
   if j<2:
    make("box","+e68c40" if rng.randf()<.53 else "2e2830",b+Vector3(j+.5,1.22,1.79),Vector3(.74,1.08,.06))
    for u in [-.2,0,.2]:make("box",wood,b+Vector3(j+.5+u,1.22,1.84),Vector3(.046,1.1,.06))
  for h in [.12,.8,1.5,2.16]:make("box",wood,b+Vector3(0,h,1.9),Vector3(4.9,.1,.16))
  for d in [-1,1]:
   for j in 3:
    var x=d*(j+.5)*.94
    var h=3.28-j*.39+(0.12 if j==2 else 0.0)
    for q in 2:make("box","d8e2ec" if q else "273746",b+Vector3(x,h+.12*q,0),Vector3(1.16,.17,5.05),Vector3(0,0,-d*(.4 if j<2 else .1)))
    for n in 5:make("rod","34404a",b+Vector3(x+(n-2)*.204,h-.065,2.52),Vector3(.13,.23,.13),Vector3(PI/2,0,0))
   make("box",wood,b+Vector3(d*2.04,1.97,2.28),Vector3(.04,.56,.04))
   make("orb","+ff8933",b+Vector3(d*2.04,1.7,2.28),Vector3(.34,.48,.34))
  make("box",wood,b+Vector3(0,3.56,0),Vector3(.28,.25,5.36))
func pine(at,h):
 make("rod","49352d",at+Vector3.UP*h*.45,Vector3(.22,h,.22))
 for i in 5:
  var s=h*(.47-i*.068)
  var b=at+Vector3.UP*h*(.38+.135*i)
  make("cone","1e4043",b,Vector3(s,h*.43,s))
  make("cone","bccfdb",b+Vector3.UP*h*.075,Vector3(s*.76,h*.37,s*.76))
  for k in 7:
   var a=k*TAU/7+i*2.7
   var offset=circle(a,s*.31,-.04*h)
   make("orb","243e47",b+offset,Vector3(.29*s,.125*h,.35*s))
   make("orb","a0b8c8",b+offset+Vector3.UP*h*.042,Vector3(.32*s,.065*h,.4*s))
func figure(i):
 var root=Node3D.new()
 add_child(root)
 actors.append(root)
 var dark="142338" if i==0 else "155254"
 var cloth="263c61" if i==0 else "d9d6bb"
 var edge="e6b965"
 for side in [-1,1]:
  make("rod","232335",Vector3(.21*side,.36,.035),Vector3(.21,.64,.22),Vector3(0,0,.21*side),root)
  make("orb","141b27",Vector3(.26*side,.09,.1),Vector3(.25,.2,.44),Vector3.ZERO,root)
  make("coat",cloth,Vector3(.32*side,1.24,.14),Vector3(.32,.61,.31),Vector3(-.59,0,side*.56),root)
  make("orb","e6ac85",Vector3(side*.45,1.06,.34),Vector3(.16,.2,.16),Vector3.ZERO,root)
  make("box",edge,Vector3(side*.1,1.26,.178),Vector3(.054,.44,.032),Vector3(0,0,-side*.54),root)
 make("coat",dark,Vector3(0,.7,0),Vector3(.89,.79,.68),Vector3.ZERO,root)
 make("coat",edge,Vector3(0,.35,0),Vector3(.87,.04,.67),Vector3.ZERO,root)
 make("coat",cloth,Vector3(0,1.24,0),Vector3(.62,.54,.45),Vector3(PI,0,0),root)
 make("rod","372a28",Vector3(0,1.005,0),Vector3(.53,.14,.43),Vector3.ZERO,root)
 make("orb",edge,Vector3(0,1.01,.22),Vector3(.14,.135,.055),Vector3.ZERO,root)
 make("orb","edbb98",Vector3(0,1.69,0),Vector3(.41,.49,.39),Vector3.ZERO,root)
 make("orb","131b27",Vector3(0,1.81,-.05),Vector3(.47,.44,.46),Vector3.ZERO,root)
 make("orb","161d27",Vector3(0,2,-.12),Vector3(.235,.24,.24),Vector3.ZERO,root)
 make("rod",edge,Vector3(0,1.938,-.1),Vector3(.235,.06,.24),Vector3.ZERO,root)
 for z in range(3):
  make("orb","101d2c",Vector3(-.08*z,1.62-z*.13,-.24-z*.12),Vector3(.235,.75,.2),Vector3(.51,0,-.26),root)
 make("box","a6392e" if i==0 else "449d94",Vector3(.16,1.58,-.58),Vector3(.093,.04,1.08),Vector3(-.32,-.31,0),root)
 for d in [-1,1]:
  make("box","281e27",Vector3(d*.088,1.687,.178),Vector3(.081,.025,.02),Vector3(0,d*.25,d*.19),root)
  make("box",cloth,Vector3(d*.17,.65,.24),Vector3(.21,.63,.035),Vector3(-.16,0,d*.21),root)
  make("box",edge,Vector3(d*.19,.65,.26),Vector3(.025,.63,.02),Vector3(-.16,0,d*.21),root)
  make("orb",dark,Vector3(d*.265,1.395,.0),Vector3(.32,.18,.42),Vector3.ZERO,root)
 make("loop","+4dddd9" if i==1 else "+68bfff",Vector3(0,.035,0),Vector3(1.36,2,1.36),Vector3.ZERO,root)
func build():
 rng.seed=43
 cam=Camera3D.new()
 add_child(cam)
 cam.position=Vector3(0,8.0,17.6)
 cam.look_at(Vector3(0,-.45,0))
 cam.fov=39
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("f3cba7")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("b9cef6")
 env.ambient_light_energy=.54
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.fog_enabled=true
 env.fog_light_color=Color("425a72")
 env.fog_density=.006
 env.fog_sky_affect=.7

 cam.environment=env
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-27,-146,0)
 sun.light_color=Color("ffda9d")
 sun.light_energy=1.62
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=55
 make("disk","182833",Vector3.DOWN*.64,Vector3(14.45,1.15,14.45))
 make("disk","ba945a",Vector3.DOWN*.13,Vector3(14.48,.05,14.48))
 make("disk","333e4b",Vector3.DOWN*.05,Vector3(14.25,.1,14.25))
 for r in [1.53,2.83,3.05,5.72,6.4,6.55,7.03]:
  make("loop","b79a64" if r>6.3 else "1d2932",Vector3.UP*.003,Vector3(r*2,.7,r*2))
 for i in 48:
  var a=i*TAU/48
  make("box","c09958",circle(a,6.72,.015),Vector3(.22,.018,.05 if i%3 else .13),Vector3(0,-a,0))
  if i%3==0:make("box","23343e",circle(a,4.22,.004),Vector3(5.27,.006,.015),Vector3(0,-a,0))
 for i in 7:
  var p=circle((i-2)*PI/3,4.52 if i!=6 else 0)
  nodes.append(p)
  make("disk","223543",p+Vector3.UP*.012,Vector3(2.01,.02,2.01))
  for r in [1.99,1.84]:make("loop","b79965",p+Vector3.UP*.028,Vector3(r,1.4,r))
  for j in 8:
   var a=j*PI/4
   for turn in [-1,1]:
    make("box","b49665",p+circle(a+.13*turn,.61,.03),Vector3(.42,.015,.031),Vector3(0,-a+.41*turn,0))
   make("loop","8d7447",p+circle(a,.4,.03),Vector3(.12,.55,.12))
  marks.append(make("loop","+6cdbcc",p+Vector3.UP*.052,Vector3(2.09,2,2.09),Vector3.ZERO,self))
 for i in 36:
  if sin(i*TAU/36)<.45:rail(i*TAU/36,7.8)
 make("disk","8dacc6",Vector3.DOWN*.5,Vector3(31,.65,31))
 for i in 130:
  var a=rng.randf()*TAU
  var w=rng.randf_range(.22,1.05)
  make("orb","dae4ed",circle(a,rng.randf_range(7.16,7.48),-.04),Vector3(w,w*.28,w*.96))
 for i in [-1,1]:
  for j in range(3):lodge(Vector3(i*(9.5+j*4.8),j*.43-.43,-10-j*5),2+j%2)
  lodge(Vector3(i*12,-.3,-2),2)
  for j in 10:pine(Vector3(i*rng.randf_range(7.7,16.5),-.35,rng.randf_range(-20,1)),rng.randf_range(3.0,6.5))
  for j in 2:
   var b=Vector3(i*(6.6+j*2.2),0,-5+j*3)
   make("rod","362c27",b+Vector3.UP*2,Vector3(.099,4,.099))
   make("box","ac8b57",b+Vector3.UP*3.8,Vector3(1.39,.09,.09))
   make("box","194349",b+Vector3.UP*2.97,Vector3(1,.0+1.7,.05))
   make("box","dcb878",b+Vector3(0,3,.04),Vector3(.36,.36,.03),Vector3(0,0,.785))
 for layer in 4:
  var peaks=SurfaceTool.new()
  peaks.begin(Mesh.PRIMITIVE_TRIANGLES)
  var back=-21-layer*8
  var tint=Color(["415667","627785","938e91","b8a39a"][layer])
  var prev=Vector3.ZERO
  for x in range(-45,46):
   var y=1.0+layer*.6+1.65*sin(.28*x+1.7*layer)+.62*cos(.88*x+layer)+rng.randf_range(-.38,.38)
   var now=Vector3(x,y,back)
   if x>-45:
    for point in [prev,now,Vector3(x,-8,back),prev,Vector3(x,-8,back),Vector3(x-1,-8,back)]:
     peaks.set_color(tint.lerp(Color("b3c6d4"),.54 if point.y<0 else .0))
     peaks.add_vertex(point)
   prev=now
  var ridge=MeshInstance3D.new()
  ridge.mesh=peaks.commit()
  var m=StandardMaterial3D.new()
  m.vertex_color_use_as_albedo=true
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  ridge.material_override=m
  ridge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(ridge)
 for i in 48:
  var off=rng.randf_range(-18,18)
  pine(Vector3(off,-2.0,rng.randf_range(-19,-15)),rng.randf_range(2.3,5.5) if abs(off)>4 else rng.randf_range(1.6,2.8))
 for i in 34:
  var a=PI+.13+i*.087
  var point=circle(a,rng.randf_range(8.4,9.25),-.13)
  var col=["243c49","654434","516168","383646"][i%4]
  var h=rng.randf_range(1.24,1.66)
  make("coat",col,point+Vector3.UP*h*.45,Vector3(.6,h*.9,.49))
  make("orb",col,point+Vector3.UP*h*.78,Vector3(.56,.35,.4))
  make("rod","281f22",point+Vector3.UP*h*.56,Vector3(.49,.1,.48))
  make("orb","bd8864",point+Vector3.UP*h,Vector3(.33,.41,.32))
  make("orb","191e2c",point+Vector3.UP*(h+.128),Vector3(.39,.23,.38))
 for i in 2:
  figure(i)
  var rim=OmniLight3D.new()
  add_child(rim)
  rim.position=Vector3(5 if i else -6,4,-5 if i else 4)
  rim.light_color=Color("ffb969" if i else "8eceff")
  rim.light_energy=3.0
  rim.omni_range=8.0
 batch()
 var snow=CPUParticles3D.new()
 add_child(snow)
 snow.position=Vector3(0,9,0)
 snow.amount=540
 snow.lifetime=10
 snow.preprocess=9
 snow.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 snow.emission_box_extents=Vector3(12,2,10)
 snow.gravity=Vector3(.07,-.16,0)
 snow.direction=Vector3(.25,-1,0)
 snow.initial_velocity_min=.4
 snow.initial_velocity_max=1
 var flake=SphereMesh.new()
 flake.radius=.019
 flake.height=.038
 flake.radial_segments=5
 flake.rings=3
 flake.material=material("+abbeca")
 snow.mesh=flake
func face():
 for i in 2:
  var other=actors[1-i].position
  if actors[i].position.distance_to(other)>.1:actors[i].look_at(other,Vector3.UP,true)


