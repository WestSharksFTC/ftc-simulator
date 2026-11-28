class_name AllianceAchievements
extends RefCounted
## O que uma aliança conquistou. Robôs indexados 0 e 1.

var auto_leave: Array[bool] = [false, false]
var auto_park: Array[bool] = [false, false]
var teleop_park: Array[bool] = [false, false]
var auto_hive_tips: int = 0
var teleop_hive_tips: int = 0
## Elementos (qualquer cor) na CELL virada para cima da HIVE desta aliança, no fim.
var cell_elements: int = 0
## Elementos ao menos parcialmente no GARDEN desta aliança, no fim.
var garden_elements: int = 0
## Faltas COMETIDAS por esta aliança (os pontos vão para a adversária).
var minor_fouls: int = 0
var major_fouls: int = 0
