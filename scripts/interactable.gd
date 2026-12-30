extends Area2D
class_name Interactable

@onready var normal_sprite: Sprite2D = $Sprite2D
@onready var button: TouchScreenButton = $TouchScreenButton
@onready var pict: Sprite2D = $Sprite2D

var player_in_range: bool = false


func _ready() -> void:
	set_in_range(false)
	button.pressed.connect(_on_button_pressed)


func set_in_range(in_range: bool) -> void:
	player_in_range = in_range

	normal_sprite.visible = not in_range
	button.visible = in_range


func _on_button_pressed() -> void:
	if player_in_range:
		interraction()
		
func interraction():
		print("Interaction with: ", name)

func setpicture(picture):
	pict.texture = picture
