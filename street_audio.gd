extends Node

const LINES = {
	"Mwizi! Mwizi!": preload("res://audio/mwizi.wav"),
	"Aki, simu yangu!": preload("res://audio/simu.wav"),
	"Weh, chunga gari!": preload("res://audio/chunga.wav"),
	"Karao ndio hao!": preload("res://audio/karao.wav"),
	"Buda, rada ni gani?": preload("res://audio/rada.wav")
}
var traffic := AudioStreamPlayer.new()
var voice := AudioStreamPlayer.new()
var duck := 0.0
var cooldown := 0.0

func _ready():
	add_child(traffic)
	add_child(voice)
	traffic.stream = preload("res://audio/nairobi.wav")
	traffic.volume_db = -12.0
	voice.volume_db = -1.5

func reset():
	voice.stop()
	cooldown = 0.0
	duck = 0.0

func speak(words, muted):
	if muted or not LINES.has(words): return
	# Avoid overlapping barks. Wanted milestones take priority over chatter.
	if words in ["Weh, chunga gari!", "Aki, simu yangu!"] and (cooldown > 0 or voice.playing): return
	voice.stream = LINES[words]
	voice.play()
	cooldown = voice.stream.get_length() + 1.3

func update_mix(game, dt):
	if game.muted:
		traffic.stop()
		reset()
		game.siren.stop()
		for effect in game.sounds.values(): effect.stop()
		return
	var paused = game.state in [game.PAUSE, game.JUNCTION]
	if game.state not in [game.RUN, game.PAUSE, game.JUNCTION] and voice.playing: reset()
	if not paused and not traffic.playing: traffic.play()
	for player in [traffic, voice, game.siren]:
		if player.stream_paused != paused: player.stream_paused = paused
	if paused: return
	cooldown = maxf(0, cooldown - dt)
	duck = move_toward(duck, 1.0 if voice.playing else 0.0, dt * (12 if voice.playing else 3))
	var ambient_db = -2.0 if game.state == game.RUN else -12.0
	traffic.volume_db = move_toward(traffic.volume_db, ambient_db - duck * 6, dt * 60)
	if game.state == game.RUN and game.heat >= 2:
		game.siren.volume_db = -35 + game.heat * 3 + game.pressure * 7 - duck * 9
		game.siren.pitch_scale = .79 + game.heat * .08
		if not game.siren.playing: game.siren.play()
	elif game.siren.playing: game.siren.stop()
