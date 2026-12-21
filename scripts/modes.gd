extends RefCounted
# وضع المدرب والتحديات اليومية
const D = preload("res://scripts/data.gd")
const Store = preload("res://scripts/store.gd")
const YEL := Color("#ff7a26")
const GRY := Color("#b9c6c9")
const RATS := ["pac", "ctl", "pas", "sho", "def", "sta"]
const TRN := [["att", "هجوم"], ["def", "دفاع"], ["fit", "لياقة"], ["rest", "راحة"]]
var M
var inn := false
var base: Array
var keep := {}
var mpos := "FW"
var msell := false
var sure := ""
var note := ""
func C() -> Dictionary: return M.S.car
static func key_id(k: String) -> Array: return [int(k.split("/")[0]), int(k.split("/")[1])]

# ---------- الدخول والخروج: المدرب ليه نسخة لوحده من الأندية
func enter() -> void:
	if inn or M.S.car == null: return
	inn = true
	base = D.CLUBS
	keep = {"me": M.S.me, "op": M.S.op}
	M.S.me = int(C().c)
	Store.lu = C().lu
	build()
func leave() -> void:
	if not inn: return
	inn = false
	D.CLUBS = base
	Store.lu = M.S.lu
	M.S.me = keep.me
	M.S.op = keep.op
func build() -> void:
	var L := base.duplicate(true)
	var keys := []
	for c in L.size():
		keys.append([])
		for i in L[c].squad.size():
			var p: Dictionary = L[c].squad[i]
			p.key = "%d/%d" % [c, i]
			var d := int(C().dev.get(p.key, 0))
			if d:
				for r in RATS: p[r] = clampi(int(p[r]) + d, 20, 99)
				if p.pos == "GK": p.gk = clampi(int(p.gk) + d, 20, 99)
			p.inj = int(C().inj.get(p.key, 0))
	var xk := []
	for c in L.size(): xk.append({"xi": L[c].get("xi", []).map(func(i): return L[c].squad[int(i)].key), "be": L[c].get("be", []).map(func(i): return L[c].squad[int(i)].key)})
	for k in C().get("kids", []): # الناشئين اللي اتصعّدوا
		if int(k.c) < 0: continue
		var p: Dictionary = k.p.duplicate(true)
		var d := int(C().dev.get(k.key, 0))
		for r in RATS: p[r] = clampi(int(p[r]) + d, 20, 99)
		p.inj = int(C().inj.get(k.key, 0))
		L[int(k.c)].squad.append(p)
	for k in C().mv:
		var a := key_id(k)
		var to := int(C().mv[k])
		for p in L[a[0]].squad:
			if p.key == k:
				L[a[0]].squad.erase(p)
				L[to].squad.append(p)
				break
	for c in L.size():
		var q: Dictionary = L[c]
		if not q.has("xi"): continue
		var at := {}
		for i in q.squad.size(): at[q.squad[i].key] = i
		var xi := []
		for n in xk[c].xi.size():
			var i: int = at.get(xk[c].xi[n], -1)
			xi.append(i)
		var slots: Array = D.FORMS[q.form]
		for n in xi.size():
			if xi[n] >= 0: continue
			var b := -1
			for i in q.squad.size():
				if xi.has(i) or (slots[n][0] == "GK") != (q.squad[i].pos == "GK"): continue
				if b < 0 or Store.ovr(q.squad[i]) + (30 if q.squad[i].pos == slots[n][0] else 0) > Store.ovr(q.squad[b]) + (30 if q.squad[b].pos == slots[n][0] else 0): b = i
			xi[n] = b
		q.xi = xi
		q.be = range(q.squad.size()).filter(func(i): return not xi.has(i) and (xk[c].be.has(q.squad[i].key) or C().mv.has(q.squad[i].key) or str(q.squad[i].key).begins_with("y")))
	for s in C().lu.keys(): # تشكيلة محفوظة بقت فيها لاعيبة مشيوا
		var l: Dictionary = C().lu[s]
		if l.get("n", -1) != L[int(s)].squad.size(): C().lu.erase(s)
	D.CLUBS = L
func me() -> Dictionary: return D.CLUBS[int(C().c)]
func fit() -> int: # المصابين يخرجوا من التشكيلة قبل الماتش
	var c := int(C().c)
	var sq: Array = me().squad
	var l := Store.line(c)
	var n := 0
	for s in 11:
		if int(sq[l.xi[s]].get("inj", 0)) <= 0: continue
		var b := -1
		for i in sq.size():
			if l.xi.has(i) or int(sq[i].get("inj", 0)) > 0 or (sq[i].pos == "GK") != (D.FORMS[l.f][s][0] == "GK"): continue
			var v := Store.ovr(sq[i]) + (30 if sq[i].pos == D.FORMS[l.f][s][0] else 0)
			if b < 0 or v > Store.ovr(sq[b]) + (30 if sq[b].pos == D.FORMS[l.f][s][0] else 0): b = i
		if b < 0: continue
		l.be.erase(b)
		l.xi[s] = b
		n += 1
	l.be = l.be.filter(func(i): return int(sq[i].get("inj", 0)) <= 0)
	if n:
		l.n = sq.size()
		C().lu[str(c)] = l
	return n

# ---------- الموسم
static func robin(n: int, twice: bool) -> Array:
	var a := range(n)
	a.shuffle()
	var R := []
	for r in n - 1:
		var q := []
		for k in n / 2:
			var x: int = a[k]
			var y: int = a[n - 1 - k]
			q.append([x, y] if (r + k) % 2 else [y, x])
		R.append(q)
		a.insert(1, a.pop_back())
	if twice:
		for r in n - 1: R.append(R[r].map(func(f): return [f[1], f[0]]))
	return R
func take(c: int, tr: int, s: String) -> void: # تدريب نادي تاني
	C().c = c
	M.S.me = c
	C().trust = tr
	C().lu.erase(str(c))
	C().goal = clampi(rank_of(c) + 1, 1, D.CLUBS.size() - 2)
	news(s)
	M.st.save()
	M.go("car")
func scout(c: int) -> String: # تقرير الكشاف عن الخصم
	var q: Dictionary = D.CLUBS[c]
	var l := Store.line(c)
	var xi: Array = l.xi.map(func(i): return q.squad[i])
	xi.sort_custom(func(a, b): return Store.ovr(a) > Store.ovr(b))
	var bits := []
	for p in xi.slice(0, 3): bits.append(M.nm(p) + (" (" + D.trs(p) + ")" if D.trs(p) != "" else ""))
	var d := Store.rating(c) - Store.rating(int(C().c))
	return "تقرير الكشاف: %s بيلعب %s، قوته %d. خطر: %s. %s" % [q.n, l.f, Store.rating(c), "، ".join(PackedStringArray(bits)), "أقوى منك، فكّر تقفل ورا وتلعب على المرتدة." if d >= 3 else ("أضعف منك، هاجم من الأول." if d <= -3 else "ماتش متكافئ.")]
func rank_of(c: int) -> int:
	var r := 1
	for i in D.CLUBS.size(): if Store.rating(i) > Store.rating(c): r += 1
	return r
func new_car(c: int) -> void:
	leave()
	M.S.car = {"c": c, "s": 1, "r": 0, "fx": robin(D.CLUBS.size(), D.CLUBS.size() < 12), "res": [], "money": snappedf(22.0 + maxf(0, Store.rating(c) - 76) * 3.2, .1), "trust": 60, "mv": {}, "dev": {}, "inj": {}, "lu": {}, "news": ["أهلًا بيك في %s" % D.CLUBS[c].n], "goal": 0, "gl": {}, "hist": [], "tr": "fit", "cup": null, "kids": []}
	cup_new()
	C().goal = clampi(rank_of(c) + 1, 1, D.CLUBS.size() - 2)
	enter()
	M.st.save()
func over() -> bool: return int(C().r) >= C().fx.size()
# الكأس ماشية مع الدوري: كل كام جولة دور
func sched() -> Array: return [3, 7, 11, 15] if D.CLUBS.size() >= 16 else [3, 7, 11]
func cup_new() -> void:
	var a := range(D.CLUBS.size()).filter(func(i): return i != int(C().c))
	a.shuffle()
	a = a.slice(0, int(pow(2, sched().size())) - 1)
	a.append(int(C().c))
	a.shuffle()
	C().cup = {"rd": [a], "res": []}
func cup_due() -> bool:
	if C().get("cup") == null: cup_new()
	var n: int = C().cup.rd.size() - 1
	return C().cup.rd[-1].size() > 1 and n < sched().size() and int(C().r) >= sched()[n]
func alive() -> bool: return C().cup.rd[-1].any(func(i): return int(i) == int(C().c))
func is_cup() -> bool: return cup_due() and alive()
func cup_name() -> String: return {16: "دور الـ16", 8: "ربع النهائي", 4: "نصف النهائي", 2: "النهائي"}.get(C().cup.rd[-1].size(), "الكأس")
func cup_play(sc = null, w := -1) -> void: # نتيجة ماتشي، والباقي محاكاة
	var R: Array = C().cup.rd[-1]
	var nx := []
	var rs := []
	for k in R.size() / 2:
		var x := int(R[k * 2])
		var y := int(R[k * 2 + 1])
		var mine: bool = sc != null and (x == int(C().c) or y == int(C().c))
		var g: Array = sc if mine else sim(x, y)
		var q: int = w if mine and w >= 0 else (x if g[0] > g[1] else (y if g[0] < g[1] else (x if randf() < .5 else y)))
		nx.append(q)
		rs.append([int(g[0]), int(g[1])] + (["ترجيح"] if g[0] == g[1] else []))
	C().cup.res.append(rs)
	C().cup.rd.append(nx)
	if nx.size() == 1:
		news("بطل الكأس: %s" % D.CLUBS[nx[0]].n)
		if nx[0] == int(C().c): C().hist.push_front("موسم %d: بطل الكأس" % int(C().s))
func tie() -> Variant:
	if over(): return null
	if is_cup():
		var R: Array = C().cup.rd[-1]
		for k in R.size() / 2: if int(R[k * 2]) == int(C().c) or int(R[k * 2 + 1]) == int(C().c): return [int(R[k * 2]), int(R[k * 2 + 1])]
	for f in C().fx[int(C().r)]:
		if int(f[0]) == int(C().c) or int(f[1]) == int(C().c): return [int(f[0]), int(f[1])]
	return null
func table() -> Array: return tbl(C())
static func tbl(X: Dictionary) -> Array:
	var T := []
	for i in D.CLUBS.size(): T.append({"i": i, "p": 0, "w": 0, "d": 0, "l": 0, "f": 0, "a": 0, "t": 0})
	for r in X.res.size():
		for k in X.res[r].size():
			var x: Dictionary = T[int(X.fx[r][k][0])]
			var y: Dictionary = T[int(X.fx[r][k][1])]
			var g := int(X.res[r][k][0])
			var h := int(X.res[r][k][1])
			x.p += 1; y.p += 1; x.f += g; x.a += h; y.f += h; y.a += g
			if g > h: x.w += 1; x.t += 3; y.l += 1
			elif g < h: y.w += 1; y.t += 3; x.l += 1
			else: x.d += 1; y.d += 1; x.t += 1; y.t += 1
	T.sort_custom(func(a, b): return a.t > b.t if a.t != b.t else ((a.f - a.a) > (b.f - b.a) if a.f - a.a != b.f - b.a else (a.f > b.f if a.f != b.f else a.i < b.i)))
	return T
func place() -> int:
	var T := table()
	for i in T.size(): if T[i].i == int(C().c): return i + 1
	return 0
func news(s: String) -> void:
	C().news.push_front(s)
	C().news = C().news.slice(0, 12)
static func sim(a: int, b: int) -> Array: # النتيجة من قوة التشكيلتين دلوقتي
	var po := func(l: float) -> int:
		var k := 0
		var p := exp(-l)
		var s := p
		var u := randf()
		while u > s and k < 8:
			k += 1
			p *= l / k
			s += p
		return k
	var d := Store.rating(a) - Store.rating(b)
	return [po.call(clampf(1.45 + d * .11, .25, 4)), po.call(clampf(1.15 - d * .11, .2, 4))]
func played(sc: Array, who: Array, goals: Array, w := -1, hk := []) -> String: # sc بترتيب صاحب الأرض، who مفاتيح اللي لعبوا
	var t: Array = tie()
	for k in hk:
		C().inj[k] = randi_range(2, 5)
	if is_cup():
		var q: int = w if w >= 0 else (t[0] if sc[0] > sc[1] else (t[1] if sc[0] < sc[1] else t[randi() % 2]))
		var won: bool = q == int(C().c)
		var last: bool = C().cup.rd[-1].size() == 2
		cup_play(sc, q)
		var mon := (16.0 if last else 3.5) if won else 1.0
		C().money = snappedf(float(C().money) + mon, .1)
		C().trust = clampi(int(C().trust) + ((15 if last else 4) if won else -3), 0, 100)
		news("الكأس: %s %d - %d %s" % [D.CLUBS[t[0]].n, sc[0], sc[1], D.CLUBS[t[1]].n])
		build()
		M.st.save()
		return ("إنت بطل الكأس! " if last and won else ("اتأهلت للدور اللي بعده. " if won else "خرجت من الكأس. ")) + "دخل النادي %.1f مليون" % mon
	var home: bool = t[0] == int(C().c)
	var a: int = sc[0] if home else sc[1]
	var b: int = sc[1] if home else sc[0]
	var res := []
	for f in C().fx[int(C().r)]: res.append(sc if int(f[0]) == t[0] else sim(int(f[0]), int(f[1])))
	C().res.append(res)
	var foe: String = D.CLUBS[t[1] if home else t[0]].n
	var inc := (3.2 if a > b else (1.6 if a == b else .8)) + (1.4 if home else .3)
	C().money = snappedf(float(C().money) + inc, .1)
	C().trust = clampi(int(C().trust) + (5 if a > b else (0 if a == b else -5)) + (1 if a - b >= 3 else 0), 0, 100)
	for k in goals: C().gl[k] = int(C().gl.get(k, 0)) + 1
	for k in C().inj.keys(): # الإصابات بتخف
		C().inj[k] = int(C().inj[k]) - 1
		if int(C().inj[k]) <= 0: C().inj.erase(k)
	var hurt: float = {"att": .035, "def": .035, "fit": .022, "rest": .01}[C().tr]
	var up: float = {"att": .075, "def": .075, "fit": .06, "rest": .02}[C().tr]
	for p in me().squad:
		var pl: bool = who.has(p.key)
		if pl and randf() < hurt:
			C().inj[p.key] = randi_range(1, 4)
			news("%s اتصاب وهيغيب %d ماتش" % [M.nm(p), int(C().inj[p.key])])
		var k := up * (1.0 if pl else .3) * (1.5 if (C().tr == "att" and p.pos in ["FW", "MF"]) or (C().tr == "def" and p.pos in ["DF", "GK"]) else 1.0)
		var d := int(C().dev.get(p.key, 0))
		if randf() < k * (1.0 - d * .13) and Store.ovr(p) < 97:
			C().dev[p.key] = d + 1
			if pl: news("%s اتطور وبقى %d" % [M.nm(p), Store.ovr(p) + 1])
		elif not pl and randf() < .012: C().dev[p.key] = d - 1
	news("%s %d - %d %s" % [me().n, a, b, foe])
	C().r = int(C().r) + 1
	while cup_due() and not alive(): cup_play()
	for k in C().get("kids", []):
		if int(k.c) < 0 and randf() < .16:
			for q in RATS: k.p[q] = clampi(int(k.p[q]) + 1, 20, int(k.pot))
	if int(C().r) % 3 == 0: deal()
	build()
	M.st.save()
	return "دخل النادي %.1f مليون. رضا الإدارة %d%%" % [inc, int(C().trust)]
func deal() -> void: # صفقة بين ناديين تانيين
	var a := randi() % D.CLUBS.size()
	var b := randi() % D.CLUBS.size()
	if a == b or a == int(C().c) or b == int(C().c) or D.CLUBS[a].squad.size() < 18: return
	var p: Dictionary = D.CLUBS[a].squad[randi() % D.CLUBS[a].squad.size()]
	if p.pos == "GK": return
	move(p, b)
	news("في اللعبة: %s راح %s" % [p.n, D.CLUBS[b].n])
func next_season() -> void:
	var pl := place()
	var ok := pl <= int(C().goal)
	var prize := snappedf(maxf(3.0, 44.0 - pl * (40.0 / D.CLUBS.size())), .1)
	C().hist.push_front("موسم %d: %s، المركز %d" % [int(C().s), me().n, pl])
	C().money = snappedf(float(C().money) + prize, .1)
	C().trust = clampi(int(C().trust) + (20 if ok else -25), 0, 100)
	C().s = int(C().s) + 1
	C().r = 0
	C().res = []
	C().gl = {}
	C().inj = {}
	cup_new()
	C().offers = []
	if ok and pl <= 4: # النجاح بيجيب عروض من أندية أكبر
		var mine := Store.rating(int(C().c))
		var up := range(D.CLUBS.size()).filter(func(i): return i != int(C().c) and Store.rating(i) > mine)
		up.shuffle()
		C().offers = up.slice(0, 2)
	C().fx = robin(D.CLUBS.size(), D.CLUBS.size() < 12)
	for i in 5: deal()
	news("موسم جديد. جايزة الموسم اللي فات %.1f مليون" % prize)
	build()
	C().goal = clampi(rank_of(int(C().c)) + 1, 1, D.CLUBS.size() - 2)
	M.st.save()
func window() -> bool: # السوق مفتوح أول الموسم وفي نصه
	var r := int(C().r)
	var h: int = C().fx.size() / 2
	return r < 4 or (r >= h and r < h + 3)
static func worth(p) -> float: return snappedf(2.1 * pow(1.155, Store.ovr(p) - 70), .1)
func ask(p, c: int) -> float: # النجم في ناديه غالي
	var l := Store.line(c)
	var star: bool = l.xi.any(func(i): return D.CLUBS[c].squad[i].key == p.key)
	return snappedf(worth(p) * (1.45 if star else 1.1), .1)

const KF := ["يوسف", "عمر", "آدم", "زياد", "مالك", "حمزة", "سيف", "كريم", "ياسين", "فارس", "تيم", "نوح"]
const KL := ["الصغير", "النجار", "السباعي", "الجندي", "البنا", "القاضي", "الهلالي", "الصياد", "الشاذلي", "المنسي", "الرفاعي", "العطار"]
func academy() -> void: # أربع ناشئين كل موسم، أسامي من خيال اللعبة
	if not C().has("kids"): C().kids = []
	C().kids = C().kids.filter(func(k): return int(k.c) >= 0)
	for i in 4:
		var id := randi() % 1000000
		var pos: String = ["FW", "MF", "DF", "MF", "FW", "DF", "GK"][randi() % 7]
		var b := randi_range(56, 66)
		var p := {"n": "%s %s" % [KF[randi() % KF.size()], KL[randi() % KL.size()]], "num": randi_range(40, 79), "pos": pos, "foot": "L" if randf() < .25 else "R", "look": {"sk": randi() % 5, "hs": randi() % 5, "hc": randi() % 3, "bd": 0, "h": snappedf(randf_range(.95, 1.04), .01)}, "gk": b if pos == "GK" else 20, "id": 5000 + id % 900, "key": "y/%d" % id, "kid": 1}
		for q in RATS: p[q] = clampi(b + randi_range(-5, 5) + (6 if (q == "sho" and pos == "FW") or (q == "pas" and pos == "MF") or (q == "def" and pos == "DF") else 0) - (14 if q == "def" and pos == "FW" else 0), 30, 80)
		C().kids.append({"key": p.key, "c": -1, "pot": randi_range(74, 92), "p": p})
func scr_cara() -> void:
	enter()
	var v: VBoxContainer = M.panel(.66, "الأكاديمية")
	if C().get("kids") == null:
		academy()
		M.st.save()
	v.add_child(M.para("أربع ناشئين كل موسم. بيتحسنوا وهم في الأكاديمية، ولما تصعّد حد بينزل في الدكة. أساميهم من خيال اللعبة.", 21))
	var l: Array = C().kids.filter(func(k): return int(k.c) < 0)
	if l.is_empty(): v.add_child(M.para("صعّدتهم كلهم. الدفعة الجديدة أول الموسم الجاي.", 23, YEL))
	for k in l:
		var star := "★".repeat(clampi((int(k.pot) - 70) / 5, 1, 4))
		v.add_child(M.row([M.man(k.p, func(): pass, false, "%s %d   موهبته %s" % [M.role(k.p), Store.ovr(k.p), star]), M.btn("صعّده", func():
			if me().squad.size() >= 40: return
			k.c = int(C().c)
			note = "%s بقى في الفريق الأول." % k.p.n
			finish_deal()
			M.go("cara"), true, 22)]))
		v.get_child(-1).get_child(1).size_flags_horizontal = Control.SIZE_SHRINK_END
		v.get_child(-1).get_child(1).custom_minimum_size.x = 130
	v.add_child(M.btn("رجوع", M.go.bind("car"), true))

# ---------- شاشات المدرب
func scr_car() -> void:
	if M.S.car == null:
		return M.pick("وضع المدرب", "اختار النادي اللي هتدرّبه. هتدير الفلوس واللاعيبة والمواسم:", func(): new_car(int(M.S.me)), false)
	enter()
	M.kind = "car"
	var v: VBoxContainer = M.panel(.6, "", 1)
	var t: Label = M.text("%s  |  موسم %d" % [me().n, int(C().s)], 30, Color.WHITE, true)
	v.add_child(M.row([M.crest(int(C().c), 56), t]))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if C().get("offers", []).size(): # أندية أكبر عايزاك
		v.add_child(M.para("عروض تدريب جاتلك بعد الموسم الحلو:", 24, YEL))
		for c in C().offers:
			v.add_child(M.btn("درّب %s (قوته %d)" % [D.CLUBS[int(c)].n, Store.rating(int(c))], func():
				C().offers = []
				take(int(c), 60, "بقيت مدرب %s بعد عرض رسمي" % D.CLUBS[int(c)].n)))
		v.add_child(M.btn("أفضل مع %s" % me().n, func():
			C().offers = []
			C().trust = clampi(int(C().trust) + 5, 0, 100)
			news("رفضت العروض وكمّلت مع %s، والإدارة فرحانة" % me().n)
			M.st.save()
			M.go("car"), false, 22))
	if int(C().trust) <= 0:
		v.add_child(M.para("الإدارة استغنت عنك. اختار نادي تاني يكمّل معاك.", 26, YEL))
		for i in 3:
			var c: int = (int(C().c) + 3 + i * 5) % D.CLUBS.size()
			v.add_child(M.btn(D.CLUBS[c].n, func(): take(c, 55, "بقيت مدرب %s" % D.CLUBS[c].n)))
		v.add_child(M.btn("رجوع", M.go.bind("home")))
		return
	v.add_child(M.para("المركز %d من %d  |  المطلوب: المركز %d أو أحسن\nالفلوس %.1f مليون  |  رضا الإدارة %d%%" % [place(), D.CLUBS.size(), int(C().goal), float(C().money), int(C().trust)], 23, YEL))
	if over():
		v.add_child(M.text("الموسم خلص في المركز %d%s" % [place(), "، إنت البطل!" if place() == 1 else ""], 28, Color.WHITE, true))
		v.add_child(M.btn("ابدأ الموسم اللي بعده", func():
			next_season()
			M.go("car"), true, 32))
	else:
		var f: Array = tie()
		v.add_child(M.text(("الكأس، %s: %s ضد %s" % [cup_name(), D.CLUBS[f[0]].n, D.CLUBS[f[1]].n]) if is_cup() else "الجولة %d من %d: %s ضد %s" % [int(C().r) + 1, C().fx.size(), D.CLUBS[f[0]].n, D.CLUBS[f[1]].n], 24, YEL if is_cup() else Color.WHITE, true))
		var fo: int = f[1] if f[0] == int(C().c) else f[0]
		v.add_child(M.para(scout(fo), 20, Color.WHITE))
		v.add_child(M.btn("أدِر الماتش من على الخط", func():
			M.kind = "car"
			M.coach = true
			M.go("pre"), true, 32))
		v.add_child(M.row([M.btn("العب بنفسك", func():
			M.kind = "car"
			M.coach = false
			M.go("pre"), false, 24), M.btn("حاكي النتيجة", func():
			fit()
			var l := Store.line(int(C().c))
			note = played(sim(f[0], f[1]), l.xi.map(func(i): return me().squad[i].key), [])
			M.go("car"), false, 24)]))
	if note != "": v.add_child(M.para(note, 20, Color.WHITE))
	note = ""
	v.add_child(M.row([M.btn("التشكيلة", func(): M.open_line(int(C().c))), M.btn("السوق" if window() else "السوق (مقفول)", M.go.bind("carm")), M.btn("الترتيب", M.go.bind("cart"))]))
	v.add_child(M.row([M.btn("الكأس", M.go.bind("carc"))]))
	v.add_child(M.small("تركيز التدريب"))
	v.add_child(M.tabs(TRN, C().tr, func(x):
		C().tr = x
		M.st.save()))
	var hurt: Array = me().squad.filter(func(p): return int(p.get("inj", 0)) > 0)
	if hurt.size(): v.add_child(M.para("مصابين: " + "، ".join(PackedStringArray(hurt.map(func(p): return "%s (%d)" % [M.nm(p), int(p.inj)]))), 20, Color("#ff9d7a")))
	v.add_child(M.small("الأخبار"))
	for s in C().news.slice(0, 6): v.add_child(M.para(s, 19))
	v.add_child(M.row([M.btn("مشوار جديد" if sure != "new" else "متأكد؟ هيتمسح", func():
		if sure != "new":
			sure = "new"
			return M.go("car")
		sure = ""
		leave()
		M.S.car = null
		M.st.save()
		M.go("car"), false, 22), M.btn("رجوع", M.go.bind("home"))]))
func scr_carc() -> void:
	enter()
	var v: VBoxContainer = M.panel(.66, "الكأس")
	cup_due()
	var K: Dictionary = C().cup
	if K.rd[-1].size() == 1: v.add_child(M.text("البطل: %s" % D.CLUBS[int(K.rd[-1][0])].n, 32, YEL, true))
	elif not alive(): v.add_child(M.text("خرجت من الكأس", 26, YEL, true))
	else: v.add_child(M.text("%s بعد الجولة %d من الدوري" % [cup_name(), sched()[K.rd.size() - 1]], 24, YEL, true))
	for i in range(K.rd.size() - 1, -1, -1):
		var R: Array = K.rd[i]
		if R.size() < 2: continue
		v.add_child(M.small({16: "دور الـ16", 8: "ربع النهائي", 4: "نصف النهائي", 2: "النهائي"}[R.size()]))
		for k in R.size() / 2:
			var mine: bool = int(R[k * 2]) == int(C().c) or int(R[k * 2 + 1]) == int(C().c)
			v.add_child(M.text(M.score_txt(int(R[k * 2]), int(R[k * 2 + 1]), K.res[i][k] if i < K.res.size() else null), 21, YEL if mine else Color.WHITE))
	v.add_child(M.btn("رجوع", M.go.bind("car"), true))
func scr_cart() -> void:
	enter()
	var v: VBoxContainer = M.panel(.76, "الترتيب")
	var g := GridContainer.new()
	g.columns = 8
	g.add_theme_constant_override("h_separation", 20)
	for h in ["", "النادي", "لعب", "فوز", "تعادل", "خسارة", "فرق", "نقاط"]: g.add_child(M.text(h, 20, GRY))
	var T := table()
	for k in T.size():
		var r: Dictionary = T[k]
		var c := YEL if r.i == int(C().c) else Color.WHITE
		g.add_child(M.text(str(k + 1), 22, c))
		var n: Label = M.text(D.CLUBS[r.i].n, 22, c, r.i == int(C().c))
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(n)
		for x in [r.p, r.w, r.d, r.l, r.f - r.a, r.t]: g.add_child(M.text(str(x), 22, c))
	v.add_child(g)
	var gl: Array = C().gl.keys()
	gl.sort_custom(func(a, b): return int(C().gl[a]) > int(C().gl[b]))
	if gl.size(): v.add_child(M.text("هدافين فريقك", 24, GRY))
	for k in gl.slice(0, 5):
		for p in me().squad: if p.key == k: v.add_child(M.text("%s  %d" % [p.n, int(C().gl[k])], 22))
	for h in C().hist.slice(0, 6): v.add_child(M.text(h, 20, GRY))
	v.add_child(M.btn("رجوع", M.go.bind("car"), true))
func scr_carm() -> void:
	enter()
	var v: VBoxContainer = M.panel(.8, "السوق  |  معاك %.1f مليون" % float(C().money))
	v.add_child(M.tabs([[false, "اشتري"], [true, "بيع"]], msell, func(x):
		msell = x
		sure = ""
		M.go("carm")))
	if not window(): v.add_child(M.para("السوق بيفتح أول 4 جولات وفي نص الموسم. تقدر تتفرج بس.", 22, YEL))
	if note != "": v.add_child(M.para(note, 22, YEL))
	note = ""
	var mc := int(C().c)
	if msell:
		var L: Array = me().squad.duplicate()
		L.sort_custom(func(a, b): return Store.ovr(a) > Store.ovr(b))
		for p in L:
			var off := snappedf(worth(p) * (.82 + fmod(absf(hash(p.key + str(int(C().r)))) * .0001, .28)), .1)
			v.add_child(M.man(p, func():
				if not window(): return
				var gks: int = me().squad.filter(func(q): return q.pos == "GK").size()
				if me().squad.size() <= 16 or (p.pos == "GK" and gks < 2):
					note = "مينفعش تبيع أكتر من كده، الفريق هينقص."
					return M.go("carm")
				if sure != p.key:
					sure = p.key
					return M.go("carm")
				var to := mc
				while to == mc: to = randi() % D.CLUBS.size()
				move(p, to)
				C().money = snappedf(float(C().money) + off, .1)
				note = "بعت %s لـ%s بـ%.1f مليون" % [M.nm(p), D.CLUBS[to].n, off]
				finish_deal(), sure == p.key, "%s %d  |  %s %.1f مليون" % [M.role(p), Store.ovr(p), "متأكد تبيع بـ" if sure == p.key else "عرض", off]))
	else:
		v.add_child(M.tabs([["FW", "هجوم"], ["MF", "وسط"], ["DF", "دفاع"], ["GK", "حراس"]], mpos, func(x):
			mpos = x
			sure = ""
			M.go("carm")))
		var L := []
		for c in D.CLUBS.size():
			if c == mc: continue
			for p in D.CLUBS[c].squad: if p.pos == mpos: L.append([p, c, ask(p, c)])
		L.sort_custom(func(a, b): return Store.ovr(a[0]) > Store.ovr(b[0]) if Store.ovr(a[0]) != Store.ovr(b[0]) else a[2] < b[2])
		var can: Array = L.filter(func(q): return q[2] <= float(C().money)).slice(0, 26)
		var dear: Array = L.filter(func(q): return q[2] > float(C().money)).slice(0, 6)
		if can.is_empty(): v.add_child(M.para("فلوسك مش مكفية لحد في المركز ده.", 22))
		for q in can + dear:
			var p: Dictionary = q[0]
			v.add_child(M.man(p, func():
				if not window(): return
				if q[2] > float(C().money):
					note = "فلوسك مش مكفية لـ%s" % M.nm(p)
					return M.go("carm")
				if me().squad.size() >= 40 or D.CLUBS[q[1]].squad.size() <= 16:
					note = "الصفقة دي مش متاحة."
					return M.go("carm")
				if sure != p.key:
					sure = p.key
					return M.go("carm")
				C().money = snappedf(float(C().money) - q[2], .1)
				move(p, mc)
				note = "اشتريت %s بـ%.1f مليون. هتلاقيه في الدكة." % [M.nm(p), q[2]]
				finish_deal(), sure == p.key, "%d  |  %s  |  %s%.1f مليون" % [Store.ovr(p), D.CLUBS[q[1]].n, "متأكد؟ " if sure == p.key else "", q[2]]))
	v.add_child(M.btn("رجوع", M.go.bind("car"), true))
func move(p: Dictionary, to: int) -> void:
	if str(p.key).begins_with("y"):
		for k in C().kids: if k.key == p.key: k.c = to
		return
	if key_id(p.key)[0] == to: C().mv.erase(p.key)
	else: C().mv[p.key] = to
func finish_deal() -> void:
	sure = ""
	news("في اللعبة: " + note)
	var l = C().lu.get(str(int(C().c)))
	var keys := {}
	if l: keys = {"xi": l.xi.map(func(i): return me().squad[int(i)].key), "be": l.be.map(func(i): return me().squad[int(i)].key), "f": l.f}
	C().lu.erase(str(int(C().c)))
	build()
	if keys.size(): # نرجّع تشكيلته لو كلها لسه موجودة
		var at := {}
		for i in me().squad.size(): at[me().squad[i].key] = i
		if keys.xi.all(func(k): return at.has(k)):
			var xi: Array = keys.xi.map(func(k): return at[k])
			C().lu[str(int(C().c))] = {"f": keys.f, "xi": xi, "be": range(me().squad.size()).filter(func(i): return not xi.has(i) and (keys.be.has(me().squad[i].key) or C().mv.has(me().squad[i].key) or str(me().squad[i].key).begins_with("y"))), "n": me().squad.size()}
	M.st.save()
	M.go("carm")

# ---------- التحديات اليومية
const CH := [
	{"n": "اقلبها", "d": "خسران 0-1 والدقيقة 80", "from": {"m": 80, "a": 0, "b": 1}, "s": ["اتعادل", "اكسب", "اكسب بفرق هدفين"], "g": ["d", "w", "w2"]},
	{"n": "اقفل الماتش", "d": "كسبان 1-0 والدقيقة 75، والخصم ضاغط", "from": {"m": 75, "a": 1, "b": 0, "first": 1}, "s": ["متخسرش", "اكسب", "اكسب من غير ما يدخل فيك"], "g": ["d", "w", "c"], "op": 2},
	{"n": "نص ساعة", "d": "0-0 والدقيقة 60", "from": {"m": 60, "a": 0, "b": 0}, "s": ["سجّل هدف", "اكسب", "اكسب بفرق هدفين"], "g": ["g1", "w", "w2"]},
	{"n": "قناص", "d": "5 ضربات حرة", "fk": 5, "s": ["هدف", "هدفين", "أربع أهداف"], "g": ["f1", "f2", "f4"]},
	{"n": "عشر لاعيبة", "d": "ناقص لاعب، 0-0 والدقيقة 70", "from": {"m": 70, "a": 0, "b": 0}, "ten": true, "s": ["متخسرش", "اكسب", "اكسب من غير ما يدخل فيك"], "g": ["d", "w", "c"]},
	{"n": "ليلة مطر", "d": "ملعب الحي مبلول، 0-0 والدقيقة 60", "from": {"m": 60, "a": 0, "b": 0}, "wet": true, "place": 2, "s": ["متخسرش", "اكسب", "سجّل 3 أهداف"], "g": ["d", "w", "g3"]},
	{"n": "ركلات الترجيح", "d": "إنت والحارس والجمهور", "pens": true, "s": ["اكسب", "اكسب وحارسك يصدّ", "متضيّعش ولا ركلة"], "g": ["w", "ps", "pm"]},
	{"n": "قدام الأقوى", "d": "ضد أقوى نادي، 0-0 والدقيقة 55", "from": {"m": 55, "a": 0, "b": 0}, "top": true, "s": ["متخسرش", "اكسب", "اكسب بفرق هدفين"], "g": ["d", "w", "w2"]}]
const UNL := [0, 4, 10, 18, 30]
const BN := ["أبيض", "أصفر", "برتقالي", "نعناعي", "دهبي"]
static func today() -> String: return Time.get_date_string_from_system()
func daily() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash(today())
	var a := range(CH.size())
	for i in range(a.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var x = a[i]
		a[i] = a[j]
		a[j] = x
	return a.slice(0, 3)
func got(k: int) -> int: return int(M.S.ch.done.get("%s/%d" % [today(), k], 0))
func scr_chal() -> void:
	var v: VBoxContainer = M.panel(.66, "تحديات النهارده")
	v.add_child(M.text("معاك %d نجمة. بكرة تلات تحديات جديدة." % int(M.S.ch.stars), 23, YEL))
	for k in daily():
		var c: Dictionary = CH[k]
		var s := got(k)
		var b: Button = M.btn("%s  %s\\n%s".replace("\\n", "\n") % [c.n, "★".repeat(s) + "☆".repeat(3 - s), c.d], func():
			M.kind = "chal"
			M.chal = k
			M.start(), s == 3, 25)
		v.add_child(b)
		v.add_child(M.para("★ %s   ★★ %s   ★★★ %s" % c.s, 18))
	v.add_child(M.small("كور بتفتح بالنجوم"))
	var r := []
	for i in UNL.size():
		var open: bool = int(M.S.ch.stars) >= UNL[i]
		r.append(M.btn(BN[i] if open else "%d ★" % UNL[i], func():
			if not open: return
			M.S.set.ball = i
			M.apply()
			M.st.save()
			M.go("chal"), int(M.S.set.ball) == i, 21))
	v.add_child(M.row(r))
	v.add_child(M.btn("رجوع", M.go.bind("home")))
func stars(k: int, G: Dictionary) -> int:
	var m = G.m
	var a: int = m.T[0].score
	var b: int = m.T[1].score
	var c: Dictionary = CH[k]
	var f: Dictionary = c.get("from", {"a": 0, "b": 0})
	var sum := func(x): return x.reduce(func(p, q): return p + q, 0)
	var pa: int = sum.call(m.T[0].pens)
	var pb: int = sum.call(m.T[1].pens)
	var w: bool = a > b or (m.pk and pa > pb)
	var n := 0
	for i in 3:
		var ok: bool = {"d": a >= b, "w": w, "w2": a - b >= 2, "c": w and b == int(f.b), "g1": a - int(f.a) >= 1, "g3": a >= 3, "f1": G.get("fok", 0) >= 1, "f2": G.get("fok", 0) >= 2, "f4": G.get("fok", 0) >= 4, "ps": w and int(m.T[0].st.saves) > 0, "pm": w and not m.T[0].pens.has(0)}[c.g[i]]
		if ok: n = i + 1
	var key := "%s/%d" % [today(), k]
	var was := int(M.S.ch.done.get(key, 0))
	if n > was:
		M.S.ch.stars = int(M.S.ch.stars) + n - was
		M.S.ch.done[key] = n
		M.st.save()
	return n
