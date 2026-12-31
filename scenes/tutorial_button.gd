extends Button

@export var target_button: BaseButton


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	if target_button != null:
		target_button.visible = true
		self.visible = false