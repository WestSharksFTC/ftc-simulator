class_name ClockState
extends RefCounted
## Retrato do relógio num instante: fase, tempo mostrado no placar e o que está liberado.

## Segundos mostrados no placar (2:30 a 2:00 no AUTO, 0:08 a 0:00 na transição, 2:00 a 0:00 no TELEOP).
var display_seconds: float = 0.0
var phase: MatchPhase.Id = MatchPhase.Id.PRE
## Segundos restantes contando só os períodos jogados (base das regras de "1:00 restante").
var match_seconds_remaining: float = 0.0
## NECTAR pode entrar nas FLOWERS (G410) e todo o NECTAR pode ser introduzido (G426).
var flower_unlocked: bool = false
## Robôs podem se mover por energia própria (proibido na transição e depois do fim: G403 e G404).
var robots_enabled: bool = false
## O piloto pode controlar o robô (só no TELEOP; G401 proíbe interação no AUTO).
var driver_control: bool = false


static func make(
	new_phase: MatchPhase.Id,
	new_display_seconds: float,
	new_match_seconds_remaining: float,
	new_flower_unlocked: bool,
	new_robots_enabled: bool,
	new_driver_control: bool
) -> ClockState:
	var state := ClockState.new()
	state.phase = new_phase
	state.display_seconds = new_display_seconds
	state.match_seconds_remaining = new_match_seconds_remaining
	state.flower_unlocked = new_flower_unlocked
	state.robots_enabled = new_robots_enabled
	state.driver_control = new_driver_control
	return state
