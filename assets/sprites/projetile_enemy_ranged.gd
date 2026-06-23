extends Area2D

const VELOCIDADE = 400.0
var direcao = 1 # 1 para direita, -1 para esquerda

func _physics_process(delta: float) -> void:
	# Faz o tiro andar para frente constantemente
	position.x += direcao * VELOCIDADE * delta

# Conecte o sinal 'area_entered' do próprio Projetil aqui:
func _on_area_entered(area: Area2D) -> void:
	if area.name == "HurtboxPlayer":
		# Se a sua função no player chama receber_dano, chamamos ela aqui
		if area.get_parent().has_method("receber_dano"):
			area.get_parent().receber_dano(1)
		queue_free() # O tiro se destrói ao acertar o player

# Conecte o sinal 'screen_exited' do VisibleOnScreenNotifier2D aqui:
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free() # Destrói o tiro se ele sair da tela (evita lag)
