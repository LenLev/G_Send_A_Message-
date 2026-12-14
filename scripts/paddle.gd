extends AnimatableBody2D

@export var speed: float = 160.0

@onready var playfield: Control = get_parent()
@onready var shape: RectangleShape2D = $CollisionShape2D.shape as RectangleShape2D

func _ready() -> void:
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	var half_width := shape.size.x / 2.0
	var next_x := position.x + direction * speed * delta
	position.x = clampf(next_x, half_width, playfield.size.x - half_width)
