extends CharacterBody3D

@export var speed = 12
@export var fall_acceleration = 75
@export var jump_impulse = 20
@export var mouse_sensitivity = 0.5

@export var tilt_limit_lower := deg_to_rad(-90.0)
@export var tilt_limit_upper := deg_to_rad(90.0)
@export var camera_controller: Camera3D

var target_velocity = Vector3.ZERO
var mouse_input: bool = false
var mouse_rotation: Vector3
var rotation_input: float
var tilt_input: float
var player_rotation: Vector3
var camera_rotation: Vector3

func _physics_process(delta: float) -> void:
	var input_dir = Vector3.ZERO

	if Input.is_action_pressed("move_forward"):
		input_dir.y += 1
	if Input.is_action_pressed("move_back"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
		
	var direction: Vector3 = Vector3.ZERO
		
	if input_dir != Vector3.ZERO:
		input_dir = input_dir.normalized()
		
		var forward : Vector3 = -basis.z
		var right : Vector3 = basis.x
		
		direction = (forward * input_dir.y + right * input_dir.x).normalized()
		
		$Pivot.basis = Basis.looking_at(direction, Vector3.UP)
	
	target_velocity.x = direction.x * speed
	target_velocity.z = direction.z * speed
		
	if not is_on_floor():
		target_velocity.y -= (fall_acceleration * delta)
		
	if Input.is_action_pressed("move_jump") and is_on_floor():
		target_velocity.y = jump_impulse
		
	velocity = target_velocity
	move_and_slide()
	_update_camera(delta)
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation_input -= event.relative.x * mouse_sensitivity
		tilt_input -= event.relative.y * mouse_sensitivity
		
	if event.is_action_pressed("exit"):
		get_tree().quit()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	#timer for light increase and decrease
	add_child(light_timer)
	light_timer.wait_time = 1
	light_timer.timeout.connect(_on_light_tick)
	light_timer.start()
	
	#progress bar
	progress_bar.max_value = max_light
	progress_bar.min_value = min_light
	progress_bar.value = light
	
	
func _update_camera(delta):
	
	mouse_rotation.x += tilt_input * delta
	mouse_rotation.x = clamp(mouse_rotation.x, tilt_limit_lower, tilt_limit_upper)
	mouse_rotation.y += rotation_input * delta
	
	player_rotation = Vector3(0.0, mouse_rotation.y, 0.0)
	camera_rotation = Vector3(mouse_rotation.x, 0.0, 0.0)
	
	camera_controller.transform.basis = Basis.from_euler(camera_rotation)
	camera_controller.rotation.z = 0.0	
	
	global_transform.basis = Basis.from_euler(player_rotation)
	
	rotation_input = 0
	tilt_input = 0
	
	
#health system
var max_light: int = 60
var min_light: int = 0
var light: int = 10
var in_light: bool = false
var light_decrease: int = 1
var light_increase: int = 3

@onready var light_timer := Timer.new()
@onready var progress_bar: ProgressBar = $"../CanvasLayer/ProgressBar"

func _on_light_tick():
	if in_light:
		light = min(light + light_increase, max_light)
	else:
		light = max(light - light_decrease, min_light)
	print(light)
	$"../CanvasLayer/ProgressBar".set_light_value(light)
	progress_bar.value = light
	
	if light <= 0:
		die()




func die():
	get_tree().change_scene_to_file("res://main_menu.tscn")

#mirror move
var held_mirror: Node = null
var max_pickup_range: float = 5.0


func _process(_delta):
	if Input.is_action_just_pressed("interact"):
		if held_mirror:
			_place_mirror()
		else:
			_pick_mirror()


func _pick_mirror():
	var cam := camera_controller
	if cam == null:
		print("camera not assigned")
		return
	
	var from = cam.global_transform.origin
	var to = from + cam.global_transform.basis.z * -max_pickup_range
	
	var space = get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.from = from
	query.to = to
	query.exclude = [self]
	
	var result = space.intersect_ray(query)
	if result and result.collider.is_in_group("light_source"):
		held_mirror = result.collider
		held_mirror.drag(cam)
		print("picked up mirro")


func _place_mirror():
	if held_mirror:
		held_mirror.place_mirror()
		print("placed mirror")
		held_mirror = null
