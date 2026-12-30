extends Resource
class_name ItemData

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D

# What can be done with it (tags or interaction rules)
@export var tags: Array[StringName] = [] # e.g. [&"raw", &"cookable", &"edible"]
@export var can_be_eaten: bool = false
@export var hunger_restore: int = 0

# Optional: map a workstation ID -> resulting item when processed
@export var transforms: Dictionary = {} # e.g. {"stove": preload("res://items/cooked_meat.tres")}

func has_tag(tag: StringName) -> bool:
	return tags.has(tag)

func can_transform_at(station_id: String) -> bool:
	return transforms.has(station_id)

func get_transformed(station_id: String) -> ItemData:
	return transforms.get(station_id, null)
func empty_item() -> bool:
	return display_name == ""
