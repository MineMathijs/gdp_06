extends CharacterBody3D


@export var MoveSpeed = 5.0
@export var JumpPower = 4.5
@export var Sensitivity = 0.005

@onready var head: Node3D = $Head


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(- event.relative.x * Sensitivity)
		head.rotate_x(- event.relative.y * Sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-70), deg_to_rad(70))


func _physics_process(delta: float) -> void:
	process_move(delta)

func process_move(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JumpPower
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * MoveSpeed
		velocity.z = direction.z * MoveSpeed
	else:
		velocity.x = move_toward(velocity.x, 0, MoveSpeed)
		velocity.z = move_toward(velocity.z, 0, MoveSpeed)

	move_and_slide()
