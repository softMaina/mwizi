extends SceneTree
const Motion=preload("res://queue_motion.gd")
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.career.path=""
	game.muted=true
	game.best=100000
	seed(45)
	game.play()
	var stationary=0
	var creeping=0
	var minimum=100.
	var spread=0
	for frame in 4800:
		for row in game.rows:
			if row.has("passed"): continue
			game.lane=row.items.find(1)-1
			break
		if game.works_z>0 and game.works_z<game.speed*0.38 and game.jump<=0: game.action(0)
		var sample=game.rows[2]
		if sample.has("merge"): sample=game.rows[3]
		var previous=sample.cars[0]
		var positions=[]
		for vehicle in sample.cars: positions.append(vehicle.z+game.distance)
		var world=previous.z+game.distance
		game._process(1./30)
		if game.state==game.JUNCTION: game.decide(false)
		assert(game.state==game.RUN)
		var delta=previous.z+game.distance-world
		assert(delta>=-0.00001 and delta<=2.401/30)
		if delta<0.00001: stationary+=1
		if delta>0.05: creeping+=1
		var stopped=false
		var moving=false
		for vehicle in sample.cars:
			var advance=vehicle.z+game.distance-positions[vehicle.lane]
			if absf(advance)<0.00001: stopped=true
			if advance>0.03: moving=true
		if stopped and moving: spread+=1
		for i in range(1,game.rows.size()):
			var gap=game.rows[i].rear-game.rows[i-1].front
			minimum=minf(minimum,gap)
			assert(gap>1.5)
			var last_x=-20.0
			for car in game.rows[i].cars:
				if car.has("vacant"): continue
				assert(car.x-last_x>2.2)
				last_x=car.x
	assert(stationary>1000 and creeping>1000 and spread>2400)
	print("PASS: Mixed lanes ",spread," frames, stopped frames ",stationary,", moving frames ",creeping,", tightest clear gap ",minimum," m")
	quit()
