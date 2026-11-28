class_name ScoringEngine
extends RefCounted
## Motor de pontuação puro (Tabela 10-2 p.89; §10.5 p.84-88): recebe um MatchSnapshot
## e devolve pontos e RANKING POINTS. Cada etapa é uma função própria.


static func compute_score(snapshot: MatchSnapshot, rules: GameRules) -> MatchScore:
	var score := MatchScore.new()
	score.flowers = evaluate_flowers(snapshot)
	fill_alliance_score(score.red, Alliance.Side.RED, snapshot, score.flowers, rules)
	fill_alliance_score(score.blue, Alliance.Side.BLUE, snapshot, score.flowers, rules)
	apply_foul_points(score.red, score.blue)
	apply_totals(score.red)
	apply_totals(score.blue)
	apply_results(score.red, score.blue)
	apply_ranking_points(score.red, rules)
	apply_ranking_points(score.blue, rules)
	return score


static func evaluate_flowers(snapshot: MatchSnapshot) -> Dictionary:
	var results: Dictionary = {}
	for flower_id in FlowerIds.ALL:
		results[flower_id] = FlowerEvaluator.evaluate(snapshot.flower_stack(flower_id))
	return results


static func fill_alliance_score(
	score: AllianceScore,
	side: Alliance.Side,
	snapshot: MatchSnapshot,
	flowers: Dictionary,
	rules: GameRules
) -> void:
	var achieved := snapshot.achievements_of(side)
	score_auto_period(score, achieved, rules)
	score_teleop_period(score, achieved, rules)
	score_flowers(score, side, flowers, rules)
	score_foul_commitments(score, achieved, rules)
	score_hive_tips(score, achieved)
	score_swarm_progress(score)
	score.auto_points = score.auto_leave_points + score.auto_park_points + score.auto_hive_points
	score.teleop_points = (
		score.teleop_hive_points + score.teleop_cell_points + score.teleop_flower_points
		+ score.teleop_garden_points + score.teleop_park_points
	)


static func score_auto_period(score: AllianceScore, achieved: AllianceAchievements, rules: GameRules) -> void:
	score.auto_leave_points = count_true(achieved.auto_leave) * rules.points_leave
	score.auto_park_points = count_true(achieved.auto_park) * rules.points_auto_park
	score.auto_hive_points = achieved.auto_hive_tips * rules.points_auto_hive_tip


static func score_teleop_period(score: AllianceScore, achieved: AllianceAchievements, rules: GameRules) -> void:
	score.teleop_hive_points = achieved.teleop_hive_tips * rules.points_teleop_hive_tip
	score.teleop_cell_points = achieved.cell_elements * rules.points_cell_element
	score.teleop_garden_points = achieved.garden_elements * rules.points_garden
	score.teleop_park_points = count_true(achieved.teleop_park) * rules.points_teleop_park


## Dona da FLOWER: 2 pontos por elemento do volume. Bônus de 5 se o NECTAR mais baixo é da aliança.
static func score_flowers(score: AllianceScore, side: Alliance.Side, flowers: Dictionary, rules: GameRules) -> void:
	var points := 0
	var owned := 0
	for flower_id in flowers:
		var result: FlowerResult = flowers[flower_id]
		if result.owner_side == side:
			points += result.elements * rules.points_owned_flower_element
			owned += 1
		if result.bottom_nectar_side == side:
			points += rules.points_bottom_nectar_bonus
	score.teleop_flower_points = points
	score.flowers_owned = owned


static func score_foul_commitments(score: AllianceScore, achieved: AllianceAchievements, rules: GameRules) -> void:
	score.foul_points_committed = achieved.minor_fouls * rules.foul_minor + achieved.major_fouls * rules.foul_major


static func score_hive_tips(score: AllianceScore, achieved: AllianceAchievements) -> void:
	score.hive_tips = achieved.auto_hive_tips + achieved.teleop_hive_tips


static func score_swarm_progress(score: AllianceScore) -> void:
	score.swarm_progress = score.auto_leave_points + score.auto_park_points + score.teleop_park_points


## Os pontos das faltas de uma aliança vão para a adversária.
static func apply_foul_points(red: AllianceScore, blue: AllianceScore) -> void:
	red.foul_points_received = blue.foul_points_committed
	blue.foul_points_received = red.foul_points_committed


static func apply_totals(score: AllianceScore) -> void:
	score.total = score.auto_points + score.teleop_points + score.foul_points_received


static func apply_results(red: AllianceScore, blue: AllianceScore) -> void:
	red.result = result_of(red.total, blue.total)
	blue.result = result_of(blue.total, red.total)


static func result_of(mine: int, theirs: int) -> AllianceScore.Result:
	if mine > theirs:
		return AllianceScore.Result.WIN
	if mine == theirs:
		return AllianceScore.Result.TIE
	return AllianceScore.Result.LOSS


static func apply_ranking_points(score: AllianceScore, rules: GameRules) -> void:
	score.swarm_achieved = score.swarm_progress >= rules.swarm_threshold
	score.pollinator1_achieved = score.hive_tips >= rules.pollinator1_threshold
	score.pollinator2_achieved = score.hive_tips >= rules.pollinator2_threshold
	var points := 0
	if score.swarm_achieved:
		points += rules.rp_swarm
	if score.pollinator1_achieved:
		points += rules.rp_pollinator1
	if score.pollinator2_achieved:
		points += rules.rp_pollinator2
	points += result_ranking_points(score.result, rules)
	score.ranking_points = points


static func result_ranking_points(result: AllianceScore.Result, rules: GameRules) -> int:
	if result == AllianceScore.Result.WIN:
		return rules.rp_win
	if result == AllianceScore.Result.TIE:
		return rules.rp_tie
	return 0


static func count_true(flags: Array) -> int:
	var total := 0
	for flag in flags:
		if flag:
			total += 1
	return total
