
extends Node

const MAX_HEALTH: int = 3

var current_health: int = MAX_HEALTH

@onready var game_over_screen: Control = $"../GameOverScreen"
@onready var hearts: Array[TextureRect] = [
	$"../HeartsContainer/Heart1",
	$"../HeartsContainer/Heart2",
	$"../HeartsContainer/Heart3"
]

@export var full_heart: Texture2D
@export var empty_heart: Texture2D


func _ready() -> void:
	UpdateHearts()


func TakeDamage() -> void:
	if current_health <= 0:
		return

	current_health -= 1
	UpdateHearts()

	print("Nyawa tersisa: ", current_health)

	if current_health <= 0:
		GameOver()


func UpdateHearts() -> void:
	for i in range(MAX_HEALTH):
		if i < current_health:
			hearts[i].texture = full_heart
		else:
			hearts[i].texture = empty_heart


func GameOver() -> void:
	game_over_screen.visible = true
	get_tree().paused = true
	game_over_screen.process_mode = Node.PROCESS_MODE_ALWAYS

	print("GAME OVER!")


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scene/MainMenu.tscn")
