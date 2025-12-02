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
var pitch_angle = 0 # around x and z
var yaw_angle = 0 # around y axis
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


#The player's node that stores its rotation
@export var player_marker: Node3D

# other markers
@onready var X_marker = $X_Marker
@onready var Z_marker = $Z_Marker
@onready var Y_marker = $Y_marker
@onready var X_marker_cam = $X_Marker_cam
@onready var Z_marker_cam = $Z_Marker_cam
@onready var Y_marker_cam = $Y_marker_cam

#Debug variables
var roll_angle = 0
var debug = false
var rad_angle = PI/2

func _physics_process(delta: float) -> void:
	
	g_angle = g_vector_des.angle_to(g_vector) # angle for detecting radical changes in g_vector
	
	#var camera_angle_small = g_vector.angle_to(g_vector_des - g_vector_des.project(g_vector.cross(cam_z).normalized()))
	#var camera_angle_small = g_vector.angle_to(g_vector_des)
	#var camera_angle_small = cam_z.angle_to(-g_vector_des) - cam_z.angle_to(-g_vector)
	
	
	#cam_z -= (g_vector_des - g_vector_des.project(g_vector.cross(cam_z))).normalized() - g_vector.normalized()

	
	#Gets the magnitude of the y-component from the previous physics iteration
	var vel_projected = target_velocity.project(g_vector)
	var velocity_magn_y = vel_projected.length() * round(vel_projected.normalized().dot(g_vector))
	
	
	
	# Handle everything with the transferred coordinate axes
	if IsPointingToOrigin:
		g_vector_des =  (origin.position - self.position)
		g_magnitude = 6/sqrt(sqrt(g_vector_des.dot(g_vector_des)))
		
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
	
	# Handle inputs	
	
	var input_dir = Vector3.ZERO
	
	player_marker.basis.x = g_vector_x
	player_marker.basis.y = -g_vector
	player_marker.basis.z = g_vector_z
	
	print(g_vector)
	

		#pitch_angle = cam_z.angle_to(-g_vector)
		#yaw_angle = (cam_z.project(g_vector_x) + cam_z.project(g_vector_z)).normalized().angle_to(g_vector_z)
	"""
	cam_z = Vector3(0, 0, -1).rotated(Vector3(0, 1, 0), yaw_angle).normalized()
	cam_y = -g_vector
	cam_z = g_vector_z
	"""
	#cam_y = cam_y.rotated(cam_z, (PI - cam_y.angle_to(g_vector))/1000)
	






	if g_angle > PI/12:
		rad_angle = cam_y.angle_to((cam_y.project(g_vector) + cam_y.project(cam_z)).normalized())
		pitch_angle = PI/2 - cam_z.angle_to(-g_vector)
		pitch_angle = PI/2 - cam_z.angle_to(-g_vector)

		
		
		#syaw_angle = g_vector_z.signed_angle_to((cam_z.project(g_vector_x) + cam_z.project(g_vector_z)).normalized(), g_vector)
	#if debug == false:
	#	cam_z = g_vector_z.rotated(g_vector_x, -pitch_angle).normalized().rotated(g_vector, -yaw_angle)
	#	#Make EVERYTHING depend on cam_z
	#	cam_y = cam_z.rotated(g_vector.cross(cam_z).normalized(), PI/2).rotated(cam_z, roll_angle)
	#	cam_x = cam_y.cross(cam_z)
	
	#cam_z = cam_z.rotated(cam_z.cross(g_vector).normalized(), -camera_angle_small)
	if camera_vector_small.length() < 0.04:
		cam_z = (cam_z - camera_vector_small).normalized()
	cam_z = cam_z.rotated(g_vector, -rotation_input * 0.02)
	
	
	if cam_z.angle_to(-g_vector) > 0.05 and tilt_input < 0:
		cam_z = cam_z.rotated(cam_z.cross(g_vector).normalized(), tilt_input * 0.02)
	if cam_z.angle_to(g_vector) > 0.05 and tilt_input > 0:
		cam_z = cam_z.rotated(cam_z.cross(g_vector).normalized(), tilt_input * 0.02)
	"""if cam_z.angle_to(-g_vector) < 0.174:
		cam_z.rotated(cam_z.cross(-g_vector).normalized(), 0.04)
	if cam_z.angle_to(g_vector) < 0.174:
		cam_z.rotated(cam_z.cross(g_vector).normalized(), 0.04)"""

	#var cam_y_shouldbe = (cam_y - cam_y.project(cam_z.cross(g_vector).normalized())).normalized() 
	var cam_y_shouldbe = -g_vector.rotated(cam_z.cross(-g_vector).normalized(), PI/2 - cam_z.angle_to(-g_vector))
	
	#cam_y = cam_z.rotated(g_vector.cross(cam_z).normalized(), PI/2).rotated(cam_z, roll_angle) OLD
	#cam_y = cam_z.rotated(Vector3(0, -1, 0).cross(cam_z).normalized(), PI/2).rotated(cam_z, roll_angle) OLD
	
	
	cam_y = cam_y.rotated(cam_z.cross(cam_y).normalized(), PI/2 - cam_y.angle_to(cam_z))
	#var y_shouldbe_angle = acos(cam_y.dot(cam_y_shouldbe)/(cam_y.length() * cam_y_shouldbe.length()))
	#cam_y = cam_y.rotated(cam_z, y_shouldbe_angle)
	#cam_y = cam_y.rotated(cam_z)
	if cam_y.signed_angle_to(cam_y_shouldbe, cam_z) > 30 * PI/180:
		cam_y = cam_y.rotated(cam_z, cam_y.signed_angle_to(cam_y_shouldbe, cam_z)/20)
	else:
		cam_y = cam_y.rotated(cam_z, cam_y.signed_angle_to(cam_y_shouldbe, cam_z)/5)
	
	cam_x = cam_y.cross(cam_z)
	
	
	
	
	Z_marker_cam.position = cam_z
	Y_marker_cam.position = cam_y
	X_marker_cam.position = cam_y_shouldbe
	


	camera_controller.basis.x = cam_x
	camera_controller.basis.y = cam_y
	camera_controller.basis.z = cam_z
	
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

	
	
	#XYZ markers

	
	
	
	
	
		
	#input_dir = input_dir.rotated(g_vector, yaw_angle)
	
	
	if not is_on_floor():
		velocity_magn_y += fall_acceleration * delta * g_magnitude
		floorCounter -= 1
	else:
		floorCounter = 12
	
	if floorCounter > 0:
		input_dir /= 2
	"""
	if Input.is_action_pressed("move_down") and floorCounter > 0:
		velocity_magn_y = -jump_impulse * 2
	"""
	if Input.is_action_pressed("move_jump") and floorCounter > 0:
		velocity_magn_y= -jump_impulse
		floorCounter = 0
	
	target_velocity = input_dir * speed
	
	
	
	target_velocity += g_vector * velocity_magn_y
	velocity = target_velocity
	
	if debug == false:
		move_and_slide()
	
	#pitch_angle = clamp(pitch_angle, -PI/2, PI/2)
	
	
		
		
	"""
	var cam_z = Vector3(0, 0, -1).rotated(Vector3(0, 1, 0), yaw_angle).normalized()
	cam_z = cam_z.rotated(cam_z.cross(Vector3(0, 1, 0)).normalized(), -pitch_angle).normalized()
	var cam_y = Vector3(-sin(yaw_angle)*sin(-pitch_angle), -cos(-pitch_angle), -sin(-pitch_angle)*cos(yaw_angle))
	var cam_x = cam_z.cross(cam_y)
	"""
	
	#camera_controller.basis.x = cam_x
	#camera_controller.basis.y = cam_y
	#camera_controller.basis.z = -cam_zo
	
	#camera_controller.transform.basis = cam_basis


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
	#pitch_angle -= tilt_input * 0.02
	
	rotation_input = 0
	tilt_input = 0
