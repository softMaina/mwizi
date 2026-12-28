extends SceneTree
func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.muted=true
	game.career.path="user://chase-test.cfg"
	game.career.setup(ConfigFile.new())
	game.play()
	for i in 10:
		game.collect({"tier":i%5})
		assert(game.heat==mini(5,1+floori((i+1)/2.)))
		assert(game.multiplier()==[1,1,2,2,3,3,3,3,3,5][i])
		game.scene.sync(game)
		assert(game.scene.pursuit.bikes[0].visible==(game.heat>=3))
	assert(game.loot==10+25+100+200+1500+30+75+150+300+2500)
	var wallet=game.career.wallet
	game.state=game.JUNCTION
	game.decide(false)
	assert(game.multiplier()==10 and game.state==game.RUN)
	game.missed()
	assert(game.combo==0 and game.multiplier()==2)
	game.missed()
	assert(game.state==game.CRASH and game.career.wallet==wallet)
	game._process(.8)
	game.play()
	for i in 5: game.collect({"tier":3})
	game.state=game.JUNCTION
	game.decide(true)
	game.decide(true)
	assert(game.career.wallet==wallet+900+250)
	assert(game.career.board.size()==1 and game.career.board[0][0]==900)
	var saved=ConfigFile.new()
	saved.load(game.career.path)
	game.career.setup(saved)
	assert(game.career.wallet==wallet+1150)
	for i in 4:
		game.career.outfit=i
		game.scene.sync(game)
		assert(game.scene.runner.style==i)
	print("PASS: phone tiers, five levels, streaks, risk, arrest, escape, rewards, saved leaderboard and crew")
	quit()
