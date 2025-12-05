extends CharacterBody3D

"""
STUFF TO DO
- dislocate the camera from the player body (complete freecam not affected by gravity)
- Make it so the camera input vector is projected to the xy grav plane
- add smooth g_vector rotation
- (potentially) make it so the camera artificially rotates slightly when on the floor
- (potentially) make the camera tilt towards the g_vector
"""


# These are the maiplayer variables
@export var speed = 12
@export var fall_acceleration = 75
@export var jump_impulse = 20
@export var mouse_sensitivity = 0.5

var target_velocity = Vector3.ZERO # The velocity that the player aims to get to

# Variables to do with mouse input
var mouse_input: bool = false 
var mouse_rotation: Vector3
var rotation_input: float
var tilt_input: float

var player_rotation: Vector3 # The player body's main rotation, separate from the character3D and the camera
var floorCounter = 12 #simple timer to make the player stick to the floor

#Camera variables
@export var camera_controller: Camera3D
@export var tilt_limit_lower := deg_to_rad(-90.0)
@export var tilt_limit_upper := deg_to_rad(90.0)
var cam_x= Vector3(1, 0, 0)
var cam_y= Vector3(0, 1, 0)
var cam_z= Vector3(0, 0, -1)

@export var g_vector_des = Vector3(0, -1, 0) # The desired g_vector that other objects call to the player
var g_vector = Vector3(0, -1, 0) # The player's actual g vector
var g_angle = 0
@export var g_magnitude = 1.0
@export var IsPointingToOrigin = true
@export var origin: Node3D
var g_vector_x = Vector3(0.9, 0, 0)
var g_vector_z = Vector3(0, 0, 1)
var g_spherical = Vector2(0, 0)

#The player's horizontal (movement) and vertical (jump and grav) movement
var vel_vertical = Vector3(0, 0, 0)

#The player's node that stores its rotation
@export var player_marker: Node3D

#Inventory
var hotslot: Node3D
var interact_trigger = 0

# other markers
@onready var X_marker = $X_Marker
@onready var Z_marker = $Z_Marker
@onready var Y_marker = $Y_marker
@onready var X_marker_cam = $X_Marker_cam
@onready var Z_marker_cam = $Z_Marker_cam
@onready var Y_marker_cam = $Y_marker_cam
@onready var global_marker = $"../GlobalMarker"

# Light and HP
@onready var lightcheck = $lightcheck
@export var star: StaticBody3D
@export var light_emitters: Array[Node3D] = []
var health = 100

#Debug variables
var roll_angle = 0
var debug = false
var rad_angle = PI/2
var hyper_jump = 0

func _physics_process(delta: float) -> void:
		
	g_angle = g_vector_des.angle_to(g_vector) # angle for detecting radical changes in g_vector
		
	# Handle everything with the transferred coordinate axes
	if IsPointingToOrigin:
		g_vector_des =  (origin.position - self.position)
		g_magnitude = 0.8/sqrt(sqrt(g_vector_des.dot(g_vector_des)))
		
	var camera_vector_small = (g_vector_des - g_vector_des.project(g_vector.cross(cam_z))).normalized() - g_vector.normalized()		

	g_vector = g_vector_des
		
	g_vector = g_vector.normalized()
	
	var g_x_cross = (g_vector.cross(g_vector_x)).normalized()
	
	if g_vector == Vector3(1, 0, 0) or g_vector == Vector3(-1, 0, 0):
		g_vector_x = Vector3(0, 1, 0)
	else:
		g_vector_x = g_vector_x.rotated(g_x_cross, PI/2 - g_vector.angle_to(g_vector_x)).normalized()
	
	g_vector_z = g_vector.rotated(g_vector_x, PI/2)
	
	self.up_direction = -g_vector
	
	Y_marker.position = g_vector * 1.2
	Z_marker.position = -g_vector_z * 1.2
	X_marker.position = g_vector_x * 1.2
		
	var input_dir = Vector3.ZERO
	
	player_marker.basis.x = g_vector_x
	player_marker.basis.y = -g_vector
	player_marker.basis.z = g_vector_z


	"CAMERA BS"

	if g_angle > PI/12:
		rad_angle = cam_y.angle_to((cam_y.project(g_vector) + cam_y.project(cam_z)).normalized())


	if camera_vector_small.length() < 0.04:
		cam_z = (cam_z - camera_vector_small).normalized()
	cam_z = cam_z.rotated(g_vector, -rotation_input * 0.02)
	
	if cam_z.angle_to(-g_vector) > 0.05 and tilt_input < 0:
		cam_z = cam_z.rotated(cam_z.cross(g_vector).normalized(), tilt_input * 0.02)
	if cam_z.angle_to(g_vector) > 0.05 and tilt_input > 0:
		cam_z = cam_z.rotated(cam_z.cross(g_vector).normalized(), tilt_input * 0.02)

	var cam_y_shouldbe = -g_vector.rotated(cam_z.cross(-g_vector).normalized(), PI/2 - cam_z.angle_to(-g_vector))
	
	cam_y = cam_y.rotated(cam_z.cross(cam_y).normalized(), PI/2 - cam_y.angle_to(cam_z))
	
	if cam_y.signed_angle_to(cam_y_shouldbe, cam_z) > 30 * PI/180:
		cam_y = cam_y.rotated(cam_z, cam_y.signed_angle_to(cam_y_shouldbe, cam_z)/20)
	else:
		cam_y = cam_y.rotated(cam_z, cam_y.signed_angle_to(cam_y_shouldbe, cam_z)/5)
	
	cam_x = cam_y.cross(cam_z)
	
	
	"MARKERS"
	
	Z_marker_cam.position = cam_z
	Y_marker_cam.position = cam_y
	X_marker_cam.position = cam_y_shouldbe
	


	camera_controller.basis.x = cam_x
	camera_controller.basis.y = cam_y
	camera_controller.basis.z = cam_z
	
	# Handle inputs	
	
	if Input.is_action_pressed("move_back"):
		input_dir += (cam_z.project(g_vector_x) + cam_z.project(g_vector_z)).normalized()
	if Input.is_action_pressed("move_forward"):
		input_dir -= (cam_z.project(g_vector_x) + cam_z.project(g_vector_z)).normalized()
	if Input.is_action_pressed("move_left"):
		input_dir -= (cam_x.project(g_vector_x) + cam_x.project(g_vector_z)).normalized()
	if Input.is_action_pressed("move_right"):
		input_dir += (cam_x.project(g_vector_x) + cam_x.project(g_vector_z)).normalized()
	if Input.is_action_pressed("move_up"):
		pass
	if Input.is_action_pressed("move_up_2"):
		debug = true
	if Input.is_action_pressed("move_down_2"):
		debug = false	
	if Input.is_action_pressed("interact"):
		if hotslot == null and interact_trigger == 0:
			_tractor_beam(cam_z)
		if interact_trigger == 2:
			hotslot.get_node_or_null("CollisionShape3D").disabled = false
			hotslot = null
			interact_trigger = -1
	elif interact_trigger == 1 or interact_trigger == -1:
		interact_trigger += 1
	if interact_trigger > 0:
		_move_hotlsot(hotslot)

	if input_dir == Vector3.ZERO:
		vel_vertical = vel_vertical.project(g_vector)


	vel_vertical += g_vector * g_magnitude

	if not is_on_floor():
		floorCounter -= 1
	else:
		floorCounter = 12
		vel_vertical = Vector3(0, 0, 0)
	
	if floorCounter > 0:
		input_dir /= 2
		
	if Input.is_action_pressed("shift") and Input.is_action_pressed("move_jump") and floorCounter > 0:
		print("MI BOMBO")
		vel_vertical -= g_vector * jump_impulse * 2.5
		floorCounter = 0
	
	if Input.is_action_pressed("move_jump") and floorCounter > 0:
		vel_vertical -= g_vector * jump_impulse
		floorCounter = 0
		
		
	
	
	target_velocity = input_dir * speed

	target_velocity += vel_vertical
	velocity = target_velocity
	
	if debug == false:
		move_and_slide()
	
	_update_camera(delta)
	
	"Light Functions"
	
	if _isinlight(light_emitters) == true:
		health += 1
	else:
		health -= 0.05
	health = clamp(health, 0, 100)
	print(health)


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	light_emitters.append(star)
	
	#add_child(light_timer)
	#light_timer.wait_time = 1
	#light_timer.timeout.connect(_on_light_tick)
	#light_timer.start()
	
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
	rotation_input = 0
	tilt_input = 0

func _isinlight(light_emitters):
	var is_in_light = false
	var space_state = get_world_3d().direct_space_state

	var query := PhysicsRayQueryParameters3D.new()
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.from = self.position
	
	for emitter in light_emitters:
		
		#print(" ")
		#print(emitter)
		
		query.to = emitter.position
		
		if emitter.get_scene_file_path() == "res://Scenes/satellite.tscn":
			query.to += emitter.transform.basis.x * 0.8
			#print((self.position - query.to).angle_to(emitter.transform.basis.x))
			if (self.position - query.to).angle_to(emitter.transform.basis.x) > 16 * PI/180 and (self.position - query.to).length() > 1	:
				continue
		
		var result := space_state.intersect_ray(query)
		if not(result.size() > 0):
			is_in_light = true
	#print("light: ", is_in_light)
	return is_in_light

func _tractor_beam(cam_z):
	var space_state = get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collide_with_areas = true
	ray.collide_with_bodies = true
	ray.from = self.position
	ray.to = self.position - cam_z*50
	var res = space_state.intersect_ray(ray)
	if not res.is_empty():
		res = res.collider
		#print(res)
		#If it's far away
		if res is RigidBody3D:
			res.apply_impulse(cam_z, Vector3(0, 0, 0))
			
		if res.is_in_group("pickup") and (res.position - self.position).length() < 3:
			hotslot = res
			hotslot.linear_velocity = Vector3(0, 0, 0)
			hotslot.angular_velocity = Vector3(0, 0, 0)
			interact_trigger = 1

func _move_hotlsot(hotslot):
	var collider = hotslot.get_node_or_null("CollisionShape3D")
	collider.disabled = true
	hotslot.position = self.position - cam_z*2 - cam_y * 0.5
	hotslot.transform.basis.x = -cam_z
	hotslot.transform.basis.y = cam_y
	hotslot.transform.basis.z = cam_x
	#print(collider)
















"""
#FROM HERE ON ITS JOSEFS STUFF
	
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
	#print(light)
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
			pass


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
		print(held_mirror)
		held_mirror.drag(cam)
		#print("picked up mirror")


func _place_mirror():
	if held_mirror:
		held_mirror.place_mirror()
		print("placed mirror")
		held_mirror = null
"""
