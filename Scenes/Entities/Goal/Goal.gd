extends Area2D

@export_file("*.tscn") var next_level: String

const LAST_PHASE_1_LEVEL = "res://Scenes/Levels/Phase1/TestV2.tscn"
const LAST_PHASE_2_LEVEL = "res://Scenes/Levels/Phase2/SawChase.tscn"

var triggered := false

func _on_body_entered(_body):
	call_deferred("_end_stage")

func _end_stage():
	if not triggered and next_level:
		triggered = true
		var current_scene = get_tree().current_scene.scene_file_path
		if current_scene == LAST_PHASE_1_LEVEL or current_scene == LAST_PHASE_2_LEVEL:
			await Global.fade_in(true, false, next_level)
		else:
			await Global.fade_in(false, false, next_level)
