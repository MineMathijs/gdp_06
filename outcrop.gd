extends StaticBody3D

@export var max_interacts: int = 3
var interact_count: int = 0

var aluminium = preload("res://aluminium.tscn")
var glass = preload("res://glass.tscn")
var gold = preload("res://gold.tscn")


func interact():
	interact_count += 1
	print("Interacted:", interact_count)
	
	if interact_count >= max_interacts:
		break_stone()


func break_stone():
	print("Stone Broke")
	drop_random_item()
	queue_free()


func drop_random_item():
	var options = [aluminium, glass, gold]
	var scene_to_spawn = options[randi() % options.size()]
	
	var item = scene_to_spawn.instantiate()
	
	item.global_transform.origin = global_transform.origin
	get_tree().current_scene.add_child(item)
	
	#if item is RigidBody3D:
	#	item.apply_impulse(Vector3(0, 1, 0))
