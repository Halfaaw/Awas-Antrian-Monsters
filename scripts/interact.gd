extends State

@onready var idle: State = $"../Idle"

var target: Node2D = null
var animation_done: bool = false

var original_parent: Node = null
var original_position: Vector2

var original_global_position: Vector2
var target_collision: CollisionShape2D

func Enter() -> void:
	target = player.interaction_area.interactable
	animation_done = false

	if !is_instance_valid(target):
		animation_done = true
		return

	# INTERAKSI DENGAN CUSTOMER
	if target.is_in_group("customer"):
		print("NPC terdeteksi: ", target.name)
		target.TryServe(player)
		animation_done = true
		return

	# CEK APAKAH OBJEK BISA DIAMBIL (TANAMAN MATANG ATAU SWORD)
	var is_sword = target.is_in_group("sword")
	var is_ready_crop = target.is_in_group("carryable") and target.get("is_mature") == true

	if !is_sword and !is_ready_crop:
		animation_done = true
		return
	
	target_collision = target.get_node_or_null("CollisionShape2D")

	if target_collision:
		target_collision.set_deferred("disabled", true)

	original_parent = target.get_parent()
	original_global_position = target.global_position

	target.reparent(player.carry_position)
	target.position = Vector2.ZERO

	player.body.animation_finished.connect(_on_animation_finished)
	player.PlayAnimation("carry")


func _on_animation_finished() -> void:
	animation_done = true


func Process(_delta: float) -> State:
	if animation_done:
		if is_instance_valid(target) and (target.is_in_group("carryable") or target.is_in_group("sword")):

			var item_name = "Sword" if target.is_in_group("sword") else target.get_meta("item_name", target.name)
			var success = player.AddToInventory(item_name)

			if success:
				player.pickup_sound.play()

				# Jika objek adalah Sword
				if target.is_in_group("sword"):
					target.PickUp()

				# Jika objek adalah tanaman
				else:
					target.harvest()

					target.reparent(original_parent, true)
					target.global_position = original_global_position

					if target_collision:
						target_collision.set_deferred("disabled", false)

			else:
				print("Pengambilan dibatalkan: Inventory penuh!")

				target.reparent(original_parent, true)
				target.global_position = original_global_position

				if target_collision:
					target_collision.set_deferred("disabled", false)

		return idle

	return null


func Exit() -> void:
	if player.body.animation_finished.is_connected(_on_animation_finished):
		player.body.animation_finished.disconnect(_on_animation_finished)

	target = null
