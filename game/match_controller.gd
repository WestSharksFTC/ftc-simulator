class_name MatchController
extends Node
## Controle da partida: avança o relógio no passo fixo da física, troca de fase e avisa por sinais.
## Não conhece robôs, campo nem interface. Quem possui o campo entrega um `snapshot_provider`
## (Callable que devolve um MatchSnapshot) para a pontuação.

signal match_started
signal phase_changed(previous: MatchPhase.Id, current: MatchPhase.Id)
signal second_changed(display_seconds: int)
signal flower_unlocked
signal pause_changed(is_paused: bool)
signal match_finished(score: MatchScore)
signal event_logged(entry: Dictionary)

enum Mode { PRACTICE, MATCH }

## Tempo para os elementos assentarem depois do fim antes de pontuar (segundos).
@export var settle_seconds: float = 3.0

var mode: Mode = Mode.MATCH
var rules: GameRules
var snapshot_provider: Callable = Callable()
var elapsed: float = 0.0
var final_score: MatchScore = null
var event_log: Array[Dictionary] = []

var _clock: ClockState
var _started: bool = false
var _paused: bool = false
var _finished: bool = false
var _settle_timer: float = 0.0
var _last_display_second: int = -1
var _stopped_robots: Dictionary = {}


func _ready() -> void:
	if rules == null:
		rules = GameRules.load_default()
	set_physics_process(false)
	reset_state()


func _physics_process(delta: float) -> void:
	if _paused or _finished:
		return
	advance_elapsed(delta)
	refresh_clock()
	if _clock.phase == MatchPhase.Id.POST:
		advance_settle_timer(delta)


# ---------- configuração ----------

func configure(new_mode: Mode, new_rules: GameRules = null) -> void:
	mode = new_mode
	if new_rules != null:
		rules = new_rules
	elif rules == null:
		rules = GameRules.load_default()
	reset_state()


func set_snapshot_provider(provider: Callable) -> void:
	snapshot_provider = provider


# ---------- ciclo de vida ----------

func start_match() -> void:
	if _started:
		return
	_started = true
	set_physics_process(true)
	refresh_clock()
	log_event(&"match_started")
	match_started.emit()


func restart_match() -> void:
	reset_state()
	start_match()


func pause_match() -> void:
	if not is_running() or _paused:
		return
	_paused = true
	log_event(&"paused")
	pause_changed.emit(true)


func resume_match() -> void:
	if not _paused:
		return
	_paused = false
	log_event(&"resumed")
	pause_changed.emit(false)


func toggle_pause() -> void:
	if _paused:
		resume_match()
	else:
		pause_match()


func finish_match() -> void:
	if _finished:
		return
	_finished = true
	set_physics_process(false)
	final_score = compute_final_score()
	log_event(&"match_finished")
	match_finished.emit(final_score)


func reset_state() -> void:
	elapsed = 0.0
	final_score = null
	event_log.clear()
	_started = false
	_paused = false
	_finished = false
	_settle_timer = 0.0
	_last_display_second = -1
	_stopped_robots.clear()
	_clock = compute_clock()
	set_physics_process(false)


# ---------- tempo ----------

func advance_elapsed(delta: float) -> void:
	elapsed += delta


func advance_settle_timer(delta: float) -> void:
	_settle_timer += delta
	if _settle_timer >= settle_seconds:
		finish_match()


func compute_clock() -> ClockState:
	if mode == Mode.PRACTICE:
		return MatchClock.practice_state(elapsed)
	if not _started:
		return MatchClock.clock_at(-1.0, rules)
	return MatchClock.clock_at(elapsed, rules)


func refresh_clock() -> void:
	var next := compute_clock()
	detect_phase_change(next)
	detect_flower_unlock(next)
	detect_second_change(next)
	_clock = next


func detect_phase_change(next: ClockState) -> void:
	if next.phase == _clock.phase:
		return
	log_event(&"phase_changed", {"from": _clock.phase, "to": next.phase})
	phase_changed.emit(_clock.phase, next.phase)


func detect_flower_unlock(next: ClockState) -> void:
	if mode != Mode.MATCH:
		return
	var just_unlocked := next.flower_unlocked and not _clock.flower_unlocked
	if just_unlocked and next.phase == MatchPhase.Id.TELEOP:
		log_event(&"flower_unlocked")
		flower_unlocked.emit()


func detect_second_change(next: ClockState) -> void:
	var whole := MatchClock.whole_seconds_of(next.display_seconds)
	if whole == _last_display_second:
		return
	_last_display_second = whole
	second_changed.emit(whole)


# ---------- pontuação ----------

func compute_final_score() -> MatchScore:
	return ScoringEngine.compute_score(request_snapshot(), rules)


## Placar ao vivo, sem encerrar a partida.
func preview_score() -> MatchScore:
	return compute_final_score()


func request_snapshot() -> MatchSnapshot:
	if snapshot_provider.is_valid():
		var provided: Variant = snapshot_provider.call()
		if provided is MatchSnapshot:
			return provided
	return MatchSnapshot.new()


# ---------- consultas ----------

func current_clock() -> ClockState:
	return _clock


func is_running() -> bool:
	return _started and not _finished


func is_paused() -> bool:
	return _paused


func is_finished() -> bool:
	return _finished


func is_driver_control_enabled() -> bool:
	return is_running() and not _paused and _clock.driver_control


func is_robot_enabled(robot_key: StringName) -> bool:
	return is_running() and not _paused and _clock.robots_enabled and not _stopped_robots.has(robot_key)


# ---------- parada de emergência ----------

func emergency_stop_robot(robot_key: StringName) -> void:
	_stopped_robots[robot_key] = true
	log_event(&"emergency_stop", {"robot": robot_key})


func clear_emergency_stop(robot_key: StringName) -> void:
	_stopped_robots.erase(robot_key)


# ---------- registro de eventos ----------

func log_event(kind: StringName, data: Dictionary = {}) -> void:
	var entry := {
		"kind": kind,
		"time": elapsed,
		"clock": MatchClock.format_clock(_clock.display_seconds) if _clock != null else "",
		"data": data,
	}
	event_log.append(entry)
	event_logged.emit(entry)
