
extends State

@export var roll_speed: float = 250.0
@export var roll_duration: float = 0.5

@onready var idle: State = $"../Idle"
@onready var walking: State = $"../Walking"

var roll_timer: float = 0.0
var roll_direction: Vector2 = Vector2.DOWN


func Enter() -> void:
	roll_timer = roll_duration
	roll_direction = player.facing_direction

	player.PlayAnimation("roll")


func Physics(delta: float) -> State:
	roll_timer -= delta

	player.velocity = roll_direction * roll_speed

	if roll_timer <= 0:
		if Input.get_vector("left", "right", "up", "down") != Vector2.ZERO:
			return walking
		return idle

	return null
