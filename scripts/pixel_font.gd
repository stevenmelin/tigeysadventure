extends RefCounted
## Tiny 3x5 bitmap font (assets/font.png). Glyph order MUST match FONT_ORDER in tools/make_art.py.

const ORDER := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!'.-:/+? "
const TEX := preload("res://assets/font.png")
const ADV := 4


static func width(text: String) -> int:
	return maxi(text.length() * ADV - 1, 0)


static func draw_text(ci: CanvasItem, text: String, pos: Vector2, color := Color.WHITE, shadow := true) -> void:
	var up := text.to_upper()
	if shadow:
		_draw_raw(ci, up, pos + Vector2(1, 1), Color(0.094, 0.063, 0.125, color.a))
	_draw_raw(ci, up, pos, color)


static func draw_centered(ci: CanvasItem, text: String, center_x: float, y: float, color := Color.WHITE) -> void:
	draw_text(ci, text, Vector2(roundf(center_x - width(text) / 2.0), y), color)


static func _draw_raw(ci: CanvasItem, up: String, pos: Vector2, color: Color) -> void:
	for i in up.length():
		var idx := ORDER.find(up[i])
		if idx < 0:
			push_error("PixelFont: no glyph for '%s' in text '%s'" % [up[i], up])
			continue
		ci.draw_texture_rect_region(TEX, Rect2(pos + Vector2(i * ADV, 0), Vector2(3, 5)),
			Rect2(idx * ADV, 0, 3, 5), color)
