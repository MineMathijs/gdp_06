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
	
	if Input.is_action_pressed("move_back"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_forward"):
		input_dir.y += 1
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

#inventory
var inventory_open: bool = false

func _input(event: InputEvent) -> void:
	#inventory
	if inventory_open and event is InputEventMouseMotion:
		return
		
	if event is InputEventMouseMotion:
		rotation_input -= event.relative.x * mouse_sensitivity
		tilt_input -= event.relative.y * mouse_sensitivity
		
	if event.is_action_pressed("exit"):
		get_tree().quit()


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	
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


#interact with stones
@onready var interact_ray: RayCast3D = $Marker3D/Camera3D/RayCast3D

func _process(_delta):
	_handel_interaction()
	
	if Input.is_action_just_pressed("drop") and hovered_slot_index != -1:
		print("pressed drop key")
		drop_hovered_item()


func _handel_interaction():
	if interact_ray.is_colliding():
		var target = interact_ray.get_collider()
		
		if target != null and Input.is_action_just_pressed("interact"):
			#to break outcrops
			if target.has_method("interact"):
				target.interact()
				return
			
			#for inventory system
			if target.has_method("get_material_name"):
				store_items(target)
				return


#inventory
@export var inv: Inv
@export var aluminium_item: InvItem
@export var glass_item: InvItem
@export var gold_item: InvItem

var hovered_slot_index: int = -1


func store_items(item):
	var item_name = item.get_material_name()
	var resource_item: InvItem = null
	
	match item_name:
		"aluminium": resource_item = aluminium_item
		"glass": resource_item = glass_item
		"gold": resource_item = gold_item
	
	if resource_item:
		inv.insert(resource_item)
	item.queue_free()


func drop_hovered_item():
	if hovered_slot_index < 0 or hovered_slot_index >= inv.slots.size():
		return
	
	var slot = inv.slots[hovered_slot_index]
	if not slot.item:
		return
		
	var item_res: InvItem = slot.item
	var dropped_scene: PackedScene = item_res.scene
	
	inv.remove_item_at(hovered_slot_index)
	
	if dropped_scene:
		var dropped = dropped_scene.instantiate()
		var spawn_pos = global_transform.origin + -global_transform.basis.z * 2
		get_tree().current_scene.add_child(dropped)
		dropped.global_transform.origin = spawn_pos
