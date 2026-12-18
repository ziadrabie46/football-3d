extends RefCounted
# نجم واحد: لاعب باسمك وشكلك، بيبدأ من الدكة ويكبر ماتش بماتش
const D = preload("res://scripts/data.gd")
const Store = preload("res://scripts/store.gd")
const Modes = preload("res://scripts/modes.gd")
const YEL := Color("#ffd21f")
const GRY := Color("#b9c6c9")
const RT := ["pac", "sho", "pas", "ctl", "def", "sta"]
const NAMES := ["كابتن الحارة", "الفنان", "الصاروخ", "الموهوب", "الجناح الطاير"]
const AIM := {"FW": [["سجّل هدف", "g", 1], ["سدد مرتين على المرمى", "so", 2], ["اعمل هدف أو صناعة", "ga", 1]], "MF": [["اصنع هدف", "a", 1], ["10 باصات صح", "ps", 10], ["اقطع الكورة مرتين", "tk", 2]], "DF": [["اقطع الكورة 3 مرات", "tk", 3], ["8 باصات صح", "ps", 8], ["متدخلش فيكم أهداف", "cs", 1]]}
var M
var inn := false
var base: Array
var keep := {}
var note := ""
var sure := false
var draft = null
func X() -> Dictionary: return M.S.star
func fresh() -> Dictionary: return {"n": NAMES[0], "num": 10, "pos": "FW", "foot": "R", "look": {"sk": 2, "hs": 1, "hc": 0, "bd": 0, "h": 1.0, "fc": 0, "bl": 1, "ls": 0, "tt": 0}, "pac": 68, "sho": 66, "pas": 65, "ctl": 67, "def": 55, "sta": 66, "gk": 20, "id": 777, "key": "star"}
func enter() -> void:
	if inn or M.S.star == null: return
	inn = true
	base = D.CLUBS
	keep = {"me": M.S.me, "op": M.S.op, "lu": Store.lu}
	build()
func build() -> void:
	var L := base.duplicate(true)
	var c := int(X().c)
	L[c].squad.append(X().p.duplicate(true))
	D.CLUBS = L
	M.S.me = c
	var l := {}
	Store.lu = l
	var q := Store.line(c)
	var i: int = L[c].squad.size() - 1
	var b := -1 # مكانه: أضعف واحد في نفس مركزه
	for s in 11:
		if D.FORMS[q.f][s][0] != X().p.pos: continue
		if b < 0 or Store.ovr(L[c].squad[q.xi[s]]) < Store.ovr(L[c].squad[q.xi[b]]): b = s
	q.be.erase(i)
	q.be.push_front(q.xi[b])
	q.xi[b] = i
	q.n = L[c].squad.size()
	l[str(c)] = q
func leave() -> void:
	if not inn: return
	inn = false
	D.CLUBS = base
	Store.lu = keep.lu
	M.S.me = keep.me
	M.S.op = keep.op
func ovr() -> int: return Store.ovr(X().p)
func level() -> int: return 0 if int(X().tr) < 35 else (1 if int(X().tr) < 60 else 2) # دكة، تبادل، أساسي
func over() -> bool: return int(X().r) >= X().fx.size()
func tie() -> Variant:
	if over(): return null
	for f in X().fx[int(X().r)]:
		if int(f[0]) == int(X().c) or int(f[1]) == int(X().c): return [int(f[0]), int(f[1])]
	return null
func place() -> int:
	var T := Modes.tbl(X())
	for i in T.size(): if T[i].i == int(X().c): return i + 1
	return 0
func from() -> Dictionary: # بداية الماتش حسب مكانته
	var l := level()
	if l == 2: return {}
	var t: Array = tie()
	var mn := 46 if l == 1 else 65
	var s := Modes.sim(t[0], t[1])
	var f := func(x: int) -> int:
		var k := 0
		for i in x: if randf() < mn / 90.0: k += 1
		return k
	var h: bool = t[0] == int(X().c)
	var a := [f.call(s[0]), f.call(s[1])]
	return {"m": mn, "a": a[0] if h else a[1], "b": a[1] if h else a[0], "first": randi() % 2}
func aim(m, st: Dictionary) -> Array: # [الوصف، اتحقق؟]
	var q: Array = AIM[X().p.pos][int(X().r) % 3]
	var v: int = int(st.g) + int(st.a) if q[1] == "ga" else (1 if int(m.T[1].score) == int(st.b0) else 0) if q[1] == "cs" else int(st.get(q[1], 0))
	return [q[0], v >= int(q[2])]
static func rate(st: Dictionary, win: int) -> float: return clampf(6.1 + st.g * 1.15 + st.a * .8 + st.so * .18 + st.tk * .22 + minf(1.1, st.ps * .07) - st.ms * .05 + win * .3, 4.0, 10.0)
func finish(sc: Array, st: Dictionary, m) -> String:
	var t: Array = tie()
	var h: bool = t[0] == int(X().c)
	var a: int = sc[0] if h else sc[1]
	var b: int = sc[1] if h else sc[0]
	var r := rate(st, signi(a - b))
	var q := aim(m, st)
	var xp := maxi(1, roundi((r - 5.4) * 1.6)) + (2 if q[1] else 0)
	var was := level()
	var res := []
	for f in X().fx[int(X().r)]: res.append(sc if int(f[0]) == t[0] else Modes.sim(int(f[0]), int(f[1])))
	X().res.append(res)
	X().r = int(X().r) + 1
	X().xp = int(X().xp) + xp
	X().tr = clampi(int(X().tr) + roundi((r - 6.2) * 7.0), 0, 100)
	X().ap = int(X().ap) + 1
	X().g = int(X().g) + int(st.g)
	X().a = int(X().a) + int(st.a)
	X().sg = int(X().sg) + int(st.g)
	X().rt.append(snappedf(r, .1))
	X().rt = X().rt.slice(-8)
	var s := "تقييمك %.1f  |  %s: %s  |  +%d نقطة تطوير" % [r, q[0], "تم" if q[1] else "متحققش", xp]
	if level() > was: s += "\n" + ["", "المدرب بدأ يعتمد عليك: هتنزل من أول الشوط التاني!", "بقيت أساسي في الفريق!"][level()]
	elif level() < was: s += "\nالمدرب زعلان شوية، لازم ترجع مستواك."
	M.st.save()
	return s
func cost(v: int) -> int: return 1 + maxi(0, (v - 64) / 7)
# ---------- الشاشات
func scr_star() -> void:
	if M.S.star == null:
		if draft == null: draft = fresh()
		return scr_make()
	enter()
	M.kind = "star"
	var p: Dictionary = X().p
	var v: VBoxContainer = M.panel(.58, "", 1)
	var t: Label = M.text("%s  |  قوتك %d" % [p.n, ovr()], 30, Color.WHITE, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(M.row([M.crest(int(X().c), 56), t]))
	v.add_child(M.para("%s، %s  |  موسم %d، المركز %d\nماتشات %d  |  أهداف %d  |  صناعة %d\nثقة المدرب %d%%: %s" % [D.CLUBS[int(X().c)].n, D.POSN[p.pos], int(X().s), place(), int(X().ap), int(X().g), int(X().a), int(X().tr), ["بتبدأ من الدكة وتنزل الدقيقة 65", "بتنزل من أول الشوط التاني", "أساسي"][level()]], 22, YEL))
	if over():
		v.add_child(M.text("الموسم خلص. سجّلت %d هدف" % int(X().sg), 26, Color.WHITE, true))
		v.add_child(M.para("العروض اللي جتلك. اختار هتكمّل فين:", 22))
		v.add_child(M.btn("كمّل مع %s" % D.CLUBS[int(X().c)].n, next.bind(int(X().c)), true, 26))
		for c in offers(): v.add_child(M.btn("%s  %d" % [D.CLUBS[c].n, Store.rating(c)], next.bind(c), false, 26))
	else:
		var f: Array = tie()
		v.add_child(M.text("الجولة %d من %d: %s ضد %s" % [int(X().r) + 1, X().fx.size(), D.CLUBS[f[0]].n, D.CLUBS[f[1]].n], 23, Color.WHITE, true))
		v.add_child(M.para("المطلوب منك: " + str(AIM[p.pos][int(X().r) % 3][0]), 21, Color.WHITE))
		v.add_child(M.btn("انزل الملعب", M.start, true, 34))
	if note != "": v.add_child(M.para(note, 21, Color.WHITE))
	note = ""
	v.add_child(M.small("طوّر نفسك: معاك %d نقطة" % int(X().xp)))
	for q in [RT.slice(0, 3), RT.slice(3, 6)]:
		v.add_child(M.row(q.map(func(k):
			var c := cost(int(p[k]))
			return M.btn("%s %d\n+1 بـ%d" % [D.RAT[k], int(p[k]), c], func():
				if int(X().xp) < c or int(p[k]) >= 97: return
				X().xp = int(X().xp) - c
				p[k] = int(p[k]) + 1
				build()
				M.st.save()
				M.go("star"), int(X().xp) >= c, 20))))
	v.add_child(M.row([M.btn("الترتيب", M.go.bind("startab"), false, 22), M.btn("مشوار جديد" if not sure else "متأكد؟ هيتمسح", func():
		if not sure:
			sure = true
			return M.go("star")
		sure = false
		leave()
		M.S.star = null
		M.st.save()
		M.go("star"), false, 22), M.btn("رجوع", M.go.bind("home"), false, 22)]))
func scr_startab() -> void:
	var v: VBoxContainer = M.panel(.6, "الترتيب")
	var T := Modes.tbl(X())
	for k in T.size():
		var r: Dictionary = T[k]
		var c := YEL if r.i == int(X().c) else Color.WHITE
		var n: Label = M.text("%d  %s" % [k + 1, D.CLUBS[r.i].n], 22, c, r.i == int(X().c))
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(M.row([n, M.text("لعب %d" % r.p, 20, GRY), M.text("%d نقطة" % r.t, 22, c)]))
	for h in X().hist: v.add_child(M.text(h, 20, GRY))
	v.add_child(M.btn("رجوع", M.go.bind("star"), true))
func offers() -> Array: # أندية أقوى شوية من مستواك، وثابتة لنفس الموسم
	var l := range(D.CLUBS.size()).filter(func(i): return i != int(X().c))
	var w: float = ovr() + 6 + int(X().sg) * .4
	l.sort_custom(func(a, b): return absf(Store.rating(a) - w) < absf(Store.rating(b) - w))
	return l.slice(0, 3)
func next(c: int) -> void:
	X().hist.push_front("موسم %d: %s، %d هدف" % [int(X().s), D.CLUBS[int(X().c)].n, int(X().sg)])
	X().hist = X().hist.slice(0, 8)
	if c != int(X().c): X().tr = 40
	X().c = c
	X().s = int(X().s) + 1
	X().r = 0
	X().res = []
	X().sg = 0
	X().xp = int(X().xp) + 4
	X().fx = Modes.robin(D.CLUBS.size(), D.CLUBS.size() < 12)
	build()
	M.st.save()
	M.go("star")
func scr_make() -> void:
	M.kind = "star"
	var p: Dictionary = draft
	var v: VBoxContainer = M.panel(.56, "نجم واحد", 1)
	v.add_child(M.para("اعمل لاعبك، وابدأ من الدكة لحد ما تبقى نجم الفريق. بتتحكم فيه هو بس.", 21))
	v.add_child(M.small("اسمك"))
	v.add_child(M.field(p.n, func(x): if str(x).strip_edges() != "": p.n = str(x).strip_edges()))
	v.add_child(M.row([M.btn("اسم تاني", func():
		p.n = NAMES[(NAMES.find(p.n) + 1) % NAMES.size()]
		M.go("star"), false, 22), M.btn("رقم -", func():
		p.num = posmod(int(p.num) - 2, 99) + 1
		M.go("star"), false, 22), M.text(str(int(p.num)), 34, YEL, true), M.btn("رقم +", func():
		p.num = int(p.num) % 99 + 1
		M.go("star"), false, 22)]))
	var set_ := func(k: String, x):
		if k in ["pos", "foot"]: p[k] = x
		else: p.look[k] = x
		if k == "pos":
			p.sho = {"FW": 69, "MF": 63, "DF": 52}[x]
			p.pas = {"FW": 62, "MF": 69, "DF": 62}[x]
			p.def = {"FW": 42, "MF": 60, "DF": 70}[x]
		M.go("star")
	v.add_child(M.tabs([["FW", "هجوم"], ["MF", "وسط"], ["DF", "دفاع"]], p.pos, func(x): set_.call("pos", x)))
	v.add_child(M.tabs([["R", "رجله اليمين"], ["L", "رجله الشمال"]], p.foot, func(x): set_.call("foot", x)))
	for q in [["البشرة", "sk", D.SKINS], ["لون الشعر", "hc", D.HAIRC]]:
		v.add_child(M.small(q[0]))
		var r := []
		for i in q[2].size():
			var b: Button = M.btn("", func(): set_.call(q[1], i))
			var s := StyleBoxFlat.new()
			s.bg_color = Color(q[2][i])
			s.set_corner_radius_all(10)
			if int(p.look[q[1]]) == i:
				s.set_border_width_all(5)
				s.border_color = YEL
			for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, s)
			b.custom_minimum_size.y = 52
			r.append(b)
		v.add_child(M.row(r))
	v.add_child(M.row([M.btn("قصة تانية", func(): set_.call("hs", (int(p.look.hs) + 1) % 7), false, 22), M.btn("دقن تانية", func(): set_.call("bd", (int(p.look.bd) + 1) % 4), false, 22), M.btn("وش تاني", func(): set_.call("fc", (int(p.look.get("fc", 0)) + 1) % 8), false, 22), M.btn("أقصر", func(): set_.call("h", maxf(.92, float(p.look.h) - .02)), false, 22), M.btn("أطول", func(): set_.call("h", minf(1.08, float(p.look.h) + .02)), false, 22)]))
	v.add_child(M.row([M.btn(["رفيع", "جسم عادي", "قوي"][int(p.look.get("bl", 1))], func(): set_.call("bl", (int(p.look.get("bl", 1)) + 1) % 3), false, 22), M.btn(["كم قصير", "كم طويل"][int(p.look.get("ls", 0))], func(): set_.call("ls", 1 - int(p.look.get("ls", 0))), false, 22), M.btn(["من غير وشم", "وشم شمال", "وشم يمين"][int(p.look.get("tt", 0))], func(): set_.call("tt", (int(p.look.get("tt", 0)) + 1) % 3), false, 22)]))
	v.add_child(M.small("ناديك الأول: %s" % D.CLUBS[int(M.S.me)].n))
	v.add_child(M.row([M.btn("النادي اللي قبله", func():
		M.S.me = posmod(int(M.S.me) - 1, D.CLUBS.size())
		M.go("star"), false, 22), M.btn("النادي اللي بعده", func():
		M.S.me = (int(M.S.me) + 1) % D.CLUBS.size()
		M.go("star"), false, 22)]))
	v.add_child(M.row([M.btn("ابدأ المشوار", func():
		if M.S.op == M.S.me: M.S.op = (int(M.S.me) + 1) % D.CLUBS.size()
		M.S.star = {"p": p, "c": int(M.S.me), "s": 1, "r": 0, "fx": Modes.robin(D.CLUBS.size(), D.CLUBS.size() < 12), "res": [], "tr": 22, "xp": 3, "g": 0, "a": 0, "sg": 0, "ap": 0, "rt": [], "hist": []}
		draft = null
		M.st.save()
		M.go("star"), true, 30), M.btn("رجوع", M.go.bind("home"))]))
