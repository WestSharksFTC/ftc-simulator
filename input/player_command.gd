class_name PlayerCommand
extends RefCounted
## O que um jogador pede neste passo da física. Os botões "pressed" valem só por um passo.
## O objeto é reaproveitado a cada passo (sem alocar memória em loop).

## Direita positiva.
var move_x: float = 0.0
## Frente positiva.
var move_y: float = 0.0
## Anti-horário positivo (como o heading do manual).
var turn: float = 0.0
var intake_held: bool = false
var launch_pressed: bool = false
var place_pressed: bool = false
var nectar_pressed: bool = false
## Ajuste contínuo do lançador (-1 a 1).
var speed_delta: float = 0.0
var pitch_delta: float = 0.0


func clear() -> void:
	move_x = 0.0
	move_y = 0.0
	turn = 0.0
	intake_held = false
	launch_pressed = false
	place_pressed = false
	nectar_pressed = false
	speed_delta = 0.0
	pitch_delta = 0.0
