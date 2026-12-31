extends Button
var equiped:bool = false
@onready var workst: workstation = $".."
@export var ic: Texture2D = icon
@onready var tutorial: AnimatedSprite2D = $"../CanvasLayer/AnimatedSprite2D"

func _ready() -> void:
	tutorial.visible = false

func _on_pressed() -> void:
	if !workst.item_in_scene.empty_item():
		if equiped:
			workst.input.unbind_gesture("zigzag")
			equiped = false
			icon = ic
			tutorial.visible = false
		else:
			workst.input.bind_gesture("zigzag", workst.transform_item )
			equiped = true
			icon = null	
			tutorial.visible = true
			workst.item_changed.connect(func(): tutorial.visible = false)
