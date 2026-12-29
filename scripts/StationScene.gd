class_name StationScene
extends Control

# Emitted when the player wants to go to the root map or another workstation
signal scene_requested(scene_id: String)

var run_data: rundata

func setup(data: rundata) -> void:
	run_data = data
	_on_enter()

# Override in child workstations to bind gestures or update visuals
func _on_enter() -> void:
	pass

# Override if needed when leaving (unbind gestures here!)
func _on_exit() -> void:
	pass
