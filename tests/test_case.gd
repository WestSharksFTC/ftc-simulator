class_name TestCase
extends RefCounted
## Base mínima de testes (sem plugins). Cada função `test_*` de uma suíte é executada pelo runner.

var failures: Array[String] = []
var checks: int = 0


func reset_checks() -> void:
	failures.clear()
	checks = 0


func assert_true(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)


func assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	checks += 1
	if actual != expected:
		failures.append("%s (esperado %s, obtido %s)" % [message, str(expected), str(actual)])


func assert_near(actual: float, expected: float, message: String, epsilon: float = 0.001) -> void:
	checks += 1
	if absf(actual - expected) > epsilon:
		failures.append("%s (esperado %s, obtido %s)" % [message, str(expected), str(actual)])
