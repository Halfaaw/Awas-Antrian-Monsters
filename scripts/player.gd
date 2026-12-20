class_name Player
extends CharacterBody2D

signal inventory_changed

@onready var body: AnimatedSprite2D = $body
@onready var hair: AnimatedSprite2D = $hair
@onready var state_machine: PlayerStateMachine = $StateMachine
@onready var interaction_area: Area2D = $InteractionArea
@onready var carry_position: Marker2D = $CarryPosition
@onready var pickup_sound: AudioStreamPlayer = $PickupSound

var facing_direction: Vector2 = Vector2.DOWN
var carried_object: Node2D = null

const MAX_INVENTORY: int = 3

var inventory: Array[String] = ["", "", ""]
var selected_slot: int = 0


# Opsional: Hubungkan node InventoryUI lewat Inspector jika ingin UI otomatis update
@export var inventory_ui: Control


func _ready() -> void:
	state_machine.Initialize(self)
	PlayAnimation("idle")


func _process(_delta: float) -> void:
	hair.animation = body.animation
	hair.set_frame_and_progress(
		body.frame,
		body.frame_progress
	)


func _physics_process(_delta: float) -> void:
	move_and_slide()


func PlayAnimation(animation_name: String) -> void:
	body.play(animation_name)


func SetFacing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return

	facing_direction = direction.normalized()

	if direction.x < 0:
		body.flip_h = true
		hair.flip_h = true
		carry_position.position.x = -abs(carry_position.position.x)
	elif direction.x > 0:
		body.flip_h = false
		hair.flip_h = false
		carry_position.position.x = abs(carry_position.position.x)


func PickUpObject(object: Node2D) -> void:
	print("PickUpObject dipanggil!")
	print("Objek: ", object.name)

	carried_object = object

	object.reparent(carry_position)
	object.position = Vector2.ZERO

	print("Parent sekarang: ", object.get_parent().name)


func AddToInventory(item_name: String) -> bool:
	for i in range(MAX_INVENTORY):
		if inventory[i] == "":
			inventory[i] = item_name

			print("Barang ditambahkan: ", item_name)
			print("Inventory: ", inventory)

			inventory_changed.emit()
			return true

	print("Inventory penuh!")
	return false
