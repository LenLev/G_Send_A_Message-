extends StaticBody2D

@export_range(1, 10) var durability: int = 2

var hits_left: int = 0


func _ready() -> void:
	hits_left = durability


func on_message_hit() -> void:
	if hits_left <= 0:
		return

	hits_left -= 1
	print("Осталось попаданий до разрушения: ", hits_left)

	if hits_left == 0:
		queue_free()
