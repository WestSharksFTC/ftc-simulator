class_name Alliance
extends RefCounted
## Lados da partida. Funções pequenas para perguntar "quem é o adversário" e "como se chama".

enum Side { RED, BLUE }

const ALL := [Side.RED, Side.BLUE]


static func opponent_of(side: Side) -> Variant:
	if side == Side.RED:
		return Side.BLUE
	return Side.RED


static func label_of(side: Side) -> String:
	return "vermelha" if side == Side.RED else "azul"
