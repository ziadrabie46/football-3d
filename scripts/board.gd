extends Control
# رسمة الملعب: الـ11 في أماكنهم، والدوسة على أي لاعب بتختاره
const D = preload("res://scripts/data.gd")
signal picked(slot: int)
var M
var slots: Array = []
var men: Array = [] # {n, num, sub} لكل مكان
var kit := {}
var gk := {}
var sel := -1
func spot(i: int) -> Vector2: # الهجوم لفوق
	var s = slots[i]
	return Vector2(size.x * (.5 + float(s[2]) * .48), size.y * (.9 - (float(s[1]) + .97) / 1.36 * .81))
func _ready() -> void: resized.connect(queue_redraw)
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var b := -1
	var bd := size.y * .16
	for i in slots.size():
		var d: float = spot(i).distance_to(e.position - Vector2(0, size.y * .02))
		if d < bd:
			bd = d
			b = i
	if b >= 0:
		accept_event()
		picked.emit(b)
func _draw() -> void:
	var w := size.x
	var h := size.y
	for i in 8: draw_rect(Rect2(0, h * i / 8.0, w, h / 8.0 + 1), Color("#1d6b3a") if i % 2 else Color("#1a6135"))
	var ln := Color(1, 1, 1, .34)
	draw_rect(Rect2(6, 6, w - 12, h - 12), ln, false, 2.0)
	draw_line(Vector2(6, h * .5), Vector2(w - 6, h * .5), ln, 2.0)
	draw_arc(Vector2(w * .5, h * .5), h * .1, 0, TAU, 40, ln, 2.0)
	for s in [0, 1]:
		draw_rect(Rect2(w * .24, 6 if s == 0 else h * .86 - 6, w * .52, h * .14), ln, false, 2.0)
	var r := clampf(h * .042, 16, 30)
	for i in slots.size():
		if i >= men.size() or men[i] == null: continue
		var p := spot(i)
		var k: Dictionary = gk if slots[i][0] == "GK" else kit
		if i == sel: draw_circle(p, r + 8, Color("#ffd21f"))
		draw_circle(p + Vector2(0, 3), r + 1, Color(0, 0, 0, .35))
		draw_circle(p, r + 2, Color(k.c2))
		draw_circle(p, r, Color(k.c1))
		var c := Color(k.c1)
		var fs := int(r * 1.05)
		var t: String = men[i].num
		draw_string(M.bold, p + Vector2(-r, fs * .36), t, HORIZONTAL_ALIGNMENT_CENTER, r * 2, fs, Color("#10161a") if c.get_luminance() > .5 else Color.WHITE)
		var n: String = men[i].n
		var f2 := 21
		var tw: float = M.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, f2).x
		while tw > w * .23 and f2 > 14:
			f2 -= 1
			tw = M.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, f2).x
		draw_rect(Rect2(p.x - tw * .5 - 6, p.y + r + 4, tw + 12, f2 + 7), Color("#ffd21f") if i == sel else Color(0, .05, .03, .72))
		draw_string(M.bold, Vector2(p.x - tw * .5, p.y + r + 5 + f2 * .88), n, HORIZONTAL_ALIGNMENT_LEFT, -1, f2, Color("#10161a") if i == sel else Color.WHITE)
		if men[i].get("sub", "") != "":
			draw_circle(p + Vector2(r, -r), 11, Color("#37c56b"))
			draw_string(M.bold, p + Vector2(r - 11, -r + 7), "⇄" if M.bold.has_char(0x21c4) else "↑", HORIZONTAL_ALIGNMENT_CENTER, 22, 18, Color.WHITE)
