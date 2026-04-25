extends Sprite2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event):
	if event.is_action_pressed("pause"):
		get_tree().paused = !get_tree().paused
		hide()
		print("dog")
