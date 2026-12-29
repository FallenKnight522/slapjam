# GdUnit generated TestSuite
class_name MemTest
extends GdUnitTestSuite
@warning_ignore('unused_parameter')
@warning_ignore('return_value_discarded')

func test_node_cleanup_with_auto_free() -> void:
	# Wrap ANY Node you instantiate in auto_free()
	var holder: Node = auto_free(Node.new())
	holder.name = "TempHolder"

	# If your code needs _ready(), timers, or get_tree(), add it to the test suite's tree:
	var child: Node = auto_free(Node.new())
	holder.add_child(child)
	add_child(holder)

	assert_str(holder.name).is_equal("TempHolder")
	assert_bool(holder.is_inside_tree()).is_true()
