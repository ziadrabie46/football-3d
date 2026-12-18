extends Control
# أزرار اللمس: كل صباع ليه دور لوحده. دوسة + أربع سحبات لكل زر
signal pressed(k, f)
signal swiped(k, dir, vec, f)
signal released(k, f, sec)
signal dropped(k)
signal touched
const KEYS := ["run", "pass", "shoot", "through", "skill"]
const LAY := {"run": [74, 74, 112], "pass": [192, 62, 100], "shoot": [84, 194, 100], "through": [190, 168, 88], "skill": [290, 104, 84], "stick": [124, 118, 132]}
const FACE := {
	"ball": {"run": "جري", "pass": "تمرير", "through": "بينية", "shoot": "تسديد", "skill": "مهارة"},
	"opp": {"run": "ضغط", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل", "skill": "أوامر"},
	"mate": {"run": "اطلبها", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل", "skill": "أوامر"},
	"loose": {"run": "الحقها", "pass": "تبديل", "through": "رقابة", "shoot": "تدخل", "skill": "أوامر"}}
const MV := {
	"ball": {"shoot": {"up": "ساقطة", "down": "زاحفة", "left": "ملفوفة", "right": "صاروخ"}, "pass": {"up": "عالية", "down": "هات وخد", "left": "صاروخي", "right": "قلب اللعب"}, "through": {"up": "عالية", "down": "كعب", "left": "ملفوفة", "right": "سريعة"}, "run": {"up": "انطلاقة", "down": "وقفة", "left": "حماية", "right": "مراوغة قريبة"}, "skill": {"up": "ستيب أوفر", "down": "سحبة لورا", "left": "لفة 360", "right": "إيلاستيكو"}},
	"opp": {"shoot": {"up": "كتف", "down": "زحلقة", "left": "قطع جانبي", "right": "قطع وتشتيت"}, "pass": {"up": "اللي فوق", "down": "اللي تحت", "left": "اللي شمال", "right": "اللي يمين"}, "through": {"up": "مصيدة تسلل", "down": "الفريق يرجع", "left": "اقفل الشمال", "right": "اقفل اليمين"}, "run": {"up": "اندفاع", "down": "غطّي ورا", "left": "زميل يضغط", "right": "ضغط جماعي"}, "skill": {"up": "الخط يطلع", "down": "الحارس يخرج", "left": "ميل شمال", "right": "ميل يمين"}}}
const V4 := {"up": Vector2(0, -1), "down": Vector2(0, 1), "left": Vector2(-1, 0), "right": Vector2(1, 0)}
const COL := {"run": Color("#ffd21f"), "pass": Color("#e6f2e0"), "shoot": Color("#d8452a"), "through": Color("#0f5a38"), "skill": Color("#0f5a38")}
var fin := {}
var stick := Vector2.ZERO
var origin := Vector2.ZERO
var sit := "ball"
var on := false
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
	var l = LAY[k]
	var u := unit()
	var right := (k != "stick") != lefty
	return Vector2(size.x - l[0] * u if right else l[0] * u, size.y - l[1] * u)
func radius(k: String) -> float: return LAY[k][2] * unit() * .5
func held(k: String): 
	for f in fin.values():
		if f.k == k: return f
	return null
func reset() -> void:
	fin.clear()
	stick = Vector2.ZERO
	power = -1.0
static func dir4(v: Vector2) -> String:
	if absf(v.x) > absf(v.y): return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"

func _input(e: InputEvent) -> void:
	if not on: return
	if e is InputEventScreenTouch:
		if e.pressed: down(e.index, e.position - global_position)
		else: up(e.index, e.canceled)
	elif e is InputEventScreenDrag: move(e.index, e.position - global_position)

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
	var f := {"k": best, "p": p, "t": Time.get_ticks_msec(), "sit": sit_now.call(), "used": false, "dir": "", "a": p, "at": Time.get_ticks_msec(), "last": 0, "far": 0.0}
	fin[i] = f
	pressed.emit(best, f)

func move(i: int, p: Vector2) -> void:
	if not fin.has(i): return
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
		if now - f.at > 240:
			f.a = p
			f.at = now
			return
		var d: Vector2 = p - f.a
		if d.length() > 28.0 * u and now - f.last > 380:
			f.last = now
			f.a = p
			f.at = now
			swiped.emit("run", dir4(d), d.normalized(), f)
		return
	if f.used: return
	var v: Vector2 = p - f.p
	f.far = maxf(f.far, v.length() / u)
	var far := v.length() > 24.0 * u
	if f.sit == "ball" and f.k != "skill":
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
	var u := unit()
	var st = held("stick")
	var sc: Vector2 = origin if st else center("stick")
	var sr := radius("stick")
	draw_circle(sc, sr, Color(0, .06, .03, .26 if st else .16))
	draw_arc(sc, sr, 0, TAU, 56, Color(1, 1, 1, .5 if st else .28), 1.6 * u, true)
	draw_circle(sc + stick * sr * .68, sr * .4, Color(1, 1, 1, .5 if st else .26))
	for k in KEYS:
		var f = held(k)
		var c := center(k)
		var r := radius(k) * (.98 if f else .9)
		var main: bool = k == "shoot" or k == "run"
		draw_colored_polygon(hexa(c, r), Color(COL[k], .88) if f else Color(0, .06, .03, .36))
		var h := hexa(c, r)
		h.append(h[0])
		draw_polyline(h, Color(1, 1, 1, .95) if f else (Color(COL[k].lightened(.15), .95) if main else Color(1, 1, 1, .5)), (2.6 if main else 1.6) * u, true)
		if f and (k == "run" or k == "pass"): txt(c, FACE[sit][k], 17.0 * u, Color("#12301f"))
		else: soft(c, FACE[sit][k], 17.0 * u, Color.WHITE)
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
				draw_rect(Rect2(q - Vector2(w * .5, 11 * u), Vector2(w, 22 * u)), Color("#ffd21f") if hot else Color(.02, .16, .1, .88))
				txt(q, s, 13.0 * u, Color("#12301f") if hot else Color.WHITE)
	if power >= 0:
		var b := Rect2(size.x * .36, size.y - 26 * u, size.x * .22, 10 * u)
		draw_rect(b, Color(0, 0, 0, .55))
		draw_rect(Rect2(b.position, Vector2(b.size.x * clampf(power, 0, 1), b.size.y)), Color("#ffd21f").lerp(Color("#e5391f"), clampf(power, 0, 1)))
