extends Control
# لوحات البث فوق الملعب: تقديم الماتش، التشكيلة، الهدف، الإعادة، والمسحة بين اللقطات
const D = preload("res://scripts/data.gd")
const YEL := Color("#ff7a26")
var M
var it := {} # اللوحة الحالية
var t := 0.0
var wp := -1.0 # المسحة
var wf: Callable
var vig: GradientTexture2D

func _ready() -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, .55, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, .01, .02, .05), Color(0, .01, .03, .52)])
	vig = GradientTexture2D.new()
	vig.gradient = g
	vig.fill = GradientTexture2D.FILL_RADIAL
	vig.fill_from = Vector2(.5, .5)
	vig.fill_to = Vector2(1.08, 1.0)
	vig.width = 128
	vig.height = 72
func clear() -> void:
	it = {}
	wp = -1.0
	queue_redraw()
func put(k: String, d := {}, sec := 99.0) -> void:
	it = d.duplicate()
	it.k = k
	it.sec = sec
	t = 0.0
func drop(k := "") -> void:
	if k == "" or it.get("k", "") == k: it = {}
func wipe(f: Callable) -> void: # مسحة بألوان الفريقين، والتبديل بيحصل في نصها
	if wp >= 0 and wf.is_valid():
		var o := wf
		wf = Callable()
		o.call()
	wp = 0.0
	wf = f
func _process(dt: float) -> void:
	if it.size():
		t += dt
		if t > it.sec: it = {}
	if wp >= 0:
		var was := wp
		wp += dt / .62
		if was < .5 and wp >= .5 and wf.is_valid():
			var f := wf
			wf = Callable()
			f.call()
		if wp >= 1.0: wp = -1.0
	queue_redraw()

func tx(p: Vector2, s: String, px: float, c: Color, al := 0, b := true) -> float: # al: -1 من الشمال، 0 وسط، 1 من اليمين
	var f: Font = M.bold if b else M.font
	var n := int(px)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x
	var x := p.x - (w * .5 if al == 0 else (w if al > 0 else 0.0))
	draw_string(f, Vector2(x, p.y + px * .34), s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, c)
	return w
func slab(r: Rect2, c: Color, k := .28) -> void: # مستطيل مايل
	var o := r.size.y * k
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(o, 0), Vector2(r.end.x + o, r.position.y), Vector2(r.end.x - o, r.end.y), Vector2(r.position.x - o, r.end.y)]), c)
static func out(x: float) -> float: return 1.0 - pow(1.0 - clampf(x, 0, 1), 3.0)
static func ink(c: Color) -> Color: return Color("#10161a") if c.get_luminance() > .55 else Color.WHITE

func _draw() -> void:
	if not M or not M.bold: return
	if M.G: draw_texture_rect(vig, Rect2(Vector2.ZERO, size), false)
	var u := size.y / 390.0
	var W := size.x
	var H := size.y
	if it.size():
		var i := out(t / .45) * (1.0 - out((t - it.sec + .35) / .35))
		match it.k:
			"title": title(u, W, H, i)
			"line": lineup(u, W, H, i)
			"goal": goal(u, W, H, i)
			"sub": sub(u, W, H, i)
			"card": card(u, W, H, i)
			"rep":
				slab(Rect2(W * .5 - 62 * u, 22 * u, 124 * u, 30 * u), Color(it.c, .95))
				tx(Vector2(W * .5, 37 * u), "إعادة", 17 * u, ink(it.c))
				tx(Vector2(W * .5, H - 20 * u), "المس الشاشة علشان تعدّيها", 12 * u, Color(1, 1, 1, .75), 0, false)
	if wp >= 0:
		var c: Array = M.wipe_colors()
		for k in 3:
			var q := clampf(wp * 1.45 - k * .09, 0, 1)
			var a := lerpf(W + 130 * u, -W - 330 * u, q * q * (3 - 2 * q))
			slab(Rect2(a + k * 46 * u, -2, W + 200 * u - k * 92 * u, H + 4), c[k], .22)
		var m := 1.0 - absf(wp - .5) * 5.0
		if m > 0:
			var z := 96 * u
			draw_texture_rect(M.crests[c[3]], Rect2(W * .5 - z * .5, H * .5 - z * .5, z, z), false, Color(1, 1, 1, minf(1, m * 2)))

func title(u: float, W: float, H: float, i: float) -> void:
	var y := H - 92 * u
	var w := 236 * u
	var m := W * .5
	for s in [0, 1]:
		var q: Dictionary = it.a if s == 0 else it.b
		var x := m - w * i if s == 0 else m + w * (i - 1.0) + 0.0
		if s == 0: slab(Rect2(m - w * i, y, w * i, 62 * u), Color(.02, .05, .06, .9))
		else: slab(Rect2(m, y, w * i, 62 * u), Color(.02, .05, .06, .9))
		slab(Rect2(m - w * i - 10 * u if s == 0 else m + w * i, y, 10 * u, 62 * u), q.c)
		if i > .8:
			draw_texture_rect(M.crests[q.i], Rect2(m + (-w + 4 * u if s == 0 else w - 56 * u), y + 5 * u, 52 * u, 52 * u), false)
			var cx := m + (-w * .5 + 14 * u) * (1 if s == 0 else -1)
			tx(Vector2(cx, y + 23 * u), q.n, 20 * u, Color.WHITE)
			tx(Vector2(cx, y + 47 * u), "القوة %d" % q.r, 12.5 * u, Color(1, 1, 1, .7), 0, false)
	slab(Rect2(m - 26 * u, y + 12 * u, 52 * u, 38 * u), YEL)
	tx(Vector2(m, y + 31 * u), "ضد", 17 * u, Color("#10161a"))
	if i > .8: tx(Vector2(m, y - 18 * u), it.sub, 15 * u, Color.WHITE)
func lineup(u: float, W: float, H: float, i: float) -> void:
	var q: Dictionary = it.a if t < it.sec * .5 else it.b
	var e := out((t if t < it.sec * .5 else t - it.sec * .5) / .4)
	var w := minf(W * .86, 640 * u)
	var x := (W - w) * .5
	var y := H - 104 * u
	slab(Rect2(x, y, w * e, 88 * u), Color(.02, .05, .06, .88), .18)
	slab(Rect2(x, y, 8 * u, 88 * u), q.c, .18)
	if e < .9: return
	draw_texture_rect(M.crests[q.i], Rect2(x + w - 66 * u, y + 8 * u, 50 * u, 50 * u), false)
	tx(Vector2(x + w - 41 * u, y + 70 * u), q.f, 12 * u, YEL)
	var L: Array = q.xi
	var n := 4
	var cw := (w - 92 * u) / n
	for j in L.size():
		var cx := x + w - 78 * u - (j % n) * cw
		var cy := y + (18 + (j / n) * 26) * u
		var nw := tx(Vector2(cx, cy), str(L[j][0]), 13 * u, YEL, 1)
		tx(Vector2(cx - nw - 6 * u, cy), L[j][1], 13 * u, Color.WHITE, 1)
func goal(u: float, W: float, H: float, i: float) -> void:
	var c: Color = it.c
	if t < 1.9: # الكلمة الكبيرة
		var a := out(t / .28) * (1.0 - out((t - 1.5) / .4))
		var px := 108 * u * (1.25 - .25 * out(t / .3) + t * .03)
		slab(Rect2(-40 * u, H * .30, (W + 80 * u) * a, 112 * u), Color(c, .9), .2)
		slab(Rect2(-40 * u, H * .30 + 116 * u, (W + 80 * u) * out((t - .08) / .3) * a, 8 * u), Color(it.c2, .95), .2)
		if a > .5: tx(Vector2(W * .5, H * .30 + 56 * u), "جووووول", px, ink(c))
	else:
		var e := out((t - 1.9) / .4) * i
		var w := 400 * u
		var x := W * .5 - w * .5
		var y := H - 92 * u
		slab(Rect2(x, y, w * e, 66 * u), Color(.02, .05, .06, .92))
		slab(Rect2(x - 8 * u, y, 10 * u, 66 * u), c)
		if e > .85:
			draw_texture_rect(M.crests[it.i], Rect2(x + w - 62 * u, y + 7 * u, 52 * u, 52 * u), false)
			tx(Vector2(x + w - 76 * u, y + 23 * u), it.n, 21 * u, Color.WHITE, 1)
			tx(Vector2(x + w - 76 * u, y + 48 * u), it.sub, 13 * u, Color(1, 1, 1, .78), 1, false)
			tx(Vector2(x + 52 * u, y + 33 * u), it.s, 27 * u, YEL)
func card(u: float, W: float, H: float, i: float) -> void: # إنذار أو طرد
	var w := 300 * u
	var x := W * .5 - w * .5
	var y := H - 88 * u
	var c := Color("#e0261c") if it.red else Color("#ffc91f")
	slab(Rect2(x, y, w * i, 60 * u), Color(.02, .05, .06, .93))
	if i < .7: return
	var q := out((t - .25) / .3)
	draw_set_transform(Vector2(x + 34 * u, y + 30 * u - (1.0 - q) * 30 * u), .14, Vector2(q, q))
	draw_rect(Rect2(-15 * u, -22 * u, 30 * u, 44 * u), c)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	draw_texture_rect(M.crests[it.i], Rect2(x + w - 52 * u, y + 8 * u, 44 * u, 44 * u), false)
	tx(Vector2(x + w - 64 * u, y + 21 * u), it.n, 18 * u, Color.WHITE, 1)
	tx(Vector2(x + w - 64 * u, y + 44 * u), it.sub, 14 * u, c.lightened(.25), 1)
func sub(u: float, W: float, H: float, i: float) -> void:
	var w := 330 * u
	var x := W * .5 - w * .5
	var y := H - 84 * u
	slab(Rect2(x, y, w * i, 56 * u), Color(.02, .05, .06, .92))
	slab(Rect2(x - 8 * u, y, 10 * u, 56 * u), it.c)
	if i < .85: return
	draw_texture_rect(M.crests[it.i], Rect2(x + w - 52 * u, y + 6 * u, 44 * u, 44 * u), false)
	tx(Vector2(x + w - 64 * u, y + 19 * u), "تبديل:  " + it.n, 17 * u, YEL, 1)
	tx(Vector2(x + w - 64 * u, y + 41 * u), it.sub, 12 * u, Color(1, 1, 1, .85), 1, false)
