class_name UIStyle
extends RefCounted

## Reusable StyleBoxFlat helpers to avoid repeating StyleBox boilerplate across UI scripts.

static func flat(
	bg_color: Color,
	border_color: Color = Color.TRANSPARENT,
	radius: int = 6,
	border_width: int = 0,
	pad_x: int = -1,
	pad_y: int = -1
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	if radius > 0:
		sb.set_corner_radius_all(radius)
	if border_width > 0:
		sb.border_color = border_color
		sb.set_border_width_all(border_width)
	if pad_x >= 0:
		sb.content_margin_left = pad_x
		sb.content_margin_right = pad_x
	if pad_y >= 0:
		sb.content_margin_top = pad_y
		sb.content_margin_bottom = pad_y
	return sb

static func apply_button(
	btn: Button,
	bg_color: Color,
	border_color: Color = Color.TRANSPARENT,
	radius: int = 6,
	border_width: int = 1,
	pad_x: int = -1,
	pad_y: int = -1
) -> StyleBoxFlat:
	var normal_sb := flat(bg_color, border_color, radius, border_width, pad_x, pad_y)
	var hover_sb := flat(bg_color.lightened(0.10), border_color.lightened(0.12), radius, border_width, pad_x, pad_y)
	var pressed_sb := flat(bg_color.darkened(0.12), border_color, radius, border_width, pad_x, pad_y)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	return normal_sb
