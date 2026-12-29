extends Control
@onready var active_scene: Control = $Active_scene


const SCENES := {
	## TODO - remember where on root i left of and return there
	"root_map": preload("res://scenes/RootMap.tscn"),
	"cutting_board": preload("res://scenes/cutting_board.tscn"),
	#"stove": preload("res://scenes/workstation_stove.tscn"),
	#"stove": preload("res://scenes/workstation_stove.tscn"),
	#"sink": preload("res://scenes/workstation_sink.tscn"),
}


var run_data: rundata
var _current_scene: StationScene = null
var _run_active: bool = false

func _ready() -> void:
	start_new_run()

func start_new_run() -> void:
	run_data = rundata.new()
	_run_active = true

	run_data.run_over.connect(_on_run_over)

	switch_scene("root_map")

func _process(delta: float) -> void:
	if not _run_active:
		return
	run_data.tick_timer(delta)

func switch_scene(scene_id: String) -> void:
	if not SCENES.has(scene_id):
		push_error("Unknown scene_id: " + scene_id)
		return

	# 1. Clean up old scene & gestures
	if _current_scene != null:
		_current_scene._on_exit()
		_current_scene.scene_requested.disconnect(switch_scene)
		_current_scene.queue_free()
		_current_scene = null

	# 2. Instantiate and mount new scene
	var instance := SCENES[scene_id].instantiate() as StationScene
	_current_scene = instance
	active_scene.add_child(instance)

	# 3. Wire communication
	_current_scene.scene_requested.connect(switch_scene)
	_current_scene.setup(run_data)

func _on_run_over(reason: String) -> void:
	_run_active = false
	print("Run ended: ", reason)
