extends Button
# شكل القوايم: كل اختيار «تذكرة ماتش»: ورق فاتح وكعب بلون ناديك عليه رسمة
const INK := Color("#eef3f4")
const PAPER := Color(.047, .086, .106, .95)
const CARD := Color("#17242b")
const EDGE := Color("#2c3f48")
const DEEP := Color("#0f1a1f")
const MUTE := Color("#93a6ad")
const YEL := Color("#ff7a26")
var ic := ""
var hue := INK
var hot := false
var badge := 0
var post := false # الكعب فوق بدل الجنب
var prog := -1.0
var pack := -1
static func box(c: Color, r := 14, b := 0, bc := Color.BLACK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_border_width_all(b)
	s.border_color = bc
	s.anti_aliasing_size = .7
	return s
static func tkt(M, t: String, s: String, i: String, f: Callable, o := {}) -> Button:
	var b = load("res://scripts/ui.gd").new()
	b.ic = i
	b.hue = o.get("hue", DEEP)
	b.hot = o.get("hot", false)
	b.badge = int(o.get("badge", 0))
	b.post = o.get("post", false)
	b.prog = o.get("prog", -1.0)
	b.pack = o.get("pack", -1)
	b.disabled = o.get("off", false)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = o.get("h", 96)
	for k in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	var z: int = o.get("z", 28)
	var q: Label = M.text(t, z, INK, true)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(q)
	if s != "":
		var p: Label = M.para(s, maxi(17, int(z * .66)), Color("#fff1e6") if b.hot else MUTE)
		v.add_child(p)
	if not b.post: for l in v.get_children(): l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT # أول السطر في العربي
	m.add_child(v)
	b.add_child(m)
	var fit := func():
		var st: float = b.stub()
		m.add_theme_constant_override("margin_right", 12 if b.post else int(st) + 16)
		m.add_theme_constant_override("margin_left", 12)
		m.add_theme_constant_override("margin_top", int(st) + 4 if b.post else 6)
		m.add_theme_constant_override("margin_bottom", 8)
	b.resized.connect(fit)
	b.button_down.connect(func(): b.queue_redraw())
	b.button_up.connect(func(): b.queue_redraw())
	b.pressed.connect(f)
	return b
func stub() -> float: return size.y * .5 if post else minf(size.y * .95, 118.0)
func _draw() -> void:
	var dn := 4.0 if is_pressed() else 0.0
	var r := Rect2(0, dn, size.x, size.y - 5)
	draw_style_box(box(Color(0, 0, 0, .35), 14), Rect2(0, 6, size.x, size.y - 5))
	draw_style_box(box(YEL if hot else (CARD if not disabled else DEEP), 14, 0 if hot else 2, EDGE), r)
	var st := stub()
	var h := hue if not disabled else Color("#33434a")
	var s := Rect2(0, dn, size.x, st) if post else Rect2(size.x - st, dn, st, r.size.y)
	var x := box(Color("#c9540f") if hot else h, 14)
	if post:
		x.corner_radius_bottom_left = 0
		x.corner_radius_bottom_right = 0
	else:
		x.corner_radius_top_left = 0
		x.corner_radius_bottom_left = 0
	draw_style_box(x, s)
	# خرم التذكرة
	var n := int((s.size.x if post else s.size.y) / 13)
	for i in n: draw_circle(Vector2(6.5 + i * 13.0, dn + st) if post else Vector2(size.x - st, dn + 6.5 + i * 13.0), 3.2, YEL if hot else (CARD if not disabled else DEEP))
	if pack >= 0: foil(self, s.get_center(), st * .84, pack)
	else: icon(self, ic, s.get_center(), minf(s.size.x, s.size.y) * .3, Color.WHITE if hot else (YEL if h == DEEP else (Color.WHITE if h.get_luminance() < .55 else Color("#10191e"))))
	if prog >= 0:
		var w := size.x - (0.0 if post else st) - 32
		draw_style_box(box(Color(1, 1, 1, .1), 5), Rect2(16, r.end.y - 18, w, 9))
		if prog > 0: draw_style_box(box(YEL if h == DEEP else h, 5), Rect2(16 + w * (1.0 - prog), r.end.y - 18, maxf(9, w * prog), 9))
	if badge > 0:
		var c := Vector2(22, dn + 22)
		draw_circle(c, 16, Color("#d8322a"))
		var f: Font = get_theme_font("font", "Button")
		draw_string(f, c + Vector2(-16, 8), str(badge), HORIZONTAL_ALIGNMENT_CENTER, 32, 21, Color.WHITE)
static func foil(ci: CanvasItem, c: Vector2, h: float, k: int) -> void: # شكل البكج
	var C: Array = [["#8fa3ad", "#5d6f78"], ["#e8b62a", "#a87508"], ["#8f4be0", "#4c1f8c"]][k]
	var w := h * .68
	var a := c - Vector2(w, h) * .5
	var p := PackedVector2Array()
	for i in 9: p.append(a + Vector2(w * i / 8.0, 0.0 if i % 2 else h * .045))
	for i in range(8, -1, -1): p.append(a + Vector2(w * i / 8.0, h if i % 2 else h * .955))
	ci.draw_colored_polygon(p, Color(C[1]))
	ci.draw_colored_polygon(PackedVector2Array([a + Vector2(0, h * .1), a + Vector2(w, h * .1), a + Vector2(w, h * .52), a + Vector2(0, h * .78)]), Color(C[0]))
	ci.draw_colored_polygon(PackedVector2Array([a + Vector2(w * .12, h * .1), a + Vector2(w * .3, h * .1), a + Vector2(w * .12, h * .72), a + Vector2(0, h * .76), a + Vector2(0, h * .5)]), Color(1, 1, 1, .18))
	icon(ci, "ball", c + Vector2(0, h * .02), h * .17, Color.WHITE)
static func shirt(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-.45, -.9) * r, c + Vector2(-.18, -.72) * r, c + Vector2(.18, -.72) * r, c + Vector2(.45, -.9) * r, c + Vector2(1.05, -.5) * r, c + Vector2(.78, -.02) * r, c + Vector2(.55, -.15) * r, c + Vector2(.55, .95) * r, c + Vector2(-.55, .95) * r, c + Vector2(-.55, -.15) * r, c + Vector2(-.78, -.02) * r, c + Vector2(-1.05, -.5) * r]), col)
static func icon(ci: CanvasItem, k: String, c: Vector2, r: float, col: Color) -> void:
	var w := maxf(2.0, r * .16)
	var ln := func(a: Vector2, b: Vector2): ci.draw_line(c + a * r, c + b * r, col, w, true)
	var pg := func(a: Array): ci.draw_colored_polygon(PackedVector2Array(a.map(func(v): return c + v * r)), col)
	match k:
		"ball":
			ci.draw_arc(c, r, 0, TAU, 40, col, w, true)
			var p := []
			for i in 5: p.append(Vector2.UP.rotated(i * TAU / 5) * .4)
			pg.call(p)
			for i in 5: ln.call(Vector2.UP.rotated(i * TAU / 5) * .4, Vector2.UP.rotated(i * TAU / 5) * .95)
		"vs":
			shirt(ci, c + Vector2(-.62, .1) * r, r * .62, col)
			shirt(ci, c + Vector2(.62, -.1) * r, r * .62, Color(col, .55))
		"four": for q in [Vector2(-.6, -.55), Vector2(.6, -.55), Vector2(-.6, .65), Vector2(.6, .65)]: shirt(ci, c + q * r, r * .48, Color(col, 1.0 if q.x < 0 else .55))
		"cup":
			pg.call([Vector2(-.6, -.95), Vector2(.6, -.95), Vector2(.5, -.2), Vector2(.18, .15), Vector2(.14, .6), Vector2(.5, .7), Vector2(.5, .95), Vector2(-.5, .95), Vector2(-.5, .7), Vector2(-.14, .6), Vector2(-.18, .15), Vector2(-.5, -.2)])
			for s in [-1, 1]: ci.draw_arc(c + Vector2(s * .62, -.5) * r, r * .34, 0, TAU, 24, col, w, true)
		"table":
			for i in 4:
				ci.draw_circle(c + Vector2(.8, -.75 + i * .5) * r, r * .13, col)
				ci.draw_line(c + Vector2(.5, -.75 + i * .5) * r, c + Vector2(-.95 + i * .28, -.75 + i * .5) * r, col, r * .2, true)
		"shirt": shirt(ci, c, r, col)
		"cards":
			ci.draw_style_box(box(Color(col, .5), int(r * .15)), Rect2(c + Vector2(-.95, -.75) * r, Vector2(1.05, 1.5) * r))
			ci.draw_style_box(box(col, int(r * .15)), Rect2(c + Vector2(-.2, -.9) * r, Vector2(1.15, 1.7) * r))
		"pack": foil(ci, c, r * 2.1, 1)
		"coach":
			ci.draw_arc(c + Vector2(-.15, .2) * r, r * .6, 0, TAU, 30, col, w * 1.4, true)
			pg.call([Vector2(-.15, -.45), Vector2(1.0, -.45), Vector2(1.0, -.05), Vector2(.4, .05)])
			ci.draw_circle(c + Vector2(-.15, .2) * r, r * .2, col)
		"gift":
			ci.draw_rect(Rect2(c + Vector2(-.85, -.2) * r, Vector2(1.7, 1.1) * r), col, false, w)
			ci.draw_rect(Rect2(c + Vector2(-1.0, -.5) * r, Vector2(2.0, .34) * r), col)
			ln.call(Vector2(0, -.5), Vector2(0, .9))
			for s in [-1, 1]: ci.draw_arc(c + Vector2(s * .33, -.75) * r, r * .28, 0, TAU, 20, col, w, true)
		"medal":
			ci.draw_arc(c + Vector2(0, .35) * r, r * .55, 0, TAU, 30, col, w * 1.3, true)
			ci.draw_circle(c + Vector2(0, .35) * r, r * .25, col)
			ln.call(Vector2(-.55, -1.0), Vector2(-.2, -.15))
			ln.call(Vector2(.55, -1.0), Vector2(.2, -.15))
		"gear":
			ci.draw_arc(c, r * .55, 0, TAU, 30, col, w * 1.6, true)
			for i in 8: ln.call(Vector2.UP.rotated(i * TAU / 8) * .62, Vector2.UP.rotated(i * TAU / 8) * .98)
		"home": pg.call([Vector2(0, -.95), Vector2(1.0, -.05), Vector2(.7, -.05), Vector2(.7, .85), Vector2(.22, .85), Vector2(.22, .25), Vector2(-.22, .25), Vector2(-.22, .85), Vector2(-.7, .85), Vector2(-.7, -.05), Vector2(-1.0, -.05)])
		"more": for i in 3: ci.draw_circle(c + Vector2(-.75 + i * .75, 0) * r, r * .24, col)
		"bot":
			ci.draw_style_box(box(col, int(r * .25)), Rect2(c + Vector2(-.8, -.45) * r, Vector2(1.6, 1.25) * r))
			for s in [-1, 1]: ci.draw_circle(c + Vector2(s * .35, .1) * r, r * .17, Color(0, 0, 0, .55))
			ln.call(Vector2(0, -.45), Vector2(0, -.85))
			ci.draw_circle(c + Vector2(0, -.9) * r, r * .16, col)
		"bolt": pg.call([Vector2(.25, -1.0), Vector2(-.6, .15), Vector2(-.08, .15), Vector2(-.25, 1.0), Vector2(.6, -.2), Vector2(.08, -.2)])
		"coin":
			ci.draw_circle(c, r, Color("#e2a80f"))
			ci.draw_circle(c, r * .8, Color("#ffd84a"))
			ci.draw_arc(c, r * .45, .6, TAU - .6, 20, Color("#a87508"), r * .2, true)
		"back": # السهم ناحية اليمين: رجوع في العربي
			ln.call(Vector2(-.8, 0), Vector2(.8, 0))
			ln.call(Vector2(.8, 0), Vector2(.15, -.6))
			ln.call(Vector2(.8, 0), Vector2(.15, .6))
		"clock":
			ci.draw_arc(c, r * .9, 0, TAU, 36, col, w, true)
			ln.call(Vector2.ZERO, Vector2(0, -.55))
			ln.call(Vector2.ZERO, Vector2(.4, .15))
