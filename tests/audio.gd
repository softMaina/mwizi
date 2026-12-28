extends SceneTree

func _initialize():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.career.path=""
	game.muted=false
	game.play()
	var street=game.street
	street.update_mix(game,.03)
	assert(street.traffic.playing)
	assert(street.traffic.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(street.traffic.stream.get_length()>14.)
	assert(street.LINES.size()==5)
	for line in street.LINES:
		street.reset()
		game.announce(line)
		assert(street.voice.playing and street.voice.stream==street.LINES[line])
		assert(game.call_time>1.)
		assert(street.voice.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED)
	game.heat=3
	street.update_mix(game,.05)
	assert(street.duck>0 and game.siren.playing)
	game.toggle_pause()
	street.update_mix(game,.05)
	assert(street.traffic.stream_paused and street.voice.stream_paused and game.siren.stream_paused)
	game.toggle_pause()
	street.update_mix(game,.05)
	assert(not street.traffic.stream_paused and not street.voice.stream_paused)
	game.muted=true
	street.update_mix(game,.05)
	assert(not game.siren.playing and not street.voice.playing and not street.traffic.playing)
	game.announce("Mwizi! Mwizi!")
	assert(not street.voice.playing)
	game.muted=false
	game.reset_run()
	game.collect({"tier":0})
	assert(street.voice.stream==street.LINES["Mwizi! Mwizi!"])
	game.state=game.JUNCTION
	street.update_mix(game,.03)
	game.decide(false)
	street.update_mix(game,.03)
	assert(street.voice.stream==street.LINES["Buda, rada ni gani?"] and street.voice.playing)
	game.muted=true
	street.update_mix(game,.05)
	print("PASS: voice events, loop settings, ducking, mute, pause and junction resume")
	# Allow the audio mixer to release queued playbacks before shutdown.
	await create_timer(2.2).timeout
	quit()
