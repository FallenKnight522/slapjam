extends Button

@export var main: Node
@export var tutorial: Node


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	if tutorial != null:
		for child in tutorial.get_children():
			if child is CanvasItem or child is CanvasLayer:
				child.visible = false

	hide()

	if main != null:
		main.start_new_run()