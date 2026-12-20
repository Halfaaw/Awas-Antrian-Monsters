extends State

@export var move_speed: float = 100.0

@onready var idle: State = $"../Idle"
@onready var run: State = $"../Run"
@onready var roll: State = $"../Roll"


func Enter() -> void:
	player.PlayAnimation("walking")


func Process(_delta: float) -> State:
	if Input.is_action_just_pressed("roll"):
		return roll
	
	var direction = Input.get_vector(
		"left", "right", "up", "down"
	)

	if direction == Vector2.ZERO:
		return idle

	if Input.is_action_pressed("run"):
		return run

	return null


func Physics(_delta: float) -> State:
	var direction = Input.get_vector(
		"left", "right", "up", "down"
	)

	player.SetFacing(direction)
	player.velocity = direction * move_speed
	return null
