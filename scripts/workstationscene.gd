extends StationScene





func _on_button_pressed() -> void:
	scene_requested.emit("root_map")
