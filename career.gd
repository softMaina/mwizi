extends RefCounted
const TASKS=["Grab 15 phones in one run","Escape a 3+ star chase","Reach Githurai","Chain 5 close calls","Collect 3 premium or better"]
const GOALS=[15,1,1,5,3]
const NAMES=["Kito  /  Harambee","Nia  /  Ocean hoodie","Jay  /  Night tracksuit","Zee  /  Gold eleven"]
const COST=[0,500,2500,10000]
var progress=[0,0,0,0,0]
var wallet=0
var board=[]
var outfit=0
var day=""
var config
var path="user://record.cfg"
func setup(file):
	config=file
	wallet=config.get_value("career","wallet",0)
	board=config.get_value("career","board",[])
	outfit=config.get_value("career","outfit",0)
	day=config.get_value("daily","date","")
	progress=config.get_value("daily","progress",progress)
	check_date()
func check_date():
	var today=Time.get_date_string_from_system()
	if day!=today:
		day=today
		progress=[0,0,0,0,0]
func save():
	config.set_value("career","wallet",wallet)
	config.set_value("career","outfit",outfit)
	config.set_value("career","board",board)
	config.set_value("daily","date",day)
	config.set_value("daily","progress",progress)
	if path: config.save(path)
func track(game,escaped=false,premium=false):
	check_date()
	var stats=[game.score,int(escaped and game.heat>=3),int(game.distance>=360),game.close_chain,progress[4]+int(premium)]
	var changed=escaped
	for i in 5:
		if stats[i]<=progress[i] or progress[i]>=GOALS[i]: continue
		progress[i]=mini(stats[i],GOALS[i])
		changed=true
		if progress[i]==GOALS[i]:
			wallet+=250
			game.reward=2.
	if escaped:
		wallet+=game.loot
		board.append([game.loot,game.score,int(game.distance),game.heat])
		board.sort_custom(func(a,b): return a[0]>b[0])
		if board.size()>10: board.resize(10)
	if changed: save()
