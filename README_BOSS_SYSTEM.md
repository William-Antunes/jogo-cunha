# 🎮 CONJUNTO COMPLETO DE SCRIPTS - BOSS 2D

## 📋 ARQUIVOS GERADOS

### 1. **Boss.gd**
- **Localização**: `assets/scenes/Boss.gd`
- **Extends**: `CharacterBody2D`
- **Descrição**: Script principal do boss com máquina de estados completa
- **Funcionalidades**:
  - ✓ Máquina de estados: IDLE, CHASE, MELEE_ATTACK, RANGED_ATTACK, HURT, DEAD
  - ✓ Detecção e perseguição do jogador
  - ✓ Ataques aleatórios (melee/ranged) com telegraph
  - ✓ Sistema de vida com sinais
  - ✓ Cooldown de ataque automático

### 2. **Projectile.gd**
- **Localização**: `assets/scenes/Projectile.gd`
- **Extends**: `Area2D`
- **Descrição**: Script do projétil disparado pelos ataques ranged do boss
- **Funcionalidades**:
  - ✓ Movimento em linha reta
  - ✓ Detecção de colisão com player
  - ✓ Autodestruição após tempo máximo
  - ✓ Chamada de take_damage() no player

### 3. **Player_example.gd**
- **Localização**: `assets/scenes/Player_example.gd`
- **Extends**: `CharacterBody2D`
- **Descrição**: Exemplo de script do player com sistema de vida
- **Funcionalidades**:
  - ✓ Sistema de vida com redução de saúde
  - ✓ Invulnerabilidade temporária
  - ✓ Sinais para UI (health_changed, player_died)
  - ✓ Grupo "player" para detecção

### 4. **VERIFICACAO_CONSISTENCIA.md**
- **Localização**: `VERIFICACAO_CONSISTENCIA.md`
- **Descrição**: Documento de verificação de consistência entre todos os 3 scripts
- **Contém**:
  - ✓ Tabelas de verificação
  - ✓ Assinaturas de funções
  - ✓ Listagem de animações
  - ✓ Instruções de montagem de cenas

---

## 🔧 MONTAGEM DAS CENAS

### Boss.tscn (CharacterBody2D)

Estrutura necessária:
```
Boss (CharacterBody2D)
├── AnimatedSprite2D
│   └── [Configure 6 animações: idle, chase, melee_attack, ranged_attack, hurt, death]
├── MeleeHitbox (Area2D)
│   └── CollisionShape2D [Forma do ataque melee]
├── ProjectileSpawn (Marker2D) [Posição de origem dos projéteis]
└── AttackCooldownTimer (Timer) [wait_time padrão, use @export attack_cooldown]
```

### Projectile.tscn (Area2D)

Estrutura necessária:
```
Projectile (Area2D)
├── CollisionShape2D [Hitbox do projétil]
├── Sprite2D [Visual do projétil - opcional]
└── LifetimeTimer (Timer) [Autodestruição]
```

### Player.tscn (CharacterBody2D)

Estrutura básica esperada:
```
Player (CharacterBody2D)
├── Sprite2D
├── CollisionShape2D
└── [Adicionar ao grupo "player" via add_to_group("player")]
```

---

## ⚙️ CONFIGURAÇÃO NO EDITOR GODOT

### 1. Atribuir Scripts

1. **Boss.tscn**:
   - Selecione o nó raiz (Boss)
   - No inspetor, atribua `assets/scenes/Boss.gd` em "Script"

2. **Projectile.tscn**:
   - Selecione o nó raiz (Projectile)
   - No inspetor, atribua `assets/scenes/Projectile.gd` em "Script"

3. **Player.tscn**:
   - Use o script existente do seu player OU
   - Use o exemplo em `assets/scenes/Player_example.gd` como referência

### 2. Configurar @export do Boss

No inspetor do Boss.tscn, você poderá ajustar:

```
detection_range: 400.0          # Raio de detecção do player
melee_range: 50.0              # Raio para ataque melee
attack_cooldown: 1.5           # Tempo entre ataques
telegraph_time: 0.3            # Tempo de preparação antes de atacar
hitbox_active_time: 0.2        # Tempo que hitbox fica ativa
melee_damage: 15               # Dano do ataque melee
ranged_damage: 10              # Dano do projétil
move_speed: 100.0              # Velocidade de perseguição
max_health: 100                # Vida máxima
projectile_scene: [Selecione Projectile.tscn aqui]
projectile_speed: 200.0        # Velocidade do projétil
```

---

## 📡 SINAIS PARA CONECTAR EM UI/SOM

### Sinais do Boss

```gdscript
# attack_started(attack_type: String)
# Emitido quando: Boss inicia um ataque
# Valores de attack_type: "melee" ou "ranged"
# Usar para: Efeito sonoro de ataque, animação de aviso

# attack_finished
# Emitido quando: Ataque completamente finalizado
# Usar para: Sons de impacto, efeitos visuais

# boss_died
# Emitido quando: Boss morre
# Usar para: Tela de vitória, som de morte, rewards

# health_changed(current: int, max: int)
# Emitido quando: Vida do boss muda
# Usar para: Barra de vida do boss na tela
```

### Sinais do Player

```gdscript
# health_changed(current: int, max: int)
# Emitido quando: Vida do player muda
# Usar para: Barra de vida do player na UI

# player_died
# Emitido quando: Player morre
# Usar para: Game Over, restart de cena
```

---

## 🎯 EXEMPLO DE USO

```gdscript
# Em um Manager ou Autoload para conectar sinais

func _ready() -> void:
    var boss = get_node("Boss")  # Ou carregue a cena
    var player = get_node("Player")
    var ui = get_node("UI")
    
    # Conectar sinais do Boss
    boss.attack_started.connect(func(type): 
        print("Boss atacando: ", type)
        # Toque som de ataque aqui
    )
    
    boss.boss_died.connect(func():
        print("Boss derrotado!")
        # Mostre tela de vitória
    )
    
    boss.health_changed.connect(func(cur, max):
        ui.update_boss_health_bar(cur, max)
    )
    
    # Conectar sinais do Player
    player.health_changed.connect(func(cur, max):
        ui.update_player_health_bar(cur, max)
    )
    
    player.player_died.connect(func():
        print("Você foi derrotado!")
        # Mostre tela de game over
    )
```

---

## 🐛 DEBUG E TROUBLESHOOTING

### O Boss não detecta o Player

- ✓ Verifique se o Player está no grupo "player"
- ✓ Em Player.gd, adicione em _ready(): `add_to_group("player")`
- ✓ Verifique se `detection_range` é maior que a distância

### O Boss não ataca

- ✓ Verifique se `projectile_scene` está atribuído em Boss.tscn
- ✓ Verifique se `attack_cooldown_timer` existe como filho do Boss
- ✓ Verifique se a Projectile.tscn tem o script Projectile.gd

### O Player não recebe dano

- ✓ Verifique se Player.gd tem a função `take_damage(amount: int)`
- ✓ Verifique se o Player tem um CollisionShape2D
- ✓ Verifique se está no grupo "player"

### Projétil não colide

- ✓ Verifique se Projectile.tscn (Area2D) tem um CollisionShape2D
- ✓ Verifique se Player.tscn tem um CollisionShape2D
- ✓ Verifique tipos de colisão no Physics2D

---

## 📝 NOTAS IMPORTANTES

1. **Animações**: Boss.gd espera 6 animações específicas. Se estiverem com nomes diferentes, atualize em `_change_state()`.

2. **Grupos**: O sistema depende de grupos. Certifique-se que:
   - Boss está no grupo "boss" (opcional)
   - Player está no grupo "player" (obrigatório)

3. **Caminho do Projectile**: Em `_do_ranged_attack()`, o caminho da cena é referenciado via @export `projectile_scene`. Atribua Projectile.tscn no inspetor.

4. **Timer de Cooldown**: O `AttackCooldownTimer` controla o cooldown entre ataques. Configure o `wait_time` se necessário.

5. **Invulnerabilidade do Player**: O exemplo include invulnerabilidade temporária após receber dano. Ajuste `invulnerability_duration` conforme necessário.

---

## 🚀 PRÓXIMOS PASSOS

1. ✓ Monte as cenas no editor Godot
2. ✓ Atribua os scripts aos nós
3. ✓ Configure as @export variables
4. ✓ Crie as animações necessárias
5. ✓ Conecte os sinais à UI/áudio
6. ✓ Teste o funcionamento

---

**Gerado para trabalho acadêmico**
Todos os scripts incluem comentários em português explicando cada seção do código.
