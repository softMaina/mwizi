extends SceneTree
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.career.path=""
	game.muted=true
	game.best=10000
	for side in [-1,1]:
		game.reset_run()
		game.state=game.RUN
		var row=game.rows[0]
		if side==-1:
			game.rows.clear()
			game.append_queue(14.7,0,-1,[2,3,5,7])
			row=game.rows[0]
		game.scene.sync(game)
		var car=game.scene.traffic[row.id].get_node("Target")
		var phone=car.get_node("Phone")
		assert(phone.visible and sign(car.position.x)==side)
		assert(sign(phone.position.x)==-side)
		for i in 360:
			game._process(1.0/120)
			if game.score: break
		game.scene.sync(game)
		assert(game.score==1 and game.hand_side==side)
		assert(not phone.visible and game.scene.runner.handset.visible)
		game.action(side)
		game._process(0.05)
		assert(game.road_x==0)
		for i in 120:
			game._process(1.0/60)
			if game.road_x==side: break
		assert(game.score==1 and game.road_x==side)
	game.reset_run()
	game.rows[0].items[0]=0
	game.action(-1)
	for i in 165:
		game._process(1.0/60)
		if game.rows[0].has("passed"): break
	assert(game.rows[0].has("passed"))
	assert(game.score==0 and game.state==game.RUN)
	game.reset_run()
	for i in 165:
		if game.rows[0].z<9.0 and game.jump==0: game.action(0)
		game._process(1.0/60)
		if game.rows[0].has("passed"): break
	assert(game.rows[0].has("passed"))
	assert(game.score==0 and game.state==game.RUN)
	print("PASS: both passenger windows, single point, held phone, queued swipe, missed lane and jump")
	quit()
