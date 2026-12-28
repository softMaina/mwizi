extends Node3D
const Geo=preload("res://geometry.gd")
const Fleet=preload("res://traffic.gd")
const WHITE="f6f3df"
const DARK="313744"
const STEEL="949da3"
var pursuit=preload("res://pursuit.gd").new()
var sun=DirectionalLight3D.new()
var landmarks=[]
var camera=Camera3D.new()
var fleet=Fleet.new()
var runner=preload("res://athlete.gd").new()
var sections=[]
var traffic={}
var rng=RandomNumberGenerator.new()
var road_mat=ShaderMaterial.new()
var cues=[]
var glows=[]
var traffic_far=[]
var works=Node3D.new()
var blockade=Node3D.new()
var neon=[]
const Motion=preload("res://queue_motion.gd")
func _ready():
	rng.seed=254
	add_child(camera)
	camera.current=true
	camera.fov=64
	camera.near=0.12
	camera.far=285
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sky_mat=ShaderMaterial.new()
	sky_mat.shader=load("res://nairobi.gdshader")
	sky.sky_material=sky_mat
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dce9ff")
	env.ambient_light_energy=0.304
	env.fog_enabled=true
	env.fog_light_color=Color("c7d0da")
	env.fog_density=0.0028
	env.fog_sky_affect=0.09
	camera.environment=env

	add_child(sun)
	sun.rotation_degrees=Vector3(-43,-32,0)
	sun.light_color=Color("ffe5be")
	sun.light_energy=0.81
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=58
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias=0.046
	road_mat.shader=load("res://asphalt.gdshader")
	var ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(110,275)
	ground.position.z=-125
	ground.material_override=road_mat
	add_child(ground)
	for i in 7:
		var section=Node3D.new()
		add_child(section)
		sections.append(section)
		construct(section,i)
	var hills=Geo.new(self)
	for j in 12:
		hills.oval(-140+25*j,0,-205,72,22+sin(j*1.6)*12,34,"6d8277")
	hills.bake()
	add_child(works)
	works.add_child(blockade)
	var stripe=Geo.new(blockade)
	for x in [-3.5,0,3.5]:
		stripe.box(x,.46,.102,1.84,.35,.06,"0c2651")
		stripe.text("POLICE",x,.46,.142,.25,WHITE)
		stripe.box(x-.79,.737,0,.21,.17,.21,"ed151b")
		stripe.box(x+.79,.737,0,.21,.17,.21,"045bff")
		var barrier=fleet.make(6)
		works.add_child(barrier)
		barrier.position.x=x
	stripe.bake()
	for i in 48:
		var car=fleet.make([2,3,4,5,7,8][i%6])
		add_child(car)
		traffic_far.append(car)
		if i%4: car.rotation.y=PI
	add_child(runner)
	add_child(pursuit)
	pursuit.setup(fleet)
	for i in 10:
		var node=Node3D.new()
		add_child(node)
		landmarks.append(node)
		var g=Geo.new(node)
		var col=["be5425","0e7740","cc353a","619328","b7214e","145fb4","ef7d16","1d805f","545ac9","128452"][i]
		for x in [-6,6]: g.box(x,5,0,.3,10,.3,STEEL)
		g.box(0,9,0,13,3,.4,col)
		g.text(["PANGANI","MUTHAIGA","ALLSOPS","GARDEN CITY","TRM","ROYSAMBU","GITHURAI","RUIRU","JUJA","THIKA"][i],0,9.4,.23,1.18)
		g.text(["CITY EXIT","GOLF CLUB","INTERCHANGE","MALL","SHOPPING CENTRE","ROUNDABOUT","MARKET","BYPASS","UNIVERSITY","BLUE POST"][i],0,8.21,.23,.57,"ffe589")
		var edge=Geo.new(node)
		for y in [7.48,10.52]: edge.box(0,y,.231,13,.106,.07,WHITE)
		var tube=edge.bake()
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color("22ffed" if i%2 else "ff48d7")
		tube.material_override=mat
		neon.append(tube)
		if i in [3,4,8]:
			for j in 4: g.box(0,11+j*.32,0,12-j*2,.24,.41,col)
		elif i in [0,2,5,7]:
			for x in [-4,4]: g.oval(x,11,0,2.3,2.3,.5,col)
		else:
			for j in 8: g.box(j*1.6-5.6,10.74,0,1.6,.49,.63,col if j%2 else WHITE)
		g.bake()
func equip(style):
	if runner.style==style: return
	runner.queue_free()
	runner=preload("res://athlete.gd").new()
	runner.style=style
	add_child(runner)
func _exit_tree():
	fleet.dispose()
func construct(node,i):
	var g=Geo.new(node)
	# Four outbound lanes, divided inbound carriageway and service lane.
	for x in [-13,-3.5,0,3.5,11.4,14.9,18.4]:
		for j in 4: g.box(x,0.012,-j*9,0.133,0.013,3.42,WHITE)
	for x in [-7.1,7.1,8.0,22.0,-10.2]:
		g.box(x,0.012,-16,0.155,0.014,36,"ffbc12" if x>6 and x<9 else WHITE)
	if i%2==0:
		for x in [-5.25,-1.75,1.75,5.25]:
			g.box(x,0.019,-17,0.18,0.016,3.6,WHITE)
			for s in [-1,1]:
				g.box(x+0.235*s,0.019,-18.13,0.18,0.016,1.46,WHITE,Basis(Vector3.UP,s*0.33))
	for x in [-8.61,7.55,23]:
		var median=x<0
		if median: g.box(x,0.13,-16,1.86,0.29,36,"88784b")
		g.box(x,0.2,-16,0.51,0.4,36,"928c7d")
		g.box(x,0.503,-16,0.292,0.424,36,"b9b4a5")
		g.box(x,0.73,-16,0.33,0.045,36,"d5cfc0")
		for j in 12:
			g.box(x,0.277,-j*3+0.5,0.524,0.22,2.98,WHITE if j%2==0 else "292729")
		for j in 6:
			var side=1 if x<0 else -1
			g.box(x+side*0.176,0.558,-j*6,0.076,0.126,0.221,"ffab14")
		if x==23: continue
		g.rod(Vector3(x,0.6,-10),Vector3(x,9.96,-10),0.117,"525961")
		for s in [-1,1]:
			g.rod(Vector3(x,9.9,-10),Vector3(x+s*1.9,10.64,-10),0.089,"56595c")
			g.box(x+s*2.09,10.62,-10,0.92,0.138,0.29,DARK)
			g.box(x+s*2.09,10.538,-10,0.68,0.04,0.25,WHITE)
	for side in [-1,1]:
		var edge=-17.1 if side==-1 else 24.8
		g.box(edge+side*10,0.089,-16,21,0.18,36,"a16c44")
		g.box(edge,0.141,-16,2.1,0.284,36,"bcaa94")
		for j in 2:
			var z=-7-j*18
			building(g,edge+side*8.9,z,side,i*2+j)
			tree(g,edge+side*0.74,z+rng.randf_range(-6.5,5.7))
			if side<0: tree(g,-8.94,z+2.9,0.54)
	if i in [0,3,5]: bridge(g,i)
	elif i==4:
		for s in [-1,1]: g.box(s*7.54,3.4,-13,0.41,6.8,0.47,STEEL)
		g.box(0,6.4,-13,15.2,0.73,0.49,STEEL)
		g.box(0,7.72,-13,9.5,3.7,0.25,"0856a1")
		g.text("THIKA   SUPERHIGHWAY",0,8.44,-12.83,0.646)
		g.text("KEEP LEFT   •   80 km/h",0,7.1,-12.83,0.55)
	g.bake()
func tree(g,x,z,k=1.0):
	var y=rng.randf_range(4.6,7.6)*k
	g.rod(Vector3(x,0,z),Vector3(x+0.18,y,z),0.36*k,"53402e")
	for j in 7:
		var dx=cos(j*2.4)*2.47*k
		var dz=sin(j*2.4)*2.47*k
		var h=y+rng.randf_range(-0.46,0.95)*k
		g.rod(Vector3(x,y*0.57,z),Vector3(x+dx,h,z+dz),0.145*k,"4d412c")
		g.oval(x+dx,h,z+dz,(3.94+cos(j*2.1))*k,(2.28+sin(j*2.37))*k,3.82*k,["456431","6c8132","3b582c","53692e"][j%4])
func building(g,x,z,s,id):
	var floors=rng.randi_range(3,8)
	var c=["d9b693","ba693e","e6dac0","b48c75","cd8253","b2b5b2"][id%6]
	var h=floors*3.15+3.5
	var face=x-s*6
	g.box(x,h/2,z,12,h,15.1,c)
	g.box(x,h,z,12.48,0.35,15.46,"ece0cc")
	g.box(x,h+0.9,z,5,1.89,5.8,c)
	g.rod(Vector3(x,h+1.7,z),Vector3(x,h+3.33,z),2.18,"2b2b31")
	for j in floors:
		var y=j*3.15+5.4
		g.box(face,y-1.33,z,0.46,0.25,15.3,"e7dfcc")
		for l in 5:
			var fz=z+l*2.88-5.8
			g.box(face,y,fz,0.23,1.87,2.12,"3c4648")
			g.box(face-s*0.12,y,fz,0.08,1.76,0.072,"e9dbbf")
			g.box(x+l*2.25-4.5,y,z+7.57,1.53,1.78,0.12,"425668")
		if id%2==0:
			g.box(face-s*0.51,y-1.29,z,1.64,0.17,13.02,"f1d3b3")
			g.box(face-s*1.26,y-0.65,z,0.122,0.97,13.02,"686660")
	for j in 4: g.box(face,1.55,z+j*3.62-5.43,0.23,2.92,3.15,DARK)
	g.box(face-s*0.32,3.12,z,0.75,1.31,15,["067e54","a6321d","2659a3"][id%3])
	g.text(["M-PESA    •    AGENT","KASARANI   HARDWARE","HOTEL   •   ROOMS","CHEMIST","RUIRU   AUTO   SPARES"][id%5],face-s*0.74,3.1,z,0.81,WHITE,-s)
func bridge(g,i):
	var z=-34
	for x in [-17,-8.8,7.58,23]:
		g.box(x,3.19,z,0.86,6.38,2.54,"a39887")
		g.box(x,5.81,z,1.61,0.74,3.53,"847c73")
	g.box(3,6.37,z,44,0.94,3.51,"c8b597")
	g.box(3,5.96,z,44,0.37,3.52,"736d65")
	for j in 56:
		g.box(-18+j*0.77,7.59,z+1.64,0.053,1.63,0.067,DARK)
	for y in [7.14,8.39]: g.box(3,y,z+1.64,44,0.094,0.092,DARK)
	for side in [-1,1]:
		var x=side*3.65
		g.box(x,7.084,z+1.89,6.93,2.781,0.14,WHITE)
		g.box(x,7.084,z+1.98,6.765,2.624,0.103,"004c34")
		var town=["Service Rd","Bypass","Shops"][0 if i==0 else (1 if i==3 else 2)]
		g.text(town if side<0 else "Thika",x,7.56,z+2.045,0.89)
		g.text("↖    EXIT" if side<0 else "A2     ↑",x,6.51,z+2.047,0.654,"ffda59")
func place_row(row):
	var group=Node3D.new()
	add_child(group)
	for i in 4:
		var data=row.cars[i]
		if data.has("vacant"):
			group.add_child(Node3D.new())
			continue
		var car=fleet.make(data.model,-row.side if i==row.slot else 0)
		if row.has("merge") and i==row.merge.from:
			fleet.add_indicator(car,row.merge.dir)
		if i==row.slot: car.name="Target"
		group.add_child(car)
		car.position.x=data.x
	traffic[row.id]=group
func sync(game):
	var x=game.road_x*3.5
	var swing=0.0
	var widen=0.0
	var bias=0.0
	for row in game.rows:
		if row.has("merge"):
			# Keep the car crossing the lane line in frame during the dodge.
			var view=smoothstep(5.6,10.5,row.base)*(1.0-smoothstep(14.0,20.5,row.base))
			widen+=view
			bias+=clampf(row.merge.gap*3.5-x,-3.5,3.5)*0.32*view
		if row.items.has(1) or row.items.has(-1):
			var proximity=1.0-smoothstep(0.5,8.6,abs(row.z-6.5))
			var target=max(row.items.find(-1),row.items.find(1))-1
			swing+=proximity*row.side*(1.0-smoothstep(0.1,0.89,abs(target-game.road_x)))
	equip(game.career.outfit)
	pursuit.sync(game)
	for i in 10:
		var sign_node=landmarks[i]
		neon[i].visible=game.dusk>.35
		sign_node.position=Vector3(-14.6,0,fposmod(game.distance-i*60.-45.-12.,600.)-588.)
		sign_node.visible=sign_node.position.z> -100
	sun.light_energy=.81-.56*game.dusk-.21*game.rain
	sun.light_color=Color("ffe5be").lerp(Color("ff9363"),game.dusk)
	camera.environment.fog_density=.0028+game.rain*.006
	camera.environment.fog_light_color=Color("c7d0da").lerp(Color("623e69"),game.dusk)
	camera.environment.sky.sky_material.set_shader_parameter("dusk",game.dusk)
	road_mat.set_shader_parameter("wet",game.rain)
	camera.fov=64+7*widen-6*sin(game.slowmo*PI/.39)
	camera.position=Vector3(x*0.87-1.38*swing+bias,2.82+game.elevation()*0.24-0.32*abs(swing)+0.54*widen,4.62+0.64*widen)
	camera.rotation.x=deg_to_rad(-13.1+abs(swing)*2.5)
	camera.rotation.y=-0.022*x-swing*0.33
	if game.heat>=3:
		camera.position+=Vector3(0,.64,1.05)
		camera.rotation.x-=.055
	if game.page==1:
		camera.position=Vector3(0,1.50,2.59)
		camera.rotation=Vector3(-.19,0,0)
	road_mat.set_shader_parameter("scroll",game.distance)
	for i in sections.size(): sections[i].position.z=fposmod(game.distance-36*i-43,252)-209
	works.visible=game.works_z!=INF
	blockade.visible=game.heat>=4
	if works.visible: works.position.z=-game.works_z
	glows.clear()
	pursuit.patrol.visible=false
	for i in traffic_far.size():
		var obj=traffic_far[i]
		var lane=i%4
		var profile=game.lanes[3-lane]
		var time=Motion.lane_time(profile,game.flow_time,0.32*sin(i*0.71))
		var travel=game.flow_time+Motion.deviation(profile,time)
		var dir=1 if lane==0 else -1
		var z=fposmod(game.distance-dir*travel+i*2.625,126)-114
		if lane==0 and i%16==0 and game.heat>=4 and z> -35 and z<=3:
			obj.visible=false
			pursuit.patrol.visible=true
			pursuit.patrol.position=Vector3(-11.54,0,z)
			fleet.roll(pursuit.patrol,travel,true,true)
			continue
		obj.position=Vector3([-11.54,10.01,13.67,17.41][lane],0,z)
		obj.visible=z> -97
		if obj.visible and lane!=0 and game.dusk>.1 and z> -40:
			for side in [-1,1]:
				var lamp=Vector3(obj.position.x+side*.64,.64,z+2.37)
				if not camera.is_position_behind(lamp): glows.append(camera.unproject_position(lamp))
		if obj.visible: fleet.roll(obj,travel,Motion.braking(time),z> -24)
	var gone=traffic.keys()
	cues.clear()
	var reaching=0.0
	for row in game.rows:
		if not traffic.has(row.id): place_row(row)
		gone.erase(row.id)
		var group=traffic[row.id]
		var z=6.5-row.z
		for j in 4:
			var model=group.get_child(j)
			var data=row.cars[j]
			if data.has("vacant"): continue
			model.position.x=data.x
			model.position.z=6.5-data.z
			if row.has("merge") and j==row.merge.from:
				var m=row.merge
				model.rotation.y=-m.dir*0.24*sin(m.progress*PI)
				model.get_node("Indicator").visible=m.signalling and fposmod(game.flow_time,0.57)<0.34
			model.visible=model.position.z<3.17
			if model.visible: fleet.roll(model,game.distance+data.z,data.braking,model.position.z> -23)
		var car=group.get_node_or_null("Target")
		if car:
			var phone=car.get_node("Phone")
			phone.visible=not row.has("passed") or row.items.has(1)
			if z<0.0 and z> -38 and not row.has("passed") and cues.is_empty() and phone.visible:
				cues.append(camera.unproject_position(phone.global_position))
			if z> -2.12 and z<0.6 and abs(game.road_x-row.items.find(1)+1)<0.24:
				reaching=row.side*smoothstep(-2.12,-.46,z)*(1.-smoothstep(.06,.43,game.elevation()))
	for id in gone:
		traffic[id].queue_free()
		traffic.erase(id)
	runner.animate(game,reaching)
