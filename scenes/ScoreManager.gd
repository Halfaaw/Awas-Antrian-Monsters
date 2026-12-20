
extends Node

const SCORE_PER_CUSTOMER: int = 100

var current_score: int = 0

@export var digits_atlas: Texture2D

@onready var digit_nodes: Array[TextureRect] = [
	$"../ScorePanel/ScoreDigits/Digit1",
	$"../ScorePanel/ScoreDigits/Digit2",
	$"../ScorePanel/ScoreDigits/Digit3",
	$"../ScorePanel/ScoreDigits/Digit4",
	$"../ScorePanel/ScoreDigits/Digit5",
	$"../ScorePanel/ScoreDigits/Digit6"
]

@onready var final_digit_nodes: Array[TextureRect] = [
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit1",
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit2",
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit3",
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit4",
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit5",
	$"../GameOverScreen/FinalScorePanel/ScoreDigits/Digit6"
]

@onready var score_popup: TextureRect = $"../ScorePopup"
@onready var score_up: AudioStreamPlayer = $ScoreUp


func _ready() -> void:
	UpdateScore()


func AddScore() -> void:
	current_score += SCORE_PER_CUSTOMER

	UpdateScore()
	ShowScorePopup()

	score_up.play()

	print("Skor bertambah: +100")
	print("Total skor: ", current_score)


func UpdateScore() -> void:
	var score_text = str(current_score).pad_zeros(6)

	UpdateDigitDisplay(digit_nodes, score_text)
	UpdateDigitDisplay(final_digit_nodes, score_text)


func UpdateDigitDisplay(nodes: Array[TextureRect], score_text: String) -> void:
	for i in range(nodes.size()):
		var digit = int(score_text[i])

		var atlas_texture = AtlasTexture.new()
		atlas_texture.atlas = digits_atlas
		atlas_texture.region = Rect2(digit * 12, 0, 12, 16)

		nodes[i].texture = atlas_texture


func ShowScorePopup() -> void:
	score_popup.visible = true
	score_popup.modulate.a = 1.0

	var start_position = score_popup.position

	var tween = create_tween()

	tween.parallel().tween_property(
		score_popup,
		"position:y",
		start_position.y - 12,
		0.7
	)

	tween.parallel().tween_property(
		score_popup,
		"modulate:a",
		0.0,
		0.7
	)

	await tween.finished

	score_popup.visible = false
	score_popup.position = start_position
	score_popup.modulate.a = 1.0
