class_name AllianceScore
extends RefCounted
## Pontuação final de uma aliança, linha por linha da Tabela 10-2.

enum Result { LOSS, TIE, WIN }

var auto_leave_points: int = 0
var auto_park_points: int = 0
var auto_hive_points: int = 0
var auto_points: int = 0

var teleop_hive_points: int = 0
var teleop_cell_points: int = 0
var teleop_flower_points: int = 0
var teleop_garden_points: int = 0
var teleop_park_points: int = 0
var teleop_points: int = 0

## Pontos recebidos por faltas da adversária.
var foul_points_received: int = 0
## Pontos dados à adversária por faltas próprias.
var foul_points_committed: int = 0
var total: int = 0

var flowers_owned: int = 0
var hive_tips: int = 0

## SWARM soma LEAVE + PARK do AUTO + PARK do fim (confirmado na calculadora oficial).
var swarm_progress: int = 0
var swarm_achieved: bool = false
var pollinator1_achieved: bool = false
var pollinator2_achieved: bool = false

var ranking_points: int = 0
var result: Result = Result.LOSS
