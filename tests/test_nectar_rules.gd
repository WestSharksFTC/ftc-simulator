extends TestCase

var rules: GameRules = GameRules.load_default()


func test_no_introduction_outside_match() -> void:
	var pre := NectarRules.allowance(4, 0, 3, 150.0, MatchPhase.Id.PRE, rules)
	var post := NectarRules.allowance(4, 0, 3, 0.0, MatchPhase.Id.POST, rules)
	assert_eq(pre, 0, "nada antes da partida")
	assert_eq(post, 0, "nada depois da partida")


func test_one_nectar_per_own_hive_tip() -> void:
	var allowed := NectarRules.allowance(5, 1, 3, 100.0, MatchPhase.Id.TELEOP, rules)
	assert_eq(allowed, 2, "3 TIPs - 1 já introduzido = 2")


func test_allowance_capped_by_available_nectar() -> void:
	var allowed := NectarRules.allowance(1, 0, 4, 100.0, MatchPhase.Id.TELEOP, rules)
	assert_eq(allowed, 1, "não passa do que existe na área")


func test_everything_released_with_one_minute_left() -> void:
	var allowed := NectarRules.allowance(6, 0, 0, 60.0, MatchPhase.Id.TELEOP, rules)
	assert_eq(allowed, 6, "G426: todo o restante com 1:00")
