extends Interactable
@onready var root: StationScene = $".."
@export var goto: String = ""
@export var picture: Texture2D

func _ready() -> void:
	super._ready()
	setpicture(picture)

func interraction():
	root.scene_requested.emit(goto)
