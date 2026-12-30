extends Interactable
@onready var root: StationScene = $".."
@export var goto: String = ""

func interraction():
	root.scene_requested.emit(goto)
