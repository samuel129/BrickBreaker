extends Sprite2D

var font = load("res://dogicapixel.ttf")

func _ready():
	await get_tree().process_frame
	for i in range(GameState.total_levels):
		
		var button = Button.new()
		button.text = str(i + 1)
		button.add_theme_font_override("font", font)
		button.pressed.connect(_on_level_pressed.bind(i))
		$Control/MarginContainer/FlowContainer.add_child(button)
		
func _on_level_pressed(level: int):
	GameState.selected_level = level
	self.visible = false
	get_tree().change_scene_to_file("res://brick-breaker.tscn")
	
