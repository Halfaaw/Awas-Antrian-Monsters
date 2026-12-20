
extends StaticBody2D

@onready var sprite: Sprite2D = $Sprite2D

@export var growth_stages: Array[Texture2D] = []
@export var seconds_per_stage: float = 2.0
@export var item_name: String = "Carrot"

var growth_stage: int = 0
var is_mature: bool = false


func _ready() -> void:
	if growth_stages.is_empty():
		push_error("Growth stages belum diisi!")
		return

	sprite.texture = growth_stages[0]
	grow()


func grow() -> void:
	for i in range(1, growth_stages.size()):
		await get_tree().create_timer(seconds_per_stage).timeout

		growth_stage = i
		sprite.texture = growth_stages[i]

	is_mature = true
	print(item_name, " sudah matang!")


func harvest() -> void:
	if !is_mature:
		return

	is_mature = false
	growth_stage = 0
	sprite.texture = growth_stages[0]

	print(item_name, " dipanen!")

	grow()
