extends StationScene
class_name  workstation
@onready var inventory: Button = $VBoxContainer/MarginContainer3/inventory
@export var station_name = ""



func _on_button_pressed() -> void:
	scene_requested.emit("root_map")
	
func _on_enter() -> void:
	wire_item()

func wire_item():
	if !run_data.item.empty():
		inventory.icon = run_data.item.icon
	inventory.disabled = run_data.item.has_tag(station_name)

func _on_inventory_pressed() -> void:
	pass # Replace with function body.
