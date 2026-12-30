extends workstation
@onready var hunger_bar: CanvasLayer = $CanvasLayer/HungerBar
var sedated = 8

func enable_procesing():
	input.bind_gesture("swipe_u", feed)
func disable_procesing():
	input.unbind_gesture("swipe_u")


func feed():
	if item_in_scene.can_be_eaten:
		run_data.change_hunger(item_in_scene.hunger_restore)
		item_in_scene = ItemData.new()
		sedated -= item_in_scene.hunger_restore
		wire_item()
		if sedated <0:
			run_data.run_over.emit("win")
