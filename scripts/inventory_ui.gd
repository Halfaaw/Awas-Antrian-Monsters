
extends Control

@onready var player: Player = get_node("../..")

@onready var slot_highlight: TextureRect = $InventoryBar/SlotHighlight

@onready var slots: Array[TextureRect] = [
	$InventoryBar/Slot1,
	$InventoryBar/Slot2,
	$InventoryBar/Slot3
]

# Daftar gambar barang
# Daftar gambar barang
const ITEM_TEXTURES = {
	"Carrot": preload("res://assets/Crops/carrots/carrot_05.png"),
	"Beetroot": preload("res://assets/Crops/beetroot/beetroot_05.png"),
	"Sword": preload("res://assets/Tools/sword.png")
}


func _ready() -> void:
	player.inventory_changed.connect(UpdateInventory)

	UpdateInventory()
	UpdateHighlight()


# MEMPERBARUI GAMBAR INVENTORY
func UpdateInventory() -> void:
	for i in range(3):
		var item_name = player.inventory[i]

		if item_name != "":
			slots[i].visible = true

			var texture_name = item_name

			# Menghilangkan angka di belakang nama item
			texture_name = texture_name.trim_suffix("2")
			texture_name = texture_name.trim_suffix("3")
			texture_name = texture_name.trim_suffix("4")

			slots[i].texture = ITEM_TEXTURES.get(texture_name, null)

		else:
			slots[i].visible = false
			slots[i].texture = null


# MEMINDAHKAN HIGHLIGHT
func UpdateHighlight() -> void:
	slot_highlight.position = slots[player.selected_slot].position

# MEMILIH SLOT
func SelectSlot(index: int) -> void:
	if index < 0 or index >= 3:
		return

	player.selected_slot = index
	UpdateHighlight()


# INPUT KEYBOARD
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("slot_1"):
		SelectSlot(0)

	elif event.is_action_pressed("slot_2"):
		SelectSlot(1)

	elif event.is_action_pressed("slot_3"):
		SelectSlot(2)
