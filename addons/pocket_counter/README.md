# Pocket Counter player

Add a `PocketCounterPlayer` node to your Godot 4 scene. Under **Gestures**, create a `PocketCounterGesture`, give it a unique **Id**, and add audio streams to **Takes**. Call `play_gesture(&"your_id")` on the node. A gesture with multiple distinct streams avoids repeating its previous stream. A single take retriggers normally.

The **Max Voices** property limits overlapping one-shots. Configure **Bus** and **Volume Db** in the inspector. `stop_all()` stops all active voices.

Code is MIT-licensed. The optional demo project and six sounds are available in the [project releases](https://github.com/VpitonAI/pocket-counter-godot/releases).

The full sound library contains 24 inventory and shop gestures with three takes each. [Preview Pocket Counter](https://pocket-counter.vincentpiton.workers.dev/)
