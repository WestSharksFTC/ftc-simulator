extends TestCase

var rules: GameRules = GameRules.load_default()


func build_red_heavy_snapshot() -> MatchSnapshot:
	var snapshot := MatchSnapshot.new()
	snapshot.red.auto_leave = [true, true]
	snapshot.red.auto_park = [true, false]
	snapshot.red.teleop_park = [true, false]
	snapshot.red.auto_hive_tips = 1
	snapshot.red.teleop_hive_tips = 2
	snapshot.red.cell_elements = 3
	snapshot.red.garden_elements = 2
	snapshot.blue.minor_fouls = 1
	snapshot.set_flower_stack(
		FlowerIds.RED_ALLIANCE,
		[FlowerElement.Kind.RED_NECTAR, FlowerElement.Kind.POLLEN, FlowerElement.Kind.RED_NECTAR]
	)
	return snapshot


func test_empty_match_is_a_tie_with_one_ranking_point_each() -> void:
	var score := ScoringEngine.compute_score(MatchSnapshot.new(), rules)
	assert_eq(score.red.total, 0, "vermelha 0")
	assert_eq(score.blue.total, 0, "azul 0")
	assert_eq(score.red.result, AllianceScore.Result.TIE, "empate")
	assert_eq(score.red.ranking_points, rules.rp_tie, "RP de empate")


func test_auto_points() -> void:
	var score := ScoringEngine.compute_score(build_red_heavy_snapshot(), rules)
	# LEAVE 2 x 3 + PARK 1 x 5 + 1 TIP x 20
	assert_eq(score.red.auto_points, 31, "pontos do AUTO")


func test_teleop_points() -> void:
	var score := ScoringEngine.compute_score(build_red_heavy_snapshot(), rules)
	# TIPs 40 + CELL 6 + GARDEN 2 + PARK 5 + FLOWER (3 x 2 + bônus 5) = 64
	assert_eq(score.red.teleop_points, 64, "pontos do TELEOP")
	assert_eq(score.red.flowers_owned, 1, "uma FLOWER")


func test_fouls_go_to_the_opponent() -> void:
	var score := ScoringEngine.compute_score(build_red_heavy_snapshot(), rules)
	assert_eq(score.red.foul_points_received, rules.foul_minor, "vermelha recebe a falta menor")
	assert_eq(score.red.total, 31 + 64 + rules.foul_minor, "total vermelho")
	assert_eq(score.blue.total, 0, "azul sem pontos")


func test_ranking_points_for_winner() -> void:
	var score := ScoringEngine.compute_score(build_red_heavy_snapshot(), rules)
	assert_eq(score.red.result, AllianceScore.Result.WIN, "vermelha vence")
	assert_eq(score.red.swarm_progress, 16, "6 + 5 + 5")
	assert_true(score.red.swarm_achieved, "SWARM atingido")
	assert_true(not score.red.pollinator1_achieved, "3 TIPs não bastam")
	assert_eq(score.red.ranking_points, rules.rp_win + rules.rp_swarm, "vitória + SWARM")
	assert_eq(score.blue.ranking_points, 0, "azul sem RP")
