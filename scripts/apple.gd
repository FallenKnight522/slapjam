extends Button
@onready var pantry: workstation = $".."
@export var item_num: int
@export var item_count: int

func  _ready() -> void:
	if(item_count) <=0:
		hide()

func _on_pressed() -> void:
	if( item_count >= 1 && pantry.run_data.empty_item()):
		pantry.run_data.add_item( pantry.items[item_num] )
		pantry.wire_item()
		if( item_count == 1):
			hide()
		item_count-=1
