extends Area2D

@export var powerup_type: int
@export var fall_speed = 50
@export var key_to_sprite = {
	3: preload("res://ghost.png"),
	2: preload("res://lazer.png"),
	1: preload("res://three-balls.png"),
}

func _ready():
	$Sprite2D.texture = key_to_sprite[powerup_type]

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	
