class_name GameRules
extends RefCounted
## Regras do manual BIOBUZZ TU07, lidas de data/rules/biobuzz-tu07.json.
## Cada valor tem nome próprio: nenhum outro sistema precisa conhecer o formato do JSON.

const RULES_PATH := "res://data/rules/biobuzz-tu07.json"

static var _default_rules: GameRules = null

var valid: bool = true
var errors: PackedStringArray = PackedStringArray()
var manual_version: String = ""

var points_leave: int = 0
var points_auto_park: int = 0
var points_teleop_park: int = 0
var points_auto_hive_tip: int = 0
var points_teleop_hive_tip: int = 0
var points_cell_element: int = 0
var points_bottom_nectar_bonus: int = 0
var points_owned_flower_element: int = 0
var points_garden: int = 0

var foul_minor: int = 0
var foul_major: int = 0

var rp_swarm: int = 0
var rp_pollinator1: int = 0
var rp_pollinator2: int = 0
var rp_win: int = 0
var rp_tie: int = 0
var swarm_threshold: int = 0
var pollinator1_threshold: int = 0
var pollinator2_threshold: int = 0

var period_auto: float = 0.0
var period_transition: float = 0.0
var period_teleop: float = 0.0
var flower_unlock_clock: float = 0.0
var nectar_release_all_clock: float = 0.0
var max_controlled_elements: int = 0


## Regras padrão, lidas uma única vez.
static func load_default() -> GameRules:
	if _default_rules == null:
		_default_rules = load_from_file(RULES_PATH)
	return _default_rules


static func load_from_file(path: String) -> GameRules:
	return from_dictionary(read_json_file(path))


static func read_json_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("GameRules: não foi possível abrir %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	push_error("GameRules: JSON inválido em %s" % path)
	return {}


static func from_dictionary(raw: Dictionary) -> GameRules:
	var rules := GameRules.new()
	rules._read_meta(raw)
	rules._read_points(raw)
	rules._read_fouls(raw)
	rules._read_ranking_points(raw)
	rules._read_periods(raw)
	rules._read_milestones(raw)
	rules._read_limits(raw)
	return rules


func _read_meta(raw: Dictionary) -> void:
	var meta: Dictionary = raw.get("meta", {})
	manual_version = str(meta.get("manualVersion", ""))


func _read_points(raw: Dictionary) -> void:
	points_leave = _required_number(_find_scoring_item(raw, "leave").get("auto"), "leave.auto")
	points_auto_park = _required_number(_find_scoring_item(raw, "park").get("auto"), "park.auto")
	points_teleop_park = _required_number(_find_scoring_item(raw, "park").get("teleop"), "park.teleop")
	points_auto_hive_tip = _required_number(_find_scoring_item(raw, "hiveTip").get("auto"), "hiveTip.auto")
	points_teleop_hive_tip = _required_number(_find_scoring_item(raw, "hiveTip").get("teleop"), "hiveTip.teleop")
	points_cell_element = _required_number(_find_scoring_item(raw, "cellRemaining").get("teleop"), "cellRemaining.teleop")
	points_bottom_nectar_bonus = _required_number(_find_scoring_item(raw, "bottomNectarBonus").get("teleop"), "bottomNectarBonus.teleop")
	points_owned_flower_element = _required_number(_find_scoring_item(raw, "ownedFlowerElement").get("teleop"), "ownedFlowerElement.teleop")
	points_garden = _required_number(_find_scoring_item(raw, "garden").get("teleop"), "garden.teleop")


func _read_fouls(raw: Dictionary) -> void:
	var penalties: Dictionary = raw.get("penalties", {})
	var values: Dictionary = penalties.get("values", {})
	foul_minor = _required_number(values.get("minor"), "penalties.minor")
	foul_major = _required_number(values.get("major"), "penalties.major")


func _read_ranking_points(raw: Dictionary) -> void:
	var swarm := _find_ranking_rule(raw, "swarm")
	var pollinator1 := _find_ranking_rule(raw, "pollinator1")
	var pollinator2 := _find_ranking_rule(raw, "pollinator2")
	rp_swarm = _required_number(swarm.get("rp"), "swarm.rp")
	rp_pollinator1 = _required_number(pollinator1.get("rp"), "pollinator1.rp")
	rp_pollinator2 = _required_number(pollinator2.get("rp"), "pollinator2.rp")
	rp_win = _required_number(_find_ranking_rule(raw, "win").get("rp"), "win.rp")
	rp_tie = _required_number(_find_ranking_rule(raw, "tie").get("rp"), "tie.rp")
	swarm_threshold = _required_number(swarm.get("threshold"), "swarm.threshold")
	pollinator1_threshold = _required_number(pollinator1.get("threshold"), "pollinator1.threshold")
	pollinator2_threshold = _required_number(pollinator2.get("threshold"), "pollinator2.threshold")


func _read_periods(raw: Dictionary) -> void:
	period_auto = float(_required_number(_find_period(raw, "auto").get("duration"), "period auto"))
	period_transition = float(_required_number(_find_period(raw, "transition").get("duration"), "period transition"))
	period_teleop = float(_required_number(_find_period(raw, "teleop").get("duration"), "period teleop"))


func _read_milestones(raw: Dictionary) -> void:
	var match_data: Dictionary = raw.get("match", {})
	var milestones: Array = match_data.get("milestones", [])
	flower_unlock_clock = float(_required_number(_find_by_id(milestones, "flowerUnlock").get("clock"), "milestone flowerUnlock"))
	var human_player: Dictionary = raw.get("humanPlayer", {})
	var nectar_entry: Dictionary = human_player.get("nectarEntry", {})
	nectar_release_all_clock = float(_required_number(nectar_entry.get("allRemainingAtClock"), "humanPlayer.allRemainingAtClock"))


func _read_limits(raw: Dictionary) -> void:
	var robot: Dictionary = raw.get("robot", {})
	max_controlled_elements = _required_number(robot.get("maxControlledElements"), "robot.maxControlledElements")


func _find_scoring_item(raw: Dictionary, item_id: String) -> Dictionary:
	var scoring: Dictionary = raw.get("scoring", {})
	return _find_by_id(scoring.get("items", []), item_id)


func _find_ranking_rule(raw: Dictionary, rule_id: String) -> Dictionary:
	var scoring: Dictionary = raw.get("scoring", {})
	return _find_by_id(scoring.get("rankingPoints", []), rule_id)


func _find_period(raw: Dictionary, period_id: String) -> Dictionary:
	var match_data: Dictionary = raw.get("match", {})
	return _find_by_id(match_data.get("periods", []), period_id)


func _find_by_id(entries: Array, entry_id: String) -> Dictionary:
	for entry in entries:
		if entry is Dictionary and entry.get("id") == entry_id:
			return entry
	_fail("item '%s' ausente no arquivo de regras" % entry_id)
	return {}


func _required_number(value: Variant, label: String) -> int:
	if value == null:
		_fail("valor '%s' ausente" % label)
		return 0
	return int(value)


func _fail(message: String) -> void:
	valid = false
	errors.append(message)
	push_error("GameRules: %s" % message)
