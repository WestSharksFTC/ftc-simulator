extends SceneTree
## Executa todas as suítes.
## Primeira vez no projeto: godot --headless --path . --import
## Depois:                  godot --headless --path . -s res://tests/run_tests.gd

const SUITES := [
	"res://tests/test_match_clock.gd",
	"res://tests/test_nectar_rules.gd",
	"res://tests/test_flower_evaluator.gd",
	"res://tests/test_scoring_engine.gd",
	"res://tests/test_drive_mapper.gd",
	"res://tests/test_field_geometry.gd",
]


func _init() -> void:
	var failed := run_all_suites()
	quit(1 if failed > 0 else 0)


func run_all_suites() -> int:
	var failed := 0
	var passed := 0
	for path in SUITES:
		var counts := run_suite(path)
		passed += counts.x
		failed += counts.y
	print("---- %d testes passaram, %d falharam" % [passed, failed])
	return failed


## Devolve (aprovados, reprovados) da suíte.
func run_suite(path: String) -> Vector2i:
	var script: GDScript = load(path)
	var suite: TestCase = script.new()
	var counts := Vector2i.ZERO
	for method in suite.get_method_list():
		var method_name := str(method["name"])
		if method_name.begins_with("test_"):
			counts += run_single_test(suite, method_name, path)
	return counts


func run_single_test(suite: TestCase, method_name: String, path: String) -> Vector2i:
	suite.reset_checks()
	suite.call(method_name)
	if suite.failures.is_empty():
		print("OK      %s :: %s" % [path.get_file(), method_name])
		return Vector2i(1, 0)
	print("FALHOU  %s :: %s" % [path.get_file(), method_name])
	for failure in suite.failures:
		print("          - %s" % failure)
	return Vector2i(0, 1)
