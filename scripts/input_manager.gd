extends Node2D
class_name InputManager

@onready var trail: Line2D = $TrailLayer/SwipeTrail

signal gesture_detected(gesture_name: String)

const REFERENCE_SHORT_SIDE := 720.0

@export var min_segment_length: float = 45.0   # Tuned for 720x1280
@export var min_total_distance: float = 90.0
@export var min_wobble_distance: float = 15.0  # Lift-off wobble filter
@export var min_circle_length: float = 220.0   # Unused unless switching to geometry-based circle detection
@export var min_trail_spacing: float = 10.0
@export var point_lifetime: float = 0.25
@export var auto_scale_to_viewport: bool = true

var _bindings: Dictionary[String, Callable] = {}

var _touch_index: int = -1
var _trail_points: Array[Dictionary] = [] # Visual trail: {"pos": Vector2, "age": float}
var _gesture_points: Array[Vector2] = []  # Intact points for classification

func _input_scale() -> float:
	if not auto_scale_to_viewport or not is_inside_tree():
		return 1.0
	var vp_size := get_viewport().get_visible_rect().size
	var short_side := minf(vp_size.x, vp_size.y)
	return short_side / REFERENCE_SHORT_SIDE if short_side > 0.0 else 1.0

func _ready() -> void:
	trail.clear_points()
	_trail_points.clear()

func _process(delta: float) -> void:
	if _trail_points.is_empty():
		if trail.get_point_count() > 0:
			trail.clear_points()
		return

	# 1. Age every visual point and remove expired ones
	var kept: Array[Dictionary] = []
	for p in _trail_points:
		p["age"] += delta
		if p["age"] < point_lifetime:
			kept.append(p)
	_trail_points = kept

	# 2. Rebuild the Line2D from the remaining points
	trail.clear_points()
	for p in _trail_points:
		trail.add_point(p["pos"])

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_trail_points.clear()
			_gesture_points.clear()
			_add_trail_point(event.position)
			_gesture_points.append(event.position)

		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_add_trail_point(event.position)
			_gesture_points.append(event.position)

			# Classify once when the finger lifts
			var result := _classify_gesture(_gesture_points)
			if result != "":
				gesture_detected.emit(result)

	elif event is InputEventScreenDrag and event.index == _touch_index:
		var s := _input_scale()

		# Visual trail (dense points for a smooth curve)
		if _trail_points.is_empty() or event.position.distance_to(_trail_points[-1]["pos"]) >= min_trail_spacing * s:
			_add_trail_point(event.position)

		# Gesture points (spaced out to ignore thumb wobble)
		if _gesture_points.is_empty() or event.position.distance_to(_gesture_points[-1]) >= min_segment_length * s:
			_gesture_points.append(event.position)

func _add_trail_point(pos: Vector2) -> void:
	_trail_points.append({"pos": pos, "age": 0.0})

func _classify_gesture(pts: Array[Vector2]) -> String:
	if pts.size() < 2:
		return ""

	var s := _input_scale()
	var dirs: Array[String] = []
	for i in range(1, pts.size()):
		var step := pts[i] - pts[i - 1]
		if step.is_zero_approx() or (not dirs.is_empty() and step.length() < min_wobble_distance * s):
			continue
		var dir := _vector_to_cardinal(step)
		if dirs.is_empty() or dirs[-1] != dir:
			dirs.append(dir)

	# All recorded points were identical (clean tap)
	if dirs.is_empty():
		return ""

	if dirs.size() == 1:
		var total_delta := pts[-1] - pts[0]
		if total_delta.length() >= min_total_distance * s:
			return "swipe_" + dirs[0].to_lower()
		return ""

	if dirs.size() >= 3:
		var reversals := _count_reversals(dirs)
		if reversals >= 2:
			return "zigzag"

	var pattern := "-".join(dirs)
	match pattern:
		"D-R", "D-L":
			return "L_shape"
	if _is_circle_pattern(dirs):
		return "circle_ish"

	return "unknown"

func _is_circle_pattern(dirs: Array[String]) -> bool:
	# Allow 4 to 6 segments (handles slight overshoot or wobble at the end)
	if dirs.size() < 4 or dirs.size() > 6:
		return false

	# Check the first 4 unique cardinal directions in order
	var pattern := "-".join(dirs.slice(0, 4))
	return pattern in [
		# Clockwise (all 4 start points)
		"R-D-L-U", "D-L-U-R", "L-U-R-D", "U-R-D-L",
		# Counter-clockwise (all 4 start points)
		"R-U-L-D", "U-L-D-R", "L-D-R-U", "D-R-U-L",
	]

func _vector_to_cardinal(v: Vector2) -> String:
	if abs(v.x) > abs(v.y):
		return "R" if v.x > 0 else "L"
	else:
		return "D" if v.y > 0 else "U"

func _count_reversals(dirs: Array[String]) -> int:
	var count := 0
	for i in range(1, dirs.size()):
		var a := dirs[i - 1]
		var b := dirs[i]
		if (a == "L" and b == "R") or (a == "R" and b == "L") or \
		   (a == "U" and b == "D") or (a == "D" and b == "U"):
			count += 1
	return count

func bind_gesture(gesture_name: String, action: Callable) -> void:
	_bindings[gesture_name] = action

func unbind_gesture(gesture_name: String) -> void:
	_bindings.erase(gesture_name)

func clear_bindings() -> void:
	_bindings.clear()

func _dispatch_gesture(gesture_name: String) -> void:
	if _bindings.has(gesture_name):
		var action: Callable = _bindings[gesture_name]
		if action.is_valid():
			action.call()
