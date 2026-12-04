class_name UITheme
extends RefCounted

const FONT_MAIN: String = "res://assets/kenney/kenney-fonts/Fonts/Kenney Future Narrow.ttf"
const FONT_TITLE: String = "res://assets/kenney/kenney-fonts/Fonts/Kenney Blocks.ttf"
const FONT_PIXEL: String = "res://assets/kenney/kenney-fonts/Fonts/Kenney Pixel Square.ttf"


static func create_theme() -> Theme:
	var t := Theme.new()
	if ResourceLoader.exists(FONT_MAIN):
		var f := load(FONT_MAIN) as Font
		if f:
			t.default_font = f
	t.default_font_size = 20

	var btn_normal := _make_box(Color(0.16, 0.21, 0.34, 0.95), Color(0.35, 0.55, 0.85), 3, 8)
	var btn_hover := _make_box(Color(0.24, 0.34, 0.54, 1.0), Color(0.95, 0.82, 0.32), 3, 8)
	var btn_pressed := _make_box(Color(0.12, 0.16, 0.26, 1.0), Color(0.95, 0.82, 0.32), 3, 8)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_color("font_color", "Button", Color(0.95, 0.97, 1.0))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.92, 0.45))
	t.set_color("font_focus_color", "Button", Color(1.0, 0.92, 0.45))

	var panel_box := _make_box(Color(0.09, 0.11, 0.18, 0.94), Color(0.45, 0.62, 0.88), 3, 10)
	t.set_stylebox("panel", "PanelContainer", panel_box)
	return t


static func _make_box(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


static func wire_button_sfx(btn: Button) -> void:
	btn.pressed.connect(func() -> void: AudioManager.play_sfx("click"))
	btn.mouse_entered.connect(func() -> void: AudioManager.play_sfx("hover", 0.03))
	btn.focus_entered.connect(func() -> void: AudioManager.play_sfx("hover", 0.03))
