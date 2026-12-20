extends Node2D

@export var sword_scene: PackedScene
@export var spawn_interval: float = 5.0
@export var spawn_position: Vector2 = Vector2(300, 200)

var can_spawn: bool = true

func _ready() -> void:
	spawn_sword()

func spawn_sword() -> void:
	if !can_spawn:
		return

	can_spawn = false

	var sword = sword_scene.instantiate()

	# Hubungkan signal SEBELUM Sword dimasukkan ke World
	sword.sword_picked_up.connect(_on_sword_picked_up)

	get_parent().add_child.call_deferred(sword)

	await get_tree().process_frame

	sword.global_position = spawn_position

	print("Sword berhasil muncul!")
	print("Signal terhubung: ", sword.sword_picked_up.is_connected(_on_sword_picked_up))

func _on_sword_picked_up() -> void:
	print("Sword diambil! Menunggu 5 detik...")

	await get_tree().create_timer(spawn_interval).timeout

	can_spawn = true
	spawn_sword()
