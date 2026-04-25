class_name brickStats
extends Resource

@export var health = 4
@export var brick_type: int
@export var powerup_type: int
@export var damageable = true

@export var key_to_sprite = {
	7: preload("res://red-brick-powerup.png"),
	6: preload("res://red-brick-powerup.png"),
	5: preload("res://red-brick-powerup.png"),
	4: preload("res://steel-brick.png"),
	3: preload("res://yellow-brick.png"),
	2: preload("res://orange-brick.png"),
	1: preload("res://red-brick.png"),
}
