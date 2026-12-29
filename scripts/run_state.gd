class_name RunState
extends RefCounted

signal dread_changed(new_value: int)
signal run_ended

var hp: int = 3
var dread: int = 0
var _rng: SanctumRng

# Constructor injection (just like Java/C#): lets tests pass a mock RNG
func _init(rng: SanctumRng = null) -> void:
	_rng = rng if rng != null else SanctumRng.new()

func take_damage(amount: int) -> void:
	hp = maxi(0, hp - amount)
	if hp == 0:
		run_ended.emit()

func increase_dread(amount: int) -> void:
	dread += amount
	dread_changed.emit(dread)

func pull_trigger() -> bool:
	if _rng.roll_chamber() == 1:
		take_damage(1)
		return true
	return false
