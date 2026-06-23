extends Node2D

@export var is_ultima_arena: bool = false
@export_file("*.tscn") var proxima_fase: String

@onready var parede_esquerda = $Paredes/Esquerda
@onready var parede_direita = $Paredes/Direita
@onready var detector = $Detector
@onready var grupo_inimigos = $Inimigos
@onready var texto_go = %MensagemGo
@onready var tela_escura = %TelaEscura

var batalha_ativa = false

func _ready():
	# Garante que o jogador pode entrar na arena livremente no começo
	parede_esquerda.disabled = true
	parede_direita.disabled = true

# Lembre-se de ir no nó DetectorPlayer e conectar o sinal 'body_entered' aqui!
func _on_detector_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not batalha_ativa:
		iniciar_batalha()

func iniciar_batalha():
	batalha_ativa = true
	
	# Levanta as paredes invisíveis, trancando o jogador e a câmera
	parede_esquerda.set_deferred("disabled", false)
	parede_direita.set_deferred("disabled", false)
	
	# Destrói o detector para ele não disparar de novo por acidente
	detector.queue_free()
	
	for inimigo in grupo_inimigos.get_children():
		# Verifica se o nó realmente tem a variável "dormindo" para evitar erros
		if "dormindo" in inimigo:
			inimigo.dormindo = false

func _process(delta: float) -> void:
	if batalha_ativa:
		# Verifica quantos inimigos ainda existem como filhos do nó "Inimigos"
		if grupo_inimigos.get_child_count() == 0:
			finalizar_batalha()

func finalizar_batalha():
	batalha_ativa = false
	
	# Abaixa as paredes para o jogador poder seguir em frente
	parede_esquerda.set_deferred("disabled", true)
	parede_direita.set_deferred("disabled", true)
	
	print("Batalha vencida! Caminho liberado.")
	
	# Desliga o _process para economizar processamento do computador
	set_process(false)
	
	if is_ultima_arena:
		iniciar_transicao()
	else:
		mostrar_go()
	
func mostrar_go():
	texto_go.visible = true
	# O Tween vai animar a transparência do texto criando um pisca-pisca
	var tween = create_tween().set_loops(4) # Repete 4 vezes
	tween.tween_property(texto_go, "modulate:a", 0.0, 0.3) # Fica invisível
	tween.tween_property(texto_go, "modulate:a", 1.0, 0.3) # Fica visível
	
	# Espera 3 segundos e some com o texto de vez
	await get_tree().create_timer(3.0).timeout
	texto_go.visible = false

func iniciar_transicao():
	# Faz a tela escurecer lentamente
	var tween = create_tween()
	tween.tween_property(tela_escura, "modulate:a", 1.0, 1.5) # Vai para o preto em 1.5s
	
	# Espera a animação acabar
	await tween.finished
	
	# Muda para a próxima fase se você tiver configurado!
	if proxima_fase != "":
		get_tree().change_scene_to_file(proxima_fase)
	else:
		print("ATENÇÃO: Você esqueceu de colocar o arquivo da próxima fase no Inspetor da arena!")
