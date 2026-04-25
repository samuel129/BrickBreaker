extends Area2D

@export var speed = 100

func _physics_process(delta: float) -> void:
	self.global_position += Vector2.UP * speed * delta
