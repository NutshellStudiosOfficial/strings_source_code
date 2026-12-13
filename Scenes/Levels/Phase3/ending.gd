extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	SoundManager.play_music(SoundManager.MUSIC_BAD_ENDING)
	await get_tree().physics_frame
	await get_tree().create_timer(0.5).timeout
	Dialogic.start("ending")
	await Dialogic.timeline_ended
	Global.change_scene("res://Scenes/Main.tscn")
