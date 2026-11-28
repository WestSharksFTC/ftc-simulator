class_name FlowerResult
extends RefCounted
## Resultado de uma FLOWER: quem é a dona, de quem é o bônus de baixo e quantos elementos há.

## Dona = aliança do NECTAR mais alto da pilha (FlowerElement.NO_ALLIANCE se não há NECTAR).
var owner_side: int = FlowerElement.NO_ALLIANCE
## Aliança do NECTAR mais baixo da pilha.
var bottom_nectar_side: int = FlowerElement.NO_ALLIANCE
var elements: int = 0
