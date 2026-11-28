class_name NectarRules
extends RefCounted
## Quanto NECTAR o HUMAN PLAYER pode introduzir (G426 p.114): 1 por TIP da própria HIVE,
## ou todo o restante quando faltam 60 s ou menos.


static func allowance(
	in_alliance_area: int,
	already_introduced_from_staging: int,
	own_hive_tips: int,
	match_seconds_remaining: float,
	phase: MatchPhase.Id,
	rules: GameRules
) -> int:
	if not phase_allows_introduction(phase):
		return 0
	if releases_all_remaining(phase, match_seconds_remaining, rules):
		return in_alliance_area
	return earned_by_tips(in_alliance_area, already_introduced_from_staging, own_hive_tips)


static func phase_allows_introduction(phase: MatchPhase.Id) -> bool:
	return phase != MatchPhase.Id.PRE and phase != MatchPhase.Id.POST


static func releases_all_remaining(phase: MatchPhase.Id, match_seconds_remaining: float, rules: GameRules) -> bool:
	return phase == MatchPhase.Id.TELEOP and match_seconds_remaining <= rules.nectar_release_all_clock


static func earned_by_tips(in_alliance_area: int, already_introduced: int, own_hive_tips: int) -> int:
	var earned := own_hive_tips - already_introduced
	return maxi(0, mini(in_alliance_area, earned))
