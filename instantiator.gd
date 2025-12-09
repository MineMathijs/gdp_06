extends Node3D

var packed_scene = preload("res://Scenes/Cube.tscn")
var rng = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready():
	for i in range(100):
		var radius = rng.randf_range(30, 70)
		var theta = rng.randf_range(0, 2*PI)
		var phi = rng.randf_range(-0.8*PI, 0.8*PI)
		var size = 0.8
		_instantiate(rng, radius, theta, phi, size)
	for i in range(200):
		var radius = rng.randf_range(30, 140)
		var theta = rng.randf_range(0, 2*PI)
		var phi = rng.randf_range(-0.8*PI, 0.8*PI)
		var size = 0.3
		_instantiate(rng, radius, theta, phi, size)
		
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _instantiate(rng, radius, theta, phi, size):
	
	var instance = packed_scene.instantiate()
	
	radius *= rng.randf_range(0.8, 1.2)
	size * rng.randf_range(0.7, 1.3)
	
	var height = rng.randf_range(-20, 20)
	
	instance.position = Vector3(radius * sin(theta) *cos(phi), radius * sin(theta)*sin(phi), radius*cos(theta))
	
	add_child(instance)
