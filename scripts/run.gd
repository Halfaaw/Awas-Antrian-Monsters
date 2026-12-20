extends State

@export var run_speed: float = 180.0

@onready var idle: State = $"../Idle"
@onready var walking: State = $"../Walking"


func Enter() -> void:
	player.PlayAnimation("run")


func Process(_delta: float) -> State:
	var direction = Input.get_vector(
		"left", "right", "up", "down"
	)

	if direction == Vector2.ZERO:
		return idle

	if !Input.is_action_pressed("run"):
		return walking

	return null


func Physics(_delta: float) -> State:
	var direction = Input.get_vector(
		"left", "right", "up", "down"
	)

	player.SetFacing(direction)
	player.velocity = direction * run_speed
	return null
