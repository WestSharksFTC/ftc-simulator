class_name MatchSnapshot
extends RefCounted
## "Retrato" da partida que o motor de pontuação recebe. Não depende de nenhum nó 3D.

var red := AllianceAchievements.new()
var blue := AllianceAchievements.new()
## FlowerIds -> Array de FlowerElement.Kind, de baixo para cima.
var flowers: Dictionary = {}


func _init() -> void:
	clear_flowers()


func achievements_of(side: Alliance.Side) -> AllianceAchievements:
	return red if side == Alliance.Side.RED else blue


func clear_flowers() -> void:
	for flower_id in FlowerIds.ALL:
		flowers[flower_id] = []


func set_flower_stack(flower_id: StringName, stack: Array) -> void:
	flowers[flower_id] = stack


func flower_stack(flower_id: StringName) -> Array:
	return flowers.get(flower_id, [])
