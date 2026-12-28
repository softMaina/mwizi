extends SceneTree
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.muted=true
	game.play()
	var runner=game.scene.runner
	var worst=0.
	var slip=0.
	for tick in 1440:
		game.distance=tick*runner.STRIDE/240.
		game.bank=0. if tick<240 else sin(tick*.02)
		game.jump=.76*(1.-(tick-720)/240.) if tick>=720 and tick<960 else 0.
		runner.animate(game,sin(tick*.021) if tick>960 else 0.)
		for i in 2:
			var b=runner.limbs[i]
			for limb in b: assert(limb.transform.is_finite())
			for j in [0,1]:
				worst=maxf(worst,absf(1.-b[j].scale.y))
			var p=fposmod(tick/240.+.5*i,1.)
			var sole=b[2].transform*Vector3(0,-.095,-.201)
			assert(sole.y>=-.0001)
			if p<.1 and tick<240:
				slip=maxf(slip,absf(b[2].position.z+.28-runner.STRIDE*p))
	print("PASS: Sprint, lean, hurdle, reach: worst leg length deviation ",worst,"; stance drift ",slip," m")
	assert(worst<.002 and slip<.001)
	quit()
