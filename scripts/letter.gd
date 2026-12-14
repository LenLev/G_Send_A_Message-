extends CharacterBody2D
signal finished(was_delivered: bool)
const LETTER_BURST := preload("res://world/letter_burst.tscn")

@export var speed: float = 80.0
@export var launch_angle: float = -30.0

@onready var visual: Label = $Visual
@onready var playfield: Control = $"../.."

var half_size := Vector2.ZERO
var is_receiving: bool = false
var receiver_position := Vector2.ZERO
var is_finished: bool = false

func _ready() -> void:
	visual.reset_size()
	visual.position = -visual.size / 2
	half_size = visual.size / 2

	var rectangle := RectangleShape2D.new()
	rectangle.size = visual.size
	$CollisionShape2D.shape = rectangle

	velocity = Vector2.RIGHT.rotated(deg_to_rad(launch_angle)) * speed

func start_receiving(target_position: Vector2) -> void:
	if is_receiving or is_finished:
		return

	is_receiving = true
	receiver_position = target_position

	$CollisionShape2D.set_deferred("disabled", true)

func _physics_process(delta: float) -> void:
	if is_receiving:
		global_position = global_position.move_toward(
			receiver_position,
			speed * delta
		)

		if global_position == receiver_position:
			finish(true)

		return

	var motion := velocity * delta

	for attempt in range(4):
		var collision := move_and_collide(motion)

		if collision == null:
			break

		var collider := collision.get_collider()
		if collider is Node and collider.is_in_group("hazard"):
			destroy()
			return
		if collider is PhysicsBody2D and collider.is_queued_for_deletion():
			add_collision_exception_with(collider)
			motion = collision.get_remainder()
			continue

		if collider != null and collider.has_method("on_message_hit"):
			collider.call("on_message_hit")

		var normal := collision.get_normal()
		velocity = velocity.bounce(normal)
		motion = collision.get_remainder().bounce(normal)

	var limit := playfield.size - half_size

	if position.x < half_size.x or position.x > limit.x:
		position.x = clampf(position.x, half_size.x, limit.x)
		velocity.x = -velocity.x

	if position.y < half_size.y or position.y > limit.y:
		position.y = clampf(position.y, half_size.y, limit.y)
		velocity.y = -velocity.y

func destroy() -> void:
	var burst := LETTER_BURST.instantiate() as CPUParticles2D
	get_parent().add_child(burst)
	burst.global_position = global_position
	burst.finished.connect(burst.queue_free)
	burst.emitting = true
	finish(false)

func finish(was_delivered: bool) -> void:
	if is_finished:
		return

	is_finished = true

	hide()
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)

	finished.emit(was_delivered)
	queue_free()
