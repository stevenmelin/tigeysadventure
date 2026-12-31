extends RefCounted
## Fluffy stuffed-animal lettering, like the title: names of the save files and the keyboard that types them.
## Sheet and widths come from models/woolly/letters.py.

const Woolly := preload("res://scripts/woolly.gd")
const CHARS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!-.'&?"
const COLS := 7
const CELL := 144.0
const WIDTHS := {"A": 0.64, "B": 0.52, "C": 0.56, "D": 0.57, "E": 0.52, "F": 0.52, "G": 0.59, "H": 0.55, "I": 0.22, "J": 0.46, "K": 0.50, "L": 0.48, "M": 0.68, "N": 0.57, "O": 0.63, "P": 0.51, "Q": 0.68, "R": 0.52, "S": 0.49, "T": 0.57, "U": 0.57, "V": 0.62, "W": 0.81, "X": 0.62, "Y": 0.58, "Z": 0.53, "0": 0.51, "1": 0.35, "2": 0.51, "3": 0.51, "4": 0.49, "5": 0.46, "6": 0.47, "7": 0.49, "8": 0.53, "9": 0.47, "!": 0.23, "-": 0.38, ".": 0.23, "'": 0.21, "&": 0.61, "?": 0.44}
const SPACE := 0.34
const GAP := 0.02
const CAP := 0.70       # height of a capital, same unit as the widths
const RAINBOW := [Color(1.0, 0.40, 0.36), Color(1.0, 0.72, 0.24), Color(1.0, 0.92, 0.38), Color(0.50, 0.86, 0.42), Color(0.42, 0.76, 1.0), Color(0.82, 0.58, 1.0), Color(1.0, 0.56, 0.76)]


static func width(text: String) -> float:
	var w := 0.0
	for c in text:
		w += SPACE if c == " " else float(WIDTHS.get(c, 0.0)) + GAP
	return w


static func glyph(ci: CanvasItem, c: String, mid: Vector2, cap: float, col: Color, turn := 0.0) -> void:
	var i := CHARS.find(c)
	if i < 0:
		return
	var s := cap / CAP      # one unit = CELL px of the sheet
	var src := Rect2((i % COLS) * CELL, (i / COLS) * CELL, CELL, CELL)
	var t := Woolly.tex("ui_letters")
	ci.draw_set_transform(mid, turn, Vector2.ONE)
	for d in [Vector2(-0.07, 0), Vector2(0.07, 0), Vector2(0, -0.06), Vector2(0, 0.10)]:      # soft dark edge: readable on every felt
		ci.draw_texture_rect_region(t, Rect2(Vector2(-s, -s) / 2.0 + d * cap, Vector2(s, s)), src, Color(0.16, 0.07, 0.18, 0.55 * col.a))
	ci.draw_texture_rect_region(t, Rect2(Vector2(-s, -s) / 2.0, Vector2(s, s)), src, col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Rainbow name, as big as fits. align: 0 = pos is the left end, 0.5 = the middle. Returns the x where it ends.
static func draw(ci: CanvasItem, text: String, pos: Vector2, cap: float, max_w: float, align := 0.5, wobble := 0.0) -> float:
	var w := width(text)
	if w > 0.0:
		cap = minf(cap, max_w / w * CAP)
	var s := cap / CAP
	var x := pos.x - w * s * align
	var n := 0
	for c in text:
		if c == " ":
			x += SPACE * s
			continue
		var g: float = float(WIDTHS.get(c, 0.0)) * s
		glyph(ci, c, Vector2(x + g / 2.0, pos.y + sin(wobble + n * 0.9) * cap * 0.06 * signf(wobble)), cap, RAINBOW[n % RAINBOW.size()], (0.05 if n % 2 == 0 else -0.05))
		x += g + GAP * s
		n += 1
	return x
