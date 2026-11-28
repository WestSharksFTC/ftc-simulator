extends TestCase


func test_field_to_world_and_back() -> void:
	var world := FieldGeometry.to_world(10.0, 20.0, 5.0)
	assert_near(world.x, 10.0 * FieldGeometry.INCH, "x")
	assert_near(world.y, 5.0 * FieldGeometry.INCH, "z do manual vira Y")
	assert_near(world.z, -20.0 * FieldGeometry.INCH, "y do manual vira -Z")
	var back := FieldGeometry.to_field(world)
	assert_near(back.x, 10.0, "ida e volta x")
	assert_near(back.y, 20.0, "ida e volta y")
	assert_near(back.z, 5.0, "ida e volta z")


func test_side_of_x() -> void:
	assert_eq(FieldGeometry.side_of_x(-10.0), Alliance.Side.RED, "x negativo = vermelha")
	assert_eq(FieldGeometry.side_of_x(10.0), Alliance.Side.BLUE, "x positivo = azul")


func test_circle_touches_loading_zone_partially() -> void:
	var zone := FieldGeometry.loading_zone_of(Alliance.Side.RED)
	assert_true(FieldGeometry.circle_touches_rect(Vector2(-58.0, 30.0), 5.0, zone), "toca a borda")
	assert_true(not FieldGeometry.circle_touches_rect(Vector2(0.0, 0.0), 5.0, zone), "centro do campo não toca")
