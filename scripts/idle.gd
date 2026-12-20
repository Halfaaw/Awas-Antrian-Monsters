extends State

@onready var walking: State = $"../Walking"
@onready var interact: State = $"../Interact"


func Enter() -> void:
	player.PlayAnimation("idle")


func Process(_delta: float) -> State:
	if Input.is_action_just_pressed("interact"):
		print("Tombol F ditekan!")

		print("Interactable: ", player.interaction_area.interactable)

		if player.interaction_area.can_interact():
			print("Bisa berinteraksi!")
			return interact
		else:
			print("Tidak bisa berinteraksi!")

	var direction = Input.get_vector(
		"left", "right", "up", "down"
	)

	if direction != Vector2.ZERO:
		return walking

	return null


func Physics(_delta: float) -> State:
	player.velocity = Vector2.ZERO
	return null
