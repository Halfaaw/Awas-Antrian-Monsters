
extends Node2D

@export var customer_name: String = "Goblin"
@export var move_speed: float = 80.0
@export var patience_duration: float = 20.0
@export var beetroot_icon: Texture2D
@export var carrot_icon: Texture2D
@export var sword_icon: Texture2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var order_label: Label = $OrderLabel
@onready var patience_sprite: AnimatedSprite2D = $PatienceSprite
@onready var health_manager = get_tree().get_first_node_in_group("health_manager")
@onready var order_icon: TextureRect = $OrderIcon
@onready var score_manager = get_tree().get_first_node_in_group("score_manager")

var patience_remaining: float = 0.0
var waiting_for_order: bool = false
var current_happiness: int = -1

var requested_item: String = ""
var order_completed: bool = false

var target_position: Vector2
var is_moving: bool = false
var is_leaving: bool = false

var start_patience_on_arrival: bool = true

func _ready() -> void:
	print("Nama Customer: ", name)
	print("Animated Sprite: ", animated_sprite)

	GenerateRandomOrder()
	UpdateOrder()

	if animated_sprite != null:
		animated_sprite.play("idle")
	else:
		push_error("AnimatedSprite2D tidak ditemukan!")



# MEMILIH PESANAN SECARA ACAK
func GenerateRandomOrder() -> void:
	var items: Array[String] = [
		"Beetroot",
		"Carrot",
		"Sword"
	]

	requested_item = items.pick_random()
	
# MENYERAGAMKAN NAMA BARANG
func NormalizeItemName(item_name: String) -> String:
	if item_name.begins_with("Carrot"):
		return "Carrot"

	elif item_name.begins_with("Beetroot"):
		return "Beetroot"

	return item_name


# MENAMPILKAN PESANAN
func UpdateOrder() -> void:
	order_label.text = ""

	match requested_item:
		"Beetroot":
			order_icon.texture = beetroot_icon

		"Carrot":
			order_icon.texture = carrot_icon
		
		"Sword":
			order_icon.texture = sword_icon

	order_icon.visible = true

	print("Pesanan: ", requested_item)
	print("Gambar pesanan: ", order_icon.texture)
	print("Ukuran ikon: ", order_icon.size)


# BERGERAK MENUJU POSISI TUJUAN
func MoveTo(target_pos: Vector2, start_patience: bool = true) -> void:
	if animated_sprite == null:
		push_error("AnimatedSprite2D tidak ditemukan!")
		return

	target_position = target_pos
	is_moving = true
	is_leaving = false
	start_patience_on_arrival = start_patience

	animated_sprite.flip_h = true
	animated_sprite.play("walk")


# PROSES PERGERAKAN


func _process(delta: float) -> void:
	# Customer sedang berjalan
	if is_moving:
		global_position = global_position.move_toward(
			target_position,
			move_speed * delta
		)

		if global_position.distance_to(target_position) < 1.0:
			global_position = target_position
			is_moving = false

			if is_leaving:
				queue_free()
			else:
				animated_sprite.play("idle")

				if start_patience_on_arrival:
					StartPatienceTimer()

		return

	# Customer sedang menunggu pesanan
	if waiting_for_order:
		patience_remaining -= delta
		UpdatePatienceDisplay()

		if patience_remaining <= 0:
			patience_remaining = 0
			waiting_for_order = false
			UpdateHappiness(3)

			order_icon.visible = false
			order_label.text = "Marah!"

			print(customer_name, " marah! Waktu habis.")

			if health_manager:
				health_manager.TakeDamage()

			Leave()




# MELAYANI CUSTOMER


func TryServe(player: Player) -> void:
	if order_completed or is_moving:
		return

	# Pastikan slot yang dipilih valid
	var item_index = player.selected_slot

	if item_index < 0 or item_index >= player.inventory.size():
		order_label.text = "Slot kosong!"
		return

	# Ambil barang dari slot terpilih
	var selected_item = player.inventory[item_index]

	# Periksa apakah slot kosong
	if selected_item == "":
		order_label.text = "Slot kosong!"
		return

	# Samakan nama barang sebelum dibandingkan
	var normalized_item = NormalizeItemName(selected_item)

	# Periksa apakah barang sesuai pesanan
	if normalized_item != requested_item:
		order_label.text = "Barang tidak sesuai!"
		return

	# Hapus barang dari inventory
	waiting_for_order = false
	player.inventory[item_index] = ""
	player.inventory_changed.emit()

	order_completed = true

	# Tambahkan skor
	if score_manager:
		score_manager.AddScore()

	order_icon.visible = false
	order_label.text = "Terima kasih!"

	print(customer_name, " berhasil dilayani!")
	print("Barang diberikan: ", selected_item)
	print("Jenis barang: ", normalized_item)
	print("Inventory: ", player.inventory)

	Leave()




# CUSTOMER MENINGGALKAN AREA
func Leave() -> void:
	is_leaving = true

	# Hentikan pergerakan otomatis dari _process()
	is_moving = false

	# Mulai animasi berjalan
	animated_sprite.play("walk")

	# Gerakan pertama: naik sedikit
	var tween = create_tween()

	tween.tween_property(
		self,
		"global_position",
		global_position + Vector2(0, -25),
		0.3
	)

	await tween.finished

	# Berbalik arah menghadap kanan
	animated_sprite.flip_h = false

	# Gerakan kedua: berjalan ke kanan
	tween = create_tween()

	tween.tween_property(
		self,
		"global_position",
		global_position + Vector2(500, 0),
		2.0
	)

	await tween.finished

	# Hapus Customer dari scene
	queue_free()
	
func StartPatienceTimer() -> void:
	patience_remaining = patience_duration
	waiting_for_order = true
	UpdateHappiness(0)
	
func UpdatePatienceDisplay() -> void:
	var percentage = patience_remaining / patience_duration

	if percentage > 0.75:
		UpdateHappiness(0)

	elif percentage > 0.50:
		UpdateHappiness(1)

	elif percentage > 0.25:
		UpdateHappiness(2)

	else:
		UpdateHappiness(3)
	
func UpdateHappiness(stage: int) -> void:
	if current_happiness == stage:
		return

	current_happiness = stage

	patience_sprite.stop()
	patience_sprite.animation = "happiness"
	patience_sprite.frame = stage
