# GdUnit generated TestSuite
class_name RunStateTest
extends GdUnitTestSuite
@warning_ignore('unused_parameter')
@warning_ignore('return_value_discarded')

# TestSuite generated from
const __source: String = 'res://scripts/run_state.gd'
var _state: RunState

func before_test() -> void:
	# Runs before every test_*() method (like @BeforeEach in JUnit)
	_state = RunState.new()

func test_take_damage_reduces_hp() -> void:
	# Call your game class's method directly
	_state.take_damage(1)
	assert_int(_state.hp).is_equal(2)
	
func test_take_damage_clamps_at_zero(
	start_hp: int,
	dmg: int,
	expected_hp: int,
	test_parameters := [
		[3, 1, 2],
		[3, 99, 0],
		[0, 5, 0],
	]
) -> void:
	_state.hp = start_hp
	_state.take_damage(dmg)
	assert_int(_state.hp).is_equal(expected_hp)
	
	
func test_dread_emits_signal_with_value() -> void:
	# 1. Start monitoring BEFORE calling the function that emits
	monitor_signals(_state)

	# 2. Trigger the game code
	_state.increase_dread(25)

	# 3. MUST use 'await' before assert_signal(...)!
	await assert_signal(_state).is_emitted("dread_changed", 25)

func test_non_lethal_damage_does_not_end_run() -> void:
	monitor_signals(_state)
	_state.take_damage(1)

	# Short timeout so the test doesn't wait the full default ~2s
	await assert_signal(_state).wait_until(200).is_not_emitted("run_ended")

func test_pull_trigger_kills_on_one() -> void:
	# 1. Create a mock of your custom GDScript class (default mode: RETURN_DEFAULTS)
	var mock_rng: SanctumRng = mock(SanctumRng)

	# 2. Stub the method you want to control
	do_return(1).on(mock_rng).roll_chamber()

	# 3. Inject the mock into the class under test
	var state := RunState.new(mock_rng)
	monitor_signals(state)

	# 4. Call the real function on RunState
	var fired := state.pull_trigger()

	# 5. Assert outcome + verify mock interaction
	assert_bool(fired).is_true()
	assert_int(state.hp).is_equal(2)
	verify(mock_rng, 1).roll_chamber()
