extends Control

@onready var play_button: TextureButton = $PlayButton
@onready var sound_button: TextureButton = $SoundButton
@onready var background_music: AudioStreamPlayer = $BackgroundMusic

@export var sound_on_normal: Texture2D
@export var sound_on_hover: Texture2D
@export var sound_off_normal: Texture2D
@export var sound_off_hover: Texture2D

@export var game_scene_path: String = "res://scenes/World.tscn"

var sound_enabled: bool = true
var music_bus_index: int


func _ready() -> void:
	music_bus_index = AudioServer.get_bus_index("Music")

	sound_enabled = !AudioServer.is_bus_mute(music_bus_index)

	if !background_music.playing:
		background_music.play()

	play_button.pressed.connect(_on_play_pressed)
	sound_button.pressed.connect(_on_sound_pressed)

	UpdateSoundButton()


func _on_play_pressed() -> void:
	print("Tombol Play ditekan!")
	print("Path World: ", game_scene_path)

	if !ResourceLoader.exists(game_scene_path):
		print("ERROR: Scene World tidak ditemukan!")
		return

	var result = get_tree().change_scene_to_file(game_scene_path)

	if result != OK:
		print("Gagal pindah scene: ", error_string(result))


func _on_sound_pressed() -> void:
	sound_enabled = !sound_enabled

	AudioServer.set_bus_mute(music_bus_index, !sound_enabled)

	UpdateSoundButton()


func UpdateSoundButton() -> void:
	if sound_enabled:
		sound_button.texture_normal = sound_on_normal
		sound_button.texture_hover = sound_on_hover
		sound_button.texture_pressed = sound_on_hover
	else:
		sound_button.texture_normal = sound_off_normal
		sound_button.texture_hover = sound_off_hover
		sound_button.texture_pressed = sound_off_hover
