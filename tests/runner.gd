extends SceneTree
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.career.path=""
	game.muted=true
	game.best=100000
	game.play()
	for i in 145: game._process(1.0/60)
	assert(game.score==1)
	game.toggle_pause()
	var d=game.distance
	var paused_time=game.flow_time
	game._process(1)
	assert(game.distance==d and game.flow_time==paused_time)
	game.toggle_pause()
	for i in 130: game._process(1.0/60)
	assert(game.state==game.CRASH and game.score==1)
	game._process(1)
	game.play()
	assert(game.score==0)
	game.action(-1)
	for i in 145: game._process(1.0/60)
	assert(game.state==game.CRASH and game.score==0)
	game._process(1)
	game.play()
	seed(254)
	var barriers=0
	for i in 12000:
		for row in game.rows:
			if row.has("passed"): continue
			var change=signi(row.items.find(1)-1-game.lane)
			if change: game.action(change)
			break
		if game.works_z>0 and game.works_z<game.speed*0.38 and game.jump<=0:
			game.action(0)
			barriers+=1
		game._process(1.0/60)
		if game.state==game.JUNCTION: game.decide(false)
		assert(game.state==game.RUN)
	assert(game.speed==9.6 and game.score>90 and barriers>0)
	print("PASS: scoring, crash, pause, retry and endless run: ",game.score," phones, ",barriers," jumps")
	quit()
