extends Node

@export var _music_streamer: AudioStreamPlayer
@export var _sfx_streamer: AudioStreamPlayer
 
const MUSIC_BUS := "Music"
const SFX_BUS := "Sfx"
 
# Sound effects
const SFX_TEST := "test"
 
# Sound effects for the UI
const SFX_UI := "ui"
 
# Music
const MUSIC_MAIN_THEME := "main_theme"
 
var _sfx: Dictionary = {
	"SFX_BLOCK_ACTIVATED" = preload("res://assets/sfx/misc/Block_Activated.wav"),
	"SFX_BLOCK_DEACTIVATED" = preload("res://assets/sfx/misc/Block_Deactivated.wav") 
}
 
var _music: Dictionary = {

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
 
 
func reset_sound() -> void:
	_music_streamer.stop()
	_sfx_streamer.stop()
	_sfx_streamer.play()
	_sfx_streamer_playback = _sfx_streamer.get_stream_playback() as AudioStreamPlaybackPolyphonic
 
	_music_streamer.stream_paused = false
	_sfx_streamer.stream_paused = false
