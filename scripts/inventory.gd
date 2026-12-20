extends Node

signal inventory_changed
signal selection_changed

const MAX_SLOTS = 3

var items: Array[String] = []
var selected_slot: int = 0


func AddItem(item_name: String) -> bool:
	if items.size() >= MAX_SLOTS:
		print("Inventory penuh!")
		return false

	items.append(item_name)

	print("Barang ditambahkan: ", item_name)
	print("Inventory: ", items)
	print("Autoload Inventory aktif: ", items)

	inventory_changed.emit()

	return true


func RemoveItem(item_name: String) -> void:
	if items.has(item_name):
		items.erase(item_name)

		if selected_slot >= items.size():
			selected_slot = max(0, items.size() - 1)

		inventory_changed.emit()
		selection_changed.emit()


func GetSelectedItem() -> String:
	if selected_slot >= items.size():
		return ""

	return items[selected_slot]


func SelectSlot(index: int) -> void:
	if index < 0 or index >= MAX_SLOTS:
		return

	selected_slot = index
	selection_changed.emit()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		AddItem("Carrot")
