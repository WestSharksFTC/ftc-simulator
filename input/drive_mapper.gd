class_name DriveMapper
extends RefCounted
## Converte o pedido do jogador em comando de direção do robô. Funções puras, sem nós.


## Direção relativa ao robô: "frente" é a frente do robô.
static func robot_relative(command: PlayerCommand, out: DriveCommand) -> void:
	out.set_values(command.move_y, -command.move_x, command.turn)
	limit_translation(out)


## Direção relativa à câmera: "frente" é para onde a câmera olha no campo.
## `camera_forward` = direção da câmera no plano do campo; `heading` = giro do robô (rad).
static func camera_relative(command: PlayerCommand, camera_forward: Vector2, heading: float, out: DriveCommand) -> void:
	var camera_right := Vector2(camera_forward.y, -camera_forward.x)
	var wanted := camera_forward * command.move_y + camera_right * command.move_x
	var cos_h := cos(heading)
	var sin_h := sin(heading)
	out.set_values(
		wanted.x * cos_h + wanted.y * sin_h,
		-wanted.x * sin_h + wanted.y * cos_h,
		command.turn
	)
	limit_translation(out)


## Impede que a diagonal passe de 100% de potência.
static func limit_translation(out: DriveCommand) -> void:
	var length := Vector2(out.forward, out.strafe).length()
	if length > 1.0:
		out.forward /= length
		out.strafe /= length
	out.turn = clampf(out.turn, -1.0, 1.0)
