extends CharacterBody3D

@export var MoveSpeed: float = 1.0
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@export var damage := 10

@onready var progress_bar: ProgressBar = $"../CanvasLayer/ProgressBar"
@onready var timer: Timer = $"../Timer"


var player: CharacterBody3D = null
var player_in_range := false

func _ready() -> void:
	player = get_tree().get_nodes_in_group("Player")[0]

func _process(delta: float) -> void:
	navigation_agent.set_target_position(player.global_position)
	if progress_bar.value <= 0:
		die()
		

func _physics_process(delta: float) -> void:
	process_move()

func process_move() -> void:
	if navigation_agent.is_navigation_finished():
		return
	
	var next_position: Vector3 = navigation_agent.get_next_path_position()
	var dir: Vector3 = (Vector3(next_position.x, global_position.y, next_position.z) - global_position).normalized()
	
	velocity = dir * MoveSpeed
	velocity.y = 0.0
	# velocity = global_position.direction_to(next_position) * MoveSpeed
	
	move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		timer.start()
	pass # Replace with function body.


func _on_area_3d_body_exited(body: Node3D) -> void:
	pass # Replace with function body.


func _on_timer_timeout() -> void:
	progress_bar.value -= 30
	pass # Replace with function body.


func die() -> void:
	get_tree().quit()
