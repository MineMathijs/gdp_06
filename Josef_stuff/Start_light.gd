extends OmniLight3D


@onready var collision_shape: CollisionShape3D = find_child("CollisionShape3D", true)
@onready var area: Area3D = find_child("Area3D", true)


func _ready() -> void:
	#link the collision size to the light radius
	if collision_shape.shape is SphereShape3D:
		collision_shape.shape.radius = self.omni_range
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	

func _on_body_entered(body: Node) -> void:
	#print("player in light")
	if body.is_in_group("Player"):
		body.in_light = true
	#	print("player gains light")


func _on_body_exited(body: Node) -> void:
	#print("player not in light")
	if body.is_in_group("Player"):
		body.in_light = false
	#	print("player loses light")

	
