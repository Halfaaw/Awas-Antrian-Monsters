extends Node

@export var skeleton_scene: PackedScene
@export var goblin_scene: PackedScene
@export var spawn_delay: float = 2.0

@onready var spawn_point: Marker2D = $"../CustomerSpawn"
@onready var stop_point: Marker2D = $"../CustomerStop"
@onready var customers_container: Node2D = $"../Customers"
@onready var queue_positions: Array[Marker2D] = [
	$"../QueuePosition1",
	$"../QueuePosition2",
	$"../QueuePosition3"
]

const MAX_QUEUE: int = 3

# Berisi pelanggan yang sedang dilayani dan yang sedang mengantre.
var customers: Array[Node2D] = []


func _ready() -> void:
	await get_tree().create_timer(8.0).timeout
	SpawnLoop()


func SpawnLoop() -> void:
	while is_inside_tree():
		SpawnCustomer()
		await get_tree().create_timer(spawn_delay).timeout


func SpawnCustomer() -> void:
	if customers.size() >= MAX_QUEUE + 1:
		return

	var customer_scenes: Array[PackedScene] = [
		skeleton_scene,
		goblin_scene
	]

	var selected_scene: PackedScene = customer_scenes.pick_random()

	var customer = selected_scene.instantiate()
	customers_container.add_child(customer)

	customer.global_position = spawn_point.global_position

	# Masukkan pelanggan baru ke antrean.
	customers.append(customer)

	# Sambungkan sinyal ketika pelanggan dihapus.
	customer.tree_exited.connect(
		OnCustomerExited.bind(customer)
	)

	print("Customer muncul: ", customer.customer_name)

	# Perbarui posisi seluruh pelanggan.
	UpdateQueuePositions()

	print("Jumlah pelanggan: ", customers.size())


func UpdateQueuePositions() -> void:
	print("\n=== UPDATE QUEUE ===")
	print("Jumlah customer: ", customers.size())

	for i in range(customers.size()):
		var customer = customers[i]

		print("--- Index: ", i, " ---")
		print("Customer: ", customer)
		print("Valid: ", is_instance_valid(customer))

		if not is_instance_valid(customer):
			continue

		if i == 0:
			print("Target: CustomerStop")
			customer.MoveTo(stop_point.global_position, true)
		else:
			var queue_index = i - 1

			print("Target: Queue ", queue_index + 1)

			if queue_index < queue_positions.size():
				customer.MoveTo(
					queue_positions[queue_index].global_position,
					false
				)
			else:
				print("ERROR: Queue position tidak tersedia!")


func OnCustomerExited(customer: Node2D) -> void:
	customers.erase(customer)

	print("Customer telah meninggalkan area.")

	# Pelanggan di belakang maju mengisi posisi kosong.
	UpdateQueuePositions()
