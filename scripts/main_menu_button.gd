extends TextureButton


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	var scene_path = "res://scenes/main_menu.tscn"

	if !ResourceLoader.exists(scene_path):
		print("MainMenu tidak ditemukan!")
		return

	var result = get_tree().change_scene_to_file(scene_path)

	if result != OK:
		print("Gagal kembali ke MainMenu!")
