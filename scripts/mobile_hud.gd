extends CanvasLayer

signal attack_pressed
signal jump_pressed
signal dodge_pressed
signal interact_pressed
signal restart_pressed

var interact_button: Button
var restart_button: Button

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_add_action_button(root, "ضربه", Vector2(-188, -92), "attack_pressed", Color(0.48, 0.12, 0.08))
	_add_action_button(root, "پرش", Vector2(-98, -174), "jump_pressed", Color(0.16, 0.28, 0.38))
	_add_action_button(root, "جا خالی", Vector2(-286, -178), "dodge_pressed", Color(0.28, 0.25, 0.16))
	interact_button = _add_action_button(root, "بررسی", Vector2(-188, -258), "interact_pressed", Color(0.42, 0.31, 0.12))
	interact_button.visible = false
	restart_button = _add_action_button(root, "شروع دوباره", Vector2(-188, -340), "restart_pressed", Color(0.20, 0.34, 0.22))
	restart_button.size = Vector2(118, 54)
	restart_button.offset_left = -220
	restart_button.offset_right = -102
	restart_button.offset_bottom = -286
	restart_button.visible = false
	_add_move_pad(root)

func _add_action_button(root: Control, caption: String, offset: Vector2, signal_name: String, color: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(86, 64)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 86
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 64
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color(1, 0.94, 0.82))
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(18)
	style.border_color = Color(0.78, 0.63, 0.38, 0.8)
	style.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("pressed", style)
	button.pressed.connect(func(): emit_signal(signal_name))
	root.add_child(button)
	return button

func set_interact_visible(value: bool) -> void:
	if is_instance_valid(interact_button):
		interact_button.visible = value

func set_restart_visible(value: bool) -> void:
	if is_instance_valid(restart_button):
		restart_button.visible = value

func _add_move_pad(root: Control) -> void:
	var pad := Control.new()
	pad.position = Vector2(28, -206)
	pad.anchor_top = 1.0
	pad.anchor_bottom = 1.0
	pad.size = Vector2(184, 184)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pad)
	var positions := [
		["▲", Vector2(62, 0), "move_forward"],
		["▼", Vector2(62, 116), "move_backward"],
		["◀", Vector2(0, 58), "move_left"],
		["▶", Vector2(124, 58), "move_right"]
	]
	for item in positions:
		var button := Button.new()
		button.text = item[0]
		button.position = item[1]
		button.size = Vector2(58, 58)
		button.add_theme_font_size_override("font_size", 22)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.12, 0.14, 0.15, 0.72)
		style.set_corner_radius_all(14)
		style.border_color = Color(0.72, 0.61, 0.42, 0.7)
		style.set_border_width_all(1)
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("pressed", style)
		var action: String = item[2]
		button.button_down.connect(func(): Input.action_press(action))
		button.button_up.connect(func(): Input.action_release(action))
		pad.add_child(button)
