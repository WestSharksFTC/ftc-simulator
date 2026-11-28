class_name FlowerElement
extends RefCounted
## Tipos de elemento que podem estar numa pilha de FLOWER.

enum Kind { POLLEN, RED_NECTAR, BLUE_NECTAR }

## Valor devolvido quando o elemento não pertence a nenhuma aliança (POLLEN).
const NO_ALLIANCE := -1


## Aliança dona do NECTAR (como int de Alliance.Side) ou NO_ALLIANCE para POLLEN.
static func nectar_alliance(kind: int) -> int:
	if kind == Kind.RED_NECTAR:
		return Alliance.Side.RED
	if kind == Kind.BLUE_NECTAR:
		return Alliance.Side.BLUE
	return NO_ALLIANCE


static func nectar_of(side: Alliance.Side) -> Kind:
	if side == Alliance.Side.RED:
		return Kind.RED_NECTAR
	return Kind.BLUE_NECTAR
