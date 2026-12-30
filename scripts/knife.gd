extends Button
var equiped:bool = false
@onready var workst: workstation = $".."


func _on_pressed() -> void:
	if equiped:
		pass
	else:
		workst.input.bind_gesture("zigzag", workst.transform_item )
