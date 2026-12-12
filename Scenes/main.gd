extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	SoundManager.play_music(SoundManager.MUSIC_MAIN_THEME)

func _on_start_pressed() -> void:
	animation_player.play("default")
	Dialogic.start("opening")
	await Dialogic.timeline_ended
	Global.change_scene("res://Scenes/Levels/Phase1/FirstSteps.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
