extends Button
var equiped:bool = false
@onready var workst: workstation = $".."
@export var ic: Texture2D = icon

func _on_pressed() -> void:
	if !workst.item_in_scene.empty_item():
		if equiped:
			workst.input.unbind_gesture("zigzag")
			equiped = false
			icon = ic
		else:
			workst.input.bind_gesture("zigzag", workst.transform_item )
			equiped = true
			icon = null	
