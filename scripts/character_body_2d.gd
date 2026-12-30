extends CharacterBody2D

@export var speed: float = 200.0

@onready var interaction_area: Area2D = $InteractionArea


func _ready() -> void:
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)


func _physics_process(_delta: float) -> void:
	var direction = Input.get_axis("move_left", "move_right")

	velocity.x = 0
	velocity.y = direction * speed

	move_and_slide()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		area.set_in_range(true)


func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		area.set_in_range(false)
