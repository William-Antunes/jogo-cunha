extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var ataque = $AtaquePlayer
@onready var colisao_ataque = $AtaquePlayer/CollisionShape2D

var esta_atacando = false
var vida = 10 # Adicionamos a vida do Player

const SPEED = 300.0

func _ready():
	add_to_group("player")
	# animacao.play("idle")
	colisao_ataque.disabled = true

func _physics_process(delta: float) -> void:
	if esta_atacando:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var direction := Input.get_vector("Move_esquerda", "Move_direita", "Move_cima", "Move_baixo")
	velocity = direction * SPEED
	
	# --- NOVO: Virar o sprite e a área de ataque ---
	if direction.x > 0:
		animacao.flip_h = false
		ataque.scale.x = 1 # Ataque vira para a direita
	elif direction.x < 0:
		animacao.flip_h = true
		ataque.scale.x = -1 # Ataque vira para a esquerda
	
	if Input.is_action_just_pressed("Ataque") and not esta_atacando:
		atacar()
	
	move_and_slide()

func atacar():
	esta_atacando = true
	animacao.play("attack")
	colisao_ataque.set_deferred("disabled", false)
	
func _on_animated_sprite_2d_animation_finished():
	if animacao.animation == "attack":
		esta_atacando = false
		colisao_ataque.set_deferred("disabled", true)
		animacao.play("idle")

# --- NOVO: Sistema de Dano ---
func _on_hurtbox_player_area_entered(area: Area2D) -> void:
	# Verifica se a área que encostou no Player é o ataque do inimigo
	if area.name == "AtaqueEnemyMelee":
		receber_dano(1)

func receber_dano(quantidade: int):
	vida -= quantidade
	print("Player tomou dano! Vida restante: ", vida)
	
	if vida <= 0:
		print("Game Over!")
		# Aqui futuramente você pode colocar a animação de morte ou reiniciar a fase
		queue_free()
