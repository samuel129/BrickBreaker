extends RigidBody2D

var reset := false

func fire(dir):
	stop()
	self.apply_impulse(dir * 200)

func stop():
	self.linear_velocity = Vector2.ZERO
	self.angular_velocity = 0
	self.sleeping = true

func collision_on():
	$CollisionShape2D.disabled = false

func collision_off():
	$CollisionShape2D.disabled = true

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if reset:
		state.transform.origin = Vector2(81.5, 140.6)
		reset = false

func toggle_ghost_powerup_on() -> void:
	modulate.a = 0.5
	set_collision_mask_value(4, false)

func toggle_ghost_powerup_off() -> void:
		modulate.a = 1
		set_collision_mask_value(4, true)
