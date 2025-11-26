extends RigidBody3D

@export var default_radius: float = 10.0
@export var radius_when_off: float = 0.0
var mirror_light: OmniLight3D
var area: Area3D
var collision_shape: CollisionShape3D
var active_light_sources: int = 0

func _ready():
	mirror_light = find_child("MirrorLight", true, true)
	area = find_child("Area3D", true, true)
	collision_shape = find_child("CollisionShape3D", true, true)

	if collision_shape and collision_shape.shape:
		collision_shape.shape = collision_shape.shape.duplicate(true)

	update_light(false)
	update_collision_radius(radius_when_off)
	call_deferred("_connect_light_sources")

func _connect_light_sources():
	var lights = get_tree().get_nodes_in_group("light_source")
	for light in lights:
		if light == self:
			continue

		var light_area: Area3D = light.find_child("Area3D", true)
		light_area.body_entered.connect(_on_light_entered)
		light_area.body_exited.connect(_on_light_exited)

func _on_light_entered(body):
	if is_same(body, self):
		active_light_sources += 1
		update_light(true)
	print(mirror_light.omni_range)

func _on_light_exited(body):
	if is_same(body, self):
		active_light_sources -= 1
		if active_light_sources <= 0:
			update_light(false)
	print(mirror_light.omni_range)

func update_light(state: bool):
	if state and mirror_light.omni_range == default_radius:
		return # already on
	if not state and mirror_light.omni_range == radius_when_off:
		return # already off

	if state:
		mirror_light.omni_range = default_radius
		call_deferred("update_collision_radius", default_radius)
	else:
		mirror_light.omni_range = radius_when_off
		call_deferred("update_collision_radius", radius_when_off)

func update_collision_radius(value: float):
	if collision_shape and collision_shape.shape is SphereShape3D:
		if collision_shape.shape.radius != value:
			collision_shape.shape.radius = value
