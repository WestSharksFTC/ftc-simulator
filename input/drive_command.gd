class_name DriveCommand
extends RefCounted
## Comando de direção no referencial do robô, entre -1 e 1.
## `forward` frente positiva, `strafe` esquerda positiva, `turn` anti-horário positivo.

var forward: float = 0.0
var strafe: float = 0.0
var turn: float = 0.0


func set_values(new_forward: float, new_strafe: float, new_turn: float) -> void:
	forward = new_forward
	strafe = new_strafe
	turn = new_turn


func clear() -> void:
	set_values(0.0, 0.0, 0.0)
