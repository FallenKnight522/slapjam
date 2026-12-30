extends workstation
@onready var animation_player: AnimationPlayer = $"VBoxContainer_MarginContainer2_VBoxContainer_HBoxContainer#AnimationPlayer"
var sedative_scene = 0


func _ready() -> void:
	disable_procesing()
func enable_procesing():
	sedative_scene = 0
func disable_procesing():
	animation_player.play("RESET")
	sedative_scene = -1

func _on_seringe_pressed() -> void:
	if sedative_scene == 0:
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
		await  animation_player.animation_finished
		transform_item()
	else:
		push_warning("draw sedative in incorrect moment")
