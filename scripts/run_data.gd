extends RefCounted
class_name rundata

signal hunger_changed(current: int)
signal get_inventor(items: ItemData)
signal set_inventor(items: ItemData)
signal invalid_inventory_action(items: ItemData)
signal run_over(reason: String)

var item_count = [3,5,0,0,0]
var sedated = 11
var max_hunger: int = 10
var hunger: int = max_hunger
var time_left: float = 180.0
var item: ItemData = ItemData.new()

var hunger_interval: float = 10.0
var hunger_timer: float = 0.0


func tick_timer(delta: float) -> void:
	time_left = maxf(0.0, time_left - delta)

	hunger_timer += delta

	if hunger_timer >= hunger_interval:
		hunger_timer -= hunger_interval

		hunger -= 1
		hunger_changed.emit(hunger)

		if hunger <= 0:
			run_over.emit("time_up")


func add_item(new_item: ItemData) -> void:
	if(!item.empty_item()):
		invalid_inventory_action.emit(item)
	else:
		item = new_item


func remove_item() -> void:
	if item.empty_item():
		invalid_inventory_action.emit(item)
	else:
		item = ItemData.new()


func empty_item():
	return item.empty_item()

func change_hunger(amount: int):
	hunger = clampi(amount + hunger, 0, max_hunger)
	hunger_changed.emit(hunger)
