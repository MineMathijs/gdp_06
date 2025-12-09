extends Panel

@onready var item_visual: Sprite2D = $CenterContainer/Panel/item_display

var has_item: bool = false
var slot_index: int = -1
var inv: Inv = null

signal slot_clicked(index)

func update(slot: InvSlot):
	if not slot.item:
		has_item = false
		item_visual.visible = false
	else:
		has_item = true
		item_visual.visible = true
		item_visual.texture = slot.item.texture


func _on_mouse_entered():
	if has_item:
		item_visual.visible = false
		var player = get_tree().get_first_node_in_group("player")
		if player:
			player.hovered_slot_index = slot_index


func _on_mouse_exited():
	if has_item:
		item_visual.visible = true
		var player = get_tree().get_first_node_in_group("player")
		if player and player.hovered_slot_index == slot_index:
			player.hovered_slot_index = -1

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		slot_clicked.emit(slot_index)
