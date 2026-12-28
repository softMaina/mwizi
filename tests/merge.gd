extends SceneTree
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.career.path=""
	game.muted=true
	game.best=1000
	seed(542)
	for side in [-1,1]:
		for react in [false,true]:
			game.reset_run()
			game.state=game.RUN
			game.rows.clear()
			game.last_safe=0
			game.append_queue(22.,side,side,[3,5,7,8],true)
			var row=game.rows[0]
			var m=row.merge
			var start=m.x
			var warning=-1.0
			var blink=false
			var dark=false
			for i in 220:
				game._process(1./60)
				game.scene.sync(game)
				var obj=game.scene.traffic[row.id].get_child(m.from)
				assert(is_equal_approx(obj.position.x,m.x))
				if m.signalling:
					if warning<0: warning=i/60.
					if obj.get_node("Indicator").visible: blink=true
					else: dark=true
				if react and m.progress>0.02 and game.lane==0: game.action(side)
				if game.state==game.CRASH or m.progress==1.0: break
			assert(blink and dark and warning>=0.0)
			if react:
				assert(game.state==game.RUN and game.score==1)
				assert(is_equal_approx(absf(m.x-start),3.5))
			else:
				assert(game.state==game.CRASH and game.score==0)
				assert(game.flow_time-warning>1.0)
	print("PASS: left and right signals, full lane changes, collisions, escapes and pickups")
	quit()
