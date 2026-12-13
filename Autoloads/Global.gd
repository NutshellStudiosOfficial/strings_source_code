extends Node

@onready var animation_player: AnimationPlayer = $AnimationPlayer

const FINAL_LEVEL = "res://Scenes/Levels/Phase3/Final.tscn"
const ENDING_FILE_PATH = "res://Scenes/Levels/Phase3/Ending.tscn"

var PlayerPhase1 = preload("res://Scenes/Player/PlayerPhase1.tscn")
var PlayerPhase2 = preload("res://Scenes/Player/PlayerPhase2.tscn")
var PlayerPhase3 = preload("res://Scenes/Player/PlayerPhase3.tscn")
var player : Player

var ui_layer : CanvasLayer
var next_level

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
	SoundManager.reset_sfx()
	if path == "" and next_level != null:
		if get_tree().current_scene.scene_file_path == FINAL_LEVEL:
			get_tree().change_scene_to_file(ENDING_FILE_PATH)
		else:
			get_tree().change_scene_to_file(next_level)
		while get_tree().current_scene == null:
			await get_tree().process_frame
		_load()
	else:
		var err := get_tree().change_scene_to_file(path)
		if err != OK:
			push_warning("Scene change failed with path: %s" % path)
		while get_tree().current_scene == null:
			await get_tree().process_frame
		_load()

func reload():
	SoundManager.reset_sfx()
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
	
func fade_in(is_white = false, died = false, given_next_level = null):
	if died:
		if given_next_level == null:
			animation_player.play("fade_in_died")
		else:
			next_level = given_next_level
			animation_player.play("fade_in_next_level")
	else:
		print(is_white)
		if is_white and given_next_level != null:
			next_level = given_next_level
			animation_player.play("fade_in_white")
		else:
			if given_next_level != null:
				next_level = given_next_level
				animation_player.play("fade_in_next_level")
			else:
				animation_player.play("fade_in")
	await animation_player.animation_finished

func fade_in_white():
	fade_in(true)
