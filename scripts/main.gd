extends Control

@onready var active_scene: Control = $Active_scene

@export_group("Screen Shake")
@export var shake_strength: float = 1.0
@export var shake_duration: float = 0.3
@export var shake_interval: float = 0.05
@export var haptic_enabled: bool = true
@export var hunger_haptic_ms: int = 180

@export_range(0.0, 3.0, 0.05) var pre_jumpscare_duration: float = 0.8

var shake_tween: Tween


const SCENES := {
	## TODO - remember where on root i left of and return there
	"root_map": preload("res://scenes/RootMap.tscn"),
	"cutting_board": preload("res://scenes/cuttingboard.tscn"),
	"serving_station": preload("res://scenes/ServingStation.tscn"),
	"pantry": preload("res://scenes/Pantry.tscn"),
	"cellar": preload("res://scenes/Cellar.tscn"),
	"death_screen": preload("res://scenes/DeathScreen.tscn"),
	"victory" : preload("res://scenes/LevelFinished.tscn")
}


var run_data: rundata
var _current_scene: StationScene = null
var _death_screen: Node = null
var _run_active: bool = false

var scene_code = ""
var player_pos = Vector2(32,64)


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
	if is_instance_valid(_death_screen):
		_death_screen.queue_free()
		_death_screen = null

	if _current_scene != null:
		_current_scene._on_exit()
		_current_scene.scene_requested.disconnect(switch_scene)
		_current_scene.queue_free()
		_current_scene = null

	# 2. Instantiate and mount new scene
	var node: Node = SCENES[scene_id].instantiate()
	if scene_id == "death_screen" and not (node is StationScene):
		_death_screen = node
		active_scene.add_child(node)
		return

	var instance := node as StationScene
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

	if reason == "time_up":
		start_death_sequence()
	elif reason == "win":
		switch_scene("victory")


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

	_trigger_haptic(hunger_haptic_ms)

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


# DEATH SEQUENCE

func start_death_sequence() -> void:
	var layer := get_node_or_null("DeathLayer") as CanvasLayer
	if layer == null:
		layer = CanvasLayer.new()
		layer.name = "DeathLayer"
		add_child(layer)
	layer.layer = 100
	layer.show()

	var black_screen := layer.get_node_or_null("BlackScreen") as ColorRect
	if black_screen == null:
		black_screen = ColorRect.new()
		black_screen.name = "BlackScreen"
		layer.add_child(black_screen)

	black_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black_screen.color = Color.BLACK
	black_screen.modulate.a = 0.0
	black_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	black_screen.show()
	active_scene.process_mode = Node.PROCESS_MODE_DISABLED

	await _start_death_shake()

	var jumpscare := preload("res://scenes/Jumpscare.tscn").instantiate() as AnimatedSprite2D
	layer.add_child(jumpscare)
	black_screen.z_index = 100
	layer.move_child(black_screen, -1)

	await jumpscare.animation_finished
	jumpscare.pause()

	# Keep the final bite visible beneath the entire fade.
	var fade := create_tween()
	fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fade.tween_property(black_screen, "modulate:a", 1.0, 2.0)
	await fade.finished

	black_screen.modulate.a = 1.0
	await get_tree().process_frame
	jumpscare.queue_free()
	await _show_death_screen(black_screen)


func _start_death_shake() -> void:
	if pre_jumpscare_duration <= 0.0:
		return

	# Fires even if the active scene has no Camera2D, and typically
	# overrides any shorter hunger-tick buzz on the final second.
	_trigger_haptic(roundi(pre_jumpscare_duration * 1000.0))

	var camera := get_viewport().get_camera_2d()
	if camera == null:
		await get_tree().create_timer(pre_jumpscare_duration).timeout
		return

	# Cancel the normal shake triggered by the last hunger tick.
	if shake_tween and shake_tween.is_running():
		shake_tween.kill()

	var origin := camera.offset
	var death_shake := create_tween()
	var steps := maxi(2, roundi(pre_jumpscare_duration / 0.04))
	var interval := pre_jumpscare_duration / steps
	for i in range(steps - 1):
		var offset := Vector2(randi_range(-4, 4), randi_range(-4, 4))
		death_shake.tween_property(camera, "offset", origin + offset, interval)
	death_shake.tween_property(camera, "offset", origin, interval)
	await death_shake.finished


func _show_death_screen(black_screen: ColorRect) -> void:
	# Replace the scene under a fully opaque overlay.
	active_scene.process_mode = Node.PROCESS_MODE_INHERIT
	switch_scene("death_screen")
	await get_tree().process_frame
	await get_tree().process_frame

	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	reveal.tween_property(black_screen, "modulate:a", 0.0, 0.45)
	await reveal.finished
	black_screen.hide()
	black_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _trigger_haptic(duration_ms: int) -> void:
	if not haptic_enabled or duration_ms <= 0:
		return
	Input.vibrate_handheld(duration_ms)
