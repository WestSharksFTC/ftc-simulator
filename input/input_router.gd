class_name InputRouter
extends Node
## Lê as ações uma vez por passo da física e guarda um PlayerCommand por jogador.
## Prioridade negativa: roda ANTES de quem consome os comandos no mesmo passo.
## Os botões de toque único ("pressed") são lidos em _physics_process, então nenhum aperto se perde
## em telas de alta taxa de atualização (bug do projeto web original).
## As ações globais (pausar, reiniciar...) saem como sinais.

signal start_requested
signal pause_requested
signal restart_requested
signal camera_cycle_requested
signal relative_drive_toggle_requested

@export var player_count: int = 2

var _commands: Array[PlayerCommand] = []
var _names: Array[PlayerActionNames] = []


func _ready() -> void:
	process_physics_priority = -100
	build_players()


func _physics_process(_delta: float) -> void:
	for index in _commands.size():
		poll_player(_names[index], _commands[index])


func _unhandled_input(event: InputEvent) -> void:
	emit_global_requests(event)


# ---------- consulta ----------

## Comando do jogador (1 ou 2) neste passo da física.
func get_command(player: int) -> PlayerCommand:
	return _commands[player - 1]


# ---------- montagem ----------

func build_players() -> void:
	_commands.clear()
	_names.clear()
	for player in range(1, player_count + 1):
		_commands.append(PlayerCommand.new())
		_names.append(PlayerActionNames.for_player(player))


# ---------- leitura ----------

func poll_player(names: PlayerActionNames, command: PlayerCommand) -> void:
	poll_movement(names, command)
	poll_buttons(names, command)
	poll_adjustments(names, command)


func poll_movement(names: PlayerActionNames, command: PlayerCommand) -> void:
	command.move_x = Input.get_axis(names.move_left, names.move_right)
	command.move_y = Input.get_axis(names.move_back, names.move_forward)
	command.turn = Input.get_axis(names.turn_right, names.turn_left)


func poll_buttons(names: PlayerActionNames, command: PlayerCommand) -> void:
	command.intake_held = Input.is_action_pressed(names.intake)
	command.launch_pressed = Input.is_action_just_pressed(names.launch)
	command.place_pressed = Input.is_action_just_pressed(names.place)
	command.nectar_pressed = Input.is_action_just_pressed(names.nectar)


func poll_adjustments(names: PlayerActionNames, command: PlayerCommand) -> void:
	command.speed_delta = Input.get_axis(names.speed_down, names.speed_up)
	command.pitch_delta = Input.get_axis(names.pitch_down, names.pitch_up)


func emit_global_requests(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.START):
		start_requested.emit()
	elif event.is_action_pressed(InputActions.PAUSE):
		pause_requested.emit()
	elif event.is_action_pressed(InputActions.RESTART):
		restart_requested.emit()
	elif event.is_action_pressed(InputActions.CYCLE_CAMERA):
		camera_cycle_requested.emit()
	elif event.is_action_pressed(InputActions.TOGGLE_RELATIVE_DRIVE):
		relative_drive_toggle_requested.emit()
