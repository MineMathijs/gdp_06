extends Resource

class_name Inv

signal update

@export var slots: Array[InvSlot]

func insert(item: InvItem):
	var empty_slots = slots.filter(func(slot): return slot.item == null)
	if not empty_slots.is_empty():
		empty_slots[0].item = item
	update.emit()


func remove_item_at(index: int):
	if index >= 0 and index < slots.size() and slots[index].item:
		slots[index].item = null
		update.emit()
