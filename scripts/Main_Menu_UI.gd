extends CanvasLayer

const BACKGROUND_TEXTURE = preload("res://assets/Screenshot 2026-05-16 at 4.41.02 PM.png")

@export var min_board_size: int = 2
@export var max_board_size: int = 10
@export var board_size: int = 5

@onready var board = get_parent()

var menu_root: Control
var hud_window: PanelContainer
var hud_body: VBoxContainer
var size_value: Label
var dragging_hud: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	layer = 100
	build_menu()
	build_hud()
	show_menu()

func _unhandled_input(event: InputEvent) -> void:
	if menu_root != null and menu_root.visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_LEFT:
			change_board_size(-1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT:
			change_board_size(1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			start_game()
			get_viewport().set_input_as_handled()

func build_menu() -> void:
	menu_root = Control.new()
	menu_root.name = "MainMenu"
	menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(menu_root)

	var background := TextureRect.new()
	background.name = "Background"
	background.texture = BACKGROUND_TEXTURE
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_root.add_child(background)

	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.04, 0.05, 0.06, 0.54)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 32)
	center.add_theme_constant_override("margin_right", 32)
	center.add_theme_constant_override("margin_top", 32)
	center.add_theme_constant_override("margin_bottom", 32)
	menu_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 330)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 18)
	margin.add_child(stack)

	var title := Label.new()
	title.text = "Start Screen"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	stack.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Choose board size"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	stack.add_child(subtitle)

	var size_row := HBoxContainer.new()
	size_row.alignment = BoxContainer.ALIGNMENT_CENTER
	size_row.add_theme_constant_override("separation", 18)
	stack.add_child(size_row)

	var left_button := Button.new()
	left_button.text = "<"
	left_button.custom_minimum_size = Vector2(56, 48)
	left_button.pressed.connect(change_board_size.bind(-1))
	size_row.add_child(left_button)

	size_value = Label.new()
	size_value.custom_minimum_size = Vector2(90, 48)
	size_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	size_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	size_value.add_theme_font_size_override("font_size", 42)
	size_row.add_child(size_value)

	var right_button := Button.new()
	right_button.text = ">"
	right_button.custom_minimum_size = Vector2(56, 48)
	right_button.pressed.connect(change_board_size.bind(1))
	size_row.add_child(right_button)

	var start_button := Button.new()
	start_button.text = "Start"
	start_button.custom_minimum_size = Vector2(180, 56)
	start_button.pressed.connect(start_game)
	stack.add_child(start_button)

	update_size_value()

func build_hud() -> void:
	hud_window = PanelContainer.new()
	hud_window.name = "GameWindow"
	hud_window.visible = false
	hud_window.position = Vector2(24, 24)
	hud_window.custom_minimum_size = Vector2(330, 0)
	add_child(hud_window)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 12)
	hud_window.add_child(margin)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	margin.add_child(stack)

	var title_bar := HBoxContainer.new()
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	title_bar.gui_input.connect(_on_hud_title_gui_input)
	stack.add_child(title_bar)

	var title := Label.new()
	title.text = "Game"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title_bar.add_child(title)

	var minimize_button := Button.new()
	minimize_button.text = "-"
	minimize_button.custom_minimum_size = Vector2(34, 30)
	minimize_button.pressed.connect(toggle_hud_minimized)
	title_bar.add_child(minimize_button)

	hud_body = VBoxContainer.new()
	hud_body.add_theme_constant_override("separation", 6)
	stack.add_child(hud_body)

	var context := Label.new()
	context.text = "Place white and black stones on open tiles. Press E to change sides. Click a tile to place the current side's stone."
	context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	context.add_theme_font_size_override("font_size", 16)
	hud_body.add_child(context)

	var controls := Label.new()
	controls.text = "Controls\nLeft click: place stone\nE: next side\nArrow keys: board size on start screen"
	controls.add_theme_font_size_override("font_size", 15)
	hud_body.add_child(controls)

	var main_menu_button := Button.new()
	main_menu_button.text = "Main Menu"
	main_menu_button.custom_minimum_size = Vector2(150, 42)
	main_menu_button.pressed.connect(quit_to_main_menu)
	hud_body.add_child(main_menu_button)

func show_menu() -> void:
	menu_root.visible = true
	hud_window.visible = false

func start_game() -> void:
	menu_root.visible = false
	board.start_game(board_size)
	hud_window.visible = true
	hud_window.position = Vector2(24, 24)
	hud_body.visible = true

func quit_to_main_menu() -> void:
	board.quit_to_main_menu()
	show_menu()

func change_board_size(delta: int) -> void:
	board_size = clampi(board_size + delta, min_board_size, max_board_size)
	update_size_value()

func update_size_value() -> void:
	if size_value != null:
		size_value.text = str(board_size)

func toggle_hud_minimized() -> void:
	hud_body.visible = not hud_body.visible
	if not hud_body.visible:
		hud_window.position = Vector2(8, 8)

func _on_hud_title_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging_hud = event.pressed
		drag_offset = hud_window.get_global_mouse_position() - hud_window.position
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragging_hud:
		hud_window.position = keep_hud_on_screen(hud_window.get_global_mouse_position() - drag_offset)
		get_viewport().set_input_as_handled()

func keep_hud_on_screen(position: Vector2) -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	var window_size := hud_window.size
	return Vector2(
		clamp(position.x, 0.0, max(0.0, viewport_size.x - window_size.x)),
		clamp(position.y, 0.0, max(0.0, viewport_size.y - window_size.y))
	)
