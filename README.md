# FTC Simulator (Godot 4.7, Compatibility+)

Simulador de partidas FIRST Tech Challenge (jogo BIOBUZZ, manual TU07), reescrito para Godot a partir do
projeto web `ftc-buzz-simulator`. Foco em compatibilidade: renderizador `gl_compatibility`, Jolt, passo fixo de 120 Hz.

## Convenções

- **Uma função por ação**, com nome do que faz (`score_auto_period`, `detect_phase_change`, `poll_buttons`...).
- `core/` não usa nós nem cenas: só regras e contas. Tudo é testável sem abrir a janela.
- Nada é calculado por quadro de render. Tudo que importa acontece em `_physics_process`.
- Objetos de comando são reaproveitados a cada passo (sem alocação em loop).
- Dados de regra vêm de `data/rules/biobuzz-tu07.json`. Nenhum número de regra fica no código.

## Estrutura

```
core/rules/     Alliance, GameRules (lê o JSON)
core/match/     MatchPhase, ClockState, MatchClock, NectarRules
core/scoring/   Flower*, AllianceAchievements, MatchSnapshot, ScoringEngine, AllianceScore, MatchScore
core/field/     FieldGeometry (pol <-> m, zonas, GARDENS)
game/           MatchController (fases, pausa, E-stop, log), main.gd
input/          InputActions, InputMapSetup, InputRouter, PlayerCommand, DriveMapper
tests/          TestCase + suítes + run_tests.gd
```

## Como rodar

1. Abra o projeto no Godot 4.7 (Importar -> `project.godot`). Rode (F5): **Enter** inicia, **P** pausa, **R** reinicia.
2. Testes (a primeira vez precisa importar para registrar os `class_name`):
   ```
   godot --headless --path . --import
   godot --headless --path . -s res://tests/run_tests.gd
   ```
3. Ao exportar, inclua `data/*` no filtro de recursos não importados (`*.json`).

## Controles padrão

| Ação | Jogador 1 | Jogador 2 | Controle |
|---|---|---|---|
| Mover | WASD | I/K (frente/trás) | stick esquerdo |
| Girar | Q / E | J / L | stick direito |
| Intake | Espaço | H | LT / LB |
| Lançar | F | Y | RT |
| Colocar na FLOWER | G | U | RB |
| NECTAR | N | — | Y |
| Velocidade / ângulo | setas | — | direcional |

Controle 0 = jogador 1 e controle 1 = jogador 2. Para trocar: `InputMapSetup.assign_gamepad(jogador, device_id)`.
Globais: Enter (iniciar), P (pausar), R (reiniciar), C (câmera), V (direção relativa à câmera).

## Marcos

- [x] **1. Núcleo:** regras, relógio, NECTAR, pontuação, RPs, geometria, testes.
- [x] **3 (parte):** controle da partida (fases, pausa, E-stop, log) e entrada por passo de física.
- [ ] 2. Campo, elementos, HIVE e FLOWER (física Jolt).
- [ ] 3. Robô (tração, intake, lançador) usando `PlayerCommand`/`DriveMapper`.
- [ ] 4. Árbitro (faltas), HUMAN PLAYER, bots e AUTO.
- [ ] 5. Código Java das equipes via JVM externa.
- [ ] 6. Visão, replay, oficina, áudio e visual.
