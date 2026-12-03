class_name PocketCounterPlayer
extends Node
## Plays named one-shots. A gesture with multiple distinct streams avoids
## the previous stream even when a WAV is assigned more than once.

@export var gestures: Array[PocketCounterGesture] = []
@export_range(1, 32) var max_voices: int = 8
@export var bus: StringName = &"Master"
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var volume_db: float = 0.0

var _last_take: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _rng := RandomNumberGenerator.new()


## Returns the selected stream, or null if the gesture cannot play.
func play_gesture(id: StringName) -> AudioStream:
	if not is_inside_tree() or id == &"":
		return null
	for gesture in gestures:
		if gesture != null and gesture.id == id:
			var stream := _select_take(gesture)
			if stream != null:
				var voice := _acquire_voice()
				voice.stream = stream
				voice.volume_db = volume_db
				voice.bus = bus
				voice.play()
				_last_take[id] = stream
			return stream
	return null


## Stop current playback. Take history is preserved for the next gesture.
func stop_all() -> void:
	for voice in _voices:
		voice.stop()


func _select_take(gesture: PocketCounterGesture) -> AudioStream:
	var previous: AudioStream = _last_take.get(gesture.id)
	var alternatives: Array[AudioStream] = []
	var repeated: AudioStream
	for stream in gesture.takes:
		if stream == null:
			continue
		if stream == previous:
			repeated = stream
		elif not alternatives.has(stream):
			alternatives.append(stream)
	if alternatives.is_empty():
		return repeated
	return alternatives[_rng.randi_range(0, alternatives.size() - 1)]


## Keep the pool in last-played order so a full pool steals its oldest voice.
func _acquire_voice() -> AudioStreamPlayer:
	var capacity := clampi(max_voices, 1, 32)
	while _voices.size() > capacity:
		var retired: AudioStreamPlayer = _voices.pop_front()
		retired.stop()
		retired.queue_free()
	for index in range(_voices.size()):
		if not _voices[index].playing:
			var idle := _voices[index]
			_voices.remove_at(index)
			_voices.append(idle)
			return idle
	var voice: AudioStreamPlayer
	if _voices.size() == capacity:
		voice = _voices.pop_front()
		voice.stop()
	else:
		voice = AudioStreamPlayer.new()
		add_child(voice)
	_voices.append(voice)
	return voice
