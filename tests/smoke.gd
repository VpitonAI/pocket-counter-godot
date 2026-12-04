extends SceneTree
## Run after project import with: godot --headless --script res://tests/smoke.gd

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _run() -> void:
	var scene: PackedScene = load("res://demo/sound_shelf.tscn")
	var demo = scene.instantiate()
	root.add_child(demo)
	var player: PocketCounterPlayer = demo.get_node("PocketCounterPlayer")
	_check(player.gestures.size() == 7, "Six gestures and a shuffle group are required.")
	for i in range(6):
		var gesture := player.gestures[i]
		var sample := player.play_gesture(gesture.id)
		_check(sample is AudioStreamWAV, "A WAV should play for %s." % gesture.id)
		if sample is AudioStreamWAV:
			_check(sample.stereo and sample.mix_rate == 48000, "Expected a stereo 48 kHz import.")
			_check(sample.format == AudioStreamWAV.FORMAT_16_BITS, "Expected uncompressed PCM in Godot.")
		_check(sample.get_length() > 0.1, "Expected an audible-length sample.")
		_check(player.play_gesture(gesture.id) == sample, "A one-take gesture must retrigger.")

	var pool := player.gestures[6]
	var previous: AudioStream
	var seen := {}
	for i in range(256):
		var selected := player.play_gesture(pool.id)
		_check(pool.takes.has(selected), "Unexpected stream.")
		_check(selected != previous, "Two adjacent shuffle plays repeated the same stream.")
		seen[selected] = true
		previous = selected
	_check(seen.size() == 6, "Shuffle did not visit all six sounds.")

	var pair := PocketCounterGesture.new()
	pair.id = &"pair"
	pair.takes.assign([pool.takes[0], null, pool.takes[0], pool.takes[1]])
	player.gestures.append(pair)
	previous = null
	for i in range(32):
		var selected := player.play_gesture(pair.id)
		player.play_gesture(pool.id)
		_check(selected != null and selected != previous, "Null, duplicate or lost take history.")
		previous = selected
	var empty := PocketCounterGesture.new()
	empty.id = &"empty"
	empty.takes.append(null)
	player.gestures.append(empty)
	_check(player.play_gesture(empty.id) == null, "An empty bank must skip playback.")
	_check(player.play_gesture(&"unknown") == null, "An unknown ID must skip playback.")
	player.max_voices = 2
	for i in range(8):
		player.play_gesture(pool.id)
	await process_frame
	_check(player.get_child_count() <= 2, "Lowering the voice limit must retire excess voices.")
	player.stop_all()
	for voice in player.get_children():
		_check(not voice.playing, "stop_all left a voice active.")

	var key := InputEventKey.new()
	key.keycode = KEY_4
	key.pressed = true
	demo._input(key)
	_check(demo.status.text == "Played Three coins", "Hotkey 4 did not select its pad.")
	var pad := demo.find_children("*", "Button", true, false)[1] as Button
	pad.pressed.emit()
	_check(demo.status.text == "Played Ledger page", "Pad 2 did not trigger its label.")
	player.stop_all()
	# Allow the audio mixer to release voices scheduled in this synthetic burst.
	await create_timer(0.35).timeout
	if failures == 0:
		print("PASS: 6 WAVs loaded, 256 shuffles with no adjacent repeat, duplicates, nulls, per-gesture history, voice limit, stop, keyboard and button.")
	demo.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
