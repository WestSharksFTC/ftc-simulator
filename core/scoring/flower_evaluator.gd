class_name FlowerEvaluator
extends RefCounted
## Avalia uma pilha de FLOWER, de baixo para cima (§10.5.2 p.86, Fig. 10-5).
## O POLLEN é ignorado na hora de achar o NECTAR, mas conta como elemento para os pontos da dona.


static func evaluate(stack: Array) -> FlowerResult:
	var result := FlowerResult.new()
	result.elements = stack.size()
	for kind in stack:
		_apply_element(result, kind)
	return result


static func _apply_element(result: FlowerResult, kind: int) -> void:
	var side := FlowerElement.nectar_alliance(kind)
	if side == FlowerElement.NO_ALLIANCE:
		return
	if result.bottom_nectar_side == FlowerElement.NO_ALLIANCE:
		result.bottom_nectar_side = side
	result.owner_side = side
