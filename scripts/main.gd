extends Control

@onready var active_scene: Control = $Active_scene

@export_group("Screen Shake")
@export var shake_strength: float = 1.0
@export var shake_duration: float = 0.3
@export var shake_interval: float = 0.05

var shake_tween: Tween


const SCENES := {
	## TODO - remember where on root i left of and return there
	"root_map": preload("res://scenes/RootMap.tscn"),
	"cutting_board": preload("res://scenes/cuttingboard.tscn"),
	"serving_station": preload("res://scenes/ServingStation.tscn"),
	"pantry": preload("res://scenes/Pantry.tscn"),
	#"sink": preload("res://scenes/workstation_sink.tscn"),
}


var run_data: rundata
var _current_scene: StationScene = null
var _run_active: bool = false

var scene_code = ""
var player_pos = Vector2(0,0)


func _ready() -> void:
	start_new_run()


func start_new_run() -> void:
	run_data = rundata.new()
	_run_active = true

	run_data.run_over.connect(_on_run_over)
	run_data.hunger_changed.connect(_on_hunger_changed)

	switch_scene("root_map")


func _process(delta: float) -> void:
	if not _run_active:
		return

	run_data.tick_timer(delta)
	update_clock()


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
	if(scene_id == "root_map"):
		print("Setting pos:" + str(player_pos))
		_current_scene.init_palyer(scene_code, player_pos)
		_current_scene.exit_state.connect(save_root_map)

	_current_scene.scene_requested.connect(switch_scene)
	_current_scene.setup(run_data)


func save_root_map(scene: String, pos: Vector2):
	scene_code = scene
	player_pos = pos


func _on_run_over(reason: String) -> void:
	_run_active = false
	print("Run ended: ", reason)

	update_clock()


func _on_hunger_changed(current: int) -> void:
	print("Monster hunger: ", current)
	screen_shake()


# CLOCK

func update_clock() -> void:
	var clock := get_tree().get_first_node_in_group("clock") as AnimatedSprite2D

	if clock == null:
		return

	if not _run_active:
		clock.play("Stopped")
		return

	var progress := run_data.hunger_timer / run_data.hunger_interval

	var frame_count := clock.sprite_frames.get_frame_count("Running")
	var current_frame := int(progress * frame_count)

	clock.animation = "Running"
	clock.pause()
	clock.frame = clampi(current_frame, 0, frame_count - 1)


# SCREEN SHAKE

func screen_shake() -> void:
	var camera := get_viewport().get_camera_2d()

	if camera == null:
		return

	if shake_interval <= 0.0:
		return

	if shake_tween and shake_tween.is_running():
		return

	var original_offset := camera.offset
	var steps := int(shake_duration / shake_interval)

	shake_tween = create_tween()

	for i in range(steps):
		var random_offset := Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		).round()

		shake_tween.tween_property(
			camera,
			"offset",
			original_offset + random_offset,
			shake_interval
		).set_trans(Tween.TRANS_LINEAR)

	shake_tween.tween_property(
		camera,
		"offset",
		original_offset,
		shake_interval
	)