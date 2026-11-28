class_name InputMapSetup
extends RefCounted
## Registra as ações no InputMap por código (sem editar o project.godot à mão).
## Teclado fixo por jogador; controle ligado por `assign_gamepad`, que pode ser chamado de novo
## a qualquer momento (ex.: ao conectar ou trocar de controle).

const DEADZONE := 0.12
const PLAYER_COUNT := 2


static func register_defaults() -> void:
	register_global_actions()
	for player in range(1, PLAYER_COUNT + 1):
		register_player_actions(player)
		bind_keyboard(player)
	assign_gamepad(1, 0)
	assign_gamepad(2, 1)


static func register_global_actions() -> void:
	for action in InputActions.GLOBAL_ACTIONS:
		ensure_action(action)
	add_key(InputActions.START, KEY_ENTER)
	add_key(InputActions.PAUSE, KEY_P)
	add_key(InputActions.RESTART, KEY_R)
	add_key(InputActions.CYCLE_CAMERA, KEY_C)
	add_key(InputActions.TOGGLE_RELATIVE_DRIVE, KEY_V)


static func register_player_actions(player: int) -> void:
	for action in InputActions.PLAYER_ACTIONS:
		ensure_action(InputActions.name_for(player, action))


static func ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, DEADZONE)


# ---------- teclado ----------

static func bind_keyboard(player: int) -> void:
	var layout := keyboard_layout(player)
	for action in layout:
		for keycode in layout[action]:
			add_key(InputActions.name_for(player, action), keycode)


static func keyboard_layout(player: int) -> Dictionary:
	if player == 1:
		return {
			InputActions.MOVE_FORWARD: [KEY_W],
			InputActions.MOVE_BACK: [KEY_S],
			InputActions.MOVE_LEFT: [KEY_A],
			InputActions.MOVE_RIGHT: [KEY_D],
			InputActions.TURN_LEFT: [KEY_Q],
			InputActions.TURN_RIGHT: [KEY_E],
			InputActions.INTAKE: [KEY_SPACE],
			InputActions.LAUNCH: [KEY_F],
			InputActions.PLACE: [KEY_G],
			InputActions.NECTAR: [KEY_N],
			InputActions.SPEED_UP: [KEY_UP],
			InputActions.SPEED_DOWN: [KEY_DOWN],
			InputActions.PITCH_UP: [KEY_RIGHT],
			InputActions.PITCH_DOWN: [KEY_LEFT],
		}
	return {
		InputActions.MOVE_FORWARD: [KEY_I],
		InputActions.MOVE_BACK: [KEY_K],
		InputActions.TURN_LEFT: [KEY_J],
		InputActions.TURN_RIGHT: [KEY_L],
		InputActions.INTAKE: [KEY_H],
		InputActions.LAUNCH: [KEY_Y],
		InputActions.PLACE: [KEY_U],
	}


static func add_key(action: StringName, keycode: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode as Key
	InputMap.action_add_event(action, event)


# ---------- controle ----------

## Liga (ou religa) o controle `device` ao jogador. Remove antes os eventos de controle antigos.
static func assign_gamepad(player: int, device: int) -> void:
	clear_gamepad(player)
	bind_gamepad_sticks(player, device)
	bind_gamepad_buttons(player, device)


static func clear_gamepad(player: int) -> void:
	for action in InputActions.PLAYER_ACTIONS:
		var action_name := InputActions.name_for(player, action)
		for event in InputMap.action_get_events(action_name):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action_name, event)


static func bind_gamepad_sticks(player: int, device: int) -> void:
	add_axis(player, InputActions.MOVE_LEFT, device, JOY_AXIS_LEFT_X, -1.0)
	add_axis(player, InputActions.MOVE_RIGHT, device, JOY_AXIS_LEFT_X, 1.0)
	add_axis(player, InputActions.MOVE_FORWARD, device, JOY_AXIS_LEFT_Y, -1.0)
	add_axis(player, InputActions.MOVE_BACK, device, JOY_AXIS_LEFT_Y, 1.0)
	add_axis(player, InputActions.TURN_LEFT, device, JOY_AXIS_RIGHT_X, -1.0)
	add_axis(player, InputActions.TURN_RIGHT, device, JOY_AXIS_RIGHT_X, 1.0)
	add_axis(player, InputActions.INTAKE, device, JOY_AXIS_TRIGGER_LEFT, 1.0)
	add_axis(player, InputActions.LAUNCH, device, JOY_AXIS_TRIGGER_RIGHT, 1.0)


static func bind_gamepad_buttons(player: int, device: int) -> void:
	add_button(player, InputActions.INTAKE, device, JOY_BUTTON_LEFT_SHOULDER)
	add_button(player, InputActions.PLACE, device, JOY_BUTTON_RIGHT_SHOULDER)
	add_button(player, InputActions.NECTAR, device, JOY_BUTTON_Y)
	add_button(player, InputActions.SPEED_UP, device, JOY_BUTTON_DPAD_UP)
	add_button(player, InputActions.SPEED_DOWN, device, JOY_BUTTON_DPAD_DOWN)
	add_button(player, InputActions.PITCH_UP, device, JOY_BUTTON_DPAD_RIGHT)
	add_button(player, InputActions.PITCH_DOWN, device, JOY_BUTTON_DPAD_LEFT)


static func add_axis(player: int, action: StringName, device: int, axis: int, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis as JoyAxis
	event.axis_value = value
	InputMap.action_add_event(InputActions.name_for(player, action), event)


static func add_button(player: int, action: StringName, device: int, button: int) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button as JoyButton
	InputMap.action_add_event(InputActions.name_for(player, action), event)
