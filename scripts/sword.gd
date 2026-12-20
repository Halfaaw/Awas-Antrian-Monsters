extends StaticBody2D

signal sword_picked_up

var is_mature: bool = true

func _ready() -> void:
	add_to_group("interactable")
	add_to_group("carryable")
	add_to_group("sword")

func PickUp() -> void:
	print("Sword berhasil diambil!")
	sword_picked_up.emit()
	queue_free()
