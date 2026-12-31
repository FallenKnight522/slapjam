extends workstation
@onready var hunger_bar: CanvasLayer = $CanvasLayer/HungerBar

@onready var tutorial: AnimatedSprite2D =  $CanvasLayer/AnimatedSprite2D

func  _ready() -> void:
	tutorial.hide()

func enable_procesing():
	input.bind_gesture("swipe_u", feed)
	if item_in_scene.can_be_eaten:
		tutorial.show()
func disable_procesing():
	input.unbind_gesture("swipe_u")
	tutorial.hide()


func feed():
	if item_in_scene.can_be_eaten:
		run_data.change_hunger(item_in_scene.hunger_restore)
		run_data.sedated = run_data.sedated - item_in_scene.hunger_restore
		item_in_scene = ItemData.new()
		wire_item()
		print("->>>>", run_data.sedated)
		if run_data.sedated <0:
			run_data.run_over.emit("win")
