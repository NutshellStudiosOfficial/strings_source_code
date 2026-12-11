extends Area2D

@export_file("*.tscn") var next_level: String

var triggered := false


func _on_body_entered(_body):
	call_deferred("_end_stage")

func _end_stage():
	if not triggered and next_level:
		triggered = true 
		await Global.fade_in(Color.BLACK, 0.5)
		Global.clear_fade()
		Global.change_scene(next_level)
