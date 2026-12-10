extends Node2D

const LETTER_SCENE = preload("res://world/letter.tscn")

@export var message_text: String = "сведения получены"
@export_range(1.0, 1000.0) var speed: float = 80.0
@export_range(1.0, 64.0) var letter_spacing: float = 18.0
@export_range(1, 128) var font_size: int = 16

@onready var cannon: Node2D = $"../Cannon"
@onready var muzzle: Marker2D = $"../Cannon/Muzzle"

var has_fired: bool = false
var is_sending: bool = false
var next_character: int = 0
var time_until_next: float = 0.0

var shot_position := Vector2.ZERO
var shot_angle: float = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER:
			launch()


func launch() -> void:
	if has_fired or message_text.is_empty():
		return

	shot_position = get_parent().to_local(muzzle.global_position)
	shot_angle = cannon.rotation_degrees

	has_fired = true
	is_sending = true
	next_character = 0

	emit_next_character()
	time_until_next = letter_spacing / speed


func _physics_process(delta: float) -> void:
	if not is_sending:
		return

	time_until_next -= delta

	while time_until_next <= 0.0 and is_sending:
		emit_next_character()
		time_until_next += letter_spacing / speed


func emit_next_character() -> void:
	var character := message_text[next_character]
	next_character += 1

	if next_character >= message_text.length():
		is_sending = false

	if character == " ":
		return

	var letter = LETTER_SCENE.instantiate()

	letter.position = shot_position
	letter.speed = speed
	letter.launch_angle = shot_angle

	var visual: Label = letter.get_node("Visual")
	visual.text = character
	visual.add_theme_font_size_override("font_size", font_size)

	get_parent().add_child(letter)
