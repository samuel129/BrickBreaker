extends Node

@onready var sfx: AudioStreamPlayer = $SFX
@onready var music: AudioStreamPlayer = $Music
var sounds = {
	"brick_hit": preload("res://sounds/block-hit.wav"),
	"power_up": preload("res://sounds/power-up.wav"),
	"life_lost": preload("res://sounds/take-damage.wav"),
	"brick_broken": preload("res://sounds/block-broken.wav"),
	"paddle_hit": preload("res://sounds/paddle-hit.wav")
}

func play_sfx(sfx_name: String, volume_db: float = 0.0, pitch: float = 1.0):
	if !sounds.has(sfx_name):
		print("sound dne")
		return
	sfx.stream = sounds[sfx_name]
	sfx.volume_db = volume_db
	sfx.pitch_scale = pitch
	sfx.play()
