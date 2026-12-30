extends StationScene
@onready var player: Node2D = $Node2D
signal exit_state(scene: String, pos: Vector2)

func init_palyer(scene: String, pos: Vector2):
	player.set_pos(pos)
	
func _on_exit() -> void:
	exit_state.emit("", player.get_pos())
	print("Setting pos:" + str(player.get_pos()))
	
