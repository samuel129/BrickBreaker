extends StaticBody2D

@export var stats: brickStats
@export var powerup_scene: PackedScene
signal block_broken

func _ready():
	$Sprite2D.texture = stats.key_to_sprite[stats.brick_type]
	transform_brick[stats.brick_type].call()

var transform_brick = {
	1: Callable(self, "regular_brick"),
	2: Callable(self, "regular_brick"),
	3: Callable(self, "regular_brick"),
	4: Callable(self, "steel_brick"),
	5: Callable(self, "three_balls_brick"),
	6: Callable(self, "lazer_brick"),
	7: Callable(self, "pierce_brick")
}

func steel_brick():
	stats.health = 999
	stats.damageable = false
	
func regular_brick():
	stats.health = stats.brick_type

func three_balls_brick() -> void:
	stats.health = 1
	stats.powerup_type = 1
	
func lazer_brick() -> void:
	stats.health = 1
	stats.powerup_type = 2
	
func pierce_brick() -> void:
	stats.health = 1
	stats.powerup_type = 3

func take_damage(amount: int) -> bool:
	stats.health -= amount
	if stats.health > 0 and stats.health < 4:
		$Sprite2D.texture = stats.key_to_sprite[stats.health]
	if stats.powerup_type:
		var powerup = powerup_scene.instantiate()
		powerup.position = self.position
		powerup.powerup_type = stats.powerup_type
		get_tree().current_scene.call_deferred("add_child", powerup)
	if stats.health == 0:
		queue_free()
		block_broken.emit()
		return true
	return false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		if (take_damage(1)):
			AudioManager.play_sfx("brick_broken", -10, randf_range(.95, 1.05))
		else:
			AudioManager.play_sfx("brick_hit", -10, randf_range(.95, 1.05))

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("laser"):
		if (take_damage(1)):
			AudioManager.play_sfx("brick_broken", -10, randf_range(.95, 1.05))
		else:
			AudioManager.play_sfx("brick_hit", -10, randf_range(.95, 1.05))
