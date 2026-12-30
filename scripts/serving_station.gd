extends workstation
@onready var animation_player: AnimationPlayer = $"VBoxContainer_MarginContainer2_VBoxContainer_HBoxContainer#AnimationPlayer"
var sedative_scene = 0
@onready var input: Workstation = $InputManager


func _ready() -> void:
	sedative_scene = 0
	animation_player.play("RESET")

func _on_seringe_pressed() -> void:
	animation_player.play("draw_sedative")
	sedative_scene = 1
	input.bind_gesture("swipe_r", draw_sedative)

func draw_sedative():
	if sedative_scene == 1:
		sedative_scene = 2
		animation_player.play("draw_sedative_2")
		input.unbind_gesture("swipe_r")
		input.bind_gesture("swipe_d", sedate)
	else:
		push_warning("draw sedative in incorrect moment")
func sedate():
	if sedative_scene == 2:
		sedative_scene = 0
		animation_player.play("draw_sedative_3")
		input.unbind_gesture("swipe_d")
		if !item_in_scene.empty_item() and item_in_scene.can_transform_at(station_name):
			item_in_scene = item_in_scene.get_transformed(station_name)
	else:
		push_warning("draw sedative in incorrect moment")
