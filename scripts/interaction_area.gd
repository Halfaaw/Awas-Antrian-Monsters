
extends Area2D

var interactable: Node2D = null
var interactables: Array[Node2D] = []


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("interactable"):
		RegisterInteractable(body)


func _on_body_exited(body: Node2D) -> void:
	UnregisterInteractable(body)


func _on_area_entered(area: Area2D) -> void:
	print("AREA MASUK: ", area.name)

	var candidate = area.get_parent()

	if is_instance_valid(candidate) and candidate.is_in_group("customer"):
		RegisterInteractable(candidate)
		print("Customer terdeteksi: ", candidate.name)


func _on_area_exited(area: Area2D) -> void:
	print("AREA KELUAR: ", area.name)

	var candidate = area.get_parent()

	if is_instance_valid(candidate):
		UnregisterInteractable(candidate)


func RegisterInteractable(candidate: Node2D) -> void:
	if !interactables.has(candidate):
		interactables.append(candidate)

	UpdateInteractable()


func UnregisterInteractable(candidate: Node2D) -> void:
	interactables.erase(candidate)
	UpdateInteractable()


func UpdateInteractable() -> void:
	interactable = null

	# Periksa dari objek yang terakhir masuk
	for i in range(interactables.size() - 1, -1, -1):
		var candidate = interactables[i]

		if !is_instance_valid(candidate):
			interactables.remove_at(i)
			continue

		if IsInteractable(candidate):
			interactable = candidate
			return


func IsInteractable(candidate: Node2D) -> bool:
	if candidate.is_in_group("carryable"):
		return candidate.get("is_mature") == true

	if candidate.is_in_group("customer"):
		return candidate.get("is_moving") == false

	return false


func can_interact() -> bool:
	UpdateInteractable()
	return is_instance_valid(interactable)
