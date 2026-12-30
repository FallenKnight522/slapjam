# GdUnit generated TestSuite
class_name RundataTest
extends GdUnitTestSuite
@warning_ignore('unused_parameter')
@warning_ignore('return_value_discarded')

# TestSuite generated from
const __source: String = 'res://scripts/run_data.gd'
var tested: rundata
var test_item

func before_test() -> void:
	tested = rundata.new()
	test_item = ItemData.new()
	test_item.display_name = "Iterm"
	
func test_add_item_empty_slot() -> void:
	monitor_signals(tested)
	tested.add_item(test_item)
	assert_str(tested.item.display_name).is_equal(test_item.display_name)
	await assert_signal(tested).is_not_emitted("invalid_inventory_action")

func test_add_item_full_slot() -> void:
	monitor_signals(tested)
	tested.item = test_item
	tested.add_item(test_item)
	await assert_signal(tested).is_emitted("invalid_inventory_action", [test_item])

func test_remove_item_empty_slot() -> void:
	monitor_signals(tested)
	tested.remove_item()
	await assert_signal(tested).is_emitted("invalid_inventory_action",[ItemData.new()] )

func test_remove_item_full_slot() -> void:
	monitor_signals(tested)
	tested.item = test_item
	tested.remove_item()
	assert_str(tested.item.display_name).is_equal("")
	await assert_signal(tested).is_not_emitted("invalid_inventory_action")

func test_tick_timer_ends_with_hunger() -> void:
	monitor_signals(tested)
	tested.hunger = 1
	tested.tick_timer(180.0)
	await assert_signal(tested).is_emitted("run_over", ["time_up"])
