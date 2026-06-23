# 🎮 DIAGRAMA DA MÁQUINA DE ESTADOS DO BOSS

## Máquina de Estados - Diagrama de Fluxo

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     MÁQUINA DE ESTADOS DO BOSS                          │
└─────────────────────────────────────────────────────────────────────────┘

                              ┌──────────┐
                              │  IDLE    │
                              │ Parado   │
                              └────┬─────┘
                                   │
                    [Player entra em detection_range]
                                   │
                                   ▼
                              ┌──────────────┐
                              │    CHASE     │
                              │ Perseguindo  │
                              └────┬──────┬──┘
                                   │      │
                   ┌────────────────┘      │
                   │                       │
        [Player sai de          [Player entra em
         detection_range]        melee_range]
                   │                       │
                   ▼                       ▼
              ┌─────────┐          ┌──────────────────┐
              │  IDLE   │          │  DECISION POINT  │
              └─────────┘          └────────┬──────┬──┘
                                            │      │
                                    ┌───────┘      └───────┐
                                    │                      │
                            [Sorteio Aleatório]
                                    │                      │
                    ┌───────────────┘                      └──────────┐
                    │                                                  │
        [randi() % 2 == 0]                              [randi() % 2 == 1]
        [Não repete ataque]                            [Não repete ataque]
                    │                                                  │
                    ▼                                                  ▼
          ┌────────────────────┐                      ┌────────────────────┐
          │  MELEE_ATTACK      │                      │  RANGED_ATTACK     │
          │  Ataque Corporal   │                      │  Disparo Projétil  │
          └─────────┬──────────┘                      └─────────┬──────────┘
                    │                                           │
        ┌───────────────────────────────────────────────────────┘
        │
        │ [telegraph_time = 0.3s]
        │ [Hitbox ativa por 0.2s para MELEE]
        │ [Projétil criado para RANGED]
        │
        │ [attack_cooldown = 1.5s]
        │
        └─────────────────────────────────────────────────────────┐
                                                                   │
                                    ┌──────────────────────────────┘
                                    │
                                    ▼
                              ┌──────────────┐
                              │    CHASE     │
                              │ Volta a pers.│
                              └──────┬───┬───┘
                                     │   │
        ┌────────────────────────────┘   │
        │                                │
    [Se Player              [Se Player em
     distância < melee]      melee_range]
        │                                │
        ▼                                ▼
   Ataca novamente         [Cooldown em andamento]
   (após cooldown)             Fica parado


                    INTERRUPÇÃO DE ATAQUE
                              │
                    [Se tomar dano durante ataque]
                              │
                              ▼
                         ┌──────────┐
                         │  HURT    │
                         │ Machucado│
                         └────┬─────┘
                              │
                    [0.3s de reação]
                              │
                              ▼
                       [Volta para estado anterior
                        OU CHASE se estava atacando]


                        MORTE DO BOSS
                              │
                    [health <= 0 OR take_damage => death]
                              │
                              ▼
                         ┌──────────┐
                         │  DEAD    │
                         │ Morto    │
                         └────┬─────┘
                              │
                    [Toca animação "death"]
                              │
                    [Aguarda animation_finished]
                              │
                              ▼
                    [queue_free() - Remove do jogo]
```

---

## Estados Detalhados

### 1️⃣ IDLE (Parado)
```
┌─────────────────────────────────┐
│ Estado: IDLE                    │
├─────────────────────────────────┤
│ Animação: "idle"                │
│ Velocidade: 0,0                 │
│ Ação: Aguarda                   │
├─────────────────────────────────┤
│ Transição para:                 │
│ ├─ CHASE [se player em range]   │
├─────────────────────────────────┤
│ Código: _handle_idle()          │
│ Linha: ~165                     │
└─────────────────────────────────┘
```

### 2️⃣ CHASE (Perseguição)
```
┌─────────────────────────────────────┐
│ Estado: CHASE                       │
├─────────────────────────────────────┤
│ Animação: "chase"                   │
│ Velocidade: move_speed (100)        │
│ Ação: Perseguir jogador             │
├─────────────────────────────────────┤
│ Transição para:                     │
│ ├─ IDLE [se player sai do range]    │
│ ├─ MELEE_ATTACK [se em melee_range] │
│ ├─ RANGED_ATTACK [se sorteio]       │
│ ├─ HURT [se recebe dano]            │
├─────────────────────────────────────┤
│ Código: _handle_chase()             │
│ Linha: ~176                         │
└─────────────────────────────────────┘
```

### 3️⃣ MELEE_ATTACK (Ataque Corporal)
```
┌──────────────────────────────────┐
│ Estado: MELEE_ATTACK             │
├──────────────────────────────────┤
│ Animação: "melee_attack"         │
│ Velocidade: 0,0 (parado)         │
│ Ação: Ataque corpo a corpo       │
├──────────────────────────────────┤
│ Fases do Ataque:                 │
│ 1. Telegraph (0.3s) - Preparação │
│ 2. Hitbox Ativa (0.2s) - Dano    │
│ 3. Cooldown (1.5s) - Espera      │
│                                  │
│ Dano Infligido:                  │
│ ├─ Acerta 1x máximo (has_hit)    │
│ ├─ Dano: melee_damage (15)       │
├──────────────────────────────────┤
│ Transição para:                  │
│ ├─ CHASE [após cooldown]         │
│ ├─ HURT [se recebe dano]         │
├──────────────────────────────────┤
│ Código: _do_melee_attack()       │
│ Linha: ~217                      │
└──────────────────────────────────┘
```

### 4️⃣ RANGED_ATTACK (Ataque Ranged)
```
┌──────────────────────────────────┐
│ Estado: RANGED_ATTACK            │
├──────────────────────────────────┤
│ Animação: "ranged_attack"        │
│ Velocidade: 0,0 (parado)         │
│ Ação: Disparo de projétil        │
├──────────────────────────────────┤
│ Fases do Ataque:                 │
│ 1. Telegraph (0.3s) - Preparação │
│ 2. Spawn Projétil - Criação      │
│ 3. Cooldown (1.5s) - Espera      │
│                                  │
│ Projétil Criado:                 │
│ ├─ Posição: ProjectileSpawn      │
│ ├─ Direção: Para o player        │
│ ├─ Velocidade: 200 px/s          │
│ ├─ Dano: ranged_damage (10)      │
│ ├─ Lifetime: 5s (autodestrói)    │
├──────────────────────────────────┤
│ Transição para:                  │
│ ├─ CHASE [após cooldown]         │
│ ├─ HURT [se recebe dano]         │
├──────────────────────────────────┤
│ Código: _do_ranged_attack()      │
│ Linha: ~238                      │
└──────────────────────────────────┘
```

### 5️⃣ HURT (Machucado)
```
┌──────────────────────────────────┐
│ Estado: HURT                     │
├──────────────────────────────────┤
│ Animação: "hurt"                 │
│ Velocidade: 0,0 (parado)         │
│ Ação: Reação de dano             │
├──────────────────────────────────┤
│ Duração: 0.3s fixo               │
│                                  │
│ Ao Entrar em HURT:               │
│ ├─ Para ataque em andamento      │
│ ├─ Desativa hitbox               │
│ ├─ Para o timer de cooldown      │
│ ├─ Guarda estado anterior        │
├──────────────────────────────────┤
│ Transição para:                  │
│ ├─ Estado anterior [após 0.3s]   │
│ ├─ CHASE [se estava atacando]    │
│ ├─ DEAD [se health <= 0]         │
├──────────────────────────────────┤
│ Código: take_damage() / HURT     │
│ Linha: ~268 / ~282               │
└──────────────────────────────────┘
```

### 6️⃣ DEAD (Morto)
```
┌──────────────────────────────────┐
│ Estado: DEAD                     │
├──────────────────────────────────┤
│ Animação: "death"                │
│ Velocidade: 0,0 (parado)         │
│ Ação: Morte final                │
├──────────────────────────────────┤
│ Ao Entrar em DEAD:               │
│ ├─ Para o timer de cooldown      │
│ ├─ Emite sinal boss_died         │
│ ├─ Toca animação "death"         │
│ ├─ Aguarda animation_finished    │
│ ├─ queue_free() - Remove         │
├──────────────────────────────────┤
│ Evento Externo:                  │
│ - UI mostra tela de vitória      │
│ - Som de morte toca              │
│ - Possível reward/drop           │
├──────────────────────────────────┤
│ Código: _die()                   │
│ Linha: ~289                      │
└──────────────────────────────────┘
```

---

## Fluxo de Ataque em Detalhes

```
ATAQUE MELEE:

1. _choose_attack()
   └─> Sorteio: melee ou ranged?
       └─> Escolhe: melee
   
2. _do_melee_attack()
   ├─> attack_started.emit("melee") ← Sinal
   ├─> _change_state(STATE.MELEE_ATTACK)
   │   └─> Toca animação "melee_attack"
   │
   ├─> await get_tree().create_timer(0.3).timeout
   │   └─> TELEGRAPH: 0.3 segundos de preparação
   │
   ├─> melee_hitbox.monitoring = true ← Ativa hitbox
   │   └─> Pode acertar o player agora
   │
   ├─> await get_tree().create_timer(0.2).timeout
   │   └─> DANO: Hitbox ativa por 0.2s
   │
   ├─> melee_hitbox.monitoring = false ← Desativa hitbox
   │
   ├─> attack_finished.emit() ← Sinal
   ├─> attack_cooldown_timer.start(1.5) ← Cooldown
   └─> _change_state(STATE.CHASE) ← Volta perseguição


DETECÇÃO DE COLISÃO (Hitbox):

1. _on_melee_hitbox_entered(body)
   ├─> Verifica: has_hit_this_attack?
   │   └─> Se true: retorna (já acertou)
   │
   ├─> Verifica: body.is_in_group("player")?
   │   └─> Se false: retorna (não é player)
   │
   └─> body.take_damage(melee_damage) ← Inflige dano
       └─> has_hit_this_attack = true ← Marca como acertado


ATAQUE RANGED:

1. _choose_attack()
   └─> Sorteio: melee ou ranged?
       └─> Escolhe: ranged

2. _do_ranged_attack()
   ├─> attack_started.emit("ranged") ← Sinal
   ├─> _change_state(STATE.RANGED_ATTACK)
   │   └─> Toca animação "ranged_attack"
   │
   ├─> await get_tree().create_timer(0.3).timeout
   │   └─> TELEGRAPH: 0.3 segundos de preparação
   │
   ├─> projectile_scene.instantiate() ← Cria projétil
   │   ├─> Posiciona em ProjectileSpawn
   │   ├─> Calcula direção para player
   │   └─> projectile.setup(direction, ranged_damage, projectile_speed)
   │
   ├─> get_parent().add_child(projectile) ← Adiciona à cena
   │
   ├─> attack_finished.emit() ← Sinal
   ├─> attack_cooldown_timer.start(1.5) ← Cooldown
   └─> _change_state(STATE.CHASE) ← Volta perseguição


MOVIMENTO DO PROJÉTIL (Projectile.gd):

1. _physics_process(delta)
   └─> position += direction * speed * delta
       └─> Move em linha reta

2. Colisão com Player
   ├─> _on_body_entered(body)
   │   ├─> Verifica: body.is_in_group("player")?
   │   └─> body.take_damage(damage)
   │
   └─> _destroy()
       └─> queue_free() ← Remove projétil

3. Timeout do LifetimeTimer (5s)
   └─> _on_lifetime_expired()
       └─> _destroy()
           └─> queue_free() ← Autodestrói
```

---

## Matriz de Transições de Estado

```
┌──────────────┬────────────┬──────────────┬────────────┬────────────┬──────┐
│  DE / PARA   │   IDLE     │    CHASE     │   MELEE    │   RANGED   │ HURT │
├──────────────┼────────────┼──────────────┼────────────┼────────────┼──────┤
│    IDLE      │     -      │   Player in  │     -      │     -      │  -   │
│              │            │  detection   │            │            │      │
├──────────────┼────────────┼──────────────┼────────────┼────────────┼──────┤
│    CHASE     │ Player out │      -       │ Sorteio &  │ Sorteio &  │  -   │
│              │ of range   │              │ in melee   │ in range   │      │
├──────────────┼────────────┼──────────────┼────────────┼────────────┼──────┤
│    MELEE     │     -      │   Após       │     -      │     -      │ Dano │
│              │            │  cooldown    │            │            │      │
├──────────────┼────────────┼──────────────┼────────────┼────────────┼──────┤
│    RANGED    │     -      │   Após       │     -      │     -      │ Dano │
│              │            │  cooldown    │            │            │      │
├──────────────┼────────────┼──────────────┼────────────┼────────────┼──────┤
│    HURT      │    -       │  Anterior=  │ Anterior=  │  Anterior= │  -   │
│              │            │  CHASE      │  MELEE     │  RANGED    │      │
│              │            │ ou IDLE     │  → CHASE   │  → CHASE   │      │
└──────────────┴────────────┴──────────────┴────────────┴────────────┴──────┘

DEAD:
└─> Final - Remove do jogo após animação
```

---

## Sistemas Paralelos

### Sistema de Vida
```
Boss._take_damage(amount)
├─ Reduz health
├─ Emite health_changed(current, max)
├─ Se health > 0: vai para HURT
└─ Se health <= 0: vai para DEAD

Player.take_damage(amount)
├─ Se está invulnerável: ignora
├─ Reduz health
├─ Ativa invulnerabilidade (0.5s)
├─ Emite health_changed(current, max)
└─ Se health <= 0: chama _die()
```

### Sistema de Cooldown
```
AttackCooldownTimer
├─ wait_time = attack_cooldown (1.5s)
├─ Iniciado ao fim de ataque
├─ Ao timeout: chama _on_attack_cooldown_finished()
└─> Permite novo ataque se ainda em CHASE e em melee_range
```

### Sistema de Detecção
```
_find_player()
├─ Busca no grupo "player"
└─> Atualizado a cada _physics_process()

_choose_attack()
├─ Verifica distância até player
├─ Se <= melee_range: pode escolher melee ou ranged
├─ Se > melee_range: só ranged
└─> Sorteio com randi() % 2, evitando repetição
```

---

## Sumário de Timers/Delays

```
Telegraph (antes de atacar):     0.3s
Hitbox Ativa (ataque melee):     0.2s
Cooldown Entre Ataques:          1.5s
Duração HURT:                    0.3s
Lifetime do Projétil:            5.0s
Invulnerabilidade Player:        0.5s
```

