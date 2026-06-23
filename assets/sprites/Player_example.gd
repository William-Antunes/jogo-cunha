extends CharacterBody2D
@export var max_health: int = 50
var health: int
var is_invulnerable: bool = false
@export var invulnerability_duration: float = 0.5
signal health_changed(current: int, max: int)
signal player_died
func _ready() -> void:
	add_to_group("player")
	health = max_health
	emit_signal("health_changed", health, max_health)
	print("Player inicializado com ", health, " de vida máxima")
func take_damage(amount: int) -> void:
	if is_invulnerable:
		return
	print("Player recebeu ", amount, " de dano!")
	health -= amount
	health = max(0, health)
	emit_signal("health_changed", health, max_health)
	if health > 0:
		_activate_invulnerability()
	else:
		_die()
func _activate_invulnerability() -> void:
	is_invulnerable = true
	await get_tree().create_timer(invulnerability_duration).timeout
	is_invulnerable = false
func _die() -> void:
	print("Player morreu!")
	emit_signal("player_died")
func _blink_sprite() -> void:
	var sprite = $Sprite2D
	if not sprite:
		return
	var blink_duration = 0.1
	var remaining_time = invulnerability_duration
	while remaining_time > 0:
		sprite.visible = not sprite.visible
		await get_tree().create_timer(blink_duration).timeout
		remaining_time -= blink_duration
	sprite.visible = true
