extends RefCounted
const Geo=preload("res://geometry.gd")
const Body=preload("res://coachwork.gd")
const BLACK="141820"
const RED="ed2722"
const YELLOW="ffc323"
const SKIN="78412e"
var models={}
var finish=ShaderMaterial.new()
var shadows=ShaderMaterial.new()
var paints=[]
var sequence=0
func _init():
	finish.shader=load("res://finish.gdshader")
	shadows.shader=load("res://undercar.gdshader")
	for tint in ["314334","303238","98a2a8","6c2631","e3dbc6","244570","1d5556","625858"]:
		var mat=finish.duplicate()
		mat.set_shader_parameter("repaint",Vector3(Color(tint).r,Color(tint).g,Color(tint).b))
		paints.append(mat)

func spawn_car(template,kind):
	var car=template.duplicate()
	sequence+=1
	if kind!=6:
		var letters="ABCDEFGHJKLMNPRSTUVWXYZ"
		var serial=sequence*137+kind*53
		var plate="K%s%s %03d%s"%["CD"[serial%2],letters[serial%letters.length()],1+serial%999,letters[(serial/7)%letters.length()]]
		for child in car.get_children():
			if child is Label3D and (child.text.begins_with("KD") or child.text.begins_with("KC")):
				child.text=plate
				child.visibility_range_end=23.0
	if kind in [3,5,7,8] and (sequence*7+kind)%13<6:
		car.get_node("Panels").material_override=paints[(sequence*3+kind)%paints.size()]
	return car
func make(kind,window=0):
	var key=kind*10+window
	if models.has(key): return spawn_car(models[key],kind)
	var car=Node3D.new()
	var g=Body.new(car)
	if kind==6:
		for x in [-0.79,0.79]:
			g.box(x,0.32,0,0.1,0.64,0.16,BLACK)
			g.box(x,0.05,0,0.4,0.1,0.54,BLACK)
			g.oval(x,0.73,0,0.15,0.16,0.15,"ff9a08")
		g.box(0,0.45,0,2,0.37,0.12,"fff9dc")
		for i in 6: g.box(-0.88+i*0.32,0.45,0.065,0.16,0.39,0.01,"ef431d",Basis(Vector3.BACK,-0.42))
	else:
		var bus=kind in [2,4]
		var c=["7133ca","c32220","099992","d3dae0","244974","e48819"][kind-2 if kind<6 else kind-3]
		if bus: matatu(g,c,kind)
		else:
			g.build(kind,c,window)
			car.set_meta("model",kind)
		var w=0.96 if bus else g.w-.089
		var wheelbase=1.41 if bus else g.wheelbase
		for s in [-1,1]:
			for z in [-wheelbase,wheelbase]:
				var r=.355 if bus else g.rad
				var wheel=Node3D.new()
				wheel.name="Wheel"+str(car.get_child_count())
				wheel.position=Vector3(s*w,r,z)
				car.add_child(wheel)
				var rim=Body.new(wheel)
				rim.wheel(s,r,kind,bus)
				rim.bake().material_override=finish
			if bus: g.box(s*(w+.075),1.27,-.88,.22,.12,.17,BLACK)
		if bus:
			g.box(0,.54,2.51,.54,.16,.041,BLACK)
			g.box(0,.54,2.534,.51,.135,.012,YELLOW)
			g.text("KDG 254F" if kind==2 else "KCP 317G",0,.54,2.544,.096,"0e0e14")
		if window: passenger(g,car,window)
		var lights=Node3D.new()
		lights.name="Brakes"
		car.add_child(lights)
		var lamp=Body.new(lights)
		if bus:
			for side in [-1,1]:
				lamp.box(side*.799,.537,2.599,.17,.114,.02,"ff180b")
				lamp.box(side*.799,.537,2.613,.12,.032,.012,"ff9380")
			lamp.box(0,2.35,2.51,.39,.042,.03,"ff1c0e")
		else:
			g.brake_lights(lamp)
		var lit=StandardMaterial3D.new()
		lit.vertex_color_use_as_albedo=true
		lit.vertex_color_is_srgb=true
		lit.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		lamp.bake().material_override=lit
	var panels=g.bake()
	panels.name="Panels"
	panels.material_override=finish
	if kind!=6:
		var shadow=MeshInstance3D.new()
		shadow.mesh=PlaneMesh.new()
		shadow.mesh.size=Vector2(2.62,6.12 if kind in [2,4] else 5.4)
		shadow.material_override=shadows
		shadow.position.y=.035
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow.visibility_range_end=48.
		car.add_child(shadow)
	models[key]=car
	return spawn_car(car,kind)
func add_indicator(car,dir):
	var blinker=Node3D.new()
	blinker.name="Indicator"
	car.add_child(blinker)
	var g=Body.new(blinker)
	g.configure(car.get_meta("model"))
	g.indicator(g,dir)
	var material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	g.bake().material_override=material

func roll(car,travel,braking,near):
	car.get_node("Brakes").visible=braking
	if near:
		for child in car.get_children():
			if child.name.begins_with("Wheel"):
				child.rotation.x=-travel/child.position.y

func dispose():
	for obj in models.values(): obj.free()
	models.clear()
func passenger(g,car,s):
	# The rear seat, shoulder, and head stay behind the open window sill.
	g.box(s*0.48,1.06,1.01,0.39,0.5,0.17,BLACK)
	g.oval(s*0.614,1.033,0.631,0.43,0.385,0.36,"ffac23")
	g.oval(s*0.704,1.255,0.58,0.236,0.313,0.257,SKIN)
	g.oval(s*0.684,1.358,0.58,0.25,0.16,0.272,"20151b")
	g.oval(s*0.818,1.251,0.576,0.057,0.062,0.05,SKIN)
	for z in [0.527,0.637]:
		g.oval(s*0.813,1.284,z,0.021,0.026,0.029,BLACK)
	g.rod(Vector3(0.662*s,1.107,0.66),Vector3(0.853*s,1.05,0.433),0.115,"ffac23")
	g.rod(Vector3(0.853*s,1.05,0.433),Vector3(0.986*s,1.246,0.25),0.084,SKIN)
	g.oval(s*0.99,1.26,0.246,0.113,0.126,0.111,SKIN)
	var phone=Node3D.new()
	phone.name="Phone"
	car.add_child(phone)
	phone.position=Vector3(s*1.015,1.326,0.245)
	phone.rotation.y=s*0.83
	var p=Geo.new(phone)
	p.box(0,0,0,0.123,0.228,0.029,BLACK)
	p.box(0,0,0.016,0.108,0.196,0.01,"3fffe1")
	p.box(0,0.087,0.023,0.044,0.01,0.004,BLACK)
	p.bake()
func matatu(g,c,kind):
	if kind==4:
		g.box(-1.008,1.21,.64,.02,1.92,.91,BLACK)
		g.oval(-1.11,1.32,.57,.39,.65,.43,"ff811c")
		g.oval(-1.23,1.76,.6,.24,.31,.26,"68372c")
		g.oval(-1.24,1.89,.61,.29,.13,.28,"152138")
		for side in [-1,1]:
			g.rod(Vector3(-1.14,1.51,.59+.17*side),Vector3(-1.02,1.86,.6+.41*side),.093,"68372c")
			g.rod(Vector3(-1.1,1.08,.6+.13*side),Vector3(-1.04,.41,.6+.23*side),.15,"202d41")

	var accent="ffae0b" if kind==2 else "adff19"
	g.shell([[0.18,0.948,-2.44,2.44,0.12],[0.42,1.0,-2.52,2.5,0.085],[1.2,1.0,-2.51,2.5,0.084],[2.33,0.948,-2.27,2.48,0.082],[2.45,0.86,-2.22,2.42,0.106]],c)
	g.box(0,1.778,2.511,1.773,1.012,0.037,BLACK)
	g.box(0,1.644,2.534,1.66,0.646,0.025,Body.GLASS)
	# Raked windscreen with a black frit band, wipers and broad grille.
	var rake=Basis(Vector3.RIGHT,-1.36)
	g.box(0,1.733,-2.422,1.82,.061,1.101,BLACK,rake)
	g.box(0,1.736,-2.448,1.735,.051,.977,Body.GLASS,rake)
	g.box(0,2.124,-2.388,1.722,.182,.044,BLACK,rake)
	g.box(0,.743,-2.531,1.79,.488,.04,BLACK)
	for j in 4: g.box(0,.584+j*.105,-2.566,.968,.035,.029,"9aa2a8")
	g.box(0,1.089,-2.516,1.84,.133,.047,YELLOW)
	g.box(0,.305,-2.512,1.915,.223,.109,BLACK)
	g.box(0,.372,-2.571,1.788,.048,.026,"8e9398")
	g.box(0,.472,-2.584,.525,.139,.019,"e9e8dd")
	g.text("KDG 254F",0,.474,-2.597,.096,BLACK,2)
	g.box(0,2.419,-2.285,1.822,.079,.24,BLACK)
	g.box(0,2.381,2.479,1.8,.061,.072,BLACK)
	g.box(0,.35,2.571,1.78,.047,.03,"acb0b7")
	for s in [-1,1]:
		g.rod(Vector3(.41*s,1.289,-2.601),Vector3(.79*s,1.365,-2.577),.028,BLACK)
		g.box(s*.722,.78,-2.565,.369,.235,.038,"6b757d")
		for j in 2: g.oval(s*(.628+.165*j),.782,-2.59,.133,.143,.042,Body.CLEAR)
		g.box(s*.73,.625,-2.586,.354,.036,.023,Body.AMBER)
		g.box(s*.759,.318,-2.584,.188,.062,.034,Body.CLEAR)
		g.box(s*.92,.56,2.594,.068,.18,.016,"bf1120")
		for z in [-1.41,1.41]:
			g.patch(16,2,func(u,v):
				var r=.38+v*.044
				return Vector3(1.004*s,.356+r*sin(PI*u),z+r*cos(PI*u))
			,Vector3.RIGHT*s,BLACK)
	g.box(0,2.41,2.4,1.94,0.076,0.38,BLACK)
	g.box(0,1.122,2.52,1.93,0.174,0.03,YELLOW)
	g.box(0,0.29,2.5,1.95,0.137,0.15,BLACK)
	g.text("GITHURAI   45" if kind==2 else "ROUTE   44",0,2.114,2.55,0.207,accent)
	g.text("NAIROBI" if kind==2 else "KASARANI",0,1.647,2.56,0.307,"ffffff")
	g.box(0,1.418,2.556,1.54,0.026,0.016,accent)
	g.box(0,1.869,2.556,1.54,0.026,0.016,accent)
	g.text("SACCO    •    14 PAX",0,1.115,2.55,0.108,BLACK)
	for s in [-1,1]:
		for j in 4:
			g.box(s*0.981,1.745,-1.69+j*1.111,0.04,0.879,1.038,BLACK)
			g.box(s*1.005,1.751,-1.69+j*1.111,0.02,0.754,0.954,Body.GLASS)
			g.box(s*1.02,1.88,-1.69+j*1.111,0.017,0.029,0.966,"829da5")
		g.box(s*1.015,1.112,0,0.028,0.163,4.859,YELLOW)
		g.box(s*1.016,0.343,0,0.022,0.089,4.857,BLACK)
		for j in 8:
			g.box(s*1.012,0.724,-1.06+j*0.31,0.02,0.607,0.168,accent if j%2 else BLACK,Basis(Vector3.RIGHT,0.626))
		g.text("SUPER METRO" if kind==4 else "254   EXPRESS",s*1.041,1.12,0,0.14,BLACK,s)
		g.box(s*0.799,0.716,2.531,0.23,0.599,0.056,BLACK)
		for j in 3: g.box(s*0.799,0.537+j*0.18,2.57,0.17,0.135,0.051,[RED,"fff0be","ff7b00"][j])
		for j in 3: g.box(s*(0.17+j*0.182),0.864,2.53,0.08,0.244,0.036,accent,Basis(Vector3.BACK,s*0.65))
