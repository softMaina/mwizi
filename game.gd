extends Node2D

const INK = "10192e"
const GOLD = "ffcc39"
const MINT = "43ffdb"
const SAVE = "user://record.cfg"
enum { MENU, RUN, PAUSE, CRASH, JUNCTION, ESCAPED }
var state := MENU
var font := FontVariation.new()
var score := 0
var best := 0
var height := 1280.0
var distance := 0.0
const Motion=preload("res://queue_motion.gd")
var speed := 7.0
var flow_time:=0.0
var lanes=[]
var until_merge=0
var next_works:=0.0
var works_z:=INF
var lane := 0
var road_x := 0.0
var bank:=0.0
var landing:=0.0
var jump := 0.0
var reach := 0.0
var clock := 0.0
var hit := 0.0
var start_touch := Vector2.ZERO
var tracking := false
var rows := []
var last_safe := 0
var sounds := {}
var muted := false
var config := ConfigFile.new()
var scene=preload("res://highway.gd").new()
var row_id=0
var hand_side=1

const PLACES=["Pangani","Muthaiga","Allsops","Garden City","TRM","Roysambu","Githurai","Ruiru","Juja","Thika"]
const VALUES=[10,25,50,100,500]
const TIERS=["Basic","Budget","Premium","Flagship","Gold"]
const COLORS=["ffffff","71e9ff","50ffd0","ffa1ff","ffca33"]
var career=preload("res://career.gd").new()
var heat=0
var pressure=0.
var loot=0
var combo=0
var risk=1
var stage=0
var next_exit=120
var slowmo=0.
var close_chain=0
var callout=""
var call_time=0.
var reward=0.
var gain=0
var last_tier=0
var page=0
var rain=0.
var dusk=0.
var street=preload("res://street_audio.gd").new()
var siren=AudioStreamPlayer.new()
func setup_siren():
	add_child(siren)
	var wave=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wave.loop_end=44100
	var data=PackedByteArray()
	data.resize(88200)
	for i in 44100:
		var t=i/22050.
		var phase=TAU*760*t-370*cos(PI*t)
		data.encode_s16(2*i,int(14500*sin(phase)+2600*sin(3*phase)))
	wave.data=data
	siren.stream=wave
func multiplier():
	return risk*(5 if combo>=10 else 3 if combo>=5 else 2 if combo>=3 else 1)
func announce(words):
	callout=words
	street.speak(words,muted)
	call_time=street.LINES[words].get_length() if street.LINES.has(words) else 1.3
func collect(row):
	score+=1
	combo+=1
	last_tier=row.tier
	gain=VALUES[last_tier]*multiplier()
	loot+=gain
	var before=heat
	heat=mini(5,1+floori(score/2.)+roundi(log(risk)/log(2.)))
	pressure=maxf(0.,pressure-.11)
	if heat>before:
		announce(["","Mwizi! Mwizi!","Sirens nearby","Karao ndio hao!","Police roadblocks","Full pursuit!"][heat])
		if heat==4: next_works=minf(next_works,distance+8)
	elif last_tier>=3: announce("Aki, simu yangu!")
	career.track(self,false,last_tier>=2)
func missed():
	combo=0
	close_chain=0
	announce("Missed  •  Streak lost")
	if heat>=3:
		pressure=minf(1.,pressure+.27+.045*heat)
		if pressure>=1.: crash()
func decide(escape):
	if state!=JUNCTION: return
	if escape:
		state=ESCAPED
		career.track(self,true)
	else:
		next_exit+=120
		risk=mini(64,risk*2)
		heat=mini(5,heat+1)
		pressure=minf(.88,pressure+.17)
		state=RUN
		announce("Buda, rada ni gani?")
func tick_chase(dt):
	if state!=RUN: return
	call_time=maxf(0.,call_time-dt)
	reward=maxf(0.,reward-dt)
	slowmo=maxf(0.,slowmo-dt)
	if heat>=3:
		pressure+=dt*(.016+.009*(heat-3))
		if pressure>=1.: crash()
	stage=floori(distance/60.)%10
	rain=move_toward(rain,1. if stage in [2,3,7] else 0.,dt*.65)
	dusk=move_toward(dusk,1. if stage>=5 else 0.,dt*.31)
	if distance>=360 and career.progress[2]==0: career.track(self)

func _ready():
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.8
	config.load(SAVE)
	career.setup(config)
	setup_siren()
	add_child(street)
	best = config.get_value("run","best",0)
	muted = config.get_value("run","mute",false)
	add_child(scene)
	for name in ["take","hit","jump","move"]:
		var player := AudioStreamPlayer.new()
		add_child(player)
		var wav := AudioStreamWAV.new()
		wav.mix_rate = 22050
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		var data := PackedByteArray()
		var duration:float = {"take":0.21,"hit":0.38,"jump":0.17,"move":0.09}[name]
		data.resize(int(22050*duration)*2)
		for i in data.size()/2:
			var t := float(i)/22050
			var u := t/duration
			var sample := sin(TAU*t*(190+300*u))
			if name=="take": sample = sin(TAU*t*(900 if t<0.08 else 1350))
			if name=="hit": sample = randf_range(-0.6,0.6)+sin(TAU*t*(125-54*u))
			if name=="move": sample = randf_range(-0.3,0.3)
			data.encode_s16(i*2,int(sample*8500*(1-u)*minf(t*300,1)))
		wav.data = data
		player.stream = wav
		player.volume_db = -6.0 if name=="take" else -3.0
		sounds[name] = player
	reset_run()

func sound(key):
	if not muted: sounds[key].play()

func reset_run():
	street.reset()
	score = 0
	heat=0
	pressure=0.
	combo=0
	loot=0
	risk=1
	stage=0
	next_exit=120
	close_chain=0
	slowmo=0.
	call_time=0.
	reward=0.
	rain=0.
	dusk=0.
	page=0
	lane = 0
	road_x = 0
	bank=0.0
	landing=0.0
	jump = 0
	reach = 0
	hit = 0
	speed = 7
	flow_time=0.0
	lanes=Motion.new_lanes()
	until_merge=randi_range(1,3)
	works_z=INF
	next_works=80.0
	distance = 0
	last_safe = 0
	rows=[]
	append_queue(14.7,0,1,[2,5,3,7])
	append_queue(26.3,-1,-1,[5,8,4,3])
	append_queue(38.0,0,-1,[7,3,5,2])
	while rows.back().base<106: add_row()

func append_queue(base,safe,side,models,merge=false):
	row_id+=1
	var items=[0,0,0]
	items[safe+1]=1
	var cars=[]
	var slot=safe+1+(1 if side>0 else 0)
	var roll=randi_range(1,100)
	var tier=4 if roll<=3 else 3 if roll<=14 else 2 if roll<=36 else 1 if roll<=64 else 0
	var row={"tier":tier,"id":row_id,"base":base,"items":items,"side":side,"cars":cars,"slot":slot}
	for i in 4:
		var x=(i-1.5)*3.5
		var gap=i if i<safe+1 else i-1
		if i==slot:
			x=safe*3.5+1.65*side
		elif not merge and absf(i-1.5-safe)>0.5 and (rows.size()<3 or randf()<minf(0.84,0.53+distance/1700+.15*int(heat==5))):
			# A car edging across the lane line closes one running gap.
			x=(gap-1)*3.5+(-0.68 if i<safe+1 else 0.68)
			items[gap]=models[i]
		var phase=0.16*sin(row_id*0.84+i*0.2)+randf_range(-0.13,0.13)
		cars.append({"x":x,"model":models[i],"phase":phase,"lane":i,"stagger":randf_range(-0.3,0.3)})
	if merge:
		# Reserve both lanes of the manoeuvre and leave the phone on the
		# far side of the adjacent gap, one swipe from the last pickup.
		var from=last_safe+1+(1 if side>0 else 0)
		var to=from-side
		row.merge={"gap":last_safe,"from":from,"to":to,"dir":-side,"progress":0.0}
		cars[to].vacant=true
		cars[from].model=[3,7,8].pick_random()
	update_positions(row)
	rows.append(row)
	last_safe=safe

func update_positions(row):
	var rear=INF
	var front=-INF
	for car in row.cars:
		if car.has("vacant"): continue
		var profile=lanes[car.lane]
		var t=Motion.lane_time(profile,flow_time,car.phase)
		car.braking=Motion.braking(t)
		car.z=row.base+car.stagger+Motion.deviation(profile,t)
		if row.has("merge") and car.lane==row.merge.from:
			var m=row.merge
			m.progress=smoothstep(0.0,1.0,(15.0-row.base)/11.6)
			car.x=(m.from-1.5+m.dir*m.progress)*3.5
			car.z=row.base+clampf((9.2-row.base)*0.19,-1.4,1.4)
			car.braking=false
			m.z=car.z
			m.x=car.x
			m.signalling=row.base<21.2 and m.progress<1.0
		var length_half=2.53 if car.model in [2,4] else 2.21
		rear=minf(rear,car.z-length_half)
		front=maxf(front,car.z+length_half)
	row.rear=rear
	row.front=front
	row.z=row.cars[row.slot].z

func add_row():
	var safe=clampi(last_safe+[-1,0,1].pick_random(),-1,1)
	until_merge-=1
	var merge=until_merge<=0
	var side=[-1,1].pick_random()
	if merge:
		until_merge=randi_range(3,4) if heat==5 or stage in [1,4,6,8] else randi_range(4,7)
		side=-last_safe if last_safe!=0 else side
		safe=last_safe+side
	var models=[]
	for i in 4:
		models.append([3,5,7,8].pick_random() if i==safe+1+(1 if side>0 else 0) else [2,3,4,5,5,7,8].pick_random())
	append_queue(rows.back().base+randf_range(11.45,12.25),safe,side,models,merge)

func action(dir:int):
	if state!=RUN: return
	if dir==0:
		if jump<=0:
			jump = 0.76
			sound("jump")
	else:
		lane = clampi(lane+dir,-1,1)
		sound("move")

func toggle_pause():
	if state==RUN: state=PAUSE
	elif state==PAUSE: state=RUN
	tracking = false

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if state==RUN: toggle_pause()

func play():
	if state==PAUSE:
		toggle_pause()
	elif state in [MENU,ESCAPED] or (state==CRASH and hit<=0):
		reset_run()
		state=RUN
		sound("move")

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT,KEY_A: action(-1)
			KEY_RIGHT,KEY_D: action(1)
			KEY_UP,KEY_W: action(0)
			KEY_B: decide(true)
			KEY_C: decide(false)
			KEY_ESCAPE,KEY_P:
				if page: page=0
				else: toggle_pause()
			KEY_ENTER,KEY_SPACE:
				if state==JUNCTION: decide(false)
				elif state==RUN: action(0)
				else: play()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		tracking=false
		if e.pressed:
			start_touch=e.position
			if e.position.x>605 and e.position.y<140:
				if state in [RUN,PAUSE]: toggle_pause()
				else:
					muted = not muted
					config.set_value("run","mute",muted)
					config.save(SAVE)
			elif state!=RUN: tap(e.position)
			else: tracking=true
	if tracking and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		var d:Vector2=e.position-start_touch
		if d.length()>38:
			tracking=false
			if abs(d.x)>abs(d.y): action(signi(int(d.x)))
			elif d.y<0: action(0)

func elevation():
	return 1.42*sin(PI*jump/0.76)

func _process(dt):
	height = get_viewport_rect().size.y
	if state in [RUN,MENU]: clock+=dt
	tick_chase(minf(dt,.05))
	hit=maxf(0,hit-dt)
	if state==RUN:
		dt=minf(dt,0.05)
		speed=minf(9.6,7+distance*0.004)
		var destination=lane
		var slow=.48 if slowmo>0 else 1.0
		for row in rows:
			if row.has("gap") and row.front>6.38: destination=row.gap
			var slot=row.items.find(1)
			if slot>=0 and absf(road_x-slot+1)<0.22 and jump==0:
				slow=minf(slow,lerpf(0.52,1.0,smoothstep(0.42,1.65,absf(row.z-6.93))))
		var step=dt*slow
		flow_time+=step
		distance+=step*speed
		var old_x=road_x
		road_x=move_toward(road_x,destination,dt*5.6)
		bank=lerpf(bank,clampf((road_x-old_x)/maxf(.0001,dt*5.6),-1,1),1.-exp(-17.*dt))
		landing=move_toward(landing,0,step*5.7)
		if jump>0 and jump<=step: landing=1.
		jump=maxf(0,jump-step)
		reach=maxf(0,reach-dt)
		for row in rows:
			row.base+=step*(1.0-speed)
			update_positions(row)
			var entry=row.merge.z-2.21 if row.has("merge") else row.rear
			if entry<=6.74 and not row.has("gap"):
				row.gap=roundi(road_x)
				var neighbor=roundi(road_x)+signi(int((road_x-row.gap)*100))
				if absf(road_x-row.gap)>.12 and row.items[neighbor+1]>=2: row.close=true
				if row.items[row.gap+1]>=2:
					crash()
					break
			if row.has("merge"):
				var m=row.merge
				if absf(m.z-6.5)<2.43 and absf(m.x-road_x*3.5)<1.22:
					crash()
					break
			if row.z<=6.93 and not row.has("passed"):
				row.passed=true
				var slot=row.items.find(1)
				if slot>=0 and absf(road_x-slot+1)<=0.16 and (elevation()<0.42 or absf(works_z)<4.):
					hand_side=row.side
					collect(row)
					row.items[slot]=-1
					reach=0.42
					sound("take")
					if score>best:
						best=score
						config.set_value("run","best",best)
						config.save(SAVE)
					if row.has("merge") or row.get("close",false):
						slowmo=.39
						close_chain+=1
						career.track(self)
				else:
					missed()
					if state==CRASH: break
		if rows.front().front< -0.3: rows.pop_front()
		while rows.back().base<106: add_row()
		update_works(step*speed)
		stage=floori(distance/60.)%10
		if state==RUN and distance>=next_exit and jump==0 and reach<=0 and works_z>8:
			state=JUNCTION
			tracking=false
	if state==RUN:
		for row in rows:
			if row.has("passed"): continue
			if row.has("merge") and row.merge.signalling and row.items.find(1)-1!=lane and not row.has("warned"):
				row.warned=true
				street.speak("Weh, chunga gari!",muted)
			break
	street.update_mix(self,minf(dt,.05))
	if is_processing():
		scene.sync(self)
	queue_redraw()

func crash():
	state=CRASH
	hit=0.48
	sound("hit")

func update_works(moved):
	# Place roadworks between groups away from merging traffic.
	if works_z!=INF:
		var before=works_z
		works_z-=moved
		if before>0 and works_z<=0 and elevation()<0.63 and state==RUN: crash()
		if works_z< -5: works_z=INF
	elif distance>=next_works:
		for i in range(1,rows.size()):
			var gap=(rows[i-1].front+rows[i].rear)*0.5-6.5
			if rows[i].has("merge") or rows[i-1].has("merge"): continue
			if gap>12 and gap<23 and gap<rows[i].rear-7.0:
				works_z=gap
				next_works=distance+(42 if heat>=4 or stage in [3,7,9] else 85)
				break

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c))
func line(x,y,a,b,c,w=2.0):
	draw_line(Vector2(x,y),Vector2(a,b),Color(c),w,true)
func poly(points,c):
	var arr:=PackedVector2Array()
	for i in range(0,points.size(),2): arr.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(arr,Color(c))
func label(s,x,y,size,c,outline=0):
	var pos:=Vector2(x-font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y)
	if outline: draw_string_outline(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,outline,Color(INK))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))
func at(x,y):
	draw_set_transform(Vector2(x,y))
func _draw():
	if rain>0:
		for i in int(146*rain):
			var y=fposmod(i*291.+flow_time*(905+i%9*58),height)
			var x=fposmod(i*371.3-y*.18,720.)
			line(x,y,x-5,y+26,"c1ebff70",1.4)
	for p in scene.glows:
		dot(p.x,p.y,13,Color(1,.8,.6,dusk*.2))
		dot(p.x,p.y,5,Color(1,.93,.8,dusk))
	if state==RUN or (state==MENU and not page):
		for point in scene.cues:
			var x=point.x
			var y=point.y
			var r=clampf((y-height*0.31)*0.12,15,33)
			draw_arc(point,r,0,TAU,32,Color(INK),6,true)
			draw_arc(point,r,0,TAU,32,Color(MINT),3,true)
			var top=y-r-20+sin(clock*5)*4
			poly([x-19,top-16,x+19,top-16,x,top+5],INK)
			poly([x-14,top-13,x+14,top-13,x,top+1],GOLD)
	hud()
func panel(x,y,w,h,c,cut=14):
	poly([x+cut,y,x+w,y,x+w-cut,y+h,x,y+h],c)

func phone(x,y,k):
	var w:float=18*k
	rect(x-w,y-30*k,2*w,60*k,INK)
	rect(x-14*k,y-26*k,28*k,46*k,MINT)
	poly([x-13*k,y-9*k,x+3*k,y-25*k,x+12*k,y-25*k,x-13*k,y+1*k],"ccfffa")
	dot(x,y+25*k,2.6*k,"ffffff")

func title_word(word,y,size,color):
	var transform:=Transform2D(Vector2(1,0),Vector2(-0.18,0.93),Vector2(350,y))
	draw_set_transform_matrix(transform)
	var x:float=-font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	for dy in [12,0]:
		draw_string_outline(font,Vector2(x,dy),word,HORIZONTAL_ALIGNMENT_LEFT,-1,size,16,Color(INK))
		draw_string(font,Vector2(x,dy),word,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("db4726" if dy else color))
	at(0,0)

func button(x,y,w,words,color=GOLD,size=27):
	panel(x,y,w,74,color)
	label(words,x+w*.5,y+47,size,INK)
func tap(p):
	var y=height*.5
	if state==JUNCTION:
		if abs(p.x-360)<263:
			if abs(p.y-y-56)<39: decide(true)
			elif abs(p.y-y-155)<39: decide(false)
	elif state==MENU and page:
		if page==1 and abs(p.y-height+208)<48:
			var pick=clampi(int((p.x-24)/168),0,3)
			if career.wallet>=career.COST[pick]:
				career.outfit=pick
				career.save()
				sound("take")
			else: sound("hit")
		elif p.y>height-135: page=0
	elif state==MENU and p.y>height-148:
		page=clampi(int(p.x/240)+1,1,3)
		career.check_date()
	elif state in [PAUSE,ESCAPED,CRASH] and p.y>y+112 and hit<=0:
		reset_run()
		state=MENU
	else: play()
func star(x,y,on):
	var points=[]
	for i in 10:
		var a=TAU*i/10-PI*.5
		var r=17 if i%2==0 else 8
		points.append(x+cos(a)*r)
		points.append(y+sin(a)*r)
	poly(points,GOLD if on else "3c4e69")
func menu_page():
	if page==1:
		label("CREW",360,175,46,GOLD,9)
		label(career.NAMES[career.outfit],360,219,30,"ffffff",7)
		label("Bank points to unlock new runners",360,height-275,27,"ffffff",8)
		for i in 4:
			var words=career.NAMES[i].split(" ")[0] if career.wallet>=career.COST[i] else "%d pts"%career.COST[i]
			button(24+i*168,height-245,164,words,GOLD if career.outfit==i else "e4f4ff",24)
	else:
		panel(24,154,672,height-318,INK,24)
		label("DAILY JOBS" if page==2 else "TOP ESCAPES",360,239,47,GOLD)
		label("Earn 250 banked points per job" if page==2 else "On this device  •  Top 10",360,288,26,MINT)
		var spacing=minf(125,(height-530)/5.)
		if page==2:
			for i in 5:
				var y=363+spacing*i
				label(career.TASKS[i],288,y,24,"ffffff")
				label("%d / %d"%[career.progress[i],career.GOALS[i]],593,y,24,GOLD)
				rect(87,y+21,544,7,"334761")
				rect(87,y+21,544.*career.progress[i]/career.GOALS[i],7,MINT)
		else:
			if career.board.is_empty(): label("Bank your first run to get on the board",360,450,26,"ffffff")
			for i in career.board.size():
				var record=career.board[i]
				var y=368+spacing*i*.5
				label("%02d"%(i+1),100,y,26,GOLD)
				label("%d pts"%record[0],251,y,27,"ffffff")
				label("%d phones   •   %d m"%[record[1],record[2]],505,y,22,MINT)
	button(164,height-121,392,"BACK")
func hud():
	if state==MENU:
		panel(25,43,287,63,INK)
		label("BANK   %d"%career.wallet,166,85,28,MINT)
		dot(654,76,35,INK)
		poly([633,70,640,70,652,59,652,93,640,82,633,82],"ffffff")
		if muted:
			line(660,69,673,82,GOLD,4)
			line(673,69,660,82,GOLD,4)
		else:
			for r in [11,18]: draw_arc(Vector2(655,76),r,-1,1,14,Color(GOLD),3,true)
		if page:
			menu_page()
			return
		var y=maxf(252,height*.19)+sin(clock*2)*4
		title_word("MWIZI",y,139,GOLD)
		title_word("THIKA ROAD RUSH",y+71,54,"fff8de")
		label("BEST   %d PHONES"%best,360,y+132,27,MINT,8)
		button(131,height-293,458,"TAP TO RUN   ▶",GOLD,36)
		label("Swipe sideways to grab  •  Up to jump",360,height-169,28,"ffffff",9)
		for i in 3: button(23+i*226,height-128,220,["CREW","DAILY JOBS","TOP 10"][i],"ebf9ff",25)
	elif state==RUN:
		panel(18,38,581,104,INK)
		label("%d pts"%loot,148,88,35,GOLD)
		label(("%d phone   ×%d" if score==1 else "%d phones   ×%d")%[score,multiplier()],148,123,23,"ffffff")
		for i in 5: star(326+52*i,75,i<heat)
		rect(306,106,244,10,"41536a")
		rect(306,106,244*pressure,10,"ff4749")
		dot(654,84,38,INK)
		for x in [642,658]: rect(x,68,8,32,"ffffff")
		label("%s   •   %d m to exit"%[PLACES[stage],maxi(0,ceili(next_exit-distance))],360,181,28,"ffffff",8)
		if reward>0: label("Daily job   +250 banked",360,226,29,MINT,8)
		elif call_time>0: label(callout,360,226,30,GOLD,9)
		elif heat>=3: label("POLICE   •   %d%% close"%int(100*pressure),360,221,23,"ffbaa2",7)
		if slowmo>0: label("CLOSE CALL   ×%d"%close_chain,360,height*.31,33,GOLD,8)
		if reach>0:
			label("+%d"%gain,360+hand_side*115,height*.455-(.42-reach)*146,48,COLORS[last_tier],10)
		for row in rows:
			if row.has("passed"): continue
			var turn=row.items.find(1)-1-lane
			var danger=row.has("merge") and row.merge.signalling
			var tip="←   SWIPE LEFT" if turn<0 else "SWIPE RIGHT   →"
			var detail="%s  +%d     •     Streak  %d"%[TIERS[row.tier],VALUES[row.tier],combo]
			if turn==0: tip="HOLD LANE" if absf(road_x-lane)<.5 else "SWIPE QUEUED"
			if danger and turn!=0:
				detail="CAR MERGING"
				if call_time<=0: label("Weh, chunga gari!",360,270,25,GOLD,7)
			if works_z>0 and works_z<13 and (turn==0 or works_z<speed*.63):
				detail=("POLICE BLOCK" if heat>=4 else "ROADWORKS")+"    •    "+(tip if turn!=0 else "CLEAR AHEAD")
				tip="↑  JUMP NOW" if works_z<speed*.60 else "GET READY TO JUMP"
				if jump>0: tip="CLEARING BLOCK"
			panel(84,height-164,552,116,INK)
			label(detail,360,height-125,23,GOLD if danger else COLORS[row.tier])
			label(tip,360,height-75,34,GOLD if turn or works_z<13 else MINT)
			break
	elif state==CRASH and hit>0:
		rect(0,0,720,height,Color(1,.16,.1,hit))
	else:
		rect(0,0,720,height,"10192e77")
		var y=height*.5
		panel(45,y-243,630,487,INK,37)
		var headline="BUSTED!" if heat>=3 else "WIPEOUT!"
		if state==PAUSE: headline="PAUSED"
		if state==JUNCTION: headline=PLACES[stage].to_upper()
		if state==ESCAPED: headline="ESCAPED!"
		label(headline,360,y-145,57,GOLD)
		label("%d phones    •    %d m    •    %d stars"%[score,int(distance),heat],360,y-93,26,"ffffff")
		label("%d pts %s"%[loot,"lost" if state==CRASH else "banked" if state==ESCAPED else "at risk"],360,y-32,40,MINT)
		if state==JUNCTION:
			button(99,y+19,522,"BANK & ESCAPE",MINT,31)
			button(99,y+118,522,"RUN ON   ×%d   •   More pressure"%(multiplier()*(2 if risk<64 else 1)),GOLD,25)
		else:
			button(133,y+19,454,"RESUME" if state==PAUSE else "RUN AGAIN")
			label("MENU   •   FORFEIT RUN" if state==PAUSE else "MAIN MENU",360,y+168,26,"ffffff")
