extends Control

@export var inv: Inv
@onready var slots: Array = $NinePatchRect/GridContainer.get_children()
@onready var crosshair = $"../crosshair"

var is_open: bool = false

func _ready():
	inv.update.connect(update_slots)
	
	for i in range(slots.size()):
		slots[i].slot_index = i
		slots[i].inv = inv
		
	update_slots()
	close()


func update_slots():
	for i in range(min(inv.slots.size(), slots.size())):
		slots[i].update(inv.slots[i])


func _process(delta):
	if Input.is_action_just_pressed("inventory"):
		if is_open:
			close()
		else:
			open()


func open():
	visible = true
	is_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	crosshair.visible = false
	
	get_tree().get_first_node_in_group("player").inventory_open = true


func close():
	visible = false
	is_open = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	crosshair.visible = true
	
	get_tree().get_first_node_in_group("player").inventory_open = false 
