extends Node2D
@onready var body: CharacterBody2D = $CharacterBody2D

func set_pos(pos: Vector2):
	body.position = pos
func get_pos()-> Vector2:
	return body.position
	
