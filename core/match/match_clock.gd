class_name MatchClock
extends RefCounted
## Relógio oficial: AUTO 30 s, transição 8 s e TELEOP 2:00 (§10.4 p.83; Tabela 9-1 p.77).
## Todas as funções são puras: recebem o tempo decorrido e devolvem um ClockState.


static func match_duration(rules: GameRules) -> float:
	return rules.period_auto + rules.period_transition + rules.period_teleop


## `elapsed` = segundos desde o início da partida (negativo = antes do início).
static func clock_at(elapsed: float, rules: GameRules) -> ClockState:
	if elapsed < 0.0:
		return pre_match_state(rules)
	if elapsed < rules.period_auto:
		return auto_state(elapsed, rules)
	var after_auto := elapsed - rules.period_auto
	if after_auto < rules.period_transition:
		return transition_state(after_auto, rules)
	var teleop_elapsed := after_auto - rules.period_transition
	if teleop_elapsed < rules.period_teleop:
		return teleop_state(teleop_elapsed, rules)
	return post_match_state()


static func pre_match_state(rules: GameRules) -> ClockState:
	var total := rules.period_auto + rules.period_teleop
	return ClockState.make(MatchPhase.Id.PRE, total, total, false, false, false)


static func auto_state(elapsed: float, rules: GameRules) -> ClockState:
	var remaining := rules.period_auto + rules.period_teleop - elapsed
	return ClockState.make(MatchPhase.Id.AUTO, remaining, remaining, false, true, false)


static func transition_state(elapsed_in_transition: float, rules: GameRules) -> ClockState:
	var remaining := rules.period_transition - elapsed_in_transition
	return ClockState.make(MatchPhase.Id.TRANSITION, remaining, rules.period_teleop, false, false, false)


static func teleop_state(elapsed_in_teleop: float, rules: GameRules) -> ClockState:
	var remaining := rules.period_teleop - elapsed_in_teleop
	var unlocked := remaining <= rules.flower_unlock_clock
	return ClockState.make(MatchPhase.Id.TELEOP, remaining, remaining, unlocked, true, true)


static func post_match_state() -> ClockState:
	return ClockState.make(MatchPhase.Id.POST, 0.0, 0.0, true, false, false)


## Treino livre: sempre TELEOP, tudo liberado, relógio contando para cima.
static func practice_state(elapsed: float) -> ClockState:
	return ClockState.make(MatchPhase.Id.TELEOP, elapsed, 999.0, true, true, true)


## Segundos inteiros mostrados no placar. Arredonda para cima: nunca mostra 0:00 antes da hora.
static func whole_seconds_of(seconds: float) -> int:
	return maxi(0, ceili(seconds - 0.000000001))


## Formata como no placar oficial: "2:30", "0:08".
static func format_clock(seconds: float) -> String:
	var whole := whole_seconds_of(seconds)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]
