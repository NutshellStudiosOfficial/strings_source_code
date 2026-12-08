extends Node2D

@onready var control: Control = $Control

func _on_start_pressed() -> void:
	control.hide()
	Dialogic.start("opening")
	await Dialogic.timeline_ended
	Global.change_scene("res://Scenes/Levels/Test/Test.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
