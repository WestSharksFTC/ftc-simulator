class_name MatchScore
extends RefCounted
## Resultado completo: as duas alianças e o resultado de cada FLOWER (FlowerIds -> FlowerResult).

var red := AllianceScore.new()
var blue := AllianceScore.new()
var flowers: Dictionary = {}


func score_of(side: Alliance.Side) -> AllianceScore:
	return red if side == Alliance.Side.RED else blue
