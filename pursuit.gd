extends Node3D
const Geo=preload("res://geometry.gd")
var bikes=[]
var patrol
var boda
var lights=[]
func beacon(parent,y):
	var lamp=OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position=Vector3(0,y,0)
	lamp.omni_range=4
	lights.append(lamp)
	for side in [-1,1]:
		var g=Geo.new(parent)
		g.box(side*.135,y,0,.26,.11,.18,"ff2036" if side<0 else "298dff")
		g.bake()
func motorcycle(police):
	var n=Node3D.new()
	add_child(n)
	var g=Geo.new(n)
	var paint="e7edf3" if police else "e83622"
	var coat="122342" if police else "d6ee21"
	for z in [-.63,.63]:
		for part in [[.15,.59,"12151b"],[.155,.42,"a4acb4"],[.16,.34,"343941"],[.18,.14,"999aa4"]]:
			g.rod(Vector3(-part[0]/2,.30,z),Vector3(part[0]/2,.30,z),part[1],part[2])
		for s in [-1,1]: g.rod(Vector3(.097*s,.30,z),Vector3(.11*s,.85,z*.55),.05,"939baa")
	g.box(0,.45,0,.36,.37,.49,"252d3a")
	g.oval(0,.69,-.22,.52,.46,.68,paint)
	g.box(0,.75,.29,.39,.15,.7,"151922")
	g.box(0,.72,.622,.22,.09,.05,"ff2020")
	g.oval(0,.87,-.56,.42,.31,.18,"fff2bb")
	g.oval(0,1.05,.09,.52,.71,.4,coat)
	for s in [-1,1]:
		g.rod(Vector3(s*.20,.79,.13),Vector3(s*.27,.64,-.15),.18,"263248")
		g.rod(Vector3(s*.27,.64,-.15),Vector3(s*.27,.32,.04),.14,"162030")
		g.rod(Vector3(.21*s,1.25,.05),Vector3(.34*s,1.,-.42),.13,coat)
		if police: g.box(.292*s,.69,.42,.2,.35,.48,paint)
	g.oval(0,1.51,-.02,.405,.42,.42,paint)
	g.oval(0,1.54,-.021,.418,.071,.432,coat)
	g.oval(0,1.51,-.021,.416,.024,.43,"ebe626")
	g.oval(0,1.52,-.113,.409,.22,.35,"151823")
	g.box(0,1.16,.267,.42,.106,.04,"d6ee21" if police else "ed7624")
	if police:
		g.text("POLICE",0,1.16,.291,.088,"132650")
		g.box(0,.93,.55,.48,.26,.36,paint)
		g.box(0,1.01,.55,.49,.037,.37,coat)
		g.box(0,.92,.738,.37,.06,.014,"c82426")
		g.box(0,.59,.764,.25,.11,.022,"ffbc09")
		for s in [-1,1]:
			g.box(.292*s,.73,.42,.207,.074,.49,coat)
			g.rod(Vector3(.296*s,.41,.14),Vector3(.296*s,.44,.73),.11,"444858")
		beacon(n,1.13)
		n.get_child(-1).position.z=.55
		n.get_child(-2).position.z=.55
	g.bake()
	return n
func setup(fleet):
	for i in 2: bikes.append(motorcycle(true))
	boda=motorcycle(false)
	patrol=fleet.make(7)
	add_child(patrol)
	var g=Geo.new(patrol)
	g.box(0,1.85,0,1.15,.085,.27,"192a44")
	for s in [-1,1]:
		g.box(s*1.01,1,0,.05,.32,3.3,"142d6a")
		g.text("POLICE",s*1.05,1,0,.28,"ffffff",s)
	g.bake()
	beacon(patrol,1.97)
func sync(game):
	var t=game.flow_time
	for i in 2:
		var bike=bikes[i]
		bike.visible=game.heat>=3+2*i
		if bike.visible:
			var side=1 if i else -1
			bike.position=Vector3(game.road_x*3.5+side*(.49+.068*sin(4*t)),0,2.16-game.pressure*.92+i*.13)
			bike.rotation.z=-game.bank*.27+.05*sin(t*4)

	for i in lights.size():
		lights[i].light_color=Color("ff123a" if fposmod(t*3+i*.5,1)<.5 else "1c73ff")
		lights[i].light_energy=2.45
	boda.position=Vector3(-7.34+sin(t*2)*.42,0,fposmod(game.distance*.5+24,52)-46)
	boda.rotation.z=.14*cos(t*2)
