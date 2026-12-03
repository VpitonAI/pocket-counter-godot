extends MarginContainer

const SAMPLES := [
	[&"tray_set", "Wooden tray", preload("res://demo/audio/Wood/PC_01_wooden_tray_set_A.wav")],
	[&"page_turn", "Ledger page", preload("res://demo/audio/Paper/PC_05_ledger_page_turn_A.wav")],
	[&"vial_set", "Potion vial", preload("res://demo/audio/Glass/PC_09_potion_vial_set_A.wav")],
	[&"coin_count", "Three coins", preload("res://demo/audio/Metal/PC_14_coins_counted_A.wav")],
	[&"pouch_open", "Canvas pouch", preload("res://demo/audio/Cloth/PC_17_canvas_pouch_open_A.wav")],
	[&"sale", "Sale confirmed", preload("res://demo/audio/UI/PC_23_sale_confirmed_A.wav")],
]

var player := PocketCounterPlayer.new()
var status := Label.new()


func _ready() -> void:
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 12)
	add_child(menu)
	var heading := Label.new()
	heading.text = "Pocket Counter"
	heading.add_theme_font_size_override("font_size", 36)
	menu.add_child(heading)
	var guide := Label.new()
	guide.text = "Play a shop sound with the buttons or keys 1–6."
	menu.add_child(guide)
	var pads := GridContainer.new()
	pads.columns = 2
	pads.add_theme_constant_override("h_separation", 10)
	pads.add_theme_constant_override("v_separation", 10)
	menu.add_child(pads)
	var shelf := PocketCounterGesture.new()
	shelf.id = &"shelf"
	for index in range(SAMPLES.size()):
		var sample: Array = SAMPLES[index]
		var gesture := PocketCounterGesture.new()
		gesture.id = sample[0]
		gesture.takes.append(sample[2])
		player.gestures.append(gesture)
		shelf.takes.append(sample[2])
		var pad := Button.new()
		pad.text = "%d    %s" % [index + 1, sample[1]]
		pad.custom_minimum_size.y = 54
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.pressed.connect(_play.bind(gesture.id))
		pads.add_child(pad)
	player.gestures.append(shelf)
	player.name = "PocketCounterPlayer"
	add_child(player)
	var shuffle := Button.new()
	shuffle.text = "Shuffle the shelf   ·   R"
	shuffle.custom_minimum_size.y = 46
	shuffle.pressed.connect(_play.bind(shelf.id))
	menu.add_child(shuffle)
	status.text = "Ready"
	menu.add_child(status)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_6:
			_play(SAMPLES[event.keycode - KEY_1][0])
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_R:
			_play(&"shelf")
			get_viewport().set_input_as_handled()


func _play(id: StringName) -> void:
	var selected := player.play_gesture(id)
	for sample in SAMPLES:
		if sample[2] == selected:
			status.text = "Played %s" % sample[1]
			return
