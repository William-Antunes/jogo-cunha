extends Area2D
@export var lifetime: float = 5.0
var direction: Vector2 = Vector2.ZERO
var speed: float = 200.0
var damage: int = 10
var has_hit: bool = false
@onready var lifetime_timer: Timer = $LifetimeTimer
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if lifetime_timer:
		lifetime_timer.wait_time = lifetime
		lifetime_timer.timeout.connect(_on_lifetime_expired)
		lifetime_timer.start()
func _physics_process(delta: float) -> void:
	position += direction * speed * delta
func setup(new_direction: Vector2, new_damage: int, new_speed: float) -> void:
	direction = new_direction.normalized()
	damage = new_damage
	speed = new_speed
	_update_rotation()
func _update_rotation() -> void:
	if direction != Vector2.ZERO:
		rotation = direction.angle()
func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return
	if body.is_in_group("player"):
		has_hit = true
		if body.has_method("take_damage"):
			body.take_damage(damage)
		_destroy()
func _on_lifetime_expired() -> void:
	_destroy()
func _destroy() -> void:
	if lifetime_timer and not lifetime_timer.is_stopped():
		lifetime_timer.stop()
	queue_free()
