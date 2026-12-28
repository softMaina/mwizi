extends Node3D
const Tailor=preload("res://runner_mesh.gd")
const STRIDE=4.10
const UPPER=.454
const LOWER=.45
var style=0
func tailor(node):
	var part=Tailor.new(node)
	part.style=style
	return part
var body=Node3D.new()
var pelvis=Node3D.new()
var head=Node3D.new()
var handset=Node3D.new()
var limbs=[]
var shadows=[]
# The ankle path is in metres relative to the pelvis. Over the stance
# interval its forward speed exactly cancels road motion.
const KEYS=[
	[.18,.458,.19,-.54],[.25,.616,.39,-1.03],
	[.35,.56,.608,-1.64],[.45,.352,.685,-1.82],
	[.56,.06,.566,-1.48],[.68,-.262,.432,-.81],
	[.79,-.467,.31,-.235],[.865,-.51,.213,.12],
	[.93,-.474,.137,.10],[1.,-.28,.095,0.0],[1.1,.13,.095,0.0]
]

func _ready():
	add_child(body)
	add_child(pelvis)
	add_child(head)
	tailor(body).jersey()
	tailor(pelvis).hip()
	tailor(head).head()
	for s in [-1,1]:
		var parts=[]
		for section in ["thigh","shin","shoe","sleeve","forearm","fist"]:
			var n=Node3D.new()
			n.name=section+("_L" if s==-1 else "_R")
			add_child(n)
			tailor(n).call(section,s)
			parts.append(n)
		limbs.append(parts)
		var shade=MeshInstance3D.new()
		shade.mesh=PlaneMesh.new()
		shade.mesh.size=Vector2(.32,.49)
		var mat=ShaderMaterial.new()
		mat.shader=load("res://contact.gdshader")
		shade.material_override=mat
		shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shade)
		shadows.append(shade)
	add_child(handset)
	var g=Tailor.new(handset)
	g.box(0,0,0,.112,.206,.024,"121625")
	g.box(0,0,.015,.099,.18,.007,"49ffda")
	g.finish()

func ankle_path(p):
	if p<.18:
		var push=smoothstep(.104,.186,p)
		return Vector3(-.28+STRIDE*p,.095+.095*push,-.54*push)
	for i in range(1,KEYS.size()-1):
		var a=KEYS[i-1]
		var b=KEYS[i]
		var c=KEYS[i+1]
		if p>b[0]: continue
		var d=KEYS[max(0,i-2)]
		var v=Vector3.ZERO
		for j in 3:
			v[j]=cubic_interpolate_in_time(a[j+1],b[j+1],d[j+1],c[j+1],(p-a[0])/(b[0]-a[0]),b[0]-a[0],d[0]-a[0],c[0]-a[0])
		v.y=maxf(.095,v.y)
		return v
	return Vector3(-.28,.095,0)

func joint(a,b,pole,upper,lower):
	var axis=(b-a).normalized()
	var d=clampf(a.distance_to(b),.05,upper+lower-.00001)
	var along=(upper*upper-lower*lower+d*d)/(2*d)
	var bend=(pole-axis*axis.dot(pole)).normalized()
	return a+axis*along+bend*sqrt(maxf(0,upper*upper-along*along))

func fit(obj,a,b,unit,side_axis):
	var y=(a-b).normalized()
	var z=side_axis.cross(y).normalized()
	var x=y.cross(z)
	obj.transform=Transform3D(Basis(x,y*(a.distance_to(b)/unit),z),a)

func animate(game,reach):
	var idle=game.state==game.MENU
	var phase=fposmod(game.distance/STRIDE,1.0)
	var t=TAU*phase
	var breath=sin(game.clock*2.75)
	var bank=game.bank
	var flight=sin(PI*game.jump/.76)
	var tuck=smoothstep(.0,.74,flight)
	var grab=reach
	if game.reach>0:
		grab=game.hand_side*smoothstep(.0,.39,game.reach)
	var step_swing=cos(t+.41)*(1.-tuck)
	var lift=.909-.052*cos(2*t-.97)
	var tilt=-.287+.024*style-.029*cos(2*t-.46)
	var twist=.225*step_swing-.28*tuck
	var sway=-.037*cos(t-.46)
	if idle:
		lift=.944+.004*breath
		sway=-.033
		twist=.105
		tilt=-.061+.015*breath
		step_swing=0.
	var crouch=maxf(game.landing,1.0-smoothstep(0.,.098,game.jump)) if game.jump>0 else game.landing
	lift+=.036*tuck-.12*crouch
	position=Vector3(game.road_x*3.5,game.elevation(),0)
	var root=Vector3(sway+.067*bank,lift,0)
	pelvis.position=root
	pelvis.rotation=Vector3(.02,-.16*step_swing,-.055*step_swing)
	body.position=root
	body.rotation=Vector3(tilt-.10*tuck-.21*crouch,twist-.21*bank-.21*grab,.063*sin(t)-.29*bank-.12*grab)
	head.position=body.transform*Vector3(0,.738,-.054)
	head.rotation=Vector3(-.044+tilt*.18,.24*twist-.19*bank-.46*grab,-.14*bank+.019*sin(t))
	handset.visible=game.reach>0
	for i in 2:
		var s=2*i-1
		var parts=limbs[i]
		var p=fposmod(phase+.5*i,1.0)
		var track=ankle_path(p)
		var hip=pelvis.transform*Vector3(.102*s,0,0)
		var ankle=Vector3(s*(.072+.066*sin(PI*p))-.05*bank,track.y,track.x)
		var pitch=track.z
		if idle:
			ankle=Vector3(s*.175,.095,s*.113)
			pitch=0
		if tuck>0:
			ankle=ankle.lerp(Vector3(s*.167,.565 if s<0 else .446,.474 if s<0 else -.32),tuck)
			pitch=lerpf(pitch,-1.23 if s<0 else -.36,tuck)
		# Roll over the ball of the foot and keep the tread above asphalt.
		var tread=.095*cos(pitch)
		ankle.y=maxf(ankle.y,tread+maxf(-.201*sin(pitch),.081*sin(pitch)))
		# Respect the leg's reach on the final downswing and in sharp turns.
		# Shorten the step horizontally rather than stretching the calf.
		var dy=hip.y-ankle.y
		var dx=hip.x-ankle.x
		var extent=sqrt(maxf(.001,pow(UPPER+LOWER-.004,2)-dy*dy-dx*dx))
		ankle.z=clampf(ankle.z,hip.z-extent,hip.z+extent)
		var knee=joint(hip,ankle,Vector3(.104*s+.13*bank,0,-1),UPPER,LOWER)
		fit(parts[0],hip,knee,UPPER,Vector3.RIGHT)
		fit(parts[1],knee,ankle,LOWER,Vector3.RIGHT)
		parts[2].position=ankle
		parts[2].rotation=Vector3(pitch,-s*(.15 if idle else .045)-.18*bank,0.)
		shadows[i].global_position=Vector3(position.x+ankle.x,.035,ankle.z-.053)
		shadows[i].material_override.set_shader_parameter("density",.72*clampf(1.2-2.7*(ankle.y+position.y),0,1))
		var shoulder=body.transform*Vector3(.236*s,.462,0)
		# Front leg and opposite arm drive together. Opening the elbow
		# behind the torso lets the wrist clear the hip on recovery.
		var pump=cos(TAU*p+.62+style*.068)*(1.-style*.047)
		var upper_angle=lerpf(.117-1.04*pump,1.12 if s<0 else -1.0,tuck)
		var lower_angle=upper_angle+lerpf(1.392+.16*pump,1.46 if s<0 else .73,tuck)
		var elbow=shoulder+Vector3(s*(.078+.07*tuck),-(.309-.023*tuck)*cos(upper_angle),-(.309-.023*tuck)*sin(upper_angle))
		var wrist=elbow+Vector3(s*(-.052+.088*tuck),-.284*cos(lower_angle),-.284*sin(lower_angle))
		if idle:
			elbow=shoulder+Vector3(.061*s,-.30,.052)
			wrist=elbow+Vector3(-.028*s,-.266,-.11)
		if grab*s>0:
			wrist=wrist.lerp(Vector3(.573*s,1.29+.04*sin(style*2.),-.203+.041*style),abs(grab))
			var pole=(elbow-shoulder).normalized().lerp(Vector3(.31*s,-.92,.46),abs(grab))
			elbow=joint(shoulder,wrist,pole,.32,.289)
		var arm_axis=Vector3.RIGHT
		if absf((elbow-shoulder).normalized().x)>.94: arm_axis=Vector3.BACK
		fit(parts[3],shoulder,elbow,.32,arm_axis)
		fit(parts[4],elbow,wrist,.29,Vector3.RIGHT)
		parts[5].position=wrist
		parts[5].basis=parts[4].basis.orthonormalized()
		if game.hand_side==s:
			handset.position=wrist+parts[5].basis*Vector3(0,-.079,0)+Vector3(0,.059,0)
			handset.rotation=Vector3(-.13,-.36*s,.17*s)
