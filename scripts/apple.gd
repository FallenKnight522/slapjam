extends Button
@onready var pantry: workstation = $"../../.."
@export var icon2: Texture

func _on_pressed() -> void:
	var item = ItemData.new()
	var item2 = ItemData.new()
	item.display_name = "apple"
	item.icon = icon
	item2.display_name = "cooked_appel"
	item2.icon = icon2
	item.transforms = { "serving_station" : item2, "pantry" : item  }
	pantry.run_data.add_item(item)
	pantry.wire_item()
