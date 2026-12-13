extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	SoundManager.play_music(SoundManager.MUSIC_BAD_ENDING)
	await get_tree().physics_frame
	await get_tree().create_timer(0.5).timeout
	Dialogic.start("ending")
	await Dialogic.timeline_ended
	animation_player.play("credits")
	
func change_scene():
	Global.change_scene("res://Scenes/Main.tscn")
