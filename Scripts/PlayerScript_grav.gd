extends CharacterBody3D

# Main varaibles
@export var speed = 12
@export var fall_acceleration = 75
@export var jump_impulse = 20
@export var mouse_sensitivity = 0.5
var target_velocity = Vector3.ZERO
var mouse_input: bool = false
var mouse_rotation: Vector3
var rotation_input: float
var tilt_input: float
var player_rotation: Vector3
var camera_rotation: Vector3

#Camera variables
@export var camera_controller: Camera3D
var pitch_angle = 0 # around x and z
var yaw_angle = 0 # around y axis
@export var tilt_limit_lower := deg_to_rad(-90.0)
@export var tilt_limit_upper := deg_to_rad(90.0)


@export var g_vector = Vector3(0, 1, 0)
@export var origin: Node3D
var g_vector_x = Vector3(1, 0, 0)
var g_vector_z = Vector3(0, 0, 1)
var g_spherical = Vector2(0, 0)
var g_magnitude: float # WORK ON THIS


#The player's node that stores its rotation
@export var player_marker: Node3D

# other markers
@onready var X_marker = $PlayerMarker/X_Marker
@onready var Z_marker = $PlayerMarker/Z_Marker
@onready var Y_marker = $PlayerMarker/Y_marker





func _physics_process(delta: float) -> void:
	
	#Gets the magnitude of the y-component from the previous physics iteration
	
	var vel_projected = target_velocity.project(g_vector)
	var velocity_magn_y = vel_projected.length() * round(vel_projected.normalized().dot(g_vector))




	# Handle everything with the transferred coordinate axes

	var input_dir = Vector3.ZERO
	
	g_vector =  (origin.position - self.position)
	g_magnitude = 3/sqrt(sqrt(g_vector.dot(g_vector)))
	g_vector = g_vector.normalized()
	print(g_magnitude)
	
	var g_x_cross = g_vector.cross(g_vector_x).normalized()
	
	g_vector_x = g_vector_x.rotated(g_x_cross, PI/2 - g_vector.angle_to(g_vector_x))
	
	g_vector_z = g_vector.rotated(g_vector_x, PI/2)
	
	
	self.up_direction = -g_vector
	
	Y_marker.position = -g_vector * 1.2
	Z_marker.position = g_vector_z * 1.2
	X_marker.position = g_vector_x * 1.2
			
			
	# Handle inputs	
	
	if Input.is_action_pressed("move_back"):
		input_dir += g_vector_z
	if Input.is_action_pressed("move_forward"):
		input_dir -= g_vector_z
	if Input.is_action_pressed("move_left"):
		input_dir += g_vector_x
	if Input.is_action_pressed("move_right"):
		input_dir -= g_vector_x
	if Input.is_action_pressed("move_up"):
		yaw_angle += 0.1
	if Input.is_action_pressed("move_down"):
		yaw_angle -= 0.1
	if Input.is_action_pressed("move_up_2"):
		pitch_angle += 0.1
	if Input.is_action_pressed("move_down_2"):
		pitch_angle -= 0.1
	
	
	#XYZ markers
	player_marker.basis.x = g_vector_x
	player_marker.basis.y = g_vector
	player_marker.basis.z = g_vector_z
	
	input_dir = input_dir.rotated(g_vector, yaw_angle)
	
	target_velocity = input_dir * speed
	
	if not is_on_floor():
		velocity_magn_y += fall_acceleration * delta * g_magnitude
	
	if Input.is_action_pressed("move_jump") and is_on_floor():
		velocity_magn_y= -jump_impulse
		
	target_velocity += g_vector * velocity_magn_y
	velocity = target_velocity

	move_and_slide()

	pitch_angle = clamp(pitch_angle, -PI/2, PI/2)
	
	var cam_z = Vector3(0, 0, -1).rotated(Vector3(0, 1, 0), yaw_angle).normalized()
	cam_z = cam_z.rotated(cam_z.cross(Vector3(0, 1, 0)).normalized(), -pitch_angle).normalized()
	var cam_y = Vector3(-sin(yaw_angle)*sin(-pitch_angle), -cos(-pitch_angle), -sin(-pitch_angle)*cos(yaw_angle))
	var cam_x = cam_z.cross(cam_y)
	camera_controller.basis.x = cam_x
	camera_controller.basis.y = cam_y
	camera_controller.basis.z = -cam_z
	
	
	Z_marker.position = cam_z
	Y_marker.position = cam_y
	X_marker.position = cam_x



	_update_camera(delta)
	
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("exit"):
		get_tree().quit()
		
func _unhandled_input(event: InputEvent) -> void:
	mouse_input = event is InputEventMouseMotion
	if mouse_input:
		rotation_input = -event.relative.x * mouse_sensitivity
		tilt_input = -event.relative.y * mouse_sensitivity
		
func _update_camera(delta):
	mouse_rotation.x += tilt_input * delta
	mouse_rotation.x = clamp(mouse_rotation.x, tilt_limit_lower, tilt_limit_upper)
	mouse_rotation.y += rotation_input * delta
	
	yaw_angle -= rotation_input * 0.02
	pitch_angle += tilt_input * 0.02
	
	rotation_input = 0
	tilt_input = 0
