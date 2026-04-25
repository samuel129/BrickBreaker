extends Node2D
#red=1 orange=2 yellow=3 steel=4 three ball powerup=5
#paddle.position = Vector2(80, 150)

@export var brick_scene: PackedScene
@export var dot_scene: PackedScene
@export var powerup_scene: PackedScene
@export var ball_scene: PackedScene
@export var laser_scene: PackedScene
var dots = []
var columns = 9
var rows = 6
var level = 0
var brick_size = Vector2(16,8)
var start_offset = Vector2(10,6)
var spacing = Vector2(2,2)
var game_started = false
var aim_dir
var ball_count = 1
var block_count = 0
var start_time: float = 0.0
var round_timer: float = 0.0
var final_time: float = 0.0
var laser_on = false

var absorb_powerup = {
	1: Callable(self, "trigger_three_balls_powerup"),
	2: Callable(self, "trigger_laser_powerup"),
	3: Callable(self, "trigger_ghost_powerup"),
}

#[
	#[0,0,0,0,0,0,0,0,0],
	#[0,0,0,0,0,0,0,0,0],
	#[0,0,0,0,0,0,0,0,0],
	#[0,0,0,0,0,0,0,0,0],
	#[0,0,0,0,0,0,0,0,0],
	#[0,0,0,0,0,0,0,0,0],
#],

var levels = [
	[
		[0,0,0,1,1,1,0,0,0],
		[0,0,1,0,0,0,1,0,0],
		[0,1,0,0,0,0,0,1,0],
		[0,1,0,0,0,0,0,1,0],
		[0,0,1,0,0,0,1,0,0],
		[0,0,0,1,1,1,0,0,0],
	],
	[
		[0,0,0,0,0,0,0,0,0],
		[0,0,0,0,6,0,0,0,0],
		[0,0,0,1,2,1,0,0,0],
		[0,0,1,2,3,2,1,0,0],
		[0,0,0,1,2,1,0,0,0],
		[0,0,0,0,1,0,0,0,0],
	],
	[
		[0,2,1,0,0,0,6,1,0],
		[0,1,1,0,0,0,3,1,0],
		[0,0,0,0,0,0,0,0,0],
		[0,3,1,0,0,0,2,1,0],
		[0,1,1,0,0,0,1,1,0],
		[0,0,0,0,0,0,0,0,0],
	],
	[
		[0,3,0,0,3,0,0,3,0],
		[0,3,0,0,3,0,0,3,0],
		[0,3,0,0,0,0,0,3,0],
		[0,0,0,0,0,0,0,0,0],
		[0,2,0,0,3,0,0,2,0],
		[0,2,0,0,5,0,0,3,0],
	],
	[
		[1,1,1,1,1,1,1,1,1],
		[1,1,1,1,1,1,1,1,1],
		[2,2,2,2,2,2,2,2,2],
		[3,3,3,3,3,3,3,3,3],
		[4,4,4,4,0,4,4,4,4],
		[5,7,5,7,5,7,5,7,5],
	],
	[
		[0,0,0,0,3,0,0,0,0],
		[0,0,0,3,3,3,0,0,0],
		[0,3,3,5,3,7,3,3,0],
		[0,0,3,3,3,3,3,0,0],
		[0,0,0,3,3,3,0,0,0],
		[0,3,3,0,0,0,3,3,0],
	],
	[
		[0,0,0,1,1,1,0,0,0],
		[0,0,1,0,0,0,1,0,0],
		[0,1,0,0,0,0,0,1,0],
		[0,1,0,0,0,0,0,1,0],
		[0,0,1,0,0,0,1,0,0],
		[0,0,0,1,1,1,0,0,0],
	],
	[
		[1,1,1,1,1,1,1,1,1],
		[0,0,0,0,0,0,0,0,0],
		[3,3,3,7,5,6,3,3,3],
		[0,0,0,2,2,2,0,0,0],
		[0,0,0,0,0,0,0,0,0],
		[2,2,2,2,2,2,2,2,2],
	],
]

func delete_entities():
	for ball in get_tree().get_nodes_in_group("ball"):
		if ball != $Ball:
			ball.queue_free()
	for powerup in get_tree().get_nodes_in_group("Power-up"):
		powerup.queue_free()
	for brick in get_tree().get_nodes_in_group("Brick"):
		brick.queue_free()

func reset_main_ball():
	$Ball.stop()
	$Ball.reset = true
	$Ball.position = Vector2(81.3, 140)
	$Paddle.position = Vector2(81.5, 145.6)
	get_tree().call_group("ball", "toggle_ghost_powerup_off")

func draw_dots():
	for i in range(10):
		var dot = dot_scene.instantiate()
		add_child(dot)
		dot.visible = false
		dots.append(dot)

func load_level():
	delete_entities()
	reset_main_ball()
	game_started = false
	round_timer = 0.0
	spawn_bricks()
	draw_dots()
	laser_on = false
	ball_count = 1
	$Ball.call_deferred("collision_on")
	final_time = 0.0
	get_tree().paused = false

func spawn_bricks():
	block_count = 0
	for row in range(rows):
		for col in range(columns):
			var brickType = levels[level][row][col]
			if brickType == 0:
				continue
			var brick = brick_scene.instantiate()
			brick.block_broken.connect(_on_block_broken)
			brick.stats = brickStats.new()
			brick.stats.brick_type = levels[level][row][col]
			brick.position = start_offset + Vector2(
				col * (brick_size.x + spacing.x), 
				row * (brick_size.y + spacing.y)
			)
			add_child(brick)
			if brickType != 4:
				block_count += 1

func draw_aim_line(mouse_position):
	aim_dir = (mouse_position - Vector2(81.3, 140)).normalized()
	for i in range(10):
		dots[i].visible = true
		dots[i].position = aim_dir * 5 * (i + 1) + Vector2(81.5, 140.6)

func _ready():
	level = GameState.selected_level
	GameState.total_levels = levels.size()
	load_level()

func _physics_process(float) -> void:
	if get_tree().paused:
		return
		
	var mouse_position = get_global_mouse_position()
	if game_started:
		$Paddle.position.x = clamp(mouse_position.x, 15, 148)
	else:
		draw_aim_line(mouse_position)

func _process(float) -> void:
	if get_tree().paused:
		return
		
	if final_time == 0.0 and game_started:
		round_timer = (Time.get_ticks_msec() - start_time) / 1000
		$timer.text = str(round_timer)
	else:
		$timer.text = str(final_time)

func _input(event):
	if get_tree().paused:
		return
	
	if event is InputEventMouseButton and not game_started:
		game_started = true
		$Ball.fire(aim_dir)
		start_time = Time.get_ticks_msec()
		for i in range(10):
			dots[i].visible = false
	if event.is_action_pressed("pause"):
		get_tree().paused = !get_tree().paused
		$pause_menu.visible = get_tree().paused

func _on_paddle_body_entered(body: Node2D) -> void:
	if game_started and body.is_in_group("ball"):
		var offset = body.position - $Paddle.position
		var percentage = clamp(offset.x / 16, -1, 1)
		var angle = percentage * deg_to_rad(60) #parameter is maximum angle from UP
		var dir = Vector2.UP.rotated(angle).normalized()
		AudioManager.play_sfx("paddle_hit", -10, randf_range(.95, 1.05))
		
		body.fire(dir)

func _on_paddle_area_entered(area: Area2D) -> void:
	if area.is_in_group("Power-up"):
		area.queue_free()
		absorb_powerup[area.powerup_type].call()
		AudioManager.play_sfx("power_up", -10, randf_range(.95, 1.05))

func _on_bottom_bound_body_entered(_body: Node2D) -> void:
	AudioManager.play_sfx("life_lost", -10, randf_range(.95, 1.05))
	ball_count -= 1
	if ball_count == 0:
		$game_over_bg.visible = true
		get_tree().paused = true

func trigger_three_balls_powerup() -> void:
	for i in range(3):
		var ball = ball_scene.instantiate()
		ball.position = $Paddle.position + Vector2(0, -10)
		call_deferred("add_child", ball)
		ball.call_deferred("fire", Vector2.UP.rotated(deg_to_rad(-30 + (30 * i))))
		
		ball_count += 1
	
func trigger_laser_powerup() -> void:
	laser_on = true
	for i in range(4):
		for j in range(2):
			if laser_on:
				var laser = laser_scene.instantiate()
				var marker = $Paddle.get_node("Laser_marker_" + str(j + 1))
				laser.position = marker.global_position
				call_deferred("add_child", laser)
			else:
				return
		await get_tree().create_timer(1.0).timeout

func trigger_ghost_powerup() -> void:
	get_tree().call_group("ball", "toggle_ghost_powerup_on")
	await get_tree().create_timer(10.0).timeout
	get_tree().call_group("ball", "toggle_ghost_powerup_off")

func _on_restart_button_pressed() -> void:
	$game_over_bg.visible = false
	load_level()
	$timer.text = str(round_timer)

func _on_block_broken() -> void:
	block_count -= 1
	if block_count <= 0:
		win()

func win() -> void:
	$win_bg.visible = true
	final_time = round_timer
	$win_bg.get_child(0).text = "Level won in: " + str(round_timer) + "s"
	call_deferred("delete_entities")
	$Ball.call_deferred("collision_off")

func _on_next_level_button_pressed() -> void:
	$win_bg.visible = false
	level += 1
	load_level()

func _on_level_select_button_pressed() -> void:
	$game_over_bg.visible = false
	$pause_menu.visible = false
	$level_select_bg.visible = true

func _on_resume_button_pressed() -> void:
	get_tree().paused = !get_tree().paused
	$pause_menu.visible = get_tree().paused
