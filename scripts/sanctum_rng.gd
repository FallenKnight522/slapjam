class_name SanctumRng
extends RefCounted

func roll_chamber() -> int:
	return randi_range(1, 6)
