class_name State
extends Node

var player

# Dipanggil ketika state mulai aktif
func Enter() -> void:
	pass

# Dipanggil ketika state selesai
func Exit() -> void:
	pass

# Dipanggil setiap frame
func Process(_delta: float) -> State:
	return null

# Dipanggil setiap physics frame
func Physics(_delta: float) -> State:
	return null

# Dipanggil ketika ada input
func HandleInput(_event: InputEvent) -> State:
	return null
