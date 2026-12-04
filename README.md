# Pocket Counter for Godot

Play inventory and shop sounds by action name. Give an action two or more different audio streams and the player chooses a different stream on the next trigger. Rapid clicks can overlap. The voice pool reuses its oldest player when it reaches the limit.

![The Godot demo shows six playable shop sounds, with the Three coins button selected and its playback confirmed below the controls.](docs/preview.png)

## Try the sound shelf

Download the **demo ZIP** from the [latest release](https://github.com/VpitonAI/pocket-counter-godot/releases/latest), extract it, import `project.godot` and press **F5**. The example was tested with Godot 4.6.2.

| Key | Shop gesture |
| --- | --- |
| 1 | Set down a wooden tray |
| 2 | Turn a ledger page |
| 3 | Put down a potion vial |
| 4 | Count three coins |
| 5 | Open a canvas pouch |
| 6 | Confirm a sale |
| R | Play one of the six at random |

Each numbered pad plays one take from the free sampler. **R** shuffles all six sounds and skips the one it just played. The five material sounds use edited recordings. The sixth is a designed sale confirmation cue. All six WAVs are stereo 48 kHz, 24-bit PCM. The complete *Pocket Counter — Inventory & Shop Foley* library has three takes for each of 24 gestures. [Hear the collection](https://sounds.pitonrecords.com/)

## Use the player in a project

1. Unzip the **addon ZIP** from the release into your project root. You should have `res://addons/pocket_counter/pocket_counter_player.gd`.
2. In the scene tree, add a `PocketCounterPlayer` node. In its **Gestures** array, create a `PocketCounterGesture`, set its **Id** to `page_turn` and drag your audio streams into **Takes**. Use a distinct ID for each gesture.
3. Attach this script to a `Button` with the player as its child. Give the child the name `PocketCounterPlayer`.

```gdscript
extends Button

@onready var foley: PocketCounterPlayer = $PocketCounterPlayer

func _ready() -> void:
    pressed.connect(_turn_page)

func _turn_page() -> void:
    foley.play_gesture(&"page_turn")
```

`play_gesture()` returns the selected `AudioStream`, or `null` for an unknown or empty gesture. A one-take gesture can retrigger on every click. Each gesture keeps its own history, and duplicate references to a stream count as one take. Set **Bus** to an audio bus in your project and **Max Voices** to cap simultaneous playback. **Volume Db** sets the gain of newly triggered sounds. Call `stop_all()` to silence every active voice.

## Reproduce the check

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/smoke.gd
```

The included test loads the six WAVs, triggers the pads and keyboard controls, and checks shuffle history, missing streams and voice limits.

## Licenses and production

The GDScript and project documentation use the [MIT license](LICENSE). The six finished demo WAVs have a [separate audio license](demo/audio/LICENSE.txt). You can edit and embed them in commercial games. The underlying recordings retain their CC0 or public-domain terms.

The [audio credits](demo/audio/SOURCES.txt) identify the source recordings, their creators and their licenses. The project used AI assistance for implementation, sound editing, synthesis and documentation.
