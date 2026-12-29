extends GdUnitTestSuite

func test_clicking_lever_updates_label() -> void:
	# 1. Load the scene into a SceneRunner (automatically freed after the test!)
	var runner := scene_runner("res://scenes/lever_test_scene.tscn")

	# 2. Grab child nodes by name
	var lever_btn := runner.find_child("Button") as Button
	var status_label := runner.find_child("Label") as Label
	assert_object(lever_btn).is_not_null()
	assert_str(status_label.text).is_equal("READY")

	# 3. Aim at the center of the button and click it
	var center := lever_btn.global_position + (lever_btn.size / 2.0)
	runner.set_mouse_position(center)
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)

	# 4. Wait for Godot to process the input & frame update
	await runner.await_input_processed()
	await runner.simulate_frames(2)

	# 5. Assert the UI changed
	assert_str(status_label.text).is_equal("CLICKED")
