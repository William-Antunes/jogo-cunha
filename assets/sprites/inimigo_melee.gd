extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var hitbox = $AtaqueEnemyMelee
@onready var colisao_hitbox = $AtaqueEnemyMelee/CollisionShape2D
@onready var alcance_ataque = $AlcanceAtaque

const SPEED = 120.0
var vida = 3
var dormindo = true

# Estados do Inimigo
enum Estados { PERSEGUIR, ATACAR, APANHAR }
var estado_atual = Estados.PERSEGUIR

var player = null
var pode_atacar = true

func _ready():
	player = get_tree().get_first_node_in_group("player")
	print("Inimigo encontrou o player? ", player)
	colisao_hitbox.disabled = true

func _physics_process(delta: float) -> void:
	if dormindo or player == null:
		# Opcional: toca a animação parado enquanto espera
		animacao.play("idle") 
		return
	
	match estado_atual:
		Estados.PERSEGUIR:
			logica_perseguir()
		Estados.ATACAR:
			# Quando está atacando, ele fica parado desferindo o golpe
			velocity = Vector2.ZERO
			move_and_slide()

func logica_perseguir():
	if player == null:
		return
		
	# POLIMENTO: Se o inimigo puder atacar E o player estiver perto, ele ataca
	if checar_player_no_alcance():
		if pode_atacar:
			iniciar_ataque()
		return # Para a perseguição imediatamente
		
	var direcao = global_position.direction_to(player.global_position)
	velocity = direcao * SPEED
	
	if velocity.length() > 0:
		animacao.play("walk")
		
		if direcao.x > 0:
			animacao.flip_h = false
			hitbox.scale.x = 1
			alcance_ataque.position.x = abs(alcance_ataque.position.x)
		elif direcao.x < 0:
			animacao.flip_h = true
			hitbox.scale.x = -1
			alcance_ataque.position.x = -abs(alcance_ataque.position.x)
			
	move_and_slide()

func iniciar_ataque():
	estado_atual = Estados.ATACAR
	pode_atacar = false
	animacao.play("attack") # Nome da animação de ataque do inimigo
	colisao_hitbox.set_deferred("disabled", false)

# Lembre-se de conectar o sinal animation_finished do AnimatedSprite2D do INIMIGO também!
func _on_animated_sprite_2d_animation_finished() -> void:
	if animacao.animation == "attack":
		colisao_hitbox.set_deferred("disabled", true)
		
		# Após o ataque, verifica se o player ainda está por perto
		# Se estiver, ele pode atacar de novo ou voltar a perseguir
		estado_atual = Estados.PERSEGUIR
		
		await get_tree().create_timer(1.5).timeout
		pode_atacar = true

func receber_dano(quantidade: int):
	vida -= quantidade
	print("Inimigo tomou dano! Vida restante: ", vida)
	
	if vida <= 0:
		print("Inimigo derrotado!")
		queue_free() # Destrói o inimigo

func checar_player_no_alcance() -> bool:
	for corpo in alcance_ataque.get_overlapping_bodies():
		if corpo.name == "Player":
			return true
	return false

func _on_hurtbox_enemy_melee_area_entered(area: Area2D) -> void:
	print("Encostou na Hurtbox do Inimigo: ", area.name)
	
	if area.name == "AtaquePlayer":
		receber_dano(1)
