extends CharacterBody2D

@export var speed: float = 20.0

@onready var interaction_area: Area2D = $InteractionArea
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)

	var frames = animated_sprite.sprite_frames

	for animation in frames.get_animation_names():
		for i in range(frames.get_frame_count(animation)):
			var texture = frames.get_frame_texture(animation, i)

			if texture is AtlasTexture:
				texture.filter_clip = true


func _physics_process(_delta: float) -> void:
	var direction = Input.get_axis("move_up", "move_down")

	velocity.x = 0
	velocity.y = direction * speed

	if direction < 0:
		animated_sprite.play("WalkUp")
	elif direction > 0:
		animated_sprite.play("WalkDown")
	else:
		animated_sprite.stop()

	move_and_slide()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		area.set_in_range(true)


func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		area.set_in_range(false)
