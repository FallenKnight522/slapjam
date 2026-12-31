extends StationScene
class_name  workstation
@onready var inventory: Button =$CanvasLayer/inventory
@export var station_name: String = ""
var item_in_scene: ItemData	
@onready var item_picture: Sprite2D = $iterm
@onready var input: Workstation = $InputManager

signal item_changed()

func _on_button_pressed() -> void:
	scene_requested.emit("root_map")
	
func _on_enter() -> void:
	item_in_scene = ItemData.new()
	item_picture.hide()
	wire_item()
	

func wire_item():
	inventory.icon = run_data.item.icon
	if item_in_scene.empty_item():
		item_picture.hide()
	else:
		item_picture.texture = item_in_scene.icon
	inventory.disabled  = ! ( run_data.item.can_transform_at(station_name) or item_in_scene.can_transform_at(station_name))
	
	
func _on_exit() -> void:
	if !item_in_scene.empty_item() and run_data.empty_item():
		run_data.item = item_in_scene

func _on_inventory_pressed() -> void:
	if run_data.empty_item():
		take_item()
		disable_procesing()
	else:
		move_item()
		enable_procesing()
	
func move_item():
	item_in_scene = run_data.item
	run_data.remove_item()
	wire_item()
	item_picture.texture = item_in_scene.icon
	item_picture.show()

func enable_procesing():
	pass
func disable_procesing():
	pass

func take_item():
	run_data.add_item(item_in_scene)
	item_in_scene = ItemData.new()
	wire_item()
	item_picture.hide()
	
func transform_item():
	if !item_in_scene.empty_item() and item_in_scene.can_transform_at(station_name):
		item_in_scene = item_in_scene.get_transformed(station_name)
		item_picture.texture = item_in_scene.icon
		item_changed.emit()
