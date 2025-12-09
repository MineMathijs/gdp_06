extends CheckButton

@onready var options_sound: AudioStreamPlayer = $"../../MainButtons/Button2/options_sound"
@onready var credits_sound: AudioStreamPlayer = $"../../MainButtons/Button4/credits_sound"
@onready var back_sound: AudioStreamPlayer = $"../back/back_sound"
@onready var exit_sound: AudioStreamPlayer = $"../../MainButtons/Button3/exit_sound"
@onready var start_sound: AudioStreamPlayer = $"../../MainButtons/Button/start_sound"

var sounds: Array[AudioStreamPlayer] 

func _ready():
	sounds = [
		options_sound,
		credits_sound,
		back_sound,
		exit_sound,
		start_sound
	]

	for sound in sounds:
		if sound == null:
			print("ERROR: A sound path is wrong!")


func _on_toggled(toggled_on: bool) -> void:
	print("Toggle pressed:", toggled_on)
	options_sound.stream_paused = toggled_on
	pass # Replace with function body.
