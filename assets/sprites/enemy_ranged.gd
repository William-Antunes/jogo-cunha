extends CharacterBody2D

@export var projetil_cena: PackedScene 

# Velocidade do inimigo (geralmente ranged é um pouco mais lento que o melee)
const SPEED = 90.0 
var vida = 3
var dormindo = true

# Máquina de estados
enum Estados { PERSEGUIR, ATACAR }
var estado_atual = Estados.PERSEGUIR

var player = null
var pode_atirar = true
var direcao_olhar = 1 

@onready var animacao = $AnimatedSprite2D
@onready var ponto_de_tiro = $PontoDeTiro
@onready var alcance_visao = $AlcanceAtaque

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if dormindo or player == null:
		# Opcional: toca a animação parado enquanto espera
		animacao.play("idle") 
		return
		
	match estado_atual:
		Estados.PERSEGUIR:
			logica_perseguir()
		Estados.ATACAR:
			# Fica parado enquanto atira, mas continua mirando pro lado certo
			velocity = Vector2.ZERO
			virar_para_player() 
			move_and_slide()

func logica_perseguir():
	# Se a arma estiver recarregada E o player entrar no radar de tiro
	if checar_player_no_alcance():
		if pode_atirar:
			iniciar_ataque()
		return
		
	# Caso contrário, anda na direção do player
	var direcao = global_position.direction_to(player.global_position)
	velocity = direcao * SPEED
	
	if velocity.length() > 0:
		animacao.play("walk") # Certifique-se de que o nome da animação de andar está correto
		virar_para_player()
			
	move_and_slide()

# --- SISTEMA DE MIRA ---
func virar_para_player():
	var direcao_para_player = global_position.direction_to(player.global_position)
	
	if direcao_para_player.x > 0:
		animacao.flip_h = false
		direcao_olhar = 1
		ponto_de_tiro.scale.x = 1
		alcance_visao.scale.x = 1
	elif direcao_para_player.x < 0:
		animacao.flip_h = true
		direcao_olhar = -1
		ponto_de_tiro.scale.x = -1
		alcance_visao.scale.x = -1

# --- SISTEMA DE RADAR ---
func checar_player_no_alcance() -> bool:
	for corpo in alcance_visao.get_overlapping_bodies():
		if corpo.name == "Player":
			return true
	return false

# --- SISTEMA DE TIRO ---
func iniciar_ataque():
	estado_atual = Estados.ATACAR
	pode_atirar = false
	animacao.play("attack") 
	
	# Cria o tiro imediatamente
	if projetil_cena != null:
		var novo_projetil = projetil_cena.instantiate()
		novo_projetil.global_position = ponto_de_tiro.global_position
		novo_projetil.direcao = direcao_olhar 
		get_parent().add_child(novo_projetil)

# Lembre-se de conectar o sinal animation_finished deste AnimatedSprite2D!
func _on_animated_sprite_2d_animation_finished() -> void:
	if animacao.animation == "attack":
		estado_atual = Estados.PERSEGUIR
		
		# Espera 2 segundos antes de dar o próximo tiro (Cooldown)
		await get_tree().create_timer(4.0).timeout
		pode_atirar = true

# --- SISTEMA DE DANO ---
func _on_hurtbox_enemy_ranged_area_entered(area: Area2D) -> void:
	if area.name == "AtaquePlayer":
		receber_dano(1)

func receber_dano(quantidade: int):
	vida -= quantidade
	print("Inimigo Ranged tomou dano! Vida: ", vida)
	if vida <= 0:
		queue_free()
