extends Node2D

const LETTER_SCENE = preload("res://world/letter.tscn")

@export var message_text: String = "сведения получены"
@export_range(1.0, 1000.0) var speed: float = 80.0
@export_range(1.0, 64.0) var letter_spacing: float = 18.0
@export_range(1, 128) var font_size: int = 16

@onready var cannon: Node2D = $"../Cannon"
@onready var muzzle: Marker2D = $"../Cannon/Muzzle"
@onready var counter: Label = $"../../HUD/DeliveryCounter"

var finished_letters: int = 0

@export_file("*.tscn") var next_scene_path: String = ""

@onready var results: ColorRect = $"../../HUD/ResultsScreen"
@onready var score: Label = results.get_node("Center/Box/Score")
@onready var next_button: Button = results.get_node("Center/Box/Next")
@onready var retry_button: Button = results.get_node("Center/Box/Retry")

var delivered: int = 0
var total_letters: int = 0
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
	cannon.set_process(false)
	$"../../Paddle".set_physics_process(true)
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
	
	letter.finished.connect(_on_letter_finished)
	get_parent().add_child(letter)

func _ready() -> void:
	results.hide()
	total_letters = message_text.replace(" ", "").length()
	update_counter()
	next_button.pressed.connect(_on_next_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	
func update_counter() -> void:
	counter.text = "Delivered %d/%d" % [delivered, total_letters]

func _on_letter_finished(was_delivered: bool) -> void:
	finished_letters += 1

	if was_delivered:
		delivered += 1
		update_counter()

	if finished_letters == total_letters:
		show_results()

func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()


func _on_next_pressed() -> void:
	if not next_scene_path.is_empty():
		get_tree().change_scene_to_file(next_scene_path)

func show_results() -> void:
	$"../../Paddle".set_physics_process(false)
	counter.hide()

	var lost := total_letters - delivered
	score.text = "Delivered %d/%d\nLost %d" % [delivered, total_letters, lost]

	var enough_delivered := delivered * 2 >= total_letters
	next_button.disabled = next_scene_path.is_empty() or not enough_delivered
	results.show()
	retry_button.grab_focus()
