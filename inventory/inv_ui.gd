extends Control

@export var inv: Inv
@onready var slots: Array = $NinePatchRect/GridContainer.get_children()
@onready var crosshair = $"../crosshair"

var is_open: bool = false

var start_index: int = -1
var dragged_item = null

@onready var drag_icon: TextureRect = $drag_icon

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
	
	if drag_icon.visible:
		var mouse = get_viewport().get_mouse_position()
		drag_icon.global_position = mouse - drag_icon.size * 0.5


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
	var slot_item = inv.slots[index].item
	if start_index == -1:
		if inv.slots[index].item == null:
			print("empty slot, ignoring")
			return
			
		start_index = index
		dragged_item = slot_item
		print("start index: ", start_index)
		
		inv.slots[index].item = null
		inv.update.emit()
		
		drag_icon.texture = slot_item.texture
		drag_icon.visible = true
	else:
		var end_index = index
		print("end index: ", end_index)
		_finish_drag(end_index)


func _finish_drag(end_index):
	if start_index == end_index:
		inv.slots[start_index].item = dragged_item
		inv.update.emit()
	else:
		var temp = inv.slots[end_index].item
		inv.slots[end_index].item = dragged_item
		inv.slots[start_index].item = temp
		inv.update.emit()
	
	start_index = -1
	dragged_item = null
	drag_icon.visible = false
	
	print("placed in: ", end_index)
