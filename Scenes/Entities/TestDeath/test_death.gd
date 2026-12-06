extends Area2D

var triggered := false

func _on_body_entered(_body):
	if not triggered:
		triggered = true
		call_deferred("_restart_stage")

func _restart_stage():
	Global.reload()
