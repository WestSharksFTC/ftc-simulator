class_name MatchPhase
extends RefCounted
## Fases da partida, na ordem em que acontecem.

enum Id { PRE, AUTO, TRANSITION, TELEOP, POST }


static func label_of(phase: Id) -> String:
	match phase:
		Id.PRE:
			return "Antes da partida"
		Id.AUTO:
			return "AUTO"
		Id.TRANSITION:
			return "Transição"
		Id.TELEOP:
			return "TELEOP"
		Id.POST:
			return "Fim da partida"
	return ""
