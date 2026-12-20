extends Button
# كارت لاعب: وشه من مجسم اللعبة، قوته، مركزه وناديه
const Ui = preload("res://scripts/ui.gd")
const D = preload("res://scripts/data.gd")
var M
var p: Dictionary
var o := 0
var t := 0
var up := 0
var cr: Texture2D
var tex: Texture2D
var on := false
var tag := ""
var down := false # مقلوب قبل ما يتفتح
func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	for k in ["normal", "hover", "pressed", "disabled", "focus"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
func _draw() -> void:
	var T: Array = M.eco.TIER[t]
	var c := Color(T[1])
	var w := size.x
	var h := size.y - 5
	draw_style_box(Ui.box(Color(0, 0, 0, .3), 14), Rect2(0, 6, w, h))
	if down:
		draw_style_box(Ui.box(Ui.INK, 14, 4, c), Rect2(0, 0, w, h))
		Ui.icon(self, "ball", Vector2(w * .5, h * .5), w * .22, c)
		return
	draw_style_box(Ui.box(c.darkened(.12), 14, 4 if on else 0, Color.WHITE), Rect2(0, 0, w, h))
	draw_colored_polygon(PackedVector2Array([Vector2(w * .3, 0), Vector2(w - 12, 0), Vector2(w, 12), Vector2(w, h * .55), Vector2(0, h * .62), Vector2(0, h * .34)]), Color(c.lightened(.35), .75))
	if tex: draw_texture_rect(tex, Rect2(w * .16, h * .64 - w * .84, w * .84, w * .84), false)
	var f: Font = M.bold
	var dk := Color("#1b1305") if t != 3 else Color.WHITE
	draw_string(f, Vector2(8, h * .2), str(o), HORIZONTAL_ALIGNMENT_LEFT, -1, int(w * .25), dk)
	draw_string(f, Vector2(8, h * .2 + w * .15), D.POSN[p.pos], HORIZONTAL_ALIGNMENT_LEFT, -1, int(w * .115), dk)
	if cr: draw_texture_rect(cr, Rect2(8, h * .2 + w * .2, w * .22, w * .22), false)
	var b := Ui.box(Ui.CARD, 12)
	b.corner_radius_top_left = 0
	b.corner_radius_top_right = 0
	var y := h * .64
	draw_style_box(b, Rect2(4 if on else 0, y, w - (8 if on else 0), h - y - (4 if on else 0)))
	var s: String = M.nm(p)
	var z := int(w * .145)
	while z > 11 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w - 12: z -= 1
	draw_string(f, Vector2(4, y + h * .155), s, HORIZONTAL_ALIGNMENT_CENTER, w - 8, z, Ui.INK)
	var tr := D.trs(p)
	var g := tag if tag != "" else ("%s%s" % ["★ " + tr if tr != "" else T[0], "  +%d" % up if up else ""])
	var z2 := int(w * .1)
	while z2 > 9 and f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, z2).x > w - 10: z2 -= 1
	draw_string(f, Vector2(4, y + h * .285), g, HORIZONTAL_ALIGNMENT_CENTER, w - 8, z2, Ui.MUTE)
func flip() -> void: # يتقلب ويبان
	pivot_offset = size * .5
	var q := create_tween()
	q.tween_property(self, "scale", Vector2(.02, 1.06), .16)
	q.tween_callback(func():
		down = false
		queue_redraw())
	q.tween_property(self, "scale", Vector2(1.06, 1.06), .16)
	q.tween_property(self, "scale", Vector2.ONE, .12)
