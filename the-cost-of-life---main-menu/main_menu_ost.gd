extends AudioStreamPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var ogg_stream = stream as AudioStreamOggVorbis
	if ogg_stream:
		ogg_stream.loop_mode = AudioStreamOggVorbis.LOOP_ENABLED
	play()
	pass # Replace with function body.
