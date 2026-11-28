extends TestCase

var rules: GameRules = GameRules.load_default()


func test_rules_file_is_valid() -> void:
	assert_true(rules.valid, "regras devem carregar sem erro: %s" % ", ".join(rules.errors))
	assert_near(rules.period_auto, 30.0, "AUTO dura 30 s")
	assert_near(rules.period_transition, 8.0, "transição dura 8 s")
	assert_near(rules.period_teleop, 120.0, "TELEOP dura 120 s")


func test_before_start_is_pre_phase() -> void:
	var clock := MatchClock.clock_at(-1.0, rules)
	assert_eq(clock.phase, MatchPhase.Id.PRE, "fase PRE")
	assert_true(not clock.robots_enabled, "robôs desligados antes de começar")


func test_auto_enables_robots_without_driver() -> void:
	var clock := MatchClock.clock_at(0.0, rules)
	assert_eq(clock.phase, MatchPhase.Id.AUTO, "fase AUTO")
	assert_near(clock.display_seconds, 150.0, "placar começa em 2:30")
	assert_true(clock.robots_enabled, "robôs ligados no AUTO")
	assert_true(not clock.driver_control, "piloto sem controle no AUTO")


func test_transition_disables_robots() -> void:
	var clock := MatchClock.clock_at(30.0, rules)
	assert_eq(clock.phase, MatchPhase.Id.TRANSITION, "fase transição")
	assert_near(clock.display_seconds, 8.0, "transição mostra 0:08")
	assert_true(not clock.robots_enabled, "G403: sem movimento na transição")


func test_teleop_gives_driver_control() -> void:
	var clock := MatchClock.clock_at(38.0, rules)
	assert_eq(clock.phase, MatchPhase.Id.TELEOP, "fase TELEOP")
	assert_near(clock.display_seconds, 120.0, "TELEOP começa em 2:00")
	assert_true(clock.driver_control, "piloto controla no TELEOP")
	assert_true(not clock.flower_unlocked, "FLOWER ainda travada")


func test_flower_unlocks_with_one_minute_left() -> void:
	var clock := MatchClock.clock_at(38.0 + 60.0, rules)
	assert_true(clock.flower_unlocked, "FLOWER libera com 1:00 restante")


func test_match_ends_after_total_duration() -> void:
	var clock := MatchClock.clock_at(MatchClock.match_duration(rules), rules)
	assert_eq(clock.phase, MatchPhase.Id.POST, "fase POST")
	assert_true(not clock.robots_enabled, "G404: sem movimento depois de 0:00")


func test_format_clock_rounds_up() -> void:
	assert_eq(MatchClock.format_clock(150.0), "2:30", "2:30")
	assert_eq(MatchClock.format_clock(8.0), "0:08", "0:08")
	assert_eq(MatchClock.format_clock(0.4), "0:01", "não mostra 0:00 antes do fim")
	assert_eq(MatchClock.format_clock(0.0), "0:00", "0:00")
