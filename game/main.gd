extends Node
## Cena inicial. Só liga as peças: entrada, controle da partida e um HUD de depuração.
## Enter inicia, P pausa, R reinicia. Cada passo é uma função com nome próprio.

var _router: InputRouter
var _match: MatchController
var _clock_label: Label


func _ready() -> void:
	InputMapSetup.register_defaults()
	create_input_router()
	create_match_controller()
	create_debug_hud()
	connect_router_signals()
	connect_match_signals()
	update_clock_label()


func create_input_router() -> void:
	_router = InputRouter.new()
	add_child(_router)


func create_match_controller() -> void:
	_match = MatchController.new()
	add_child(_match)
	_match.configure(MatchController.Mode.MATCH)
	_match.set_snapshot_provider(build_empty_snapshot)


func create_debug_hud() -> void:
	var layer := CanvasLayer.new()
	_clock_label = Label.new()
	_clock_label.position = Vector2(24.0, 24.0)
	_clock_label.add_theme_font_size_override("font_size", 32)
	layer.add_child(_clock_label)
	add_child(layer)


func connect_router_signals() -> void:
	_router.start_requested.connect(_match.start_match)
	_router.pause_requested.connect(_match.toggle_pause)
	_router.restart_requested.connect(_match.restart_match)


func connect_match_signals() -> void:
	_match.second_changed.connect(on_second_changed)
	_match.phase_changed.connect(on_phase_changed)
	_match.pause_changed.connect(on_pause_changed)
	_match.match_finished.connect(on_match_finished)


## Enquanto não existe campo 3D, a pontuação sai de uma partida vazia.
func build_empty_snapshot() -> MatchSnapshot:
	return MatchSnapshot.new()


func on_second_changed(_display_seconds: int) -> void:
	update_clock_label()


func on_phase_changed(_previous: MatchPhase.Id, _current: MatchPhase.Id) -> void:
	update_clock_label()


func on_pause_changed(_is_paused: bool) -> void:
	update_clock_label()


func on_match_finished(score: MatchScore) -> void:
	_clock_label.text = "%s\nVermelha %d x %d Azul" % [
		MatchPhase.label_of(MatchPhase.Id.POST), score.red.total, score.blue.total
	]


func update_clock_label() -> void:
	if not _match.is_running() and not _match.is_finished():
		_clock_label.text = "Pressione Enter para iniciar"
		return
	var clock := _match.current_clock()
	var paused_text := "  (PAUSADO)" if _match.is_paused() else ""
	_clock_label.text = "%s  %s%s" % [
		MatchPhase.label_of(clock.phase), MatchClock.format_clock(clock.display_seconds), paused_text
	]
