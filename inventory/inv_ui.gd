extends Control

@export var inv: Inv
@onready var slots: Array = $NinePatchRect/GridContainer.get_children()
@onready var crosshair = $"../crosshair"

var is_open: bool = false

var start_index: int = -1

func _ready():
	inv.update.connect(update_slots)
	
	for i in range(slots.size()):
		slots[i].slot_index = i
		slots[i].inv = inv
		slots[i].connect("slot_clicked", _on_slot_clicked)
		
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


func _on_slot_clicked(index):
	if start_index == -1:
		if inv.slots[index].item == null:
			print("empty slot, ignoring")
			return
			
		start_index = index
		print("start index: ", start_index)
	else:
		var end_index = index
		print("end index: ", end_index)
		_swap(start_index, end_index)
		start_index = -1


func _swap(start, end):
	if start == end:
		print("same slot, not swap")
		return
	
	print("swapping", start, end)
	var temp = inv.slots[start].item
	inv.slots[start].item = inv.slots[end].item
	inv.slots[end].item = temp
	
	inv.update.emit()
