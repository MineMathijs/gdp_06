extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	main_buttons.visible = true
	options.visible = false
	credits.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pass # Replace with function body.

@onready var main_buttons: VBoxContainer = $MainButtons
@onready var options: Panel = $Options
@onready var credits: Panel = $Credits


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	print("Start pressed")
	$AudioStreamPlayer.play()
	get_tree().change_scene_to_file("res://mirror_move.tscn")
	pass # Replace with function body.


func _on_options_pressed() -> void:
	print("Options pressed")
	main_buttons.visible = false
	options.visible = true
	pass # Replace with function body.


func _on_exit_pressed() -> void:
	get_tree().quit()
	pass # Replace with function body.
	

func _on_button_mouse_entered() -> void:
	$MainButtons/Button/start_sound.play()
	pass # Replace with function body.


func _on_button_2_mouse_entered() -> void:
	$MainButtons/Button2/options_sound.play()
	pass # Replace with function body.


func _on_button_3_mouse_entered() -> void:
	$MainButtons/Button3/exit_sound.play()
	pass # Replace with function body.


func _on_back_options_pressed() -> void:
	_ready()
	pass # Replace with function body.


func _on_back_mouse_entered() -> void:
	$Options/back/back_sound.play()
	pass # Replace with function body.


func _on_credits_pressed() -> void:
	main_buttons.visible = false
	credits.visible = true
	print("Credits pressed")
	
	pass # Replace with function body.


func _on_button_4_mouse_entered() -> void:
	$MainButtons/Button4/credits_sound.play()
	pass # Replace with function body.


func _on_back_credits_pressed() -> void:
	_ready()
	pass # Replace with function body.


func _on_back_credits_mouse_entered() -> void:
	$Credits/back/back_crd_sound.play()
	pass # Replace with function body.
