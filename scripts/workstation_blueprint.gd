extends InputManager
class_name Workstation

const Gestures = [
	"swipe_u",
	"swipe_d",
	"swipe_l",
	"swipe_r",
	"zigzag",
	"L_shape",
	"circle_ish",
	"unknown",
]


func _ready() -> void:
	for x in Gestures:
		bind_gesture(x, func(): print(x))
	unbind_gesture("unknow")
	
