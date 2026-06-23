extends CharacterBody2D
enum STATE {
	IDLE,
	CHASE,
	MELEE_ATTACK,
	RANGED_ATTACK,
	HURT,
	DEAD
}
signal attack_started(attack_type: String)
signal attack_finished
signal boss_died
signal health_changed(current: int, max: int)
@export var detection_range: float = 400.0
@export var melee_range: float = 50.0
@export var attack_cooldown: float = 1.5
@export var telegraph_time: float = 0.3
@export var hitbox_active_time: float = 0.2
@export var melee_damage: int = 15
@export var ranged_damage: int = 10
@export var move_speed: float = 100.0
@export var max_health: int = 100
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 200.0
var current_state: STATE = STATE.IDLE
var previous_state: STATE = STATE.IDLE
var health: int
var player: Node2D = null
var velocity: Vector2 = Vector2.ZERO
var last_attack_type: String = "none"
var has_hit_this_attack: bool = false
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var melee_hitbox: Area2D = $MeleeHitbox
@onready var projectile_spawn: Marker2D = $ProjectileSpawn
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
func _ready() -> void:
	health = max_health
	emit_signal("health_changed", health, max_health)
	add_to_group("boss")
	if attack_cooldown_timer:
		attack_cooldown_timer.timeout.connect(_on_attack_cooldown_finished)
	if melee_hitbox:
		melee_hitbox.body_entered.connect(_on_melee_hitbox_entered)
		melee_hitbox.monitoring = false
	_change_state(STATE.IDLE)
func _physics_process(delta: float) -> void:
	if player == null:
		player = _find_player()
	match current_state:
		STATE.IDLE:
			_handle_idle()
		STATE.CHASE:
			_handle_chase()
		STATE.MELEE_ATTACK:
			_handle_melee_attack()
		STATE.RANGED_ATTACK:
			_handle_ranged_attack()
		STATE.HURT:
			pass
		STATE.DEAD:
			pass
	velocity = move_and_slide(velocity)
func _change_state(new_state: STATE) -> void:
	if new_state == current_state:
		return
	previous_state = current_state
	current_state = new_state
	if animated_sprite:
		animated_sprite.stop()
	match new_state:
		STATE.IDLE:
			if animated_sprite:
				animated_sprite.play("idle")
		STATE.CHASE:
			if animated_sprite:
				animated_sprite.play("chase")
		STATE.MELEE_ATTACK:
			if animated_sprite:
				animated_sprite.play("melee_attack")
		STATE.RANGED_ATTACK:
			if animated_sprite:
				animated_sprite.play("ranged_attack")
		STATE.HURT:
			if animated_sprite:
				animated_sprite.play("hurt")
		STATE.DEAD:
			if animated_sprite:
				animated_sprite.play("death")
func _handle_idle() -> void:
	velocity = Vector2.ZERO
	if player != null:
		var distance = global_position.distance_to(player.global_position)
		if distance < detection_range:
			_change_state(STATE.CHASE)
func _handle_chase() -> void:
	if player == null:
		_change_state(STATE.IDLE)
		return
	var distance = global_position.distance_to(player.global_position)
	if distance > detection_range:
		_change_state(STATE.IDLE)
		velocity = Vector2.ZERO
		return
	if distance <= melee_range:
		if not attack_cooldown_timer.is_stopped():
			velocity = Vector2.ZERO
		else:
			_choose_attack()
	else:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * move_speed
		_flip_sprite(direction.x)
func _handle_melee_attack() -> void:
	velocity = Vector2.ZERO
func _handle_ranged_attack() -> void:
	velocity = Vector2.ZERO
func _choose_attack() -> void:
	if player == null:
		return
	var distance = global_position.distance_to(player.global_position)
	var can_melee = distance <= melee_range
	var can_ranged = distance <= detection_range
	var chosen_attack: String
	if not can_melee and can_ranged:
		chosen_attack = "ranged"
	elif can_melee and not can_ranged:
		chosen_attack = "melee"
	else:
		chosen_attack = "melee" if randi() % 2 == 0 else "ranged"
		if chosen_attack == last_attack_type:
			chosen_attack = "ranged" if chosen_attack == "melee" else "melee"
	last_attack_type = chosen_attack
	if chosen_attack == "melee":
		_do_melee_attack()
	else:
		_do_ranged_attack()
func _do_melee_attack() -> void:
	attack_started.emit("melee")
	_change_state(STATE.MELEE_ATTACK)
	has_hit_this_attack = false
	await get_tree().create_timer(telegraph_time).timeout
	if melee_hitbox:
		melee_hitbox.monitoring = true
	await get_tree().create_timer(hitbox_active_time).timeout
	if melee_hitbox:
		melee_hitbox.monitoring = false
	attack_finished.emit()
	if attack_cooldown_timer:
		attack_cooldown_timer.start(attack_cooldown)
	_change_state(STATE.CHASE)
func _do_ranged_attack() -> void:
	if player == null:
		return
	attack_started.emit("ranged")
	_change_state(STATE.RANGED_ATTACK)
	await get_tree().create_timer(telegraph_time).timeout
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		if projectile_spawn:
			projectile.global_position = projectile_spawn.global_position
		else:
			projectile.global_position = global_position
		var direction = (player.global_position - projectile.global_position).normalized()
		if projectile.has_method("setup"):
			projectile.setup(direction, ranged_damage, projectile_speed)
		_flip_sprite(direction.x)
		get_parent().add_child(projectile)
	attack_finished.emit()
	if attack_cooldown_timer:
		attack_cooldown_timer.start(attack_cooldown)
	_change_state(STATE.CHASE)
func take_damage(amount: int) -> void:
	health -= amount
	health = max(0, health)
	emit_signal("health_changed", health, max_health)
	if health <= 0:
		_die()
	else:
		if attack_cooldown_timer:
			attack_cooldown_timer.stop()
		if melee_hitbox:
			melee_hitbox.monitoring = false
		previous_state = current_state
		_change_state(STATE.HURT)
		await get_tree().create_timer(0.3).timeout
		if previous_state in [STATE.MELEE_ATTACK, STATE.RANGED_ATTACK]:
			_change_state(STATE.CHASE)
		else:
			_change_state(previous_state)
func _die() -> void:
	if attack_cooldown_timer:
		attack_cooldown_timer.stop()
	_change_state(STATE.DEAD)
	boss_died.emit()
	if animated_sprite:
		await animated_sprite.animation_finished
	queue_free()
func _find_player() -> Node2D:
	var players = get_tree().get_nodes_in_group("player")
	return players[0] if players.size() > 0 else null
func _flip_sprite(direction_x: float) -> void:
	if animated_sprite:
		animated_sprite.flip_h = direction_x < 0
func _on_melee_hitbox_entered(body: Node2D) -> void:
	if has_hit_this_attack:
		return
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(melee_damage)
			has_hit_this_attack = true
func _on_attack_cooldown_finished() -> void:
	if current_state == STATE.CHASE and player != null:
		var distance = global_position.distance_to(player.global_position)
		if distance <= melee_range:
			_choose_attack()
