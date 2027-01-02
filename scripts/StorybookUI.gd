extends Control
class_name StorybookUI

signal book_finished
signal dialogue_finished

var audio: AudioManager

# Open-Book 2-Page Spread UI
var _book_root: Control
var _book_frame: PanelContainer
var _book_chapter_lbl: Label
var _book_page_lbl: Label
var _book_img: TextureRect
var _book_heading_lbl: Label
var _book_body_lbl: Label
var _book_cta_btn: Button
var _book_replay_btn: Button
var _book_open: bool = false
var _book_pages: Array = []
var _book_page_idx: int = 0

# Expressive Portrait Dialogue Box UI
var _dlg_root: Control
var _dlg_panel: PanelContainer
var _dlg_portrait: TextureRect
var _dlg_speaker_lbl: Label
var _dlg_text: RichTextLabel
var _dlg_next_lbl: Label
var _dlg_lines: Array = []
var _dlg_idx: int = 0
var _dlg_typing: bool = false
var _dlg_char_accum: float = 0.0
var _dlg_blip_cd: float = 0.0
var _dlg_open: bool = false

const SPEAKER_COLORS := {
	"Putri Maryam": Color(0.88, 0.24, 0.50),
	"Bubu": Color(0.88, 0.58, 0.06),
	"Koko si Rubah": Color(0.50, 0.22, 0.78),
	"Narator": Color(0.24, 0.42, 0.24),
}

const SPEAKER_PITCH := {
	"Putri Maryam": 1.18,
	"Bubu": 1.48,
	"Koko si Rubah": 0.92,
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_book_spread()
	_build_dialogue_box()

func _load_tex_flexible(path_or_key: String) -> Texture2D:
	if path_or_key == "":
		return null
	if path_or_key.begins_with("res://"):
		if ResourceLoader.exists(path_or_key):
			return load(path_or_key)
		return null
	var p := "res://assets/ui/%s.png" % path_or_key
	if ResourceLoader.exists(p):
		return load(p)
	return null

func _build_book_spread() -> void:
	_book_root = Control.new()
	_book_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_book_root.visible = false
	add_child(_book_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.05, 0.12, 0.80)
	_book_root.add_child(dim)

	var tap := Button.new()
	tap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	tap.pressed.connect(_on_book_tap)
	_book_root.add_child(tap)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_root.add_child(center)

	_book_frame = PanelContainer.new()
	_book_frame.custom_minimum_size = Vector2(1080.0, 590.0)
	_book_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cover_sb := StyleBoxFlat.new()
	cover_sb.bg_color = Color(0.36, 0.20, 0.12)
	cover_sb.border_color = Color(0.96, 0.78, 0.30)
	cover_sb.set_border_width_all(6)
	cover_sb.set_corner_radius_all(22)
	cover_sb.content_margin_left = 18
	cover_sb.content_margin_right = 18
	cover_sb.content_margin_top = 18
	cover_sb.content_margin_bottom = 18
	_book_frame.add_theme_stylebox_override("panel", cover_sb)
	center.add_child(_book_frame)

	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 0)
	spread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_frame.add_child(spread)

	# Left Parchment Page (Illustration)
	var left_page := PanelContainer.new()
	left_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lp_sb := StyleBoxFlat.new()
	lp_sb.bg_color = Color(0.98, 0.94, 0.84)
	lp_sb.corner_radius_top_left = 14
	lp_sb.corner_radius_bottom_left = 14
	lp_sb.border_color = Color(0.84, 0.74, 0.56)
	lp_sb.border_width_right = 3
	lp_sb.content_margin_left = 22
	lp_sb.content_margin_right = 20
	lp_sb.content_margin_top = 18
	lp_sb.content_margin_bottom = 18
	left_page.add_theme_stylebox_override("panel", lp_sb)
	spread.add_child(left_page)

	var left_v := VBoxContainer.new()
	left_v.alignment = BoxContainer.ALIGNMENT_CENTER
	left_v.add_theme_constant_override("separation", 10)
	left_page.add_child(left_v)

	_book_chapter_lbl = Label.new()
	_book_chapter_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_book_chapter_lbl.add_theme_font_size_override("font_size", 24)
	_book_chapter_lbl.add_theme_color_override("font_color", Color(0.46, 0.24, 0.14))
	left_v.add_child(_book_chapter_lbl)

	_book_img = TextureRect.new()
	_book_img.custom_minimum_size = Vector2(455.0, 320.0)
	_book_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_book_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	left_v.add_child(_book_img)

	_book_page_lbl = Label.new()
	_book_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_book_page_lbl.add_theme_font_size_override("font_size", 20)
	_book_page_lbl.add_theme_color_override("font_color", Color(0.52, 0.40, 0.28))
	left_v.add_child(_book_page_lbl)

	var spine := ColorRect.new()
	spine.custom_minimum_size = Vector2(10.0, 0.0)
	spine.color = Color(0.76, 0.65, 0.48)
	spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spread.add_child(spine)

	# Right Parchment Page (Story Text)
	var right_page := PanelContainer.new()
	right_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rp_sb := StyleBoxFlat.new()
	rp_sb.bg_color = Color(0.99, 0.96, 0.88)
	rp_sb.corner_radius_top_right = 14
	rp_sb.corner_radius_bottom_right = 14
	rp_sb.border_color = Color(0.84, 0.74, 0.56)
	rp_sb.border_width_left = 2
	rp_sb.content_margin_left = 26
	rp_sb.content_margin_right = 24
	rp_sb.content_margin_top = 24
	rp_sb.content_margin_bottom = 20
	right_page.add_theme_stylebox_override("panel", rp_sb)
	spread.add_child(right_page)

	var right_v := VBoxContainer.new()
	right_v.alignment = BoxContainer.ALIGNMENT_CENTER
	right_v.add_theme_constant_override("separation", 18)
	right_page.add_child(right_v)

	_book_heading_lbl = Label.new()
	_book_heading_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_book_heading_lbl.add_theme_font_size_override("font_size", 34)
	_book_heading_lbl.add_theme_color_override("font_color", Color(0.56, 0.16, 0.34))
	right_v.add_child(_book_heading_lbl)

	_book_body_lbl = Label.new()
	_book_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_book_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_book_body_lbl.add_theme_font_size_override("font_size", 30)
	_book_body_lbl.add_theme_constant_override("line_spacing", 8)
	_book_body_lbl.add_theme_color_override("font_color", Color(0.18, 0.13, 0.10))
	right_v.add_child(_book_body_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_row.add_theme_constant_override("separation", 12)
	right_v.add_child(btn_row)

	_book_replay_btn = _make_book_pill_btn("Suara", Color(0.18, 0.54, 0.72))
	_book_replay_btn.custom_minimum_size = Vector2(176, 62)
	_book_replay_btn.add_theme_constant_override("h_separation", 8)
	if ResourceLoader.exists("res://assets/ui/ico_sound_on.png"):
		_book_replay_btn.icon = load("res://assets/ui/ico_sound_on.png")
		_book_replay_btn.expand_icon = true
	_book_replay_btn.pressed.connect(_on_replay_narration)
	btn_row.add_child(_book_replay_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_row.add_child(spacer)

	_book_cta_btn = _make_book_pill_btn("Lanjut", Color(0.92, 0.44, 0.08))
	_book_cta_btn.custom_minimum_size = Vector2(204, 62)
	_book_cta_btn.add_theme_constant_override("h_separation", 8)
	if ResourceLoader.exists("res://assets/ui/ico_play.png"):
		_book_cta_btn.icon = load("res://assets/ui/ico_play.png")
		_book_cta_btn.expand_icon = true
	_book_cta_btn.pressed.connect(_on_book_tap)
	btn_row.add_child(_book_cta_btn)

func _make_book_pill_btn(label_text: String, bg: Color) -> Button:
	var b := Button.new()
	b.text = label_text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", Color.WHITE)
	var n := StyleBoxFlat.new()
	n.bg_color = bg
	n.set_corner_radius_all(18)
	n.content_margin_left = 18
	n.content_margin_right = 18
	n.content_margin_top = 11
	n.content_margin_bottom = 11
	var h := n.duplicate()
	h.bg_color = bg.lightened(0.12)
	var p := n.duplicate()
	p.bg_color = bg.darkened(0.12)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	return b

func _build_dialogue_box() -> void:
	_dlg_root = Control.new()
	_dlg_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dlg_root.visible = false
	add_child(_dlg_root)

	_dlg_panel = PanelContainer.new()
	_dlg_panel.anchor_left = 0.08
	_dlg_panel.anchor_right = 0.92
	_dlg_panel.anchor_top = 1.0
	_dlg_panel.anchor_bottom = 1.0
	_dlg_panel.offset_top = -224.0
	_dlg_panel.offset_bottom = -20.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.96, 0.89, 0.97)
	sb.border_color = Color(0.92, 0.66, 0.16)
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(24)
	sb.content_margin_left = 20
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	_dlg_panel.add_theme_stylebox_override("panel", sb)
	_dlg_root.add_child(_dlg_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	_dlg_panel.add_child(hbox)

	_dlg_portrait = TextureRect.new()
	_dlg_portrait.custom_minimum_size = Vector2(156.0, 156.0)
	_dlg_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hbox.add_child(_dlg_portrait)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	hbox.add_child(col)

	_dlg_speaker_lbl = Label.new()
	_dlg_speaker_lbl.add_theme_font_size_override("font_size", 28)
	_dlg_speaker_lbl.add_theme_color_override("font_color", Color(0.84, 0.24, 0.48))
	col.add_child(_dlg_speaker_lbl)

	_dlg_text = RichTextLabel.new()
	_dlg_text.bbcode_enabled = true
	_dlg_text.fit_content = false
	_dlg_text.scroll_active = false
	_dlg_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_text.add_theme_font_size_override("normal_font_size", 29)
	_dlg_text.add_theme_color_override("default_color", Color(0.18, 0.14, 0.12))
	col.add_child(_dlg_text)

	_dlg_next_lbl = Label.new()
	_dlg_next_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dlg_next_lbl.text = "Ketuk layar untuk lanjut"
	_dlg_next_lbl.add_theme_font_size_override("font_size", 20)
	_dlg_next_lbl.add_theme_color_override("font_color", Color(0.62, 0.36, 0.12))
	col.add_child(_dlg_next_lbl)

	var tap := Button.new()
	tap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	tap.pressed.connect(_on_dialogue_tap)
	_dlg_root.add_child(tap)

func show_book_pages(chapter_tag: String, pages: Array) -> void:
	if pages.is_empty():
		book_finished.emit()
		return
	_book_chapter_lbl.text = chapter_tag
	_book_pages = pages
	_book_page_idx = 0
	_book_root.visible = true
	_book_open = true
	_render_book_page()

func _render_book_page() -> void:
	var pg: Dictionary = _book_pages[_book_page_idx]
	_book_heading_lbl.text = str(pg.get("heading", ""))
	_book_body_lbl.text = str(pg.get("body", ""))
	_book_page_lbl.text = "Halaman %d dari %d" % [_book_page_idx + 1, _book_pages.size()]
	var is_last := (_book_page_idx == _book_pages.size() - 1)
	_book_cta_btn.text = "Ayo Main!" if is_last else "Lanjut"
	var nar_path: String = str(pg.get("narration", ""))
	_book_replay_btn.visible = (nar_path != "")
	_play_current_book_narration()
	var tex := _load_tex_flexible(str(pg.get("art", "")))
	if tex != null:
		_book_img.texture = tex
	_book_frame.pivot_offset = _book_frame.custom_minimum_size * 0.5
	_book_frame.scale = Vector2(0.92, 0.96)
	var tw := create_tween()
	tw.tween_property(_book_frame, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_book_tap() -> void:
	if not _book_open:
		return
	if audio != null:
		audio.play("click")
	_book_page_idx += 1
	if _book_page_idx >= _book_pages.size():
		_book_open = false
		_book_root.visible = false
		if audio != null:
			audio.stop_narration()
		book_finished.emit()
	else:
		_render_book_page()

func start_dialogue(lines: Array, instant_for_capture: bool = false) -> void:
	if lines.is_empty():
		dialogue_finished.emit()
		return
	_dlg_lines = lines
	_dlg_idx = 0
	_dlg_open = true
	_dlg_root.visible = true
	_show_current_line(instant_for_capture)

func _show_current_line(instant: bool = false) -> void:
	var line: Dictionary = _dlg_lines[_dlg_idx]
	var speaker: String = str(line.get("speaker", "Putri Maryam"))
	var portrait: String = str(line.get("portrait", "port_maryam_happy"))
	var txt: String = str(line.get("text", ""))

	_dlg_speaker_lbl.text = speaker
	_dlg_speaker_lbl.add_theme_color_override("font_color", SPEAKER_COLORS.get(speaker, Color(0.24, 0.24, 0.56)))
	var tex := _load_tex_flexible(portrait)
	if tex != null:
		_dlg_portrait.texture = tex

	_dlg_text.text = txt
	if instant:
		_dlg_text.visible_characters = -1
		_dlg_typing = false
	else:
		_dlg_text.visible_characters = 0
		_dlg_char_accum = 0.0
		_dlg_typing = true

func _process(delta: float) -> void:
	if not _dlg_open or not _dlg_typing:
		return
	_dlg_blip_cd = maxf(0.0, _dlg_blip_cd - delta)
	_dlg_char_accum += delta * 26.0
	var total := _dlg_text.get_parsed_text().length()
	var target := mini(total, int(_dlg_char_accum))
	if target > _dlg_text.visible_characters:
		_dlg_text.visible_characters = target
		if _dlg_blip_cd <= 0.0 and audio != null:
			var speaker := _dlg_speaker_lbl.text
			var pitch: float = float(SPEAKER_PITCH.get(speaker, 1.0))
			audio.play("click", -14.0, pitch)
			_dlg_blip_cd = 0.065
	if _dlg_text.visible_characters >= total:
		_dlg_text.visible_characters = -1
		_dlg_typing = false

func _on_dialogue_tap() -> void:
	if not _dlg_open:
		return
	if _dlg_typing:
		_dlg_text.visible_characters = -1
		_dlg_typing = false
		return
	if audio != null:
		audio.play("click", -6.0)
	_dlg_idx += 1
	if _dlg_idx >= _dlg_lines.size():
		_dlg_open = false
		_dlg_root.visible = false
		dialogue_finished.emit()
	else:
		_show_current_line(false)

func is_busy() -> bool:
	return _book_open or _dlg_open

func _play_current_book_narration() -> void:
	if audio == null or _book_pages.is_empty():
		return
	if _book_page_idx < 0 or _book_page_idx >= _book_pages.size():
		return
	var pg: Dictionary = _book_pages[_book_page_idx]
	var nar_path: String = str(pg.get("narration", ""))
	if nar_path != "":
		audio.play_narration(nar_path)
	else:
		audio.stop_narration()

func _on_replay_narration() -> void:
	if not _book_open:
		return
	_play_current_book_narration()

func advance_active() -> void:
	if _book_open:
		_on_book_tap()
	elif _dlg_open:
		_on_dialogue_tap()

func replay_active_narration() -> void:
	if _book_open:
		_on_replay_narration()
