class_name PlayerActionNames
extends RefCounted
## Nomes das ações de um jogador, montados uma vez (evita formatar texto a cada passo da física).

var move_left: StringName
var move_right: StringName
var move_forward: StringName
var move_back: StringName
var turn_left: StringName
var turn_right: StringName
var intake: StringName
var launch: StringName
var place: StringName
var nectar: StringName
var speed_up: StringName
var speed_down: StringName
var pitch_up: StringName
var pitch_down: StringName


static func for_player(player: int) -> PlayerActionNames:
	var names := PlayerActionNames.new()
	names.move_left = InputActions.name_for(player, InputActions.MOVE_LEFT)
	names.move_right = InputActions.name_for(player, InputActions.MOVE_RIGHT)
	names.move_forward = InputActions.name_for(player, InputActions.MOVE_FORWARD)
	names.move_back = InputActions.name_for(player, InputActions.MOVE_BACK)
	names.turn_left = InputActions.name_for(player, InputActions.TURN_LEFT)
	names.turn_right = InputActions.name_for(player, InputActions.TURN_RIGHT)
	names.intake = InputActions.name_for(player, InputActions.INTAKE)
	names.launch = InputActions.name_for(player, InputActions.LAUNCH)
	names.place = InputActions.name_for(player, InputActions.PLACE)
	names.nectar = InputActions.name_for(player, InputActions.NECTAR)
	names.speed_up = InputActions.name_for(player, InputActions.SPEED_UP)
	names.speed_down = InputActions.name_for(player, InputActions.SPEED_DOWN)
	names.pitch_up = InputActions.name_for(player, InputActions.PITCH_UP)
	names.pitch_down = InputActions.name_for(player, InputActions.PITCH_DOWN)
	return names
