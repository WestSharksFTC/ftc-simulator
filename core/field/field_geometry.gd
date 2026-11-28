class_name FieldGeometry
extends RefCounted
## Geometria do campo BIOBUZZ em polegadas, no sistema do manual:
## origem no centro, +x para a aliança azul, +y para o lado oposto à plateia, +z para cima.
## No mundo 3D do Godot (metros, Y para cima): (x, y, z) do manual vira (x, z, -y).

const INCH := 0.0254
const FIELD_HALF := 72.0
const TILE := 24.0

## Retângulos do plano (x, y) do manual: posição = canto mínimo, tamanho = largura e altura.
const LOADING_ZONE_RED := Rect2(-72.0, 24.0, 11.0, 23.0)
const LOADING_ZONE_BLUE := Rect2(61.0, -47.0, 11.0, 23.0)
const GARDEN_RED := Rect2(-72.0, -72.0, 23.0, 2.0)
const GARDEN_BLUE := Rect2(49.0, 70.0, 23.0, 2.0)

const POLLEN_RADIUS_IN := 1.4
const NECTAR_RADIUS_IN := 1.8
const POLLEN_MASS_KG := 0.021
const NECTAR_MASS_KG := 0.041


static func inches_to_meters(inches: float) -> float:
	return inches * INCH


static func meters_to_inches(meters: float) -> float:
	return meters / INCH


## Ponto do manual (pol) para o mundo 3D (m).
static func to_world(x: float, y: float, z: float) -> Vector3:
	return Vector3(x * INCH, z * INCH, -y * INCH)


## Ponto do mundo 3D (m) para o manual (pol).
static func to_field(world: Vector3) -> Vector3:
	return Vector3(world.x / INCH, -world.z / INCH, world.y / INCH)


static func loading_zone_of(side: Alliance.Side) -> Rect2:
	return LOADING_ZONE_RED if side == Alliance.Side.RED else LOADING_ZONE_BLUE


static func garden_of(side: Alliance.Side) -> Rect2:
	return GARDEN_RED if side == Alliance.Side.RED else GARDEN_BLUE


## Vermelho joga em x < 0 e azul em x > 0 (G304.A; G402).
static func side_of_x(x: float) -> Alliance.Side:
	if x < 0.0:
		return Alliance.Side.RED
	return Alliance.Side.BLUE


## O círculo toca o retângulo? Usado para "ao menos parcialmente na zona".
static func circle_touches_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var closest := Vector2(
		clampf(center.x, rect.position.x, rect.end.x),
		clampf(center.y, rect.position.y, rect.end.y)
	)
	return center.distance_squared_to(closest) <= radius * radius
