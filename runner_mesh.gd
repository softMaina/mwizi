extends "res://geometry.gd"
# Profile rows: height, half width, half depth, optional depth and side offsets.
# A rounded rectangular section keeps fabric panels and shoe uppers broad.
const SKIN="74402f"
const PALM="94543b"
const RED="bf1221"
const RUBY="6d0b1e"
const IVORY="fff5de"
const FLEECE="171e2b"
const PANEL="273143"
const INK="090d16"
const TRIM="ffbb32"
const GREEN="00845a"
func signed_pow(v,p):
	return signf(v)*pow(absf(v),p)
func loft(profile,col,shape=1.0,crease=0.0,count=24):
	var offset=vertices.size()
	for j in profile.size():
		var a=profile[j]
		for i in count:
			var u=i*TAU/count
			var fold=crease*(cos(7*u+3*a[0])+0.54*sin(12*u-8*a[0]))
			var v=Vector3((a[1]+fold)*signed_pow(sin(u),shape),a[0],(a[2]+fold)*signed_pow(cos(u),shape))
			if a.size()>3: v.z+=a[3]
			if a.size()>4: v.x+=a[4]
			vertices.append(v)
			colors.append(Color(col))
	for j in profile.size():
		var base=offset+j*count
		for i in count:
			var k=base+i
			var right=base+(i+1)%count
			var tangent=vertices[right]-vertices[base+posmod(i-1,count)]
			var vertical=vertices[k+count if j<profile.size()-1 else k]-vertices[k-count if j>0 else k]
			normals.append(tangent.cross(vertical).normalized())
			if j>0:
				for idx in [k-count,k,right,right,right-count,k-count]: indices.append(idx)
	# Cap both ends with their own normals, including the visible outsole.
	for end in [0,1]:
		var first=offset+end*(profile.size()-1)*count
		var cap=vertices.size()
		for i in count:
			vertices.append(vertices[first+i])
			normals.append(Vector3.UP if end else Vector3.DOWN)
			colors.append(Color(col))
		for i in range(1,count-1):
			indices.append(cap)
			indices.append(cap+i+end)
			indices.append(cap+i+1-end)
func seam(points,width,col):
	for i in range(1,points.size()):
		rod(points[i-1],points[i],width,col)
var style=0
func finish():
	if style:
		var fresh=[[],["067f96","113654","fa9432","935342","143653"],["202039","591d70","b2ff42","552e29","372047"],["ec9c0b","b03010","fff7c6","683427","075241"]][style]
		for i in colors.size():
			var k=[Color(RED),Color(RUBY),Color(IVORY),Color(SKIN),Color(PANEL)].find(colors[i])
			if k>=0: colors[i]=Color(fresh[k])
	var m=bake()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=0.83
	mat.metallic_specular=0.24
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.material_override=mat

func jersey():
	loft([[-.023,.158,.108],[-.015,.183,.123],[-.009,.191,.132],[.032,.199,.138],[.051,.212,.15],[.072,.205,.144],[.087,.193,.133],[.119,.203,.144],[.15,.19,.138],[.238,.189,.139],[.332,.217,.15],[.415,.245,.154],[.473,.256,.148],[.506,.255,.125],[.542,.199,.109],[.565,.107,.085],[.572,.079,.07]],RED,.77,.0035,40)
	loft([[-.036,.199,.144],[-.022,.205,.151],[.005,.209,.156]],INK,.8)
	loft([[.545,.129,.116],[.559,.125,.111],[.58,.092,.096],[.59,.088,.091]],INK)
	loft([[.56,.126,.114],[.569,.113,.108]],IVORY)
	loft([[.549,.084,.08],[.63,.076,.072],[.69,.088,.079]],SKIN)
	for s in [-1,1]:
		# Panel piping and angled shoulder tape.
		seam([Vector3(s*.089,.561,.068),Vector3(s*.155,.54,.084),Vector3(s*.218,.511,.082),Vector3(s*.25,.479,.056)],.021,INK)
		seam([Vector3(s*.091,.564,.077),Vector3(s*.158,.541,.092),Vector3(s*.226,.512,.087)],.009,IVORY)
		seam([Vector3(s*.207,.383,.088),Vector3(s*.178,.285,.078),Vector3(s*.167,.166,.081),Vector3(s*.181,.095,.074)],.012,RUBY)
		# Contrasting gussets and inset stitch line.
		seam([Vector3(s*.217,.372,.049),Vector3(s*.185,.28,.057),Vector3(s*.18,.164,.048),Vector3(s*.19,.094,.048)],.035,RUBY)
		seam([Vector3(s*.195,.373,.11),Vector3(s*.172,.28,.093),Vector3(s*.162,.176,.092),Vector3(s*.181,.085,.091)],.007,"ed5637")
	# Curved jersey print. Geometry follows the back instead of floating text.
	var digits=[["111","001","111","100","111"],["111","100","111","001","111"],["101","101","111","001","001"]]
	for n in (3 if style in [0,3] else 0):
		for j in 5:
			for k in 3:
				if digits[n][j][k]=="0": continue
				var x=(n-1)*.093+(k-1)*.024
				var y=.385-j*.031
				var z=.155-.79*x*x-.055*(.38-y)
				box(x,y-.005,z,.029,.036,.006,RUBY,Basis(Vector3.UP,1.75*x))
				box(x,y,z+.004,.0248,.0318,.005,IVORY,Basis(Vector3.UP,1.75*x))
	if style==1:
		oval(0,.447,.156,.412,.33,.22,RED)
		oval(0,.536,.19,.271,.16,.133,RUBY)
	if style==2:
		for s in [-1,1]: seam([Vector3(.206*s,.479,.111),Vector3(0,.302,.168)],.033,IVORY)
	if style>0:
		seam([Vector3(-.17,.516,.111),Vector3(0,.258,.176),Vector3(.157,.064,.134)],.039,INK)
	var word=text(["NAIROBI","","254","KENYA"][style],0,.455,.159,.051,IVORY)
	word.outline_size=6
	word.outline_modulate=Color(RUBY)
	for j in 3: box(0,.214-j*.011,.146,.116,.009,.006,[INK,RED,GREEN][j])
	# Hip pack with a zipper and brass pulls.
	loft([[.004,.211,.159],[.079,.216,.158]],INK,.72)
	box(.013,.042,.168,.258,.093,.075,INK,Basis(Vector3.BACK,-.065))
	box(.013,.037,.206,.249,.078,.024,PANEL,Basis(Vector3.BACK,-.065))
	box(.012,.052,.226,.23,.006,.006,"697589",Basis(Vector3.BACK,-.065))
	box(.086,.031,.231,.011,.038,.006,TRIM,Basis(Vector3.BACK,-.19))
	box(-.055,.022,.227,.055,.014,.005,INK)
	box(-.055,.022,.231,.039,.005,.004,IVORY)
	finish()

func head():
	loft([[-.136,.044,.061,-.039],[-.11,.085,.101,-.024],[-.062,.107,.123,-.012],[.002,.122,.134],[.082,.114,.129],[.126,.083,.091],[.15,.022,.026]],SKIN,.89)
	oval(0,-.035,-.141,.042,.043,.046,PALM)
	box(0,-.077,-.127,.065,.009,.01,"381913")
	for s in [-1,1]:
		oval(.117*s,-.023,.006,.041,.073,.051,PALM)
		oval(.127*s,-.025,.025,.019,.043,.025,SKIN)
		oval(.127*s,-.055,.018,.021,.022,.021,TRIM)
		oval(.052*s,-.004,-.124,.043,.019,.012,INK)
		box(.054*s,.021,-.129,.057,.01,.014,INK,Basis(Vector3.BACK,.11*s))
	# Close-cut sides, a shaped hairline, and short two-strand twists.
	loft([[-.068,.072,.052,.059],[-.046,.098,.072,.056],[.017,.123,.114,.027],[.082,.124,.137,.006],[.126,.103,.113],[.15,.064,.071]],"312023")
	loft([[.007,.124,.136,.011],[.046,.132,.147,.003],[.102,.13,.136],[.15,.101,.105],[.172,.053,.058]],"100f16")
	var random=RandomNumberGenerator.new()
	random.seed=254
	if style==3:
		oval(0,.14,0,.319,.152,.324,GREEN)
		oval(0,.107,.137,.265,.028,.214,GREEN)
	for band in (0 if style>=2 else 3):
		var count=[21,15,8][band]
		for i in count:
			var phi=i*TAU/count+band*.29
			var direction=Vector3(sin(phi),0,cos(phi))
			var a=direction*(.097-.038*band)+Vector3.UP*(.088+.028*band)
			var b=a+direction*.041+Vector3.UP*random.randf_range(.04,.066)
			var tip=b+direction*random.randf_range(.014,.042)+Vector3.UP*random.randf_range(-.036,.027)
			var color=["15121a","211920","110e15","2b1f20"][i%4]
			if style==1 and band==0 and direction.z>-.43:
				tip=b+direction*.051+Vector3(0,-.28+.037*cos(i*3),.037)
				rod(b.lerp(tip,.74),b.lerp(tip,.83),.042,TRIM)
			rod(a,b,.042,color)
			oval(b.x,b.y,b.z,.047,.048,.048,color)
			rod(b,tip,.034,color)
			oval(tip.x,tip.y,tip.z,.034,.036,.034,color)
			if band==0 and i in [2,3,17]: rod(b.lerp(tip,.45),b.lerp(tip,.78),.037,"d99332")
	finish()

func hip():
	loft([[-.14,.106,.095,.017],[-.095,.18,.149,.016],[-.028,.205,.166,.017],[.049,.195,.142],[.09,.167,.113]],FLEECE,.83)
	finish()
func thigh(s):
	loft([[-.498,.037,.044],[-.47,.071,.075],[-.422,.08,.086],[-.385,.087,.093],[-.371,.083,.089],[-.309,.092,.106],[-.23,.105,.115],[-.114,.114,.134],[-.031,.111,.126],[.032,.093,.095],[.065,.05,.053]],FLEECE,.88,.002)
	# Raised cargo pocket, contrast seam, woven tab.
	box(s*.096,-.224,.019,.046,.158,.162,PANEL)
	box(s*.119,-.173,.015,.019,.056,.178,"303d53")
	box(s*.103,-.203,.103,.036,.031,.005,TRIM)
	seam([Vector3(s*.076,-.085,.1),Vector3(s*.073,-.192,.089),Vector3(s*.067,-.32,.073),Vector3(s*.068,-.397,.053)],.007,"526075")
	finish()
func shin(s):
	loft([[-.41,.053,.056],[-.363,.061,.061],[-.344,.067,.068],[-.324,.059,.067],[-.302,.068,.074],[-.255,.071,.084,.01],[-.16,.084,.094,.017],[-.095,.08,.089,.012],[-.025,.075,.076],[.031,.072,.072],[.063,.047,.047]],FLEECE,.9,.002)
	loft([[-.4,.057,.056],[-.355,.066,.067]],INK)
	loft([[-.452,.054,.054],[-.394,.056,.053]],IVORY)
	loft([[-.426,.055,.055],[-.414,.056,.056]],RED)
	seam([Vector3(s*.067,-.054,.049),Vector3(s*.068,-.145,.07),Vector3(s*.05,-.295,.049)],.007,"47556d")
	finish()
func shoe(s):
	# Moulded outsole and mesh upper, heel counter and individual treads.
	loft([[-.087,.07,.148,-.069],[-.08,.082,.162,-.069],[-.068,.083,.164,-.069]],INK,.59)
	loft([[-.07,.082,.164,-.069],[-.042,.084,.165,-.069],[-.031,.079,.16,-.069]],IVORY,.58)
	loft([[-.032,.078,.16,-.07],[-.006,.079,.159,-.07],[.018,.073,.137,-.054],[.06,.068,.102,-.025],[.086,.066,.081,-.006]],IVORY,.7)
	loft([[-.038,.08,.09,.002],[.009,.079,.091,.002],[.045,.07,.082,.001],[.071,.066,.078]],RED,.65)
	loft([[.071,.068,.08],[.087,.065,.078],[.099,.059,.073]],INK,.68)
	box(0,.018,.091,.086,.034,.014,INK)
	box(0,.017,.099,.053,.009,.004,IVORY)
	for j in 5:
		box(0,.073-j*.012,-.09-j*.018,.093,.011,.013,INK,Basis(Vector3.UP,.14 if j%2 else -.14))
		box(0,-.09,-.171+j*.044,.127,.009,.025,RED if j<2 else "404856",Basis(Vector3.UP,s*.12))
	for j in [-1,1]:
		seam([Vector3(j*.079,-.015,-.154),Vector3(j*.081,.006,-.086),Vector3(j*.073,.057,-.046)],.017,RED)
	finish()
func sleeve(s):
	loft([[-.246,.084,.083],[-.213,.09,.092],[-.189,.097,.097],[-.16,.089,.096],[-.079,.103,.106],[-.013,.105,.111],[.045,.088,.083],[.073,.057,.053],[.079,.014,.016]],RED,.93,.002)
	loft([[-.251,.088,.089],[-.21,.096,.096]],INK)
	loft([[-.239,.09,.092],[-.226,.094,.095]],IVORY)
	loft([[-.201,.1,.101],[-.187,.1,.101]],GREEN)
	loft([[-.36,.039,.04],[-.342,.058,.061],[-.304,.064,.07],[-.234,.071,.077]],RED if style in [1,2] else SKIN)
	seam([Vector3(s*.018,.063,.064),Vector3(s*.078,.018,.062),Vector3(s*.093,-.064,.054),Vector3(s*.085,-.177,.05)],.015,INK)
	finish()
func forearm(s):
	if style in [1,2]:
		loft([[-.23,.052,.053],[-.17,.065,.065],[-.08,.077,.078],[0,.071,.071],[.04,.045,.042]],RED,.88,.003)
		loft([[-.238,.057,.058],[-.205,.061,.063]],INK)
		seam([Vector3(.071*s,0,.01),Vector3(.078*s,-.082,.012),Vector3(.06*s,-.202,.013)],.012,IVORY)
	loft([[-.302,.038,.039],[-.245,.044,.043],[-.155,.054,.057],[-.074,.065,.068],[-.02,.056,.057],[.023,.051,.052],[.048,.021,.022]],SKIN)
	if s<0:
		loft([[-.262,.049,.048],[-.217,.052,.052]],INK)
		box(-.046,-.237,.004,.022,.058,.055,TRIM)
		box(-.059,-.237,.004,.005,.046,.045,INK)
	else:
		for j in 5:
			loft([[-.255+j*.009,.049,.05],[-.246+j*.009,.05,.051]],[INK,IVORY,RED,IVORY,GREEN][j])
	finish()
func fist(s):
	loft([[-.103,.029,.044,-.018],[-.08,.042,.054,-.013],[-.043,.041,.051,-.006],[.008,.037,.038]],SKIN,.79)
	for j in 4:
		oval(-.011*s,-.092,-.054+j*.025,.067,.051,.029,PALM)
	oval(-.035*s,-.062,-.049,.047,.071,.041,SKIN)
	finish()
