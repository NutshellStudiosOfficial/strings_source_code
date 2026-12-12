extends Node

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var PlayerPhase1 = preload("res://Scenes/Player/PlayerPhase1.tscn")
var PlayerPhase2 = preload("res://Scenes/Player/PlayerPhase2.tscn")
var PlayerPhase3 = preload("res://Scenes/Player/PlayerPhase3.tscn")
var player : Player

var ui_layer : CanvasLayer

# fade in and out
var fade_rect : ColorRect 
var _fade_tween : Tween
# Called when the node enters the scene tree for the first time.
func _ready():
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	ui_layer.layer = 10
	_load()
		
func _load():
	var scene := get_tree().current_scene
	if scene == null or scene is not Node2D:
		return
	var spawn := get_tree().get_first_node_in_group("player_spawn") as Marker2D
	if spawn == null:
		player = null
		return
	var phase = 1
	if "player_phase" in scene:
		phase = scene.player_phase
	match phase:
		1:
			player = PlayerPhase1.instantiate()
		2:
			player = PlayerPhase2.instantiate()
		3:
			player = PlayerPhase3.instantiate()
	scene.add_child(player)
	player.global_position = spawn.global_position
	if scene is Level:
		## Eventually everything above can be moved here. I just don't want to break things in case someone has started working on levels
		await get_tree().process_frame
		scene.setup(player)

func change_scene(path: String):
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_warning("Scene change failed with path: %s" % path)
	while get_tree().current_scene == null:
		await get_tree().process_frame
	_load()


func reload():
	if get_tree().current_scene == null:
		return
	get_tree().reload_current_scene()
	while get_tree().current_scene == null:
		await get_tree().process_frame
	_load()

func set_camera_bounds(key: Variant, bounds: Rect2i, offset: Vector2):
	player.camera.set_bounds(key, bounds, offset)

func remove_camera_bounds(key: Variant):
	player.camera.remove_bounds(key)
	
func fade_in(is_white = false):
	#if _fade_tween and _fade_tween.is_valid():
		#_fade_tween.kill()
	#if fade_rect:
		#fade_rect.queue_free()
	#fade_rect = ColorRect.new()
	#fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	#fade_rect.color = color
	#fade_rect.modulate.a = 0
	#ui_layer.add_child(fade_rect)
	#fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	#_fade_tween = create_tween()
	#_fade_tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	#await _fade_tween.finished
	if is_white:
		animation_player.play("fade_in_white")
	else:
		animation_player.play("fade_in")
	await animation_player.animation_finished

func fade_out(duration: float):
	if not fade_rect:
		push_error("Tried to fade out without a fade in")
		return
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await _fade_tween.finished
	fade_rect.queue_free()

func clear_fade():
	if fade_rect:
		fade_rect.queue_free()
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

func fade_in_white():
	fade_in(true)
