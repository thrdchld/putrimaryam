extends Control
class_name VirtualJoystick

signal touch_used

var output: Vector2 = Vector2.ZERO
var deadzone: float = 0.12
var size_scale: float = 1.0
var is_active: bool = false

var _touch_index: int = -1
var _base_pos: Vector2 = Vector2.ZERO
var _tip_pos: Vector2 = Vector2.ZERO
var _rest_pos: Vector2 = Vector2(150.0, 560.0)
var _radius: float = 78.0
var _knob_radius: float = 34.0
var _pulse: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_recalc_metrics()

func _process(delta: float) -> void:
	_pulse += delta * 2.4
	if not is_active:
		_recalc_metrics()
		_base_pos = _base_pos.lerp(_rest_pos, minf(1.0, delta * 14.0))
		_tip_pos = _tip_pos.lerp(_base_pos, minf(1.0, delta * 18.0))
	queue_redraw()

func set_size_scale(s: float) -> void:
	size_scale = clampf(s, 0.8, 1.35)
	_recalc_metrics()

func _recalc_metrics() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return
	var dpi := DisplayServer.screen_get_dpi()
	var base_r: float = clampf(vp.y * 0.115, 62.0, 108.0)
	if dpi >= 120 and dpi <= 640 and OS.has_feature("mobile"):
		# ~11 mm physical radius converted to viewport coordinates
		var screen_size := Vector2(DisplayServer.screen_get_size())
		if screen_size.y > 0.0:
			var px_to_vp := vp.y / screen_size.y
			var phys_r := (dpi * 0.43) * px_to_vp
			base_r = clampf(phys_r, 64.0, 118.0)
	_radius = base_r * size_scale
	_knob_radius = _radius * 0.44
	var margin_x := clampf(vp.x * 0.045, 36.0, 84.0)
	var margin_y := clampf(vp.y * 0.075, 42.0, 88.0)
	_rest_pos = Vector2(margin_x + _radius, vp.y - margin_y - _radius)
	if _base_pos == Vector2.ZERO:
		_base_pos = _rest_pos
		_tip_pos = _rest_pos

func reset_stick() -> void:
	_touch_index = -1
	is_active = false
	output = Vector2.ZERO
	_tip_pos = _base_pos
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not visible:
		if is_active:
			reset_stick()
		return

	var vp := get_viewport_rect().size
	var left_zone_max_x := vp.x * 0.48
	var top_zone_min_y := vp.y * 0.18

	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _touch_index == -1 and ev.position.x <= left_zone_max_x and ev.position.y >= top_zone_min_y:
				_touch_index = ev.index
				is_active = true
				_base_pos = Vector2(
					clampf(ev.position.x, _radius + 18.0, left_zone_max_x - 12.0),
					clampf(ev.position.y, top_zone_min_y + _radius * 0.6, vp.y - _radius - 18.0)
				)
				_tip_pos = ev.position
				_update_output()
				touch_used.emit()
		else:
			if ev.index == _touch_index:
				reset_stick()
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _touch_index and is_active:
			var delta_vec := ev.position - _base_pos
			var dist := delta_vec.length()
			if dist > _radius * 1.15:
				# Dynamic floating follow so thumb never feels stuck
				var pull := delta_vec.normalized() * (dist - _radius)
				_base_pos += pull * 0.55
				_base_pos.x = clampf(_base_pos.x, _radius + 16.0, left_zone_max_x)
				_base_pos.y = clampf(_base_pos.y, top_zone_min_y + _radius * 0.5, vp.y - _radius - 16.0)
			_tip_pos = ev.position
			_update_output()

func _update_output() -> void:
	var vec := _tip_pos - _base_pos
	var dist := vec.length()
	if dist > _radius:
		vec = vec.normalized() * _radius
		_tip_pos = _base_pos + vec
		dist = _radius
	var norm_mag := dist / maxf(_radius, 1.0)
	if norm_mag <= deadzone:
		output = Vector2.ZERO
	else:
		var remapped := (norm_mag - deadzone) / (1.0 - deadzone)
		output = vec.normalized() * clampf(remapped, 0.0, 1.0)

func _draw() -> void:
	if not visible:
		return
	var base_alpha := 0.52 if is_active else (0.30 + 0.05 * sin(_pulse))
	var ring_col := Color(1.0, 0.96, 0.85, base_alpha)
	var fill_col := Color(0.08, 0.14, 0.28, 0.34 if is_active else 0.22)
	var knob_col := Color(1.0, 0.84, 0.32, 0.92 if is_active else 0.72)
	var knob_border := Color(1.0, 1.0, 1.0, 0.95 if is_active else 0.70)

	# Outer soft base
	draw_circle(_base_pos, _radius, fill_col)
	draw_arc(_base_pos, _radius, 0.0, TAU, 48, ring_col, 3.5, true)
	draw_arc(_base_pos, _radius * 0.58, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, base_alpha * 0.35), 1.5, true)

	# Subtle 4-way directional dots inside base
	for i in range(4):
		var a := float(i) * PI * 0.5
		var p := _base_pos + Vector2(cos(a), sin(a)) * (_radius * 0.78)
		draw_circle(p, 3.5, Color(1.0, 0.96, 0.85, base_alpha * 0.8))

	# Thumbstick knob with soft drop shadow
	draw_circle(_tip_pos + Vector2(0.0, 4.0), _knob_radius, Color(0.0, 0.0, 0.0, 0.24))
	draw_circle(_tip_pos, _knob_radius, knob_col)
	draw_arc(_tip_pos, _knob_radius, 0.0, TAU, 36, knob_border, 3.0, true)
	draw_circle(_tip_pos - Vector2(_knob_radius * 0.25, _knob_radius * 0.25), _knob_radius * 0.28, Color(1.0, 1.0, 1.0, 0.45))
