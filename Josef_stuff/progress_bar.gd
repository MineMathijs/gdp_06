extends ProgressBar

@onready var label = $Label

func set_light_value(value: float):
	self.value = value
	label.text = str(int(value))
