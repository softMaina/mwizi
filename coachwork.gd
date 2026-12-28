extends "res://geometry.gd"
# Dimensions in metres. Local +Z points toward the rear bumper.
const INK="10141b"
const SEAM="292d34"
const METAL="aeb9c3"
const CHROME="dee4e6"
const LENS="69081a"
const RUBBER="16181e"
const GLASS=Color(.1,.17,.24,.31)
const CLEAR=Color(.83,.93,1.,.18)
const RED=Color(1.,.052,.01,.18)
const AMBER=Color(1.,.52,.018,.18)
var kind:int
var body_color:Color
var w:float
var length_z:float
var roof:float
var top_rear:float
var back:float
var top_front:float
var rad:float
var axle:float
var belt:float
var top_w:float
var bottom:float
var tall:bool
var wheelbase:float
var lip:float
var cap:float

func configure(model):
	kind=model
	# Half width, half length, roof, end of roof, rear screen base,
	# windscreen top, wheel radius, waist, roof width and ride height.
	var v={
		3:[.923,2.23,1.48,.83,1.718,-.52,.326,.962,.677,.142,1.397],
		5:[.881,2.041,1.532,1.279,1.796,-.634,.31,.974,.699,.154,1.315],
		7:[.964,2.237,1.698,1.569,1.995,-.683,.36,1.029,.761,.201,1.405],
		8:[.948,2.197,1.555,1.013,1.946,-.541,.348,.994,.706,.181,1.376]
	}[kind]
	w=v[0]
	length_z=v[1]
	roof=v[2]
	top_rear=v[3]
	back=v[4]
	top_front=v[5]
	rad=v[6]
	belt=v[7]
	top_w=v[8]
	bottom=v[9]
	wheelbase=v[10]
	axle=rad
	tall=kind==7 or kind==5
	lip=rad+.047
	cap=length_z-.235

# Welded surface patches. Compute smooth normals from the actual panel
# curvature and choose the exterior winding on both sides of the car.
func patch(nx,ny,fn,outward,col):
	var start=vertices.size()
	var pitch=nx+1
	for j in ny+1:
		for i in nx+1:
			vertices.append(fn.call(float(i)/nx,float(j)/ny))
			colors.append(Color(col))
	var reverse=false
	for j in ny+1:
		for i in nx+1:
			var k=start+j*pitch+i
			var a=vertices[k+1 if i<nx else k]-vertices[k-1 if i else k]
			var b=vertices[k+pitch if j<ny else k]-vertices[k-pitch if j else k]
			var n=a.cross(b).normalized()
			if i==0 and j==0: reverse=n.dot(outward)<0.
			normals.append(-n if reverse else n)
			if i==nx or j==ny: continue
			if reverse:
				for d in [0,1,pitch,1,pitch+1,pitch]: indices.append(k+d)
			else:
				for d in [0,pitch,1,1,pitch,pitch+1]: indices.append(k+d)

func edge(path,thickness,col):
	for i in range(1,path.size()):
		rod(path[i-1],path[i],thickness,col)

func fender(z):
	return exp(-pow((absf(z)-wheelbase)/.39,2))
func width_at(z,v):
	var bulge=.024*fender(z)
	return w+bulge-.048*pow(1.-v,3)-.052*pow(v,9)-.024*pow(absf(z)/cap,6)+.012*exp(-pow((v-.86)*22,2))
func sill(z):
	return belt+.034*z/cap-.149*pow(maxf(0.,-z/cap),4)
func side(s,z,v):
	return Vector3(s*width_at(z,v),lerpf(bottom,sill(z),v),z)
func arch_y(z):
	var d=absf(absf(z)-wheelbase)
	if d>lip: return bottom
	return axle+sqrt(maxf(0.,lip*lip-d*d))
func flank(s,window):
	var outward=Vector3.RIGHT*s
	var stations=[-cap]
	for center in [-wheelbase,wheelbase]:
		stations.append(center-lip-.019)
		for k in 15: stations.append(center-lip*cos(k*PI/14))
		stations.append(center+lip+.019)
		if center<0:
			for k in 9: stations.append(-.876+.219*k)
	stations.append(cap)
	stations.sort()
	var contour=[0.,.061,.148,.22,.42,.68,.812,.86,.90,.96,1.]
	patch(stations.size()-1,contour.size()-1,func(u,v):
		var z=stations[roundi(u*(stations.size()-1))]
		var low=(arch_y(z)-bottom)/(sill(z)-bottom)
		return side(s,z,lerpf(low,1.,contour[roundi(v*(contour.size()-1))]))
	,outward,body_color)
	# Flared wheel lips and the dark inner tub leave space for the tyre.
	for center in [-wheelbase,wheelbase]:
		patch(18,3,func(u,v):
			var radius=lip+v*(.046 if kind==7 else .024)
			var z=center-radius*cos(PI*u)
			var y=axle+radius*sin(PI*u)
			return Vector3(s*(width_at(z,(y-bottom)/(sill(z)-bottom))+.012+.009*sin(PI*v)),y,z)
		,outward,INK if kind==7 else body_color)
		patch(18,1,func(u,v):
			var z=center-lip*cos(PI*u)
			var y=axle+lip*sin(PI*u)
			return Vector3(s*(width_at(z,(y-bottom)/(sill(z)-bottom))+.012-v*.226),y,z)
		,Vector3.DOWN,INK)
		rod(outward*(w-.235)+Vector3(0,axle,center),outward*(w-.185)+Vector3(0,axle,center),rad*2,INK)
	var mid=wheelbase-lip-.028
	patch(8,2,func(u,v): return side(s,lerpf(-mid,mid,u),.025+.091*v)+outward*.006,outward,INK)
	patch(8,1,func(u,v): return side(s,lerpf(-mid,mid,u),.096+.014*v)+outward*.009,outward,METAL if tall else body_color)
	for z in [-mid,.025,mid]:
		patch(1,19,func(u,v):
			var t=.12+.88*v
			return side(s,z+.013*u+.034*(1-v)*signf(-z),t)+outward*.011
		,outward,SEAM)
	for z in [-.182,.789]:
		var p=side(s,z,.784)
		oval(p.x,p.y,p.z,.03,.066,.204,SEAM)
		oval(p.x+s*.013,p.y+.008,p.z,.055,.044,.183,CHROME if kind!=8 else body_color)
	# Upper door frames, B pillars and the open rear glass.
	for pane in [[0.,.04,body_color],[.04,.414,GLASS],[.414,.452,INK],[.452,.839,GLASS],[.839,.864,INK],[.864,1.,body_color]]:
		if pane[0]==.452 and s==window: continue
		patch(4,4,func(u,v): return window_point(s,lerpf(pane[0],pane[1],u),v),outward,pane[2])
	for t in [0.,1.]:
		patch(12,1,func(u,v): return window_point(s,u,lerpf(.0,.046,v) if t==0 else .945+.055*v)+outward*.007,outward,INK)
	patch(12,1,func(u,v): return window_point(s,u,.012+.02*v)+outward*.012,outward,METAL)
	var mirror=window_point(s,.221,.124)
	rod(mirror,mirror+Vector3(.165*s,.071,0),.046,INK)
	oval(s*(w+.09),mirror.y+.087,mirror.z,.225,.124,.155,INK)
	oval(s*(w+.09),mirror.y+.112,mirror.z-.008,.226,.097,.144,body_color)
	oval(s*(w+.09),mirror.y+.081,mirror.z+.064,.175,.082,.032,GLASS)

func window_point(s,u,v):
	var low=lerpf(-1.38,back,u)
	var high=lerpf(top_front,top_rear,u)
	var base=side(s,low,1.)
	return base.lerp(Vector3(s*top_w,roof-.047,high),v)+Vector3(s*.022,.012,0)*sin(v*PI)*(1.-pow(2*u-1.,6))

func screen(u,v,end):
	var x=2*u-1
	var low=-1.38 if end<0 else back
	var high=top_front if end<0 else top_rear
	var a=Vector3(x*width_at(low,1.),sill(low)+.048*(1-x*x),low+end*.055*(1-x*x))
	var b=Vector3(x*top_w,roof-.047*x*x,high+end*.045*(1-x*x))
	return a.lerp(b,v)+Vector3(0,.017,end*.025)*sin(v*PI)*(1-x*x)

func cabin(window):
	for s in [-1,1]:
		flank(s,window)
		var outward=Vector3(0,.42,s)
		for strip in [[0.,.07,body_color],[.07,.098,INK],[.098,.902,GLASS],[.902,.93,INK],[.93,1.,body_color]]:
			patch(10 if strip[0]==.098 else 2,5,func(u,v): return screen(lerpf(strip[0],strip[1],u),v,s),outward,strip[2])
		for t in [0.,.953]:
			patch(12,1,func(u,v): return screen(u,t+v*.047,s)+outward*.007,outward,INK)
		if s==1:
			for j in 6:
				patch(6,1,func(u,v): return screen(.112+.776*u,.155+j*.12+v*.006,s)+outward*.005,outward,"465864")
		else:
			for k in [-1,1]:
				rod(screen(.48+k*.38,.088,s),screen(.47+k*.02,.094,s),.019,INK)
	patch(12,5,func(u,v): return screen(u,1.,-1).lerp(screen(u,1.,1),v)+Vector3.UP*.029*sin(PI*v),Vector3.UP,body_color)
	if kind==7:
		for s in [-1,1]:
			box(s*.626,roof+.036,.444,.064,.052,1.935,INK)
			box(s*.626,roof+.064,.444,.049,.019,1.83,METAL)
			for z in [-.375,1.25]: box(s*.626,roof+.006,z,.083,.089,.214,INK)
	elif kind==8:
		patch(10,5,func(u,v):
			var a=.066+.868*u
			var k=.052+.746*v
			return screen(a,1.,-1).lerp(screen(a,1.,1),k)+Vector3.UP*(.009+.029*sin(PI*k))
		,Vector3.UP,GLASS)
	if tall:
		box(0,roof-.028,top_rear+.082,top_w*2.04,.064,.231,body_color)
		box(0,roof-.063,top_rear+.11,top_w*1.96,.027,.193,INK)
		rod(screen(.485,.084,1)+Vector3.BACK*.05,screen(.831,.209,1)+Vector3.BACK*.042,.031,INK)
	oval(0,roof+.023,top_rear-.24,.077,.124,.179,body_color)
	# Dark dashboard and seats seen through the open window.
	box(0,.967,-.968,1.57,.126,.548,INK)
	for s in [-1,1]:
		box(s*.428,1.06,-.043,.528,.37,.125,SEAM)
		oval(.422*s,1.288,-.028,.312,.231,.163,INK)
	box(0,.868,0,1.57,.063,2.28,INK)

# The bumper, trunk lid, lamp housings and trim use one curved coordinate
# system so parts stay flush on the different body styles.
func end_pt(end,x,v,push=0.):
	var z=cap*end
	var r=absf(x)
	var bow=1.-pow(r,5.0)
	var flare=.03*sin(v*PI)-.052*pow(v,6)-.062*pow(1.-v,6)
	return Vector3(x*width_at(z,v),lerpf(bottom,sill(z),v)+.037*(1.-r*r)*v,end*(cap+(.235+flare)*bow+push))

func stripe(target,end,a,b,h1,h2,height,col,depth=.012):
	var out=Vector3.BACK*end
	target.patch(26 if absf(b-a)>1. else 10,2,func(u,v): return end_pt(end,lerpf(a,b,u),lerpf(h1,h2,u)+height*v,depth),out,col)

func endcap(end):
	var normal=Vector3.BACK*end
	patch(28,10,func(u,v): return end_pt(end,u*2.-1.,v),normal,body_color)
	patch(24,6,func(u,v):
		var p=screen(u,0.,end)
		var q=end_pt(end,u*2.-1.,1.)
		var hood=p.lerp(q,v)
		hood.y+=sin(PI*v)*(.045 if end<0 else .019)
		var z=lerpf(-1.38 if end<0 else back,cap*end,v)
		var side_edge=side(1,z,1.)
		hood.x+=pow(absf(u*2-1),4)*signf(u-.5)*(side_edge.x-lerpf(screen(1.,0.,end).x,end_pt(end,1.,1.).x,v))
		hood.y+=pow(absf(u*2-1),4)*(side_edge.y-lerpf(screen(1.,0.,end).y,end_pt(end,1.,1.).y,v)-sin(PI*v)*(.045 if end<0 else .019))
		return hood
	,Vector3.UP,body_color)
	stripe(self,end,-.992,.992,.005,.005,.125,INK,.024)
	stripe(self,end,-.92,.92,.143,.143,.022,SEAM,.024)
	stripe(self,end,-.92,.92,.421,.421,.012,SEAM,.022)
	for s in [-1,1]:
		patch(1,7,func(u,v): return end_pt(end,s*(.69+.041*v+.009*u),.444+.537*v,.014),normal,SEAM)
	if end<0:
		for side_sign in [-1,1]:
			patch(1,5,func(u,v):
				var ratio=side_sign*(.835-.148*v+.01*u)
				var a=screen(.5+.5*ratio,0.,-1)
				var b=end_pt(-1,ratio,1.)
				return a.lerp(b,v)+Vector3.UP*(.007+.045*sin(PI*v))
			,Vector3.UP,SEAM)
		stripe(self,-1,-.568,.568,.477,.477,.316,INK,.023)
		for j in 4:
			stripe(self,-1,-.533,.533,.515+j*.069,.515+j*.069,.015,METAL if kind==7 else "4b5663",.03)
		stripe(self,-1,-.58,.58,.166,.166,.218,INK,.017)
		for s in [-1,1]:
			stripe(self,-1,s*.52,s*.98,.544,.658,.235,INK,.026)
			stripe(self,-1,s*.55,s*.951,.605,.728,.138,"75899b",.035)
			stripe(self,-1,s*.55,s*.958,.755,.868,.039,CLEAR,.046)
			stripe(self,-1,s*.675,s*.918,.186,.225,.183,INK,.019)
			stripe(self,-1,s*.699,s*.888,.217,.253,.032,CLEAR,.034)
			for k in 2:
				var p=end_pt(-1,s*(.635+k*.14),.704+k*.046,.044)
				oval(p.x,p.y,p.z,.124,.109,.043,INK)
				oval(p.x,p.y,p.z-.017,.089,.079,.034,CLEAR)
	else:
		stripe(self,1,-.76,.76,.14,.14,.16,INK,.022)
		stripe(self,1,-.53,.53,.139,.139,.034,METAL if kind==7 else "424854",.025)
		if kind==8 or kind==7:
			stripe(self,1,-.403,.403,.735,.735,.111,INK,.022)
			stripe(self,1,-.396,.396,.789,.789,.022,"bc0c22",.032)
		elif kind==3:
			stripe(self,1,-.384,.384,.73,.73,.027,CHROME,.029)
		for s in [-1,1]:
			stripe(self,1,s*.691,s*.931,.284,.334,.062,INK,.018)
			stripe(self,1,s*.709,s*.91,.302,.352,.031,"d3212c",.027)
			if kind!=5:
				var p=end_pt(1,s*.67,.143,.019)
				rod(p,p+Vector3.BACK*.073,.105,METAL)
				rod(p,p+Vector3.BACK*.081,.082,INK)
			var h=.677 if kind==3 else .72
			var inner=.612 if kind==5 else .366
			stripe(self,1,s*inner,s*.992,h-.031,h+.053,.198,INK,.022)
			stripe(self,1,s*(inner+.012),s*.984,h-.017,h+.069,.171,LENS,.03)
			stripe(self,1,s*(inner+.023),s*.978,h+.097,h+.168,.036,"f43427",.038)
			stripe(self,1,s*(inner+.025),s*(inner+.16),h+.004,h+.022,.044,"e1d7ce",.04)
			if kind==5:
				stripe(self,1,s*.809,s*.976,.48,.577,.242,LENS,.025)
			if kind==7:
				stripe(self,1,s*.682,s*.809,.482,.49,.305,INK,.024)
				stripe(self,1,s*.696,s*.802,.495,.509,.292,LENS,.029)
			patch(4,2,func(u,v):
				var z=cap-.327*u
				return side(s,z,.775+.11*u+(.155-.079*u)*v)+Vector3.RIGHT*s*.009
			,Vector3.RIGHT*s,LENS)
		if kind==3 or kind==8:
			stripe(self,1,-.82,.82,.973,.973,.041,INK if kind==8 else body_color,.036)
	# Plate recess, frame and badge.
	var p=end_pt(end,0,.548,.038)
	box(0,p.y,p.z,.613,.196,.046,SEAM)
	box(0,p.y,p.z+end*.022,.547,.163,.016,INK)
	box(0,p.y,p.z+end*.034,.516,.133,.011,"ffbf15" if end>0 else "f5f4ed")
	var badge=end_pt(end,0,.785,.05)
	oval(0,badge.y,badge.z,.134,.085,.034,CHROME)
	oval(0,badge.y,badge.z+end*.015,.107,.062,.021,INK)
	for s in [-1,1]:
		box(s*.018,badge.y,badge.z+end*.029,.046,.013,.008,CHROME,Basis(Vector3.BACK,.57*s))
	if end<0:
		text({3:"KDA 812R",5:"KDL 027V",7:"KDH 608T",8:"KCY 342P"}[kind],0,p.y,p.z-.043,.099,"090c0f",2)
	if end>0:
		text({3:"KDA 812R",5:"KDL 027V",7:"KDH 608T",8:"KCY 342P"}[kind],0,p.y,p.z+.043,.099,"090c0f")
		var trim=end_pt(1,-.53,.576,.018)
		box(trim.x,trim.y,trim.z,.098,.023,.016,METAL)
		for i in 3: box(.442+i*.036,trim.y,trim.z,.025,.023,.019,METAL)

func brake_lights(g):
	for s in [-1,1]:
		if kind==3:
			stripe(g,1,.392*s,.971*s,.763,.834,.062,RED,.055)
			stripe(g,1,.674*s,.965*s,.694,.745,.029,RED,.05)
		elif kind==5:
			stripe(g,1,.808*s,.967*s,.49,.59,.291,RED,.052)
			stripe(g,1,.633*s,.978*s,.807,.886,.052,RED,.053)
		elif kind==7:
			stripe(g,1,.692*s,.783*s,.499,.502,.301,RED,.054)
			stripe(g,1,.394*s,.97*s,.804,.885,.057,RED,.055)
		else:
			stripe(g,1,.41*s,.971*s,.806,.874,.049,RED,.055)
			for j in 3: stripe(g,1,(.631+j*.097)*s,(.71+j*.097)*s,.733,.764,.049,RED,.056)
	var p=screen(.5,.939 if tall else .049,1)
	g.box(0,p.y,p.z+.032,.376,.034,.029,RED)

func indicator(g,s):
	stripe(g,1,.564*s,.964*s,.705,.774,.085,AMBER,.077)
	var mirror=window_point(s,.221,.124)
	g.box(s*(w+.094),mirror.y+.081,mirror.z+.077,.151,.026,.013,AMBER)
	g.box(s*(w-.02),belt-.074,cap-.12,.052,.059,.219,AMBER)

func build(model,tint,window):
	configure(model)
	body_color=Color(tint)
	body_color.a=.61
	cabin(window)
	endcap(1)
	endcap(-1)
	box(0,bottom+.031,0,1.45,.084,cap*2,INK)

func wheel(s,r,model,bus):
	var alloy=r*(.623 if bus else (.738 if model in [3,8] else .669))
	var outer=.054 if bus else .098
	var axis=Vector3.RIGHT*s
	# Rounded sidewalls, inset disc, cut alloy spokes and lug nuts.
	var rings=[[-.114,alloy],[-.11,r*.947],[-.082,r],[outer-.034,r],[outer-.007,r*.969],[outer+.004,r*.89],[outer,alloy]]
	patch(24,rings.size()-1,func(u,v):
		var row=rings[roundi(v*(rings.size()-1))]
		return Vector3(s*row[0],cos(u*TAU)*row[1],sin(u*TAU)*row[1])
	,-axis,RUBBER)
	rod(axis*(outer-.069),axis*(outer-.061),alloy*2.,INK)
	rod(axis*(outer-.06),axis*(outer-.053),alloy*1.66,"555963")
	for i in 2:
		var rr=alloy*(1. if i==0 else .903)
		patch(24,1,func(u,v):
			var radius=rr-v*.012
			return Vector3(s*(outer-.009+i*.006+v*.004),cos(TAU*u)*radius,sin(TAU*u)*radius)
		,axis,CHROME if i==0 else "4c545d")
	var spokes=6 if bus or model==7 else 5
	for j in spokes:
		var angle=j*TAU/spokes
		var mid=Vector3(s*(outer-.018),cos(angle)*alloy*.57,sin(angle)*alloy*.57)
		box(mid.x,mid.y,mid.z,.034,alloy*.8,.062,"474d59",Basis(Vector3.RIGHT,angle))
		for side_sign in [-1,1]:
			var t=angle+side_sign*.128
			box(s*(outer-.003),cos(t)*alloy*.595,sin(t)*alloy*.595,.018,alloy*.774,.021 if model!=7 else .033,METAL,Basis(Vector3.RIGHT,t+side_sign*.127))
	rod(axis*(outer-.041),axis*(outer+.007),alloy*.621,METAL)
	rod(axis*(outer+.006),axis*(outer+.012),alloy*.324,INK)
	for j in 5:
		box(s*(outer+.009),cos(TAU*j/5)*.052,sin(TAU*j/5)*.052,.012,.015,.015,"454953")
