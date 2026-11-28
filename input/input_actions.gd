class_name InputActions
extends RefCounted
## Nomes das ações de entrada. As ações de jogador ganham o prefixo "p1_", "p2_"...
## e as globais valem para qualquer pessoa na tela (pausar, reiniciar, trocar câmera).

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const MOVE_FORWARD := &"move_forward"
const MOVE_BACK := &"move_back"
const TURN_LEFT := &"turn_left"
const TURN_RIGHT := &"turn_right"
const INTAKE := &"intake"
const LAUNCH := &"launch"
const PLACE := &"place"
const NECTAR := &"nectar"
const SPEED_UP := &"speed_up"
const SPEED_DOWN := &"speed_down"
const PITCH_UP := &"pitch_up"
const PITCH_DOWN := &"pitch_down"

const PLAYER_ACTIONS := [
	MOVE_LEFT, MOVE_RIGHT, MOVE_FORWARD, MOVE_BACK, TURN_LEFT, TURN_RIGHT,
	INTAKE, LAUNCH, PLACE, NECTAR, SPEED_UP, SPEED_DOWN, PITCH_UP, PITCH_DOWN,
]

const START := &"start_match"
const PAUSE := &"pause_match"
const RESTART := &"restart_match"
const CYCLE_CAMERA := &"cycle_camera"
const TOGGLE_RELATIVE_DRIVE := &"toggle_relative_drive"

const GLOBAL_ACTIONS := [START, PAUSE, RESTART, CYCLE_CAMERA, TOGGLE_RELATIVE_DRIVE]


static func name_for(player: int, action: StringName) -> StringName:
	return StringName("p%d_%s" % [player, action])
