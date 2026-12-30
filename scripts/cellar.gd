extends workstation


func enable_procesing():
	input.bind_gesture("swipe_u", feed)
func disable_procesing():
	input.unbind_gesture("swipe_u")


func feed():
	if item_in_scene.can_be_eaten:
		run_data.hunger += item_in_scene.hunger_restore
		item_in_scene = ItemData.new()
		
		wire_item()
