extends Button
@onready var pantry: workstation = $".."
@export var item_num: int


func  _ready() -> void:
	pantry.entered.connect(_entered)
	
func _entered():
	if(pantry.run_data.item_count[item_num]) <=0:
		hide()

func _on_pressed() -> void:
	if( pantry.run_data.item_count[item_num] >= 1 && pantry.run_data.empty_item()):
		pantry.run_data.add_item( pantry.items[item_num] )
		pantry.wire_item()
		if( pantry.run_data.item_count[item_num] == 1):
			hide()
		pantry.run_data.item_count[item_num]-=1
