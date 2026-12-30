extends workstation
@export var items: Array[ ItemData ]
signal entered

func _on_enter() -> void:
	super._on_enter()
	entered.emit()
