extends Node2D

@export var turn_speed: float = 90.0


func _process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	rotation_degrees += direction * turn_speed * delta
