extends Node

var PlayerScene = preload("res://Scenes/Player/Player.tscn")
var player : Player
# Called when the node enters the scene tree for the first time.
func _ready():
	_load()
		

func _load():
	if get_tree().current_scene and get_tree().current_scene.get_class() == "Node2D":
		player = PlayerScene.instantiate()
		get_tree().current_scene.add_child(player)
		var spawn = get_tree().get_first_node_in_group("player_spawn") as Marker2D
		if spawn:
			player.global_position = spawn.global_position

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

func set_camera_bounds(bounds: Rect2i):
	player.camera.set_bounds(bounds)
