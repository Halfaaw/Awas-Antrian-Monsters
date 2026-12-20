
extends StaticBody2D

@onready var sprite: Sprite2D = $Sprite2D

@export var growth_stages: Array[Texture2D] = []
@export var seconds_per_stage: float = 2.0

var growth_stage: int = 0
var is_mature: bool = false


func _ready() -> void:
	if growth_stages.size() != 5:
		push_error("Beetroot membutuhkan 5 gambar pertumbuhan!")
		return

	sprite.texture = growth_stages[0]
	grow()


func grow() -> void:
	for i in range(1, growth_stages.size()):
		await get_tree().create_timer(seconds_per_stage).timeout

		growth_stage = i
		sprite.texture = growth_stages[i]

	is_mature = true
	print("Beetroot sudah matang!")


func harvest() -> void:
	if !is_mature:
		return

	is_mature = false
	growth_stage = 0
	sprite.texture = growth_stages[0]

	print("Beetroot dipanen!")
	print("Beetroot mulai tumbuh kembali...")

	grow()
