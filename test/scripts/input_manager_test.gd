# res://test/input_manager_test.gd
extends GdUnitTestSuite

var _im: InputManager
var _trail: Line2D
var _emitted: Array[String]

func before_test() -> void:
	_emitted = []
	_im = _create_input_manager()
	_trail = _im.get_node("SwipeTrail") as Line2D
	_im.gesture_detected.connect(func(g: String): _emitted.append(g))

func _create_input_manager(initial_trail_points: Array[Vector2] = []) -> InputManager:
	var im: InputManager = auto_free(InputManager.new())
	var trail := Line2D.new()
	trail.name = "SwipeTrail"
	for p in initial_trail_points:
		trail.add_point(p)
	im.add_child(trail)
	add_child(im) # Triggers _ready() and resolves @onready var trail
	return im

func _touch(index: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = pos
	ev.pressed = pressed
	return ev

func _drag(index: int, pos: Vector2) -> InputEventScreenDrag:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = pos
	return ev

# Helper: test_parameters passes untyped Array literals, so convert to Array[Vector2]
func _to_vec2_array(raw: Array) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	pts.assign(raw)
	return pts

func _make_loop(
	center: Vector2,
	rx: float,
	ry: float,
	steps: int = 16,
	start_angle: float = 0.0,
	clockwise: bool = true,
	turns: float = 1.0,
	rotation: float = 0.0
) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var dir_sign := 1.0 if clockwise else -1.0 # +Y is down in Godot 2D
	for i in range(steps + 1):
		var a := start_angle + dir_sign * TAU * turns * (float(i) / float(steps))
		var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(rotation)
		pts.append(center + p)
	return pts

# ==============================================================================
# 1. PURE CLASSIFICATION: SIMPLE SWIPES & BOUNDARIES
# ==============================================================================

func test_classify_empty_and_single_point() -> void:
	assert_str(_im._classify_gesture([])).is_equal("")
	assert_str(_im._classify_gesture([Vector2(100, 100)])).is_equal("")

func test_classify_simple_swipes_and_boundaries(
	raw_pts: Array,
	expected: String,
	test_parameters := [
		# Exact MIN_TOTAL_DISTANCE (90.0) and just below (89.9) for all 4 directions
		[[Vector2(0, 0), Vector2(0, -90.0)], "swipe_u"],
		[[Vector2(0, 0), Vector2(0, -89.9)], ""],
		[[Vector2(0, 0), Vector2(0, 90.0)], "swipe_d"],
		[[Vector2(0, 0), Vector2(0, 89.9)], ""],
		[[Vector2(0, 0), Vector2(-90.0, 0)], "swipe_l"],
		[[Vector2(0, 0), Vector2(-89.9, 0)], ""],
		[[Vector2(0, 0), Vector2(90.0, 0)], "swipe_r"],
		[[Vector2(0, 0), Vector2(89.9, 0)], ""],
		# Zero-length duplicate points
		[[Vector2(50, 50), Vector2(50, 50)], ""],
		# Multi-step collinear swipe collapses into a single direction
		[[Vector2(0, 0), Vector2(30, 0), Vector2(60, 0), Vector2(95, 0)], "swipe_r"],
		# Dominant axis wins on angled swipes
		[[Vector2(0, 0), Vector2(100, 40)], "swipe_r"],
		[[Vector2(0, 0), Vector2(40, -100)], "swipe_u"],
		# Exact 45-degree diagonals tie-break vertically (current contract)
		[[Vector2(0, 0), Vector2(100, 100)], "swipe_d"],
		[[Vector2(0, 0), Vector2(-100, -100)], "swipe_u"],
		# Negative screen coordinates work cleanly
		[[Vector2(-200, -100), Vector2(-50, -100)], "swipe_r"],
	]
) -> void:
	assert_str(_im._classify_gesture(_to_vec2_array(raw_pts))).is_equal(expected)

# ==============================================================================
# 2. PURE CLASSIFICATION: ZIGZAGS, L-SHAPES & UNKNOWN
# ==============================================================================

func test_classify_zigzags_and_shapes(
	raw_pts: Array,
	expected: String,
	test_parameters := [
		# Horizontal & vertical zigzags (2 reversals)
		[[Vector2(0, 0), Vector2(100, 0), Vector2(0, 10), Vector2(100, 20)], "zigzag"],
		[[Vector2(0, 0), Vector2(-100, 0), Vector2(0, 10), Vector2(-100, 20)], "zigzag"],
		[[Vector2(0, 0), Vector2(0, 100), Vector2(10, 0), Vector2(20, 100)], "zigzag"],
		[[Vector2(0, 0), Vector2(0, -100), Vector2(10, 0), Vector2(20, -100)], "zigzag"],
		# Longer zigzag (3 reversals)
		[[Vector2(0, 0), Vector2(100, 0), Vector2(0, 0), Vector2(100, 0), Vector2(0, 0)], "zigzag"],
		# Only 1 reversal is NOT a zigzag
		[[Vector2(0, 0), Vector2(100, 0), Vector2(0, 10)], "unknown"],
		# Staircase (R-D-R) has 0 reversals -> NOT a zigzag
		[[Vector2(0, 0), Vector2(60, 0), Vector2(60, 60), Vector2(120, 60)], "unknown"],
		# L-shapes (current contract: D-R and D-L only)
		[[Vector2(0, 0), Vector2(0, 80), Vector2(80, 80)], "L_shape"],
		[[Vector2(0, 0), Vector2(0, 80), Vector2(-80, 80)], "L_shape"],
		# Non-matching 2-segment turns
		[[Vector2(0, 0), Vector2(0, -80), Vector2(80, -80)], "unknown"],
		[[Vector2(0, 0), Vector2(80, 0), Vector2(80, 80)], "unknown"],
		# Open 3-side box (R-D-L) is NOT a circle
		[[Vector2(0, 0), Vector2(100, 0), Vector2(100, 100), Vector2(0, 100)], "unknown"],
	]
) -> void:
	assert_str(_im._classify_gesture(_to_vec2_array(raw_pts))).is_equal(expected)

# ==============================================================================
# 3. CIRCLES (ALL ROTATIONS, CW/CCW, OVERSHOOT, OVALS)
# ==============================================================================

func test_classify_all_8_circle_rotations_and_overshoot(
	raw_pts: Array,
	test_parameters := [
		# Clockwise (all 4 start corners)
		[[Vector2(0, 0), Vector2(100, 0), Vector2(100, 100), Vector2(0, 100), Vector2(0, 0)]],
		[[Vector2(100, 0), Vector2(100, 100), Vector2(0, 100), Vector2(0, 0), Vector2(100, 0)]],
		[[Vector2(100, 100), Vector2(0, 100), Vector2(0, 0), Vector2(100, 0), Vector2(100, 100)]],
		[[Vector2(0, 100), Vector2(0, 0), Vector2(100, 0), Vector2(100, 100), Vector2(0, 100)]],
		# Counter-clockwise (all 4 start corners)
		[[Vector2(0, 0), Vector2(100, 0), Vector2(100, -100), Vector2(0, -100), Vector2(0, 0)]],
		[[Vector2(100, 0), Vector2(100, -100), Vector2(0, -100), Vector2(0, 0), Vector2(100, 0)]],
		[[Vector2(100, -100), Vector2(0, -100), Vector2(0, 0), Vector2(100, 0), Vector2(100, -100)]],
		[[Vector2(0, -100), Vector2(0, 0), Vector2(100, 0), Vector2(100, -100), Vector2(0, -100)]],
		# Slight overshoot past start (5 segments: R-D-L-U-R)
		[[Vector2(0, 0), Vector2(100, 0), Vector2(100, 100), Vector2(0, 100), Vector2(0, 0), Vector2(100, 0)]],
	]
) -> void:
	assert_str(_im._classify_gesture(_to_vec2_array(raw_pts))).is_equal("circle_ish")

func test_classify_smooth_circles_cw_and_ccw(
	start_angle: float,
	clockwise: bool,
	test_parameters := [
		[0.0, true],
		[PI * 0.5, true],
		[PI, true],
		[PI * 1.5, true],
		[0.0, false],
		[PI * 0.5, false],
		[PI, false],
		[PI * 1.5, false],
	]
) -> void:
	var pts := _make_loop(Vector2(360, 640), 90.0, 90.0, 16, start_angle, clockwise)
	assert_str(_im._classify_gesture(pts)).is_equal("circle_ish")

func test_classify_tilted_oval_as_circle() -> void:
	var pts := _make_loop(Vector2(360, 640), 110.0, 55.0, 16, 0.3, true, 1.0, PI / 6.0)
	assert_str(_im._classify_gesture(pts)).is_equal("circle_ish")

# NOTE: The next 2 tests apply ONLY if you are using Option 2 (_is_circle_geometry).
# Remove them if you kept Option 1 (_is_circle_pattern), which ignores radius & extra turns.
func test_geometry_rejects_tiny_circle_and_double_loop() -> void:
	var tiny := _make_loop(Vector2(360, 640), 20.0, 20.0, 16) # perimeter ~125 < 220
	assert_str(_im._classify_gesture(tiny)).is_not_equal("circle_ish")

	var double_loop := _make_loop(Vector2(360, 640), 90.0, 90.0, 32, 0.0, true, 2.0)
	assert_str(_im._classify_gesture(double_loop)).is_not_equal("circle_ish")

# ==============================================================================
# 4. HELPER FUNCTIONS
# ==============================================================================

func test_vector_to_cardinal(v: Vector2, expected: String, test_parameters := [
	[Vector2(10, 0), "R"],
	[Vector2(-10, 0), "L"],
	[Vector2(0, 10), "D"],
	[Vector2(0, -10), "U"],
	[Vector2(10, 10), "D"],
	[Vector2(-10, -10), "U"],
	[Vector2(10, -10), "U"],
	[Vector2(-10, 10), "D"],
	[Vector2.ZERO, "U"], # Documents why duplicate release points caused the bug!
]) -> void:
	assert_str(_im._vector_to_cardinal(v)).is_equal(expected)

func test_count_reversals(raw_dirs: Array, expected: int, test_parameters := [
	[[], 0],
	[["R"], 0],
	[["R", "L"], 1],
	[["R", "L", "R"], 2],
	[["U", "D", "U", "D"], 3],
	[["R", "D", "L", "U"], 0],
	[["R", "D", "R", "L"], 1],
]) -> void:
	var dirs: Array[String] = []
	dirs.assign(raw_dirs)
	assert_int(_im._count_reversals(dirs)).is_equal(expected)

# ==============================================================================
# 5. TOUCH PIPELINE, SIGNALS & BUG REGRESSION TESTS
# ==============================================================================

func test_swipe_emits_signal_via_gdunit() -> void:
	monitor_signals(_im, false) # false because _im is already managed by auto_free()
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(160, 100)))
	_im._unhandled_input(_touch(0, Vector2(220, 100), false))
	await assert_signal(_im).is_emitted("gesture_detected", "swipe_r")

func test_clean_tap_and_short_nudge_emit_nothing() -> void:
	# Clean tap
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_touch(0, Vector2(100, 100), false))
	# Short 40 px drag (< 90 px)
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(140, 100)))
	_im._unhandled_input(_touch(0, Vector2(140, 100), false))
	assert_array(_emitted).is_empty()

# Regression test for Bug #1: apply the fix in _classify_gesture() for these to pass
func test_release_at_same_position_and_tiny_wobble_preserve_swipe() -> void:
	# Release exactly on last drag pixel
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(150, 100)))
	_im._unhandled_input(_drag(0, Vector2(220, 100)))
	_im._unhandled_input(_touch(0, Vector2(220, 100), false))
	# 5 px upward lift-off wobble
	_im._unhandled_input(_touch(0, Vector2(100, 300), true))
	_im._unhandled_input(_drag(0, Vector2(150, 300)))
	_im._unhandled_input(_drag(0, Vector2(220, 300)))
	_im._unhandled_input(_touch(0, Vector2(220, 295), false))
	assert_array(_emitted).contains_exactly(["swipe_r", "swipe_r"])

func test_fast_flick_without_drag_events_still_registers() -> void:
	_im._unhandled_input(_touch(0, Vector2(100, 300), true))
	_im._unhandled_input(_touch(0, Vector2(100, 100), false))
	assert_array(_emitted).contains_exactly(["swipe_u"])

func test_consecutive_swipes_do_not_leak_state() -> void:
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(220, 100)))
	_im._unhandled_input(_touch(0, Vector2(240, 100), false))

	_im._unhandled_input(_touch(0, Vector2(240, 300), true))
	_im._unhandled_input(_drag(0, Vector2(240, 150)))
	_im._unhandled_input(_touch(0, Vector2(240, 100), false))

	assert_array(_emitted).contains_exactly(["swipe_r", "swipe_u"])

func test_orphan_drag_and_release_are_ignored() -> void:
	_im._unhandled_input(_drag(0, Vector2(200, 200)))
	_im._unhandled_input(_touch(0, Vector2(300, 300), false))
	_im._process(0.01)
	assert_array(_emitted).is_empty()
	assert_int(_trail.get_point_count()).is_equal(0)

func test_duplicate_press_same_index_does_not_reset_active_gesture() -> void:
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(160, 100)))
	_im._unhandled_input(_touch(0, Vector2(500, 500), true)) # Should be ignored
	_im._unhandled_input(_touch(0, Vector2(220, 100), false))
	assert_array(_emitted).contains_exactly(["swipe_r"])

func test_multitouch_ignores_second_finger_until_first_releases() -> void:
	# Finger 0 starts
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	# Finger 1 presses, drags far, and lifts — must be completely ignored
	_im._unhandled_input(_touch(1, Vector2(500, 100), true))
	_im._unhandled_input(_drag(1, Vector2(500, 400)))
	_im._unhandled_input(_touch(1, Vector2(500, 500), false))
	assert_array(_emitted).is_empty()

	# Finger 0 finishes cleanly
	_im._unhandled_input(_drag(0, Vector2(100, 160)))
	_im._unhandled_input(_touch(0, Vector2(100, 240), false))
	assert_array(_emitted).contains_exactly(["swipe_d"])

	# Now Finger 1 IS allowed to own a new gesture
	_im._unhandled_input(_touch(1, Vector2(100, 100), true))
	_im._unhandled_input(_drag(1, Vector2(220, 100)))
	_im._unhandled_input(_touch(1, Vector2(250, 100), false))
	assert_array(_emitted).contains_exactly(["swipe_d", "swipe_r"])

# ==============================================================================
# 6. TRAIL LIFECYCLE & EXPIRATION
# ==============================================================================

# Regression test for Bug #2: _ready() must clear placeholder editor points
func test_ready_clears_preexisting_trail_points() -> void:
	var dirty_im := _create_input_manager([Vector2(0, 0), Vector2(100, 100)])
	var dirty_trail := dirty_im.get_node("SwipeTrail") as Line2D
	assert_int(dirty_trail.get_point_count()).is_equal(0)

func test_trail_respects_min_spacing() -> void:
	_im.min_trail_spacing = 10.0
	_im._unhandled_input(_touch(0, Vector2(0, 0), true))
	_im._unhandled_input(_drag(0, Vector2(5, 0)))   # < 10 -> ignored
	_im._unhandled_input(_drag(0, Vector2(9.9, 0))) # < 10 -> ignored
	_im._unhandled_input(_drag(0, Vector2(10.0, 0)))# >= 10 -> kept
	_im._process(0.01)
	assert_int(_trail.get_point_count()).is_equal(2)

func test_trail_expires_while_finger_is_still_held() -> void:
	_im.point_lifetime = 0.25
	_im._unhandled_input(_touch(0, Vector2(100, 100), true))
	_im._unhandled_input(_drag(0, Vector2(130, 100)))
	_im._process(0.05)
	assert_int(_trail.get_point_count()).is_equal(2)

	# Still holding — advance past point_lifetime
	_im._process(0.25)
	assert_int(_trail.get_point_count()).is_equal(0)

func test_trail_partial_aging_drops_oldest_only() -> void:
	_im.point_lifetime = 0.25
	_im.min_trail_spacing = 10.0

	_im._unhandled_input(_touch(0, Vector2(0, 0), true))
	_im._process(0.15) # Point (0,0) age = 0.15
	_im._unhandled_input(_drag(0, Vector2(50, 0))) # Point (50,0) age = 0.0
	_im._process(0.12) # (0,0) age = 0.27 (expired), (50,0) age = 0.12 (alive)

	assert_int(_trail.get_point_count()).is_equal(1)
	assert_vector(_trail.get_point_position(0)).is_equal(Vector2(50, 0))

	_im._process(0.15) # (50,0) age = 0.27 (expired)
	assert_int(_trail.get_point_count()).is_equal(0)

func test_slow_zigzag_survives_visual_trail_expiration() -> void:
	_im.point_lifetime = 0.25
	_im._unhandled_input(_touch(0, Vector2(0, 0), true))
	_im._unhandled_input(_drag(0, Vector2(100, 0)))
	# Pause longer than trail lifetime while still holding
	_im._process(0.5)
	assert_int(_trail.get_point_count()).is_equal(0)

	_im._unhandled_input(_drag(0, Vector2(0, 10)))
	_im._unhandled_input(_drag(0, Vector2(100, 20)))
	_im._unhandled_input(_touch(0, Vector2(120, 20), false))
	assert_array(_emitted).contains_exactly(["zigzag"])

func test_new_touch_clears_previous_trail_immediately() -> void:
	_im._unhandled_input(_touch(0, Vector2(0, 0), true))
	_im._unhandled_input(_drag(0, Vector2(50, 0)))
	_im._unhandled_input(_touch(0, Vector2(80, 0), false))
	# Immediately start second touch without waiting for expiration
	_im._unhandled_input(_touch(0, Vector2(400, 400), true))
	_im._process(0.01)
	assert_int(_trail.get_point_count()).is_equal(1)
	assert_vector(_trail.get_point_position(0)).is_equal(Vector2(400, 400))

func test_zero_point_lifetime_expires_next_frame() -> void:
	_im.point_lifetime = 0.0
	_im._unhandled_input(_touch(0, Vector2(10, 10), true))
	_im._process(0.016)
	assert_int(_trail.get_point_count()).is_equal(0)

func test_process_on_empty_trail_is_safe() -> void:
	_im._process(1.0)
	assert_int(_trail.get_point_count()).is_equal(0)
