extends TestCase


func make_command(move_x: float, move_y: float, turn: float) -> PlayerCommand:
	var command := PlayerCommand.new()
	command.move_x = move_x
	command.move_y = move_y
	command.turn = turn
	return command


func test_robot_relative_forward_and_strafe() -> void:
	var out := DriveCommand.new()
	DriveMapper.robot_relative(make_command(1.0, 0.0, 0.0), out)
	assert_near(out.strafe, -1.0, "direita no controle = strafe negativo")
	DriveMapper.robot_relative(make_command(0.0, 1.0, 0.5), out)
	assert_near(out.forward, 1.0, "frente")
	assert_near(out.turn, 0.5, "giro preservado")


func test_diagonal_is_limited_to_full_power() -> void:
	var out := DriveCommand.new()
	DriveMapper.robot_relative(make_command(1.0, 1.0, 0.0), out)
	assert_near(Vector2(out.forward, out.strafe).length(), 1.0, "diagonal normalizada")


func test_camera_relative_with_robot_facing_camera_forward() -> void:
	var out := DriveCommand.new()
	DriveMapper.camera_relative(make_command(0.0, 1.0, 0.0), Vector2(1.0, 0.0), 0.0, out)
	assert_near(out.forward, 1.0, "frente da câmera = frente do robô")
	assert_near(out.strafe, 0.0, "sem strafe")


func test_camera_relative_with_robot_rotated() -> void:
	var out := DriveCommand.new()
	DriveMapper.camera_relative(make_command(0.0, 1.0, 0.0), Vector2(1.0, 0.0), PI / 2.0, out)
	assert_near(out.forward, 0.0, "robô de lado: nada para frente")
	assert_near(out.strafe, -1.0, "andar para frente da câmera é strafe para a direita")
