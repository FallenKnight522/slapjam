extends Control

@onready var status_label: Label = $StatusLabel

func _on_lever_button_pressed() -> void:
	status_label.text = "CLICKED"
