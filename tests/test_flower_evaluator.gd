extends TestCase

const POLLEN := FlowerElement.Kind.POLLEN
const RED := FlowerElement.Kind.RED_NECTAR
const BLUE := FlowerElement.Kind.BLUE_NECTAR


func test_empty_flower_has_no_owner() -> void:
	var result := FlowerEvaluator.evaluate([])
	assert_eq(result.owner_side, FlowerElement.NO_ALLIANCE, "sem dona")
	assert_eq(result.elements, 0, "sem elementos")


func test_only_pollen_has_no_owner() -> void:
	var result := FlowerEvaluator.evaluate([POLLEN, POLLEN])
	assert_eq(result.owner_side, FlowerElement.NO_ALLIANCE, "POLLEN não dá dona")
	assert_eq(result.elements, 2, "POLLEN conta como elemento")


func test_top_nectar_owns_and_bottom_nectar_gets_bonus() -> void:
	var result := FlowerEvaluator.evaluate([POLLEN, BLUE, POLLEN, RED])
	assert_eq(result.owner_side, Alliance.Side.RED, "NECTAR mais alto é vermelho")
	assert_eq(result.bottom_nectar_side, Alliance.Side.BLUE, "NECTAR mais baixo é azul")
	assert_eq(result.elements, 4, "4 elementos")
