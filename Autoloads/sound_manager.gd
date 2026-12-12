extends Node

@export var _music_streamer: AudioStreamPlayer
@export var _sfx_streamer: AudioStreamPlayer
 
const MUSIC_BUS := "Music"
const SFX_BUS := "Sfx"
 
# Sound effects
const SFX_PLAYER_STEP = "player_step"
const SFX_PLAYER_LAND = "player_land"
const SFX_PLAYER_DIE = "player_die"
const SFX_PLAYER_RISE = "player_rise"
const SFX_PLAYER_FALL = "player_fall"

const SFX_STRINGS_CUT = "strings_cut"
const SFX_EVIL_LAUGH = "evil_laugh"
const SFX_BLOCK_HIT = "block_hit"
const SFX_BLOCK_ON = "block_on"
const SFX_BLOCK_OFF = "block_off"
 
# Sound effects for the UI
const SFX_UI := "ui"
 
# Music
const MUSIC_MAIN_THEME := "main_theme"
const MUSIC_PHASE_1 = "phase_1"
const MUSIC_PHASE_2 = "phase_2"
const MUSIC_PHASE_3 = "phase_3"
const MUSIC_BAD_ENDING = "bad_ending"
 
var _sfx: Dictionary = {
	"player_step" = preload("res://assets/sfx/player/Steps/player_step.wav"),
	"player_land" = preload("res://assets/sfx/player/Steps/player_land.wav"),
	"player_die" = preload("res://assets/sfx/player/player_die.wav"),
	"player_rise" = preload("res://assets/sfx/player/player_rise.wav"),
	"player_fall" = preload("res://assets/sfx/player/player_fall.wav"),
	"strings_cut" = preload("res://assets/sfx/misc/strings_cut.wav"),
	"evil_laugh" = preload("res://assets/sfx/misc/evil_laugh.wav"),
	"block_hit" = preload("res://assets/sfx/misc/block_hit.wav"),
	"block_on" = preload("res://assets/sfx/misc/block_on.wav"),
	"block_off" = preload("res://assets/sfx/misc/block_off.wav"),
	"SFX_BLOCK_ACTIVATED" = preload("res://assets/sfx/misc/Block_Activated.wav"),
	"SFX_BLOCK_DEACTIVATED" = preload("res://assets/sfx/misc/Block_Deactivated.wav") 
}
 
var _music: Dictionary = {
	"main_theme" = preload("res://assets/music/title_theme.wav"),
	"phase_1" = preload("res://assets/music/phase_1.wav"),
	"phase_2" = preload("res://assets/music/phase_2.wav"),
	"phase_3" = preload("res://assets/music/phase_2.wav"),
	"bad_ending" = preload("res://assets/music/bad_ending.wav")
}
 
var _sfx_streamer_playback: AudioStreamPlaybackPolyphonic
 
 
func _ready() -> void:
	_sfx_streamer.play()
	_sfx_streamer_playback = _sfx_streamer.get_stream_playback() as AudioStreamPlaybackPolyphonic
	#change_music_volume(GameManager.get_option_value("musicVolume"))
	#change_sfx_volume(GameManager.get_option_value("sfxVolume"))
 
 
func play_sfx(sfx_name: String, audio_stream_player: AudioStreamPlayer = null) -> void:
	if not _sfx.has(sfx_name):
		print("Invalid SFX name")
		return
 
	if audio_stream_player != null:
		audio_stream_player.stream = _sfx[sfx_name]
		audio_stream_player.play()
	else:
		_sfx_streamer_playback.play_stream(_sfx[sfx_name])
 
 
func play_music(music_name: String) -> void:
	if not _music.has(music_name):
		print("Invalid music name")
		return
 
	if _music_streamer.playing and _music_streamer.stream.resource_path == _music[music_name].resource_path:
		return
 
	_music_streamer.stream = _music[music_name]
	_music_streamer.play()
 
 
func change_music_volume(value: float) -> void:
	_music_streamer.volume_db = linear_to_db(value)
	var bus_index := AudioServer.get_bus_index(MUSIC_BUS)
	AudioServer.set_bus_mute(bus_index, value == 0)
	if not AudioServer.is_bus_mute(bus_index):
		AudioServer.set_bus_volume_db(bus_index, _music_streamer.volume_db)
 
 
func change_sfx_volume(value: float) -> void:
	_sfx_streamer.volume_db = linear_to_db(value)
	var bus_index := AudioServer.get_bus_index(SFX_BUS)
	AudioServer.set_bus_mute(bus_index, value == 0)
	if not AudioServer.is_bus_mute(bus_index):
		AudioServer.set_bus_volume_db(bus_index, _sfx_streamer.volume_db)
 
func reset_sfx() -> void:
	_sfx_streamer.stop()
	_sfx_streamer.play()
	_sfx_streamer_playback = _sfx_streamer.get_stream_playback() as AudioStreamPlaybackPolyphonic
	_sfx_streamer.stream_paused = false

func reset_sound() -> void:
	_music_streamer.stop()
	_sfx_streamer.stop()
	_sfx_streamer.play()
	_sfx_streamer_playback = _sfx_streamer.get_stream_playback() as AudioStreamPlaybackPolyphonic
 
	_music_streamer.stream_paused = false
	_sfx_streamer.stream_paused = false
