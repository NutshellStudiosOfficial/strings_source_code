extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	SoundManager.play_music(SoundManager.MUSIC_MAIN_THEME)

func _on_start_pressed() -> void:
	animation_player.play("default")
	Dialogic.start("opening")
	await Dialogic.timeline_ended
	Global.change_scene("res://Scenes/Levels/Phase1/FirstSteps.tscn")
	
func _on_options_pressed() -> void:
	animation_player.play("show_options")
	
func _on_back_pressed() -> void:
	animation_player.play("RESET")

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_music_slider_value_changed(value: float) -> void:
	SoundManager.change_music_volume(value)


func _on_sfx_slider_value_changed(value: float) -> void:
	SoundManager.change_sfx_volume(value)
