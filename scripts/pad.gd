extends Control
# أزرار اللمس: أربع زراير. كل صباع ليه دور لوحده، دوسة + أربع سحبات لكل زر
signal pressed(k, f)
signal swiped(k, dir, vec, f)
signal released(k, f, sec)
signal dropped(k)
signal touched
const KEYS := ["run", "pass", "shoot", "through"]
const LAY := {"run": [78, 78, 124], "pass": [206, 66, 110], "shoot": [86, 208, 110], "through": [206, 190, 100], "stick": [124, 118, 132]}
const FACE := {
	"ball": {"run": "جري", "pass": "تمرير", "through": "بينية", "shoot": "تسديد"},
	"opp": {"run": "ضغط", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل"},
	"mate": {"run": "اطلبها", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل"},
	"loose": {"run": "الحقها", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل"}}
const MV := {
	"ball": {"shoot": {"up": "ساقطة", "down": "زاحفة", "left": "ملفوفة", "right": "صاروخ"}, "pass": {"up": "عالية", "down": "هات وخد", "left": "صاروخي", "right": "قلب اللعب"}, "through": {"up": "عالية", "down": "كعب", "left": "ملفوفة", "right": "سريعة"}, "run": {"up": "ستيب أوفر", "down": "سحبة لورا", "left": "لفة 360", "right": "إيلاستيكو"}},
	"opp": {"shoot": {"up": "كتف", "down": "زحلقة", "left": "قطع جانبي", "right": "قطع وتشتيت"}, "pass": {"up": "اللي فوق", "down": "اللي تحت", "left": "اللي شمال", "right": "اللي يمين"}, "through": {"up": "مصيدة تسلل", "down": "الحارس يخرج", "left": "اقفل الشمال", "right": "اقفل اليمين"}, "run": {"up": "اندفاع", "down": "غطّي ورا", "left": "زميل يضغط", "right": "ضغط جماعي"}}}
const V4 := {"up": Vector2(0, -1), "down": Vector2(0, 1), "left": Vector2(-1, 0), "right": Vector2(1, 0)}
const COL := {"run": Color("#ff7a26"), "pass": Color("#e6f2e0"), "shoot": Color("#d8452a"), "through": Color("#0f5a38")}
var lay := LAY.duplicate(true)
var thr := 24.0 # طول سحبة المهارة
var edit := false # تعديل الأماكن
var pick := ""
var fin := {}
var stick := Vector2.ZERO
var origin := Vector2.ZERO
var sit := "ball"
var on := false:
	set(v):
		if on and not v: drop_all()
		on = v
var power := -1.0
var font: Font
var zoom := 1.0
var lefty := false
var sit_now: Callable

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func unit() -> float: return size.y / 390.0 * zoom
func center(k: String) -> Vector2:
	var l = lay[k]
	var u := unit()
	var right := (k != "stick") != lefty
	return Vector2(size.x - l[0] * u if right else l[0] * u, size.y - l[1] * u)
func radius(k: String) -> float: return lay[k][2] * unit() * .5
func held(k: String): 
	for f in fin.values():
		if f.k == k: return f
	return null
func reset() -> void:
	fin.clear()
	stick = Vector2.ZERO
	power = -1.0
func drop_all() -> void: # الأزرار اختفت: سيب كل حاجة، والصباع اللي لسه على الشاشة بيرجع يشتغل لما تظهر
	var ks: Array = fin.values().map(func(f): return f.k)
	reset()
	for k in ks: if k != "stick": dropped.emit(k)
func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and not edit: drop_all()
func again(i: int, p: Vector2) -> void: # صباع كان نازل قبل ما الأزرار تظهر
	if p.distance_to(center("run")) < radius("run") and not held("run"):
		var n := Time.get_ticks_msec()
		fin[i] = {"k": "run", "p": p, "t": n, "sit": sit_now.call(), "used": false, "dir": "", "h": [[n, p]], "last": n, "far": 0.0}
	elif (p.x < size.x * .5) != lefty and not held("stick") and p.y > size.y * .2:
		origin = p
		fin[i] = {"k": "stick"}
static func dir4(v: Vector2) -> String:
	if absf(v.x) > absf(v.y): return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"

func _input(e: InputEvent) -> void:
	if not on: return
	if edit: return edit_in(e)
	if e is InputEventScreenTouch:
		if e.pressed: down(e.index, e.position - global_position)
		else: up(e.index, e.canceled)
	elif e is InputEventScreenDrag: move(e.index, e.position - global_position)

func edit_in(e: InputEvent) -> void: # اسحب الزر لمكانه
	if e is InputEventScreenTouch:
		if not e.pressed:
			fin.erase(e.index)
			return
		var p: Vector2 = e.position - global_position
		for k in KEYS + ["stick"]:
			if p.distance_to(center(k)) < radius(k) * 1.05:
				pick = k
				fin[e.index] = {"k": k, "o": center(k) - p}
	elif e is InputEventScreenDrag and fin.has(e.index):
		var k: String = fin[e.index].k
		var c: Vector2 = e.position - global_position + fin[e.index].o
		var u := unit()
		var rr := radius(k)
		c.x = clampf(c.x, rr, size.x - rr)
		c.y = clampf(c.y, size.y * .16 + rr, size.y - rr * .9)
		var right := (k != "stick") != lefty
		lay[k][0] = (size.x - c.x if right else c.x) / u
		lay[k][1] = (size.y - c.y) / u
func set_lay(d: Dictionary) -> void:
	lay = LAY.duplicate(true)
	for k in d: if lay.has(k) and d[k] is Array and d[k].size() == 3: lay[k] = d[k].map(func(x): return float(x))
func down(i: int, p: Vector2) -> void:
	touched.emit()
	var best := ""
	var bd := 1.12
	for k in KEYS:
		var d := p.distance_to(center(k)) / radius(k)
		if d < bd:
			bd = d
			best = k
	if best == "":
		var left := p.x < size.x * .5
		if left == lefty or held("stick") or p.y < size.y * .14: return
		origin = p
		fin[i] = {"k": "stick"}
		stick = Vector2.ZERO
		return
	if held(best): return
	var f := {"k": best, "p": p, "t": Time.get_ticks_msec(), "sit": sit_now.call(), "used": false, "dir": "", "h": [[Time.get_ticks_msec(), p]], "last": 0, "far": 0.0}
	fin[i] = f
	pressed.emit(best, f)

func move(i: int, p: Vector2) -> void:
	if not fin.has(i): return again(i, p)
	var f = fin[i]
	var u := unit()
	if f.k == "stick":
		var r: float = radius("stick") * .84
		var v := (p - origin) / r
		if v.length() > 1.5: origin += v.normalized() * (v.length() - 1.5) * r
		stick = v.limit_length(1.0) if v.length() > .1 else Vector2.ZERO
		return
	var now := Time.get_ticks_msec()
	if f.k == "run": # الزر مضغوط طول الوقت، والسحبة السريعة هي اللي بتتحسب
		var h: Array = f.h # آخر ربع ثانية من مكان الصباع
		while h.size() > 1 and now - h[1][0] > 240: h.pop_front()
		var d: Vector2 = p - h[0][1]
		h.append([now, p])
		if d.length() > thr * u and now - f.last > 380:
			f.last = now
			f.h = [[now, p]]
			swiped.emit("run", dir4(d), d.normalized(), f)
		return
	if f.used: return
	var v: Vector2 = p - f.p
	f.far = maxf(f.far, v.length() / u)
	var far := v.length() > 24.0 * u
	if f.sit == "ball":
		f.dir = dir4(v) if far else ""
		return
	if far:
		f.used = true
		swiped.emit(f.k, dir4(v), v.normalized(), f)

func up(i: int, cancel := false) -> void:
	if not fin.has(i): return
	var f = fin[i]
	fin.erase(i)
	if f.k == "stick":
		stick = Vector2.ZERO
		return
	if cancel or f.used: dropped.emit(f.k)
	else: released.emit(f.k, f, (Time.get_ticks_msec() - f.t) / 1000.0)

func _process(_d: float) -> void:
	visible = on
	if on: queue_redraw()

func txt(p: Vector2, s: String, px: float, c: Color) -> void:
	var n := int(px)
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n)
	draw_string(font, p + Vector2(-w.x * .5, px * .34), s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, c)
func hexa(c: Vector2, r: float) -> PackedVector2Array:
	var a := PackedVector2Array()
	for i in 6: a.append(c + Vector2(sin(i * PI / 3), -cos(i * PI / 3)) * r)
	return a
func soft(p: Vector2, s: String, px: float, c: Color) -> void: # كلام بضل خفيف علشان يتقري فوق النجيلة
	txt(p + Vector2(0, px * .07), s, px, Color(0, .05, .02, .6))
	txt(p, s, px, c)
func _draw() -> void:
	if not on: return
	if edit and pick != "": draw_arc(center(pick), radius(pick) * 1.12, 0, TAU, 48, Color("#ff7a26"), 4.0, true)
	var u := unit()
	var st = held("stick")
	var sc: Vector2 = origin if st else center("stick")
	var sr := radius("stick")
	draw_circle(sc, sr, Color(.04, .07, .09, .42 if st else .3))
	draw_arc(sc, sr, 0, TAU, 56, Color(1, 1, 1, .45 if st else .25), 2.0 * u, true)
	for d in V4.values(): # أسهم الدراع
		var tp: Vector2 = sc + d * sr * .8
		var sd: Vector2 = Vector2(-d.y, d.x) * sr * .09
		draw_colored_polygon(PackedVector2Array([tp + d * sr * .1, tp + sd, tp - sd]), Color(1, 1, 1, .5 if st else .3))
	draw_circle(sc + stick * sr * .62, sr * .36, Color("#d9dfe1", .85 if st else .55))
	draw_arc(sc + stick * sr * .62, sr * .36, 0, TAU, 40, Color(0, 0, 0, .25), 2.0 * u, true)
	for k in KEYS: # زراير مدورة، حلقة برتقاني للأساسيين
		var f = held(k) if not edit else null
		var c := center(k)
		var r := radius(k) * (.97 if f else .9)
		var main: bool = k == "shoot" or k == "run"
		draw_circle(c + Vector2(0, 3 * u), r, Color(0, 0, 0, .22))
		draw_circle(c, r, Color("#ff7a26", .92) if f else Color(.05, .09, .11, .55))
		draw_arc(c, r, 0, TAU, 56, Color.WHITE if f else (Color("#ff7a26") if main else Color(1, 1, 1, .45)), (3.2 if main else 2.0) * u, true)
		if not f: draw_arc(c, r * .84, 0, TAU, 56, Color(1, 1, 1, .08), 1.2 * u, true)
		soft(c, FACE[sit][k], 18.0 * u, Color.WHITE)
		if k == "run" and sit == "ball": soft(c + Vector2(0, 19 * u), "اسحب: مهارة", 10.5 * u, Color(1, 1, 1, .85)) # المهارات في زرار الجري
	if edit: return
	for k in KEYS: # الأربع اتجاهات حوالين الزر المضغوط، فوق كل حاجة
		var f = held(k)
		var c := center(k)
		var r := radius(k)
		if f and Time.get_ticks_msec() - f.t > 110 and (k != "run" or Time.get_ticks_msec() - f.t < 1300):
			var mode: String = "ball" if f.sit == "ball" else "opp"
			for d in V4:
				var q: Vector2 = c + V4[d] * Vector2(r * 1.75, r * 1.42)
				var s: String = MV[mode][k][d]
				var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(13 * u)).x + 12 * u
				q.x = clampf(q.x, w * .5, size.x - w * .5)
				q.y = clampf(q.y, 14 * u, size.y - 14 * u)
				var hot: bool = f.dir == d
				draw_rect(Rect2(q - Vector2(w * .5, 11 * u), Vector2(w, 22 * u)), Color("#ff7a26") if hot else Color(.04, .08, .1, .9))
				txt(q, s, 13.0 * u, Color.WHITE)
	if power >= 0:
		var b := Rect2(size.x * .32, size.y - 140 - 24 * u, size.x * .22, 12 * u)
		draw_rect(b, Color(0, 0, 0, .55))
		draw_rect(Rect2(b.position, Vector2(b.size.x * clampf(power, 0, 1), b.size.y)), Color("#ff7a26").lerp(Color("#e5391f"), clampf(power, 0, 1)))
