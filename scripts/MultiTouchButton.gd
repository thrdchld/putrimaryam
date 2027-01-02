extends Control
class_name MultiTouchButton

signal pressed_now
signal released_now

var bg_color: Color = Color(0.95, 0.46, 0.0, 0.92)
var icon_texture: Texture2D
var label_text: String = ""
var is_down: bool = false

var _active_index: int = -1
var _diameter: float = 116.0
var _label_node: Label

func setup(p_icon_path: String, p_bg: Color, p_diameter: float, p_label: String = "") -> void:
	bg_color = p_bg
	_diameter = p_diameter
	label_text = p_label
	custom_minimum_size = Vector2(_diameter, _diameter)
	size = Vector2(_diameter, _diameter)
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if p_icon_path != "" and ResourceLoader.exists(p_icon_path):
		icon_texture = load(p_icon_path)
	if _label_node == null:
		_label_node = Label.new()
		_label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label_node.add_theme_font_size_override("font_size", 21)
		_label_node.add_theme_color_override("font_color", Color.WHITE)
		_label_node.add_theme_color_override("font_outline_color", Color(0.10, 0.08, 0.14, 0.92))
		_label_node.add_theme_constant_override("outline_size", 6)
		add_child(_label_node)
	_label_node.text = label_text
	_label_node.visible = (label_text != "")
	_label_node.position = Vector2(-12.0, _diameter - 6.0)
	_label_node.size = Vector2(_diameter + 24.0, 26.0)
	queue_redraw()

func set_diameter(d: float) -> void:
	_diameter = d
	custom_minimum_size = Vector2(d, d)
	size = Vector2(d, d)
	if _label_node != null:
		_label_node.position = Vector2(-12.0, _diameter - 6.0)
		_label_node.size = Vector2(_diameter + 24.0, 26.0)
	queue_redraw()

func reset_button() -> void:
	_active_index = -1
	if is_down:
		is_down = false
		released_now.emit()
		queue_redraw()

func _is_point_inside(pt: Vector2) -> bool:
	var rect := get_global_rect()
	var center := rect.get_center()
	var radius := minf(rect.size.x, rect.size.y) * 0.58
	return pt.distance_to(center) <= radius

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if is_down:
			reset_button()
		return

	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _active_index == -1 and _is_point_inside(ev.position):
				_active_index = ev.index
				is_down = true
				queue_redraw()
				pressed_now.emit()
				get_viewport().set_input_as_handled()
		else:
			if ev.index == _active_index:
				_active_index = -1
				is_down = false
				queue_redraw()
				released_now.emit()
		if ev.canceled and ev.index == _active_index:
			reset_button()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not DisplayServer.is_touchscreen_available():
			if mb.pressed and _is_point_inside(mb.position):
				is_down = true
				queue_redraw()
				pressed_now.emit()
			elif not mb.pressed and is_down:
				is_down = false
				queue_redraw()
				released_now.emit()

func _draw() -> void:
	var r := minf(size.x, size.y) * 0.48
	var c := size * 0.5
	var draw_r := r * (0.92 if is_down else 1.0)
	var col := bg_color.darkened(0.16) if is_down else bg_color

	draw_circle(c + Vector2(0.0, 5.0), draw_r, Color(0.0, 0.0, 0.0, 0.30))
	draw_circle(c, draw_r, col)
	draw_arc(c, draw_r, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.94), 4.0, true)
	draw_arc(c, draw_r - 5.0, PI * 1.15, PI * 1.85, 24, Color(1.0, 1.0, 1.0, 0.38), 3.0, true)

	if icon_texture != null:
		var ico_sz := draw_r * 1.12
		var ico_rect := Rect2(c - Vector2(ico_sz * 0.5, ico_sz * 0.5), Vector2(ico_sz, ico_sz))
		draw_texture_rect(icon_texture, ico_rect, false)
