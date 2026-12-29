extends RefCounted
class_name rundata

signal hunger_changed(current: int)
signal get_inventor(items: String)
signal set_inventor(items: String)
signal invalid_inventory_action(items: String)
signal run_over(reason: String)

var max_hunger: int = 100
var hunger: int = max_hunger
var time_left: float = 180.0
var item: String = ""



func tick_timer(delta: float) -> void:
	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		hunger-=1
		hunger_changed.emit(hunger)
		if hunger <=0:
			run_over.emit("time_up")

func add_item(item_id: String) -> void:
	if(item != ""):
		invalid_inventory_action.emit(item)
	else:
		item = item_id

func remove_item() -> void:
	if item == "":
		invalid_inventory_action.emit("")
	else:
		item = ""
