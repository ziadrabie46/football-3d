extends RefCounted
# الحفظ والدوري والكأس والتشكيلة
const D = preload("res://scripts/data.gd")
const PATH := "user://save.json"
const RN := ["ربع النهائي", "نصف النهائي", "النهائي"]
var S := {"me": 0, "op": 3, "k1": "h", "k2": "h", "form": "4-3-3", "lg": null, "cup": null, "hon": [], "set": {"minute": 3, "spd": 1, "diff": 0, "time": 2, "cam": 1, "zoom": 1, "snd": 1, "rep": 1, "low": 0, "aP": 2, "lefty": 0, "pad": 1, "talk": 1}, "v": 2, "ed": {}}
func load_all() -> void:
	if not FileAccess.file_exists(PATH): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		for k in d:
			if k == "set":
				for q in d.set:
					if S.set.has(q): S.set[q] = int(d.set[q])
			elif S.has(k): S[k] = d[k]
		if int(d.get("v", 1)) < 2: # تحديث قديم: الليل والكاميرا التلفزيونية هما الأساس
			S.set.time = 2
			S.set.cam = 1
		S.v = 2
	S.me = int(S.me) % 8
	S.op = int(S.op) % 8
	if not D.FORMS.has(S.form): S.form = "4-3-3"
	if not S.ed is Dictionary: S.ed = {}
	for c in S.ed: ed_apply(int(c))
func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(S))

# تعديلات الفرق: بنحفظ اللي اتغيّر بس، والأصل محفوظ علشان الرجوع
static var orig := {}
func ed_apply(c: int) -> void:
	if c < 0 or c > 7: return
	if not orig.has(c): orig[c] = D.CLUBS[c].duplicate(true)
	var q: Dictionary = orig[c].duplicate(true)
	var e = S.ed.get(str(c))
	if e is Dictionary:
		for k in e:
			var x = e[k]
			var a: PackedStringArray = str(k).split("/")
			if a.size() == 2:
				var i := int(a[0])
				if i < 0 or i >= q.squad.size(): continue
				var o: Dictionary = q.squad[i]
				var kk := a[1]
				if kk.begins_with("look."):
					o = o.look
					kk = kk.substr(5)
				if o.has(kk): o[kk] = (float(x) if kk == "h" else int(x)) if not x is String else (x if x.strip_edges() != "" else o[kk])
			elif k in ["n", "s"]: q[k] = x if str(x).strip_edges() != "" else q[k]
			elif str(k).begins_with("h") and str(k).length() == 2:
				var j := int(str(k)[1])
				q.h[j] = int(x) if j == 4 else x
	D.CLUBS[c] = q
func ed_set(c: int, i: int, k: String, x) -> void:
	if not S.ed.has(str(c)): S.ed[str(c)] = {}
	S.ed[str(c)][k if i < 0 else "%d/%s" % [i, k]] = x
	ed_apply(c)
	save()
func ed_reset(c: int) -> void:
	S.ed.erase(str(c))
	ed_apply(c)
	save()

static func ovr(p) -> int:
	var v := 0.0
	match p.pos:
		"GK": v = p.gk
		"DF": v = p.def * .5 + p.pac * .2 + p.sta * .12 + p.pas * .1 + p.ctl * .08
		"MF": v = p.pas * .36 + p.ctl * .28 + p.pac * .12 + p.sta * .14 + p.sho * .1
		_: v = p.sho * .42 + p.pac * .28 + p.ctl * .22 + p.pas * .08
	return floori(v + .5)
static func auto_xi(c: int, f: String) -> Array:
	var sq = D.CLUBS[c].squad
	var xi := []
	for s in D.FORMS[f]:
		var b := -1
		var bv := -1
		for i in sq.size():
			if xi.has(i): continue
			var v := ovr(sq[i]) + (100 if sq[i].pos == s[0] else (40 if s[0] != "GK" and sq[i].pos != "GK" else 0))
			if v > bv:
				bv = v
				b = i
		xi.append(b)
	return xi
static func side(c: int, f: String) -> Dictionary:
	var sq = D.CLUBS[c].squad
	var xi := auto_xi(c, f)
	var be := []
	for i in sq.size():
		if not xi.has(i): be.append(sq[i])
	return {"xi": xi.map(func(i): return sq[i]), "bench": be, "slots": D.FORMS[f]}
static func rating(c: int) -> int:
	var t := 0
	for i in auto_xi(c, "4-3-3"): t += ovr(D.CLUBS[c].squad[i])
	return roundi(t / 11.0)
static func kit(c: int, k: String) -> Dictionary:
	var q = D.CLUBS[c][k]
	return {"c1": q[0], "c2": q[1], "c3": q[2], "so": q[3], "pat": q[4]}
static func dist(a: String, b: String) -> float:
	var x := Color(a)
	var y := Color(b)
	return Vector3(x.r - y.r, x.g - y.g, x.b - y.b).length() * 255.0
static func kits(a: int, ka: String, b: int, kb: String) -> Array: # لو الألوان قريبة حد يلبس الاحتياطي
	var o := {"h": "a", "a": "h"}
	for p in [[ka, kb], [ka, o[kb]], [o[ka], kb], [o[ka], o[kb]]]:
		if dist(kit(a, p[0]).c1, kit(b, p[1]).c1) >= 135: return p
	return [ka, kb]

static func sim_score(a: int, b: int) -> Array:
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
	var sa: int = D.CLUBS[a].str
	var sb: int = D.CLUBS[b].str
	return [po.call(clampf(1.4 + (sa - sb) * .07, .25, 4)), po.call(clampf(1.15 + (sb - sa) * .07, .2, 4))]
static func shuf() -> Array:
	var a := [0, 1, 2, 3, 4, 5, 6, 7]
	a.shuffle()
	return a
func new_league() -> void:
	var a := shuf()
	var fx := []
	for r in 7:
		var m := []
		for i in 4: m.append([a[i], a[7 - i]] if (r + i) % 2 else [a[7 - i], a[i]])
		fx.append(m)
		a.insert(1, a.pop_back())
	S.lg = {"me": S.me, "fx": fx, "r": 0, "res": []}
	save()
func lg_next():
	if S.lg == null or int(S.lg.r) >= 7: return null
	for f in S.lg.fx[int(S.lg.r)]:
		if int(f[0]) == int(S.lg.me) or int(f[1]) == int(S.lg.me): return [int(f[0]), int(f[1])]
	return null
func table() -> Array:
	var T := []
	for i in 8: T.append({"i": i, "p": 0, "w": 0, "d": 0, "l": 0, "f": 0, "a": 0, "t": 0})
	for r in S.lg.res.size():
		for k in 4:
			var x: Dictionary = T[int(S.lg.fx[r][k][0])]
			var y: Dictionary = T[int(S.lg.fx[r][k][1])]
			var g := int(S.lg.res[r][k][0])
			var h := int(S.lg.res[r][k][1])
			x.p += 1; y.p += 1; x.f += g; x.a += h; y.f += h; y.a += g
			if g > h: x.w += 1; x.t += 3; y.l += 1
			elif g < h: y.w += 1; y.t += 3; x.l += 1
			else: x.d += 1; y.d += 1; x.t += 1; y.t += 1
	T.sort_custom(func(a, b): return a.t > b.t if a.t != b.t else ((a.f - a.a) > (b.f - b.a) if a.f - a.a != b.f - b.a else (a.f > b.f if a.f != b.f else a.i < b.i)))
	return T
func lg_round(score: Array) -> void:
	var res := []
	for f in S.lg.fx[int(S.lg.r)]: res.append(score if int(f[0]) == int(S.lg.me) or int(f[1]) == int(S.lg.me) else sim_score(int(f[0]), int(f[1])))
	S.lg.res.append(res)
	S.lg.r = int(S.lg.r) + 1
	save()
func new_cup() -> void:
	S.cup = {"me": S.me, "rounds": [shuf()], "res": []}
	save()
func cup_tie():
	if S.cup == null: return null
	var r: Array = S.cup.rounds[-1].map(func(v): return int(v))
	var i := r.find(int(S.cup.me))
	if r.size() < 2 or i < 0: return null
	return [r[i - 1], r[i]] if i % 2 else [r[i], r[i + 1]]
func cup_round(mine = null) -> void:
	var r: Array = S.cup.rounds[-1].map(func(v): return int(v))
	var n := []
	var rs := []
	for i in range(0, r.size(), 2):
		var a: int = r[i]
		var b: int = r[i + 1]
		if mine != null and (a == int(S.cup.me) or b == int(S.cup.me)):
			n.append(mine.w)
			rs.append([mine.g[0], mine.g[1], mine.t])
		else:
			var g := sim_score(a, b)
			n.append(a if g[0] > g[1] or (g[0] == g[1] and randf() < .5) else b)
			rs.append([g[0], g[1], "ترجيح" if g[0] == g[1] else ""])
	S.cup.res.append(rs)
	S.cup.rounds.append(n)
	save()
