extends CheckButton

@onready var start_sound: AudioStreamPlayer = $"../../MainButtons/Button/start_sound"
@onready var options_sound: AudioStreamPlayer = $"../../MainButtons/Button2/options_sound"
@onready var credits_sound: AudioStreamPlayer = $"../../MainButtons/Button4/credits_sound"
@onready var exit_sound: AudioStreamPlayer = $"../../MainButtons/Button3/exit_sound"
@onready var back_sound: AudioStreamPlayer = $"../back/back_sound"
@onready var back_crd_sound: AudioStreamPlayer = $"../../Credits/back/back_crd_sound"

var sounds: Array[AudioStreamPlayer]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sounds = [
		start_sound,
		options_sound,
		credits_sound,
		exit_sound,
		back_sound,
		back_crd_sound
	]
	
	for sound in sounds:
		print("Sound loaded: ", sound.name)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_toggled(toggled_on: bool) -> void:
	print("CheckButton toggled:", toggled_on)
	for sound in sounds:
		sound.volume_db = -80.0 if toggled_on else 0.0
	pass # Replace with function body.
