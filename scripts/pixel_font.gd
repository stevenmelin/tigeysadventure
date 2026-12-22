extends RefCounted
## All game text: Fredoka Bold (SIL Open Font License, assets/fredoka-OFL.txt) with a dark outline.

const FONT := preload("res://assets/fredoka-bold.ttf")
const SIZE := 7


static func width(text: String) -> int:
	return ceili(FONT.get_string_size(text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x)


static func draw_text(ci: CanvasItem, text: String, pos: Vector2, color := Color.WHITE, shadow := true, size := SIZE) -> void:
	var up := text.to_upper()
	var base := pos + Vector2(0, 5.2 + (size - SIZE) * 0.4)
	if shadow:
		ci.draw_string_outline(FONT, base + Vector2(0, 0.4), up, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 2, Color(0.16, 0.08, 0.14, color.a * 0.85))
	ci.draw_string(FONT, base, up, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func draw_centered(ci: CanvasItem, text: String, center_x: float, y: float, color := Color.WHITE, size := SIZE) -> void:
	var w := FONT.get_string_size(text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_text(ci, text, Vector2(center_x - w / 2.0, y), color, true, size)
