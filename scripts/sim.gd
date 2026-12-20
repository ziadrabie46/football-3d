extends RefCounted
# محرك المباراة: الفيزيا والذكاء والقوانين، من غير أي رسم. اتحوّل آليًا من نسخة الويب، وعدّل فيه عادي.

class Ball extends RefCounted:
	var x := 0.0
	var y := 0.13
	var z := 0.0
	var vx := 0.0
	var vy := 0.0
	var vz := 0.0
	var cv := 0.0
	var gc := 0.0
	var top := 0.0
	func dup() -> Ball:
		var b := Ball.new()
		b.x = x; b.y = y; b.z = z; b.vx = vx; b.vy = vy; b.vz = vz; b.cv = cv; b.gc = gc; b.top = top
		return b

class Pl extends RefCounted:
	var p = null
	var role = ""
	var ba = null
	var assist = null
	var caught = null
	var cor = null
	var sm = null
	var w = null
	var calling = null
	var t = 0
	var i = 0
	var bx = 0
	var bz = 0
	var pac = 0
	var ctl = 0
	var sho = 0
	var pas = 0
	var def = 0
	var sta = 0
	var phy = 0
	var gk = 0
	var foot = 0
	var kf = 0
	var x = 0
	var z = 0
	var vx = 0
	var vz = 0
	var a = 0
	var ph = 0
	var sp = 0
	var st = 0
	var sT = 0
	var ex = 0
	var cd = 0
	var stam = 0
	var yel = 0
	var out = 0
	var think = 0
	var ntl = 0
	var hold = 0
	var ev = 0
	var skT = 0
	var drag = 0
	var pkT = 0
	var burst = 0
	var close = 0
	var shT = 0
	var poke = 0
	var sd = 0
	var dz = 0
	var dv = 0
	var dy = 0
	var bw = 0
	var gkc = 0
	var gT = 0
	var kk = 0
	var ka = 0
	var kT = 0
	var offT = 0
	var off = 0
	var tp = 0
	var tc = 0
	var hit = 0
	var tAlt = 0
	var gr := 0.0 # قرّب ياخد الكورة قد إيه في الالتحام
	var brk := 0.0 # الالتحام بيبطّأه
	var tr := [] # المميزات
	func _init(d):
		for k in d: set(k, d[k])
	func is_(k: String) -> bool: return tr.has(k)

var o = null
var t = null
var clock = null
var half = null
var ev = null
var goals = null
var cards = null
var rate = null
var add = null
var u = null
var T = null
var P = null
var ref = null
var tac = null
var inp = null
var cfg = null
var buf = null
var owner = null
var recv = null
var last = null
var shot = null
var offs = null
var ctrl = null
var swT = null
var pred = null
var pk = null
var first = null
var poss = null
var exc = null
var tr = null
var rs = null
var o2 = null
var rbp = null
var sk = null
var chase = null
var woodT = null
var phase = null
var kt = null
var passBy = null
var runs = null
var ft = null
var dr = null
var next = null
var dT = null
var in0 = null
var prevLast = null
var _w = null
var rT = null
var lsh = null
var pp = null
var ps = null
var pressers = null
var gT = null
var gBy = null
var gTeam = null
var joyK = null
var pt = null
var penDone = null
var k4 = null
var runT = null
var lo = null
var b: Ball = null
var rs_ := 0
var wet := false
var sty := [0, 0] # -1 دفاع، 0 متوازن، 1 هجوم، 2 ضغط عالي
var hurtR := 0.0 # احتمال الإصابة مع كل وقعة
var sup := {} # اللي بيفتحوا نفسهم للي معاه الكورة
var adv = null # إتاحة فرصة
var wall: Array = []
var lines: Array = []
var strict := 1.0
var hum: Array = [] # لما يبقى فيه اتنين بيلعبوا
var scn = null # مشهد الحكم والكورة واقفة
var lock = null # وضع النجم: التحكم ثابت في لاعب واحد
const REG := ["ctrl", "inp", "tac", "buf", "swT", "lo", "pp"]
func cx(t_: int) -> void:
	if hum.is_empty() or t_ == u: return
	var a: Dictionary = hum[u]
	for k in REG: a[k] = self[k]
	u = t_
	a = hum[u]
	for k in REG: self[k] = a[k]
func me_(p) -> bool: return p == ctrl and not o.ai[p.t]

const PL = 52.5
const PW = 34
const GW = 3.66
const GH = 2.44
const BR = 0.13
const G = 9.8
static var RC := 0.95 # احتكاك النجيلة، بيقل في المطر
const RK = 0.012
const ST = {"RUN": 0, "KICK": 1, "SLIDE": 2, "FALL": 3, "DIVE": 4, "JOY": 5, "HEAD": 6, "HOLD": 7, "SAD": 8, "THROW": 9, "POKE": 10, "SKILL": 11, "JOCK": 12, "STUM": 13, "PLANT": 14, "TRAP": 15, "SHIELD": 16, "SAVE": 17}
const FR_P = 8
const FR_N = (3 + (25 * FR_P)) # 22 لاعب وحكم واتنين خطوط
const SK = {"step": "ستيب أوفر", "drag": "سحبة لورا", "spin": "لفة 360", "elas": "إيلاستيكو"}

func R() -> float:
	# نفس مولّد الأرقام العشوائية بتاع النسخة الأصلية
	rs_ = (rs_ + 0x6D2B79F5) & 0xFFFFFFFF
	var t_ := ((rs_ ^ (rs_ >> 15)) * (1 | rs_)) & 0xFFFFFFFF
	t_ = ((t_ + (((t_ ^ (t_ >> 7)) * (61 | t_)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t_
	return float((t_ ^ (t_ >> 14)) & 0xFFFFFFFF) / 4294967296.0
static func jsround(v) -> int: return floori(v + 0.5)
static func jsmod(a, c):
	return a % c if a is int and c is int else fmod(a, c)
static func farr(n) -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(n)
	return f
static func amap(a, f: Callable, n := 1) -> Array:
	var o_ := []
	for i_ in a.size(): o_.append(f.call(a[i_], i_) if n > 1 else f.call(a[i_]))
	return o_
static func afilter(a, f: Callable, n := 1) -> Array:
	var o_ := []
	for i_ in a.size():
		if f.call(a[i_], i_) if n > 1 else f.call(a[i_]): o_.append(a[i_])
	return o_
static func afind(a, f: Callable):
	for v in a:
		if f.call(v): return v
	return null
static func asort(a: Array, f: Callable) -> Array:
	# ترتيب ثابت زي JavaScript
	for i_ in range(1, a.size()):
		var v = a[i_]
		var j_ := i_ - 1
		while j_ >= 0 and f.call(a[j_], v) > 0:
			a[j_ + 1] = a[j_]
			j_ -= 1
		a[j_ + 1] = v
	return a
static func asplice(a: Array, i_: int, n: int) -> Array:
	var o_ := a.slice(i_, i_ + n)
	for k_ in n: a.remove_at(i_)
	return o_
static func dupl(a):
	return a.duplicate() if a is Dictionary else a.dup()
static func merged(a, d: Dictionary) -> Dictionary:
	var o_: Dictionary = {} if a == null else a.duplicate()
	o_.merge(d, true)
	return o_

static func wrapa(a):
	while a > PI:
		a -= 6.283185
	while a < -PI:
		a += 6.283185
	return a

static func gait(v):
	var T_ = 1.0 / (0.8 + (0.12 * v))
	var d = clampf((0.6 - (0.08 * v)), 0.2, 0.6)
	return {"T": T_, "d": d, "S": ((v * T_) * d)}

static func rollV(D, va):
	return sqrt(maxf(0, ((((va * va) + (RC / float(RK))) * exp(((2 * RK) * D))) - (RC / float(RK)))))

static func rollT(v0, va):
	var q_ = sqrt((RK / float(RC)))
	return (atan((v0 * q_)) - atan((va * q_))) / float(sqrt((RC * RK)))

static func air(v):
	return 0.0105 + (0.0125 * clampf(((14 - v) / 6.0), 0, 1))

func _init(o_):
	o = o_
	rs_ = int(o.seed if o.has("seed") else randi() % 1000000000)
	t = 0
	clock = 0
	half = 1
	ev = []
	goals = []
	cards = []
	rate = 90.0 / (o_.minute * 60)
	add = 1 + (R() * 2)
	u = -1 if o_.ai[0] else 0
	T = amap([0, 1], func(t_): return {"score": 0, "pens": [], "dir": (-1 if t_ else 1), "subs": 0, "bench": o_.sides[t_].bench.duplicate(), "st": {"shots": 0, "on": 0, "poss": 0, "passes": 0, "ok": 0, "foul": 0, "corner": 0, "yel": 0, "red": 0, "saves": 0}}, 1)
	P = []
	for t_ in [0, 1]:
		var _l1 = o_.sides[t_].xi
		for i in _l1.size():
			var p = _l1[i]
			P.append(mk(p, t_, i))
	ref = {"x": 6, "z": 8, "a": 0, "ph": 0, "sp": 0, "st": 0, "sT": 0.0, "ex": 0, "go": null}
	lines = []
	for k_ in 2: lines.append({"x": 10.0 * (1 - 2 * k_), "z": (PW + 1.5) * (2 * k_ - 1), "a": PI * k_, "ph": 0.0, "sp": 0.0, "st": 0, "sT": 0.0, "ex": 0})
	wet = o_.get("wet", false)
	RC = 0.58 if wet else 0.95
	strict = [0.75, 1.0, 1.3][randi() % 3]
	b = Ball.new()
	tac = {"press": 0, "drop": 0, "up": 0, "gk": 0, "shift": 0, "side": 0, "trap": 0}
	inp = {"x": 0, "z": 0, "run": false, "jock": false}
	cfg = {"aP": 2, "aS": 2, "auto": 1}
	buf = null
	owner = null
	recv = null
	last = null
	shot = null
	offs = null
	ctrl = null
	swT = 0
	pred = []
	pk = 0
	first = 0 if (R() < 0.5) else 1
	poss = first
	exc = 0.25
	if not o_.ai[0] and not o_.ai[1]:
		hum = [{}, {"ctrl": null, "inp": {"x": 0, "z": 0, "run": false, "jock": false}, "tac": tac.duplicate(), "buf": null, "swT": 0, "lo": null, "pp": null}]
	if o_.has("from"):
		clock = o_.from.m
		half = 2 if clock >= 45 else 1
		T[0].score = o_.from.a
		T[1].score = o_.from.b
		add = 3.0
		first = o_.from.get("first", 0)
	setPiece("kickoff", first, 0, 0)

func mk(p, t_, i):
	var s = o.sides[t_]
	var g = func(k): return clampf(p[k], 10, 99)
	var sl = s.slots[i]
	return Pl.new({"p": p, "t": t_, "i": i, "role": sl[0], "bx": sl[1], "bz": sl[2], "pac": g.call("pac"), "ctl": g.call("ctl"), "sho": g.call("sho"), "pas": g.call("pas"), "def": g.call("def"), "sta": g.call("sta"), "phy": clampf((((p.def * 0.35) + (p.sta * 0.35)) + (p.ctl * 0.3)), 20, 96), "gk": g.call("gk"), "foot": (-1 if (p.foot == "L") else 1), "kf": 0, "w": null, "x": 0, "z": 0, "vx": 0, "vz": 0, "a": (-1.57 if t_ else 1.57), "ph": (R() * 6), "sp": 0, "st": 0, "sT": 0, "ex": 0, "cd": 0, "stam": 1, "yel": 0, "out": false, "think": (R() * 0.3), "ntl": (R() * 6), "hold": 0, "ev": 0, "skT": 0, "drag": 0, "pkT": 0, "burst": 0, "close": 0, "shT": 0, "sm": null, "tr": p.get("tr", [])})

func team(t_):
	return afilter(P, func(p): return ((p.t == t_) and (not p.out)), 1)

func gkOf(t_):
	return afind(P, func(p): return (((p.t == t_) and (p.role == "GK")) and (not p.out))) if afind(P, func(p): return (((p.t == t_) and (p.role == "GK")) and (not p.out))) else team(t_)[0]

func q(t_):
	return o.q[t_]

func emit(k, d = null):
	ev.append(merged(d, {"k": k}))

func set_st(p, st, ex = 0):
	p.st = st
	p.sT = 0
	p.ex = ex

func near(t_, x, z, skip = null):
	var b_ = null
	var bd = 1000000000
	for p in P:
		if ((p.t == t_) and (not p.out)) and (p != skip):
			var d = Vector2((p.x - x), (p.z - z)).length()
			if d < bd:
				bd = d
				b_ = p
	return [b_, bd]

func gauss():
	return (((R() + R()) + R()) - 1.5) * 1.15

func train(kind):
	tr = kind
	var on = {"def": [0, 3, 6, 9, 11, 20], "att": [0, 8, 9, 10, 11, 13, 14], "turn": [0, 8, 9, 11, 13], "free": [0, 8, 9, 10, 11]}[kind]
	var b_ = b
	sk = null
	rbp = sk
	o2 = rbp
	rs = o2
	buf = rs
	offs = buf
	shot = offs
	recv = shot
	owner = recv
	tac = {"press": 0, "drop": 0, "up": 0, "gk": 0, "shift": 0, "side": 0, "trap": 0}
	chase = null
	goals = []
	woodT = 0
	var _l2 = P
	for i in _l2.size():
		var p = _l2[i]
		p.out = not on.has(i)
		p.sp = 0
		p.vz = p.sp
		p.vx = p.vz
		p.cd = 0
		p.stam = 1
		p.yel = 0
		p.w = null
		p.off = 0
		p.shT = 0
		p.close = p.shT
		p.burst = p.close
		p.drag = p.burst
		p.ev = p.drag
		p.pkT = p.ev
		p.skT = p.pkT
		p.ba = null
		set_st(p, 0)
		p.x = 999 if p.out else (((T[p.t].dir * p.bx) * PL) * 0.8)
		p.z = 0 if p.out else ((p.bz * PW) * 0.7)
	var at = func(i_101, x, z):
		var p_102 = P[i_101]
		p_102.x = x
		p_102.z = z
		p_102.a = T[p_102.t].dir * 1.57
		return p_102
	var o_ = null
	if kind == "def":
		ctrl = at.call(3, -14, 2)
		at.call(6, -20, -14)
		at.call(9, 6, -13)
		o_ = at.call(20, 0, 0)
	else:
		if kind == "att":
			ctrl = at.call(9, 20, -5)
			o_ = ctrl
			at.call(8, 16, -18)
			at.call(10, 18, 16)
			at.call(13, 33, -2)
			at.call(14, 35, 7)
		else:
			if kind == "turn":
				var s = -1 if (R() < 0.5) else 1
				(at.call(9, 34, (s * 2))).a = -1.57
				o_ = at.call(8, 17, (-s * 7))
				o_.a = 1.2
				at.call(13, 41, (s * (R() * 3)))
			else:
				ctrl = at.call(9, 4, 0)
				o_ = ctrl
				at.call(8, 14, -14)
				at.call(10, 14, 14)
	b_.x = (o_.x + (T[o_.t].dir * 0.6))
	b_.y = BR
	b_.z = o_.z
	b_.vx = 0
	b_.vy = 0
	b_.vz = 0
	b_.cv = 0
	b_
	phase = "play"
	last = o_
	owner = last
	o_.hold = 0
	o_.think = 0.6
	poss = o_.t
	kt = t
	passBy = null
	swT = t
	runs = null
	ft = null
	dr = null
	if kind == "turn":
		ctrl = P[9]
		dr = {"t": t, "st": 0, "away": false, "on": false, "t2": 0, "t3": 0}

func dead(type, team_, x, z, wait = 1.1):
	if phase == "dead":
		return
	phase = "dead"
	next = {"type": type, "team": team_, "x": x, "z": z}
	dT = wait
	offs = null
	shot = offs
	recv = shot
	owner = recv

func shape(p, poss_):
	cx(p.t)
	var d = T[p.t].dir
	var bx = b.x * d
	var bz = b.z
	var has = poss_ == p.t
	if p.role == "GK":
		var k = clampf(((PL + bx) * 0.1), 0.8, 9)
		return [(d * (-PL + k)), clampf((bz * 0.12), -2.6, 2.6)]
	var x = (((p.bx * PL) * 0.72) + (bx * 0.52)) + (9 if has else -5)
	var z = ((p.bz * PW) * (0.92 if has else 0.66)) + (bz * (0.16 if has else 0.34))
	if has and (p.role == "FW"):
		x += 5 + (sin(((t * 0.7) + p.ntl)) * 6)
	if has and (p.role == "MF"):
		x += sin(((t * 0.45) + p.ntl)) * 4
	if has and (p.role == "DF"):
		x = minf(x, 12)
	if (not has) and (p.role == "DF"):
		x = clampf(x, (-PL + 9), maxf((-PL + 9), minf((bx - 4), 8)))
	var y_: int = sty[p.t]
	if y_ == 1: x += 6.0 if has else 2.0
	elif y_ == -1: x -= 7.0 if has else 4.0
	elif y_ == 2: x += 2.0 if has else 6.0
	if p.t == u:
		var T_ = tac
		var t_ = t
		if T_.drop > t_:
			x -= 8
		if T_.up > t_:
			x += 7
		if (T_.trap > t_) and (p.role == "DF"):
			x += 7
		if T_.shift and (T_.shift.t > t_):
			z += T_.shift.s * 7
	x = clampf(x, (-PL + 5), (PL - 5))
	z = clampf(z, (-PW + 2), (PW - 2))
	if has:
		x = minf(x, (offLine(p.t) - 0.7))
	return [(x * d), z]

func offLine(t_):
	if tr:
		return PL
	var d = T[t_].dir
	var a = -99
	var b_ = -99
	for q_ in P:
		if (q_.t != t_) and (not q_.out):
			var x = q_.x * d
			if x > a:
				b_ = a
				a = x
			else:
				if x > b_:
					b_ = x
	return maxf(maxf(b_, (b.x * d)), 0)

func setPiece(type, team_, x, z):
	var d = T[team_].dir
	var b_ = b
	var mine = team(team_)
	var opp = team((1 - team_))
	var R_ = R
	b_.x = x
	b_.y = BR
	b_.z = z
	b_.vx = 0
	b_.vy = 0
	b_.vz = 0
	b_.cv = 0
	b_
	buf = null
	offs = buf
	shot = offs
	recv = shot
	owner = recv
	poss = team_
	wall = []
	adv = null
	var tk = null
	var put = func(p, px, pz):
		p.x = px
		p.z = pz
		p.sp = 0
		p.vz = p.sp
		p.vx = p.vz
		p.a = atan2((b_.x - px), (b_.z - pz))
		set_st(p, 0)
		p.cd = 0
		p.w = null
		p.kT = 0
	if type == "kickoff":
		for p in P:
			if not p.out:
				put.call(p, (T[p.t].dir * clampf((((p.bx - 0.45) * PL) * 0.68), (-PL + 1.2), -1.2)), ((p.bz * PW) * 0.85))
		for p_1 in opp:
			if Vector2(p_1.x, p_1.z).length() < 9.6:
				var k = 9.8 / (Vector2(p_1.x, p_1.z).length() if Vector2(p_1.x, p_1.z).length() else 1)
				put.call(p_1, (p_1.x * k), (p_1.z * k))
		var f = asort((afilter(mine, func(p_102): return (p_102.role != "GK"), 1)), func(a, c): return ((c.bx - a.bx) if (c.bx - a.bx) else (absf(a.bz) - absf(c.bz))))
		tk = f[0]
		put.call(tk, (-d * 0.6), 0)
		put.call(f[1], (-d * 2), 5)
	else:
		if type == "throw":
			tk = (asort((afilter(mine, func(p_102): return (p_102.role != "GK"), 1)), func(a, c): return (Vector2((a.x - x), (a.z - z)).length() - Vector2((c.x - x), (c.z - z)).length())))[0]
			put.call(tk, x, (signf(z) * (PW + 0.35)))
			set_st(tk, ST.THROW)
		else:
			for p_2 in P:
				if not p_2.out:
					var s = shape(p_2, team_)
					put.call(p_2, s[0], s[1])
			var best = func(k_103): return (asort((afilter(mine, func(p_204): return (p_204.role != "GK"), 1)), func(a, c): return (c[k_103] - a[k_103])))[0]
			var fkm = afind(mine, func(p_204): return p_204.is_("fk") and not p_204.out and p_204.role != "GK") if type == "free" else null
			tk = gkOf(team_) if (type == "goalkick") else (best.call("sho") if ((type == "pen") or (type == "shoot")) else (best.call("pas") if (type == "corner") else (fkm if fkm and Vector2(d * PL - x, z).length() < 33 else best.call(("sho" if (absf(((x * d) - PL)) < 32) else "pas")))))
			if type == "shoot":
				var l = asort((afilter(mine, func(p_103): return (p_103.role != "GK"), 1)), func(a, c): return (c.sho - a.sho))
				tk = l[jsmod(T[team_].pens.size(), l.size())]
			if type == "corner":
				var sp = [[-9, 1.5], [-6, -4], [-11, 5], [-5, 4.5], [-13, -2], [-17, 3]]
				var s_3 = -signf(z)
				var _l3 = (asort((afilter(mine, func(p_104): return ((p_104 != tk) and (p_104.role != "GK")), 1)), func(a, c): return (((c.phy + c.sho) - a.phy) - a.sho) + (60 if c.is_("head") else 0) - (60 if a.is_("head") else 0))).slice(0, 6)
				for i in _l3.size():
					var p_4 = _l3[i]
					put.call(p_4, ((d * (PL + sp[i][0])) + R_.call()), ((sp[i][1] * s_3) + R_.call()))
				var _l4 = (asort((afilter(opp, func(p_105): return (p_105.role != "GK"), 1)), func(a, c): return (c.def - a.def))).slice(0, 7)
				for i_6 in _l4.size():
					var p_5 = _l4[i_6]
					var q_ = sp[i_6] if (i_6 < sp.size()) else [-3, 2]
					put.call(p_5, (d * ((PL + q_[0]) + 1.5)), ((q_[1] * s_3) - 0.4))
			if (type == "pen") or (type == "shoot"):
				var i_7 = 0
				for p_8 in P:
					if ((not p_8.out) and (p_8 != tk)) and (p_8.role != "GK"):
						var _u5 = i_7
						i_7 += 1
						var k_9 = _u5
						put.call(p_8, (d * ((PL - 18.5) - (jsmod(k_9, 3) * 1.6))), (-14 + (k_9 * 1.5)))
				put.call(gkOf((1 - team_)), (d * (PL - 0.3)), 0)
				if type == "shoot":
					put.call(gkOf(team_), (d * (PL - 20)), 18)
			var gd = Vector2(((d * PL) - x), z).length()
			if type == "free":
				for p_10 in opp:
					var D = Vector2((p_10.x - x), (p_10.z - z)).length()
					if (D < 9.2) and (p_10.role != "GK"):
						var k_11 = 9.6 / (D if D else 1)
						put.call(p_10, clampf((x + ((p_10.x - x) * k_11)), -PL, PL), clampf((z + ((p_10.z - z) * k_11)), -PW, PW))
				if gd < 31:
					var gx = ((d * PL) - x) / float(gd)
					var gz = -z / float(gd)
					var _l6 = (afilter(opp, func(p_112): return ((p_112.role == "MF") or (p_112.role == "FW")), 1)).slice(0, 3 if gd > 26 else (4 if gd > 20 else 5))
					for i_13 in _l6.size():
						var p_12 = _l6[i_13]
						wall.append(p_12)
						put.call(p_12, ((x + (gx * 9.2)) - ((gz * (i_13 - 1.5)) * 0.62)), ((z + (gz * 9.2)) + ((gx * (i_13 - 1.5)) * 0.62)))
			var ax = (-d * 0.5) if (type == "corner") else (-d if (type == "goalkick") else ((-((d * PL) - x) / float(gd)) * 0.9))
			var az = (signf(z) * 0.6) if (type == "corner") else (0 if (type == "goalkick") else ((z / float(gd)) * 0.9))
			put.call(tk, (x + ax), (z + az))
	phase = "restart"
	rs = {"type": type, "team": team_, "tk": tk, "t": 0, "wait": (1 if (type == "throw") else 1.5)}
	tk.a = atan2((d * 0.5), -signf(z)) if ((type == "corner") or (type == "throw")) else atan2(((d * PL) - x), -z)
	cx(team_)
	if team_ == u and not lock:
		ctrl = tk
	emit("restart", {"type": type, "team": team_})

func restartStep(dt):
	var r = rs
	var b_ = b
	var p = r.tk
	r.t += dt
	if r.type == "throw":
		b_.x = p.x
		b_.z = p.z
		b_.y = 2.05
	cx(r.team)
	var u_: bool = r.team == u and (not lock or r.tk == lock)
	var i = inp
	if u_ and (Vector2(i.x, i.z).length() > 0.3):
		p.a += wrapa((atan2(i.x, i.z) - p.a)) * minf(1, (dt * 6))
	var df: int = 1 - r.team
	if not o.ai[df] and not lock and (r.type in ["pen", "shoot"] or (r.type == "free" and Vector2(T[r.team].dir * PL - b_.x, b_.z).length() < 31)):
		var g_ = gkOf(df) # حرّك حارسك على الخط قبل الضربة
		var j: Dictionary = inp if hum.is_empty() else hum[df].inp
		g_.z = clampf(g_.z + j.z * 2.4 * dt, -2.6, 2.6)
		g_.vz = j.z * 2.4
	for q_ in P:
		if ((q_ != p) and (not q_.out)) and (q_.st == 0):
			if ["pen", "shoot", "kickoff", "corner"].has(r.type) or ((r.type == "free") and (Vector2((q_.x - b_.x), (q_.z - b_.z)).length() < 12)):
				stop(q_, dt)
				face(q_, b_.x, b_.z, dt)
				continue
			var s = shape(q_, r.team)
			if q_.t != r.team:
				var D = Vector2((s[0] - b_.x), (s[1] - b_.z)).length()
				var m = 3 if (r.type == "throw") else 9.5
				if D < m:
					s[0] = b_.x + (((s[0] - b_.x) * m) / float((D if D else 1)))
					s[1] = clampf((b_.z + (((s[1] - b_.z) * m) / float((D if D else 1)))), -PW, PW)
			go(q_, s[0], s[1], false, dt)
	if (not p.w) and (((not u_) and (r.t > r.wait)) or (u_ and (r.t > 9))):
		if r.type == "throw":
			autoRestart()
		else:
			wind(p, func(): return autoRestart(), 0.2)

func autoRestart():
	var r = rs
	var p = r.tk
	var d = T[r.team].dir
	var b_ = b
	var gd = Vector2(((d * PL) - b_.x), b_.z).length()
	if (r.type == "pen") or (r.type == "shoot"):
		return doShot(p, ((-1 if (R() < 0.5) else 1) * (1.6 + (R() * 1.5))), (0.35 + (R() * 0.4)))
	if (r.type == "free") and (gd < 29):
		return doShot(p, ((-1 if (R() < 0.5) else 1) * 2.7), 0.62)
	if r.type == "corner":
		return lobTo(p, (d * ((PL - 7) - (R() * 5))), ((-signf(b_.z) * R()) * 4), null)
	if (r.type == "goalkick") and (R() < 0.6):
		var m = afilter(team(r.team), func(q_): return ((q_.role == "MF") or (q_.role == "FW")), 1)
		var q_ = m[int((R() * m.size()))]
		return lobTo(p, q_.x, q_.z, q_)
	var c = bestPass(p, true)
	if c:
		if r.type == "throw":
			lobTo(p, c.x, c.z, c)
		else:
			passTo(p, c)
	else:
		lobTo(p, (b_.x + (d * 20)), (b_.z * 0.5), null)

func vmax(p, spr):
	if p.has_meta("inj"): return 2.9
	return (((((3.6 + (p.pac * 0.0155)) * (1.49 if spr else 1)) * ((1.2 if p.is_("fast") else 1.14) if ((p.burst > 0) and spr) else 1)) * (1.05 if spr and p.is_("fast") else 1.0) * (0.8 if (p.close > 0) else 1) * (1.0 - p.brk)) * (0.86 + (0.14 * p.stam))) * ((0.985 + ((q(p.t) - 1) * 0.42)) if o.ai[p.t] else 1)

func go(p, x, z, spr, dt, full = null):
	var dx = x - p.x
	var dz = z - p.z
	var d = Vector2(dx, dz).length()
	if d < 0.25:
		return stop(p, dt)
	var v = vmax(p, spr)
	if not full:
		v = minf(v, ((1 + (d * 1.6)) if (d < 2) else ((3.2 + (d * 0.45)) if (d < 8) else v)))
	acc(p, ((dx / float(d)) * v), ((dz / float(d)) * v), dt)

func turn(p, to, dt, w):
	var d = wrapa((to - p.a))
	var m = w * dt
	p.a = wrapa((p.a + clampf((d * minf(1, (dt * 14))), -m, m)))

func acc(p, vx, vz, dt):
	var dx = vx - p.vx
	var dz = vz - p.vz
	var D = Vector2(dx, dz).length()
	var sp0 = Vector2(p.vx, p.vz).length()
	var want = Vector2(vx, vz).length()
	var cs = (((vx * p.vx) + (vz * p.vz)) / float((sp0 * want))) if ((sp0 > 0.5) and (want > 0.5)) else 1
	var me = (p == ctrl) and (not o.ai[p.t])
	if ((cs < -0.2) and (sp0 > 3)) and (p.st == 0):
		set_st(p, ST.PLANT, (signf(((vx * p.vz) - (vz * p.vx))) if signf(((vx * p.vz) - (vz * p.vx))) else 1))
		p.tp = t if (owner == p) else -9
	var pl = p.st == ST.PLANT
	var A = (((14.5 if me else 10) * (2 if pl else (1.3 if ((cs < 0.6) or (want < sp0)) else (1.28 - (sp0 * 0.07))))) * (0.85 + (p.phy * 0.002))) * (0.88 if wet else 1.0) * (1.12 if p.is_("fast") else 1.0) * dt
	var k = (A / float(D)) if (D > A) else 1
	p.vx += dx * k
	p.vz += dz * k
	var sp = Vector2(p.vx, p.vz).length()
	if want > 0.3:
		turn(p, atan2(((vx * 0.65) + (p.vx * 0.35)), ((vz * 0.65) + (p.vz * 0.35))), dt, (8.5 if pl else ((12.8 if me else 11.0) - (sp * 0.8))))

func stop(p, dt):
	var v = Vector2(p.vx, p.vz).length()
	var k = maxf(0, (1 - ((13 * dt) / float(v)))) if v else 0
	p.vx *= k
	p.vz *= k

func face(p, x, z, dt):
	turn(p, atan2((x - p.x), (z - p.z)), dt, 9)

func reach(p):
	var v = vmax(p, true) * 0.95
	var n = pred.size()
	for i in int(n):
		var b_ = pred[i]
		if (b_.y < (2.3 if p.is_("head") and Vector2(T[p.t].dir * PL - b_.x, b_.z).length() < 16 else 1 if ((p == recv) and ((T[p.t].dir * b.x) < (PL - 22))) else 1.9)) and (Vector2((b_.x - p.x), (b_.z - p.z)).length() < (((v * i) * 0.1) + 0.6)):
			return [b_.x, b_.z, (i * 0.1)]
	var b_1 = pred[(n - 1)] if pred[(n - 1)] else b
	return [b_1.x, b_1.z, (3 + (Vector2((b_1.x - p.x), (b_1.z - p.z)).length() / float(v)))]

func meet(p, dx, dz, m):
	var best = null
	var bs := -1e9
	var v = vmax(p, inp.run) * (1.0 if m > 0.12 else 0.8)
	var foe := 99.0
	for q_ in P:
		if q_.t != p.t and not q_.out: foe = minf(foe, Vector2(q_.x - p.x, q_.z - p.z).length())
	var n = pred.size()
	var t0 := -1.0
	for i in int(n):
		var b_ = pred[i]
		var T_ = i * 0.1
		if b_.y > 1.0: continue
		if t0 >= 0.0 and T_ > t0 + (0.45 if m > 0.12 else 1.6): break
		var ex = b_.x - p.x
		var ez = b_.z - p.z
		var D = Vector2(ex, ez).length()
		if D > (v * maxf(T_ - 0.05, 0.0)) + 0.5: continue
		if t0 < 0.0: t0 = T_
		var sc = -(T_ * (1.1 if foe > 6.0 else 3.4))
		if m > 0.12: sc += ((ex * dx) + (ez * dz)) * 1.2
		else: sc -= D * 0.9
		if sc > bs:
			bs = sc
			best = [b_.x, b_.z, T_]
	return best if best else reach(p)

func predict():
	var b_ = dupl(b)
	pred = []
	var out = pred
	for i in int(30):
		out.append({"x": b_.x, "y": b_.y, "z": b_.z})
		phys(b_, 0.05)
		phys(b_, 0.05)
		if (absf(b_.x) > (PL + 1)) or (absf(b_.z) > (PW + 1)):
			break

func phys(b_, dt):
	if (b_.y > (BR + 0.02)) or (absf(b_.vy) > 0.5):
		var v = Vector3(b_.vx, b_.vy, b_.vz).length()
		var q_ = (air(v) * v) * dt
		b_.vx -= b_.vx * q_
		b_.vy -= (b_.vy * q_) + ((G + (b_.top if b_.top else 0)) * dt)
		b_.vz -= b_.vz * q_
		if b_.cv:
			var s = Vector2(b_.vx, b_.vz).length() if Vector2(b_.vx, b_.vz).length() else 1
			var ax = (-b_.vz / float(s)) * b_.cv
			var az = (b_.vx / float(s)) * b_.cv
			b_.vx += ax * dt
			b_.vz += az * dt
			b_.cv *= 1 - (0.2 * dt)
	else:
		var s_1 = Vector2(b_.vx, b_.vz).length()
		var k = maxf(0, (1 - (((RC + ((RK * s_1) * s_1)) * dt) / float(s_1)))) if s_1 else 0
		b_.vx *= k
		b_.vz *= k
		b_.y = BR
		b_.vy = 0
		b_.top = 0
		b_.cv = b_.top
		if b_.gc:
			var q_2 = Vector2(b_.vx, b_.vz).length() if Vector2(b_.vx, b_.vz).length() else 1
			var ax_3 = (-b_.vz / float(q_2)) * b_.gc
			var az_4 = (b_.vx / float(q_2)) * b_.gc
			b_.vx += ax_3 * dt
			b_.vz += az_4 * dt
	b_.x += b_.vx * dt
	b_.y += b_.vy * dt
	b_.z += b_.vz * dt
	if b_.y < BR:
		b_.y = (2 * BR) - b_.y
		if b_.vy < -0.9:
			var e = clampf((0.68 + (b_.vy * 0.012)), 0.45, 0.68)
			var f = 1 - minf(0.3, (0.06 - (b_.vy * 0.022))) * (0.45 if wet else 1.0)
			b_.vy *= -e
			b_.vx *= f
			b_.vz *= f
			b_.top = 0
		else:
			b_.vy = 0
			b_.y = BR

func flight(tx, ty, tz, T_, cv = 0, top = 0):
	var b_ = b
	var v = {"x": ((tx - b_.x) / float(T_)), "y": (((ty - b_.y) / float(T_)) + ((0.5 * G) * T_)), "z": ((tz - b_.z) / float(T_))}
	var n = maxf(8, jsround((T_ * 60)))
	var dt = T_ / float(n)
	for k in int(7):
		var c = {"x": b_.x, "y": (b_.y + 50), "z": b_.z, "vx": v.x, "vy": v.y, "vz": v.z, "cv": cv, "top": top, "gc": 0}
		for i in int(n):
			phys(c, dt)
		v.x += (tx - c.x) / float(T_)
		v.y += ((ty + 50) - c.y) / float(T_)
		v.z += (tz - c.z) / float(T_)
	return v

func cross(X):
	var c = dupl(b)
	var s = signf((X - c.x))
	for i in int(120):
		var x0 = c.x
		var y0 = c.y
		var z0 = c.z
		phys(c, (1 / 60.0))
		if ((X - c.x) * s) <= 0:
			var k = (X - x0) / float(((c.x - x0) if (c.x - x0) else 1))
			return {"t": ((i + k) / 60.0), "y": (y0 + ((c.y - y0) * k)), "z": (z0 + ((c.z - z0) * k))}
	return null

func kick(p, vx, vy, vz, anim = ST.KICK):
	var b_ = b
	var inplay = phase == "restart"
	var ty = rs.type if inplay else ""
	if inplay:
		phase = "play"
		if ty == "shoot":
			phase = "pens"
		b_.y = 2 if (ty == "throw") else BR
	in0 = {"x": inp.x, "z": inp.z}
	offs = null
	if not ["throw", "corner", "goalkick"].has(ty):
		var L = offLine(p.t)
		var d = T[p.t].dir
		offs = amap((afilter(P, func(q_): return ((((q_.t == p.t) and (q_ != p)) and (not q_.out)) and ((q_.x * d) > (L + 0.35))), 1)), func(q_): return q_, 1)
	b_.vx = vx
	b_.vy = vy
	b_.vz = vz
	b_.cv = 0
	b_.gc = 0
	b_.top = 0
	b_
	rbp = null
	p.ba = null
	if b_.y < BR:
		b_.y = BR
	if (Vector2(vx, vz).length() > 3) and (anim != ST.HEAD):
		p.ka = atan2(vx, vz)
		p.kT = 0.22
	owner = null
	shot = null
	prevLast = last
	last = p
	p.cd = 0.4
	set_st(p, (ST.THROW if (ty == "throw") else anim), (1 if (ty == "throw") else (((p.kf if p.kf else p.foot) * ((p.kk if p.kk else 0) + clampf((Vector3(vx, vy, vz).length() / 28.0), 0.2, 0.95))) if (anim == ST.KICK) else (1.0 if anim == ST.HEAD and p.is_("head") else 0.0))))
	kt = t
	predict()
	emit("kick", {"v": Vector3(vx, vy, vz).length(), "p": p, "n": ("head" if (anim == ST.HEAD) else ("shot" if (p.kk == 1) else "pass"))})

func wind(p, fn, t_ = 0.13, kk = 0):
	if p.w:
		return
	var b_ = b
	var sd = ((b_.x - p.x) * cos(p.a)) - ((b_.z - p.z) * sin(p.a))
	p.kf = -1 if (sd > 0.16) else (1 if (sd < -0.16) else p.foot)
	p.w = {"t": t_, "fn": fn}
	p.kk = kk
	set_st(p, ST.KICK, (p.kf * (kk + 0.5)))
	p.sT = -t_

func winds(dt):
	for p in P:
		if p.w:
			var ok = ((phase == "play") and (owner == p)) or ((phase == "restart") and (rs.tk == p))
			if not ok:
				p.w = null
				if p.st == ST.KICK:
					set_st(p, 0)
				continue
			p.w.t -= dt
			if p.w.t <= 0:
				var f = p.w.fn
				p.w = null
				_w = true
				f.call()
				_w = false

func footOf(p):
	return 1.3 if (p.kf and (p.kf != p.foot)) else 1

func err(p, stat, k = 1):
	var _t7 = near((1 - p.t), p.x, p.z)
	var d = _t7[1]
	return ((((gauss() * (1.12 - (stat / 100.0))) * k) * footOf(p)) * (1.5 if (d < 1.8) else 1)) * ((1.9 - q(p.t)) if o.ai[p.t] else 0.85)

func passTo(p, q_, lead = 0, sa = null, k = 1, fast = 0):
	cx(p.t)
	var b_ = b
	var d = T[p.t].dir
	var tx = q_.x
	var tz = q_.z
	var v = 10
	var va = 7
	for i in int(4):
		var D = Vector2((tx - b_.x), (tz - b_.z)).length()
		va = 13 if fast else (5.4 if lead else clampf((7.0 + (D * 0.15)), 7.4, 11.4))
		v = minf(28, rollV(D, va))
		var T_ = minf(3, rollT(v, va))
		tx = (q_.x + ((q_.vx * T_) * 0.9)) + (d * lead)
		tz = (q_.z + ((q_.vz * T_) * 0.9)) - ((signf(q_.z) * minf(absf(q_.z), (lead * 0.25))) if lead else 0)
	tx = clampf(tx, (-PL + 1), (PL - 1.5))
	tz = clampf(tz, (-PW + 1), (PW - 1))
	var D_1 = Vector2((tx - b_.x), (tz - b_.z)).length() if Vector2((tx - b_.x), (tz - b_.z)).length() else 1
	var ta = atan2((tx - b_.x), (tz - b_.z))
	var back = clampf(((absf(wrapa((ta - p.a))) - 1.1) / 1.6), 0, 1)
	var a = (ta if (sa == null) else (sa + (wrapa((ta - sa)) * k))) + err(p, p.pas, (0.13 * (1 + (back * 0.9)) * (0.45 if p.is_("pass") else 1.0)))
	v = clampf((rollV(D_1, va) * (1 + err(p, p.pas, 0.07))), 7, 28)
	kick(p, (sin(a) * v), 0, (cos(a) * v))
	recv = q_
	rT = 0
	T[p.t].st.passes += 1
	passBy = p
	if p.is_("pass") and D_1 > 17 and R() < 0.5: emit("tr", {"p": p, "n": "pass"})
	if (p.t == u) and (cfg.auto or (p == ctrl)):
		ctrl = q_

func lobTo(p, x, z, q_, slow = 1):
	cx(p.t)
	var b_ = b
	x = clampf(x, (-PL + 1), (PL - 1))
	z = clampf(z, (-PW + 1), (PW - 1))
	var D = Vector2((x - b_.x), (z - b_.z)).length()
	var thr = (phase == "restart") and (rs.type == "throw")
	var T_ = clampf((D / 12.0), 0.5, 1.2) if thr else clampf(((D / 16.5) * slow), 0.85, 2.9)
	var hk = 0.4 if p.is_("cross") else (0.65 if p.is_("pass") else 1.0)
	var e = err(p, p.pas, (1 + (D * 0.055)) * hk)
	if thr:
		b_.y = 2
	if not q_:
		var l = asort((afilter(team(p.t), func(m): return ((m != p) and (m.role != "GK")), 1)), func(a, c): return (Vector2((a.x - x), (a.z - z)).length() - Vector2((c.x - x), (c.z - z)).length()))
		q_ = l[0] if l.size() else null
	var top = 0 if thr else -1.2
	var v = flight((x + e), 0.9, (z + err(p, p.pas, (1 + (D * 0.055)) * hk)), T_, 0, top)
	kick(p, v.x, v.y, v.z)
	b_.top = top
	predict()
	recv = q_ if q_ else null
	rT = 0
	T[p.t].st.passes += 1
	passBy = p
	if ((p.t == u) and q_) and (cfg.auto or (p == ctrl)):
		ctrl = q_

func fkick(tz: float, ty: float, sag: float, pow_: float): # sag: أقصى انحراف جانبي للمسار بالمتر
	var p = rs.tk if phase == "restart" else null
	if p == null or p.w or rs.team != u: return false
	wind(p, func():
		var b_ = b
		var d = T[p.t].dir
		var pen_: bool = rs.type in ["pen", "shoot"]
		var z_ = tz + err(p, p.sho, 0.55 if pen_ else (0.5 if p.is_("fk") else 1.3))
		var y_ = clampf(ty + err(p, p.sho, 0.4 if pen_ else (0.35 if p.is_("fk") else 0.75)), 0.14, 5.0)
		var D = Vector2(d * PL - b_.x, z_ - b_.z).length()
		var sp = 19.0 + pow_ * 9.0
		var T_ = D / sp
		var cv_ = clampf(8.0 * sag / (T_ * T_), -15.0, 15.0) * d
		var top_ := 0.0
		if wall.size() and D > 12.0: # تنزل بعد ما تعدّي الحيطة
			var t_ = T_ * 9.4 / D
			top_ = clampf(2.0 * (2.32 + gauss() * 0.16 - 0.13 - (y_ - 0.13) * t_ / T_) / (t_ * (T_ - t_)) - G, 0.0, 9.0)
		var v = flight(d * PL, y_, z_, T_, cv_, top_)
		for q_ in wall:
			if not q_.out and not pen_: set_st(q_, ST.HEAD)
		kick(p, v.x, v.y, v.z)
		b_.cv = cv_
		b_.top = top_
		predict()
		recv = null
		var on = absf(z_) < GW and y_ < GH
		shot = {"p": p, "t": 0, "on": on, "d": D, "type": "curl" if absf(sag) > 0.8 else "", "dv": 0, "rolled": 0, "pen": 1 if pen_ else 0, "fk": 1}
		lsh = {"p": p, "t": t}
		T[p.t].st.shots += 1
		if on: T[p.t].st.on += 1
		exc = maxf(exc, 0.9)
		emit("shot", {"p": p, "d": D, "n": "curl" if absf(sag) > 0.8 else "normal"}), 0.24, 1)
	return true

func joy(k: int) -> void: # المستخدم بيختار الاحتفال
	if phase != "goal" or not gBy or gBy.out: return
	joyK = k
	set_st(gBy, ST.JOY, k)

func doShot(p, aimZ, pow, head = null, type = "", side = 0):
	cx(p.t)
	var b_ = b
	var d = T[p.t].dir
	var gx = d * PL
	var was_fk: bool = phase == "restart" and rs.type in ["free", "pen"]
	var pen = (phase == "restart") and ((rs.type == "pen") or (rs.type == "shoot"))
	var volley = ((not head) and (phase != "restart")) and (b_.y > 0.45)
	if ((not head) and (not type)) and (pow > 0.9):
		type = "power"
	if pen and (type == "chip"):
		type = "panenka"
		aimZ = 0
	if type == "curl":
		if not side:
			side = signf(aimZ) if (absf(aimZ) > 0.5) else (-signf(b_.z) if -signf(b_.z) else 1)
		if absf(aimZ) < 2.2:
			aimZ = side * 2.8
	var D = Vector2((gx - b_.x), (aimZ - b_.z)).length()
	var chip = (type == "chip") or (type == "panenka")
	var sp = (13 + (pow * 6)) if head else ((16 + (minf(pow, 0.9) * 13.5)) + ((p.sho - 70) * 0.05))
	var e = 1
	if type == "power":
		sp += 4
		e = 1.3
	if type == "low":
		sp += 1.5
		e = 0.85
	if type == "curl":
		sp *= 0.84
		e = 0.72
	if volley:
		sp += 2.5
		e *= 1.35
	if head:
		if p.is_("head"):
			sp += 3.5
			e *= 0.5
	else:
		if p.is_("power") and not chip:
			sp += 1.2 if type != "curl" else 0.6
			if D > 17: e *= 0.8
		if p.is_("curl") and type == "curl": e *= 0.6
		if p.is_("finish") and D < 17: e *= 0.62
		if was_fk and not pen and p.is_("fk"): e *= 0.55
	var T_ = clampf((D / 12.5), 0.75, 1.75) if chip else (D / float(sp))
	var far = 1 + (D * 0.05)
	var ez = err(p, p.sho, (((4.4 * far) * e) * (0.5 if chip else 1)))
	var ey = (err(p, p.sho, ((2.6 * far) * e)) * (0.5 + pow)) * (0.35 if chip else 1)
	var ty = clampf(((0.25 + (pow * 1.95)) + ey), 0.12, 6)
	if chip:
		ty = clampf(((1.35 + ((pow - 0.5) * 0.9)) + ey), 0.3, 4)
	if type == "low":
		ty = clampf((0.2 + (absf(ey) * 0.25)), 0.12, 0.8)
	if type == "power":
		ty = clampf((1.1 + (ey * 1.3)), 0.15, 6)
	if type == "curl":
		ty = clampf((1.45 + (ey * 0.7)), 0.2, 5)
	var tz = aimZ + ez
	var cv = 0 if ((head or chip) or (type == "low")) else (((side * d) * 8.5) if (type == "curl") else ((clampf((-(b_.z - aimZ) * 0.25), -4, 4) * (1 if (D > 14) else 0.3)) * d))
	var top = 3 if (type == "power") else (2 if (type == "low") else (-1.5 if chip else 0))
	var v = flight(gx, ty, tz, T_, cv, top)
	kick(p, v.x, v.y, v.z, (ST.HEAD if head else ST.KICK))
	b_.cv = cv
	b_.top = top
	predict()
	recv = null
	var on = (absf(tz) < GW) and (ty < GH)
	shot = {"p": p, "t": 0, "on": on, "d": D, "type": type, "dv": 0, "rolled": 0, "pen": 0}
	if was_fk: shot["fk2"] = 1
	lsh = {"p": p, "t": t}
	var st = T[p.t].st
	st.shots += 1
	if on:
		st.on += 1
	exc = maxf(exc, 0.8)
	emit("shot", {"p": p, "d": D, "n": ("head" if head else ("volley" if volley else (type if type else "normal")))})

func mode():
	var u_ = u
	return "att" if (((owner and (owner.t == u_)) or ((phase == "restart") and (rs.team == u_))) or (((not owner) and recv) and (recv.t == u_))) else "def"

func press(kind, pow = 0.3, type = "", side = 0):
	var p = ctrl
	var b_ = b
	if not p:
		return
	if (p.w or (phase == "pens")) or ((phase == "restart") and (rs.team != u)) or (lock and phase == "restart" and rs.tk != lock):
		return
	if (phase == "restart") or (owner == p):
		if (phase == "restart") and (rs.t < 0.1):
			return
		return act(p, kind, pow, type, side)
	if phase != "play":
		return
	if (not owner) and ((recv == p) or ((Vector2((b_.x - p.x), (b_.z - p.z)).length() < 4) and (mode() == "att"))):
		buf = {"kind": kind, "pow": pow, "type": type, "side": side, "t": t}
		return

func sit():
	var c = ctrl
	var o_ = owner
	var u_ = u
	if phase == "restart":
		if lock and rs.tk != lock: return "mate" if rs.team == u_ else "opp"
		return "ball" if (rs.team == u_) else "opp"
	if o_:
		return "ball" if (o_ == c) else ("mate" if (o_.t == u_) else "opp")
	return "ball" if (recv and (recv == c)) else ("opp" if (recv and (recv.t != u_)) else "loose")

func idle(p):
	return ((((p.st == 0) or (p.st == ST.JOCK)) or (p.st >= ST.PLANT)) or ((p.st == ST.STUM) and (p.sT > 0.3))) if ((not p.out) if p else p) else ((not p.out) if p else p)

func tackle():
	var p = ctrl
	var b_ = b
	if ((phase != "play") or (not idle(p))) or (p.pkT > 0.25):
		return false
	var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
	if D < 4:
		p.a = atan2((b_.x - p.x), (b_.z - p.z))
	set_st(p, ST.POKE)
	p.poke = 2
	p.pkT = 0.6
	var v = 5.6 if (D < 4) else 3
	p.vx = sin(p.a) * v
	p.vz = cos(p.a) * v
	return true

func slideT():
	var p = ctrl
	if (phase != "play") or (not idle(p)):
		return false
	var b_ = b
	if (Vector2((b_.x - p.x), (b_.z - p.z)).length() < 5) and (Vector2(inp.x, inp.z).length() < 0.3):
		p.a = atan2((b_.x - p.x), (b_.z - p.z))
		p.vz = 0
		p.vx = p.vz
	slide(p)
	return true

func pokeQ(p, o_):
	var b_ = b
	var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
	var dA = absf(wrapa((atan2((b_.x - p.x), (b_.z - p.z)) - p.a)))
	var loose = Vector2((b_.x - o_.x), (b_.z - o_.z)).length()
	return ((clampf((1.2 - (D * 0.55)), 0, 1) * 0.4) + (clampf((1.1 - dA), 0, 1) * 0.35)) + (clampf(((loose - 0.45) / 0.4), 0, 1) * 0.25)

func skill(kind = null, who = null):
	var p = who if who else ctrl
	var i = inp
	if ((((((not p) or p.w) or (phase != "play")) or (owner != p)) or (p.role == "GK")) or (not idle(p))) or (p.skT > 0):
		return null
	var _t8 = near((1 - p.t), p.x, p.z)
	var op = _t8[0]
	var od = _t8[1]
	var ob = wrapa((atan2((op.x - p.x), (op.z - p.z)) - p.a)) if op else 0
	var me = (p == ctrl) and (not o.ai[p.t])
	var m = Vector2(i.x, i.z).length() if me else 0
	var ia = wrapa((atan2(i.x, i.z) - p.a)) if (m > 0.3) else 0
	if not kind:
		kind = "spin" if ((absf(ob) > 1.9) and (od < 2.5)) else ("drag" if ((od < 1.5) and (absf(ob) < 0.6)) else ("step" if (R() < 0.5) else "elas"))
	var s = signf(ia) if (absf(ia) > 0.35) else (-1 if (ob > 0) else 1)
	var v = maxf(p.sp, 2.4)
	var front = (absf(ob) < 1.5) if ((od < 2.8) if op else op) else ((od < 2.8) if op else op)
	p.sm = {"n": kind, "s": s, "go": 0, "a": wrapa((p.a + {"step": (s * 0.75), "drag": ((PI * 0.92) * s), "spin": (s * 0.7), "elas": (s * 1.05)}[kind])), "v": {"step": (v + 1.1), "drag": 3.2, "spin": (v + 0.9), "elas": (v + 0.7)}[kind], "at": {"step": 0.22, "drag": 0.24, "spin": 0.27, "elas": 0.2}[kind]}
	var slow = {"step": 0.8, "drag": 0.25, "spin": 0.85, "elas": 0.7}[kind]
	p.vx *= slow
	p.vz *= slow
	p.skT = 0.95
	p.ev = 0.62
	p.stam = maxf(0.1, (p.stam - (0.006 if p.is_("drib") else 0.014)))
	set_st(p, ST.SKILL, {"step": (-s * 2), "drag": 0, "spin": 3, "elas": (s * 4)}[kind])
	if front:
		var lunge = (op.st == ST.POKE) or (Vector2((op.vx - p.vx), (op.vz - p.vz)).length() > 3.5)
		var ok = clampf((((0.38 + ((p.ctl - op.def) * 0.008)) + (0.25 if lunge else 0)) + (0.12 if ((kind == "spin") and (od < 1.3)) else 0)) + (0.2 if p.is_("drib") else 0.0) - (0.12 if op.is_("wall") else 0.0), 0.12, 0.92)
		if R() < ok:
			if p.is_("drib"): emit("tr", {"p": p, "n": "drib"})
			op.cd = 0.7
			if idle(op):
				set_st(op, ST.STUM, -s)
	emit("skill", {"p": p, "n": SK[kind]})
	return SK[kind]

func skillStep(p, dt):
	cx(p.t)
	var s = p.sm
	if not s:
		return
	if p.sT < s.at:
		return
	if not s.go:
		s.go = 1
		if s.n == "drag":
			p.ba = null
	turn(p, s.a, dt, (16 if (s.n == "drag") else 11))
	var k = minf(1, (dt * 14))
	p.vx += ((sin(s.a) * s.v) - p.vx) * k
	p.vz += ((cos(s.a) * s.v) - p.vz) * k

func flick(btn, dir, w):
	var p = ctrl
	var b_ = b
	var T_ = tac
	var t_ = t
	var o_ = owner
	if (phase != "play") or (not p):
		return null
	var mine = o_ == p
	var a = atan2(w.x, w.z)
	var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
	if (btn == "run") and mine:
		if not idle(p):
			return null
		if dir == "up":
			p.burst = 1.1
			p.stam = maxf(0.1, (p.stam - 0.03))
			var v = minf(vmax(p, true), (p.sp + 1.6))
			p.vx = sin(p.a) * v
			p.vz = cos(p.a) * v
			return "انطلاقة"
		if dir == "down":
			p.vx *= 0.1
			p.vz *= 0.1
			p.drag = 0.5
			p.ev = 0.35
			set_st(p, ST.SKILL, 0)
			p.sm = null
			return "وقفة مفاجئة"
		if dir == "left":
			p.shT = 1.6
			return "حماية الكورة"
		p.close = 2.4
		return "مراوغة قريبة"
	if btn == "run":
		if not idle(p):
			return null
		if dir == "up":
			var q_ = atan2((b_.x - p.x), (b_.z - p.z)) if (D < 9) else a
			var v_1 = vmax(p, true) * 1.12
			p.a = q_
			p.vx = sin(q_) * v_1
			p.vz = cos(q_) * v_1
			p.pkT = minf(p.pkT, 0.05)
			return "اندفاع"
		if dir == "down":
			T_.side = {"n": "back", "t": (t_ + 1.1), "p": p}
			return "ارجع غطّي"
		if dir == "left":
			T_.press = t_ + 4
			return "زميلك بيضغط معاك"
		T_.press = t_ + 5
		T_.up = t_ + 5
		T_.drop = 0
		return "ضغط جماعي"
	if btn == "shoot":
		if dir == "down":
			return "زحلقة" if slideT() else null
		if (not idle(p)) or (p.pkT > 0.3):
			return null
		if dir == "up":
			p.pkT = 0.8
			set_st(p, ST.POKE)
			p.poke = 0
			var q_2 = atan2((b_.x - p.x), (b_.z - p.z))
			p.a = q_2
			p.vx = sin(q_2) * 5.6
			p.vz = cos(q_2) * 5.6
			if ((o_ and (o_.t != p.t)) and (o_.role != "GK")) and (Vector2((o_.x - p.x), (o_.z - p.z)).length() < 1.7):
				var ok = clampf(((0.42 + ((p.phy - o_.phy) * 0.012)) - (0.3 if (o_.ev > 0) else 0)), 0.08, 0.85)
				if R() < ok:
					o_.vx += sin(q_2) * 3
					o_.vz += cos(q_2) * 3
					steal(p, o_)
				else:
					if R() < 0.25:
						foul(p, o_)
					else:
						p.pkT = 0.9
			return "كتف قانوني"
		set_st(p, ST.POKE)
		p.poke = 3 if (dir == "right") else 2
		p.pkT = 0.65
		if D < 4:
			p.a = atan2((b_.x - p.x), (b_.z - p.z))
		if dir == "right":
			p.vx = sin(p.a) * 6
			p.vz = cos(p.a) * 6
			return "قطع وتشتيت"
		var sd = (signf(wrapa((o_.a - p.a))) if signf(wrapa((o_.a - p.a))) else 1) if o_ else 1
		p.vx = sin((p.a + (sd * 0.7))) * 6
		p.vz = cos((p.a + (sd * 0.7))) * 6
		return "قطع جانبي"
	if btn == "through":
		if dir == "up":
			T_.trap = t_ + 2.6
			return "مصيدة تسلل"
		if dir == "down":
			T_.gk = t_ + 3.5
			return "الحارس يخرج"
		T_.side = {"n": "cut", "w": w, "t": (t_ + 1.1), "p": p}
		return "اقفل الشمال" if (dir == "left") else "اقفل اليمين"
	if btn == "skill":
		if dir == "up":
			T_.up = t_ + 6
			T_.drop = 0
			return "الخط يطلع"
		if dir == "down":
			T_.gk = t_ + 3.5
			return "الحارس يخرج"
		T_.shift = {"s": (signf(w.z) if signf(w.z) else 1), "t": (t_ + 5)}
		return "الفريق يميل شمال" if (dir == "left") else "الفريق يميل يمين"
	return null

func act(p, kind, pow, type = "", side = 0):
	cx(p.t)
	if (not _w) and (not ((phase == "restart") and (rs.type == "throw"))):
		var s = dupl(inp)
		var _f9 = func():
			cx(p.t)
			var q_ = inp
			inp = merged(q_, {"x": s.x, "z": s.z})
			act(p, kind, pow, type, side)
			inp = q_
		return wind(p, _f9, (0.22 if (phase == "restart") else ((0.15 + (pow * 0.08)) if (kind == "shoot") else (0.14 if (((type == "lob") or (type == "wide")) or (pow > 0.5)) else (0.06 + (pow * 0.06))))), (1 if (kind == "shoot") else (2 if (((type == "lob") or (type == "wide")) or ((kind == "pass") and (pow > 0.5))) else 0)))
	var i = inp
	var m = Vector2(i.x, i.z).length()
	var a = atan2(i.x, i.z) if (m > 0.3) else p.a
	var b_ = b
	var d = T[p.t].dir
	var rt = rs.type if (phase == "restart") else ""
	if rt == "throw":
		kind = "pass"
	if (kind == "shoot") and (rt != "goalkick"):
		var gd = Vector2(((d * PL) - b_.x), b_.z).length()
		if gd < 42:
			return doShot(p, aim(i, m, rt, d), pow, false, type, side)
		return lobTo(p, (b_.x + (sin(a) * (22 + (pow * 25)))), (b_.z + (cos(a) * (22 + (pow * 25)))), null)
	if (((((kind == "through") and (not type)) and (not rt)) and o2) and (o2.p != p)) and (not o2.p.out):
		var q_ = o2.p
		o2 = null
		passTo(p, q_, (5 + (pow * 8)))
		emit("pass", {"n": "رجّعها له"})
		return
	if type and (not rt):
		var r = special(p, kind, pow, type, side, a, d)
		if r:
			emit("pass", {"n": r})
			return
	var best = pickPass(p, a, kind, pow, rt)
	var lob = (kind == "pass") and ((((pow > 0.5) and (rt != "throw")) or (rt == "corner")) or ((rt == "goalkick") and (pow > 0.35)))
	if not best and rt == "throw": best = near(p.t, b_.x, b_.z, p)[0] # التماس دايمًا لأقرب زميل
	if not best:
		var L = 18 if (kind == "through") else 12
		var x = b_.x + (sin(a) * L)
		var z = b_.z + (cos(a) * L)
		if lob or (rt == "throw"):
			return lobTo(p, (b_.x + (sin(a) * (14 + (pow * 22)))), (b_.z + (cos(a) * (14 + (pow * 22)))), null)
		var _t10 = near(p.t, x, z, p)
		var q_1 = _t10[0]
		kick(p, (sin(a) * 14), 0, (cos(a) * 14))
		recv = q_1
		rT = 0
		passBy = p
		T[p.t].st.passes += 1
		if p.t == u:
			ctrl = q_1
		return
	if rt == "throw":
		return lobTo(p, best.x, best.z, best)
	if lob:
		return lobTo(p, ((best.x + best.vx) + (d * 2)), (best.z + best.vz), best)
	if (((((kind == "pass") and (not o.ai[p.t])) and (cfg.aP == 2)) and (not rt)) and (lane(b_, best, p.t) < 0.8)) and (Vector2((best.x - b_.x), (best.z - b_.z)).length() > 9):
		p.kk = 2
		return lobTo(p, (best.x + (best.vx * 0.9)), (best.z + (best.vz * 0.9)), best)
	passTo(p, best, ((7 + (pow * 9)) if (kind == "through") else 0), (a if (m > 0.3) else null), [0, 0.6, 1][cfg.aP])

func pickPass(p, a, kind = "pass", pow = 0, rt = ""):
	var b_ = b
	var d = T[p.t].dir
	var L = offLine(p.t)
	var far = 28 if (pow > 0.5) else 13
	var old = pp.q if (pp and (pp.p == p)) else null
	var best = null
	var bs = 1000000000
	for q_ in team(p.t):
		if q_ != p:
			var dx = q_.x - b_.x
			var dz = q_.z - b_.z
			var D = Vector2(dx, dz).length()
			if ((D < 2.5) or (D > 55)) or ((q_.role == "GK") and (D > 25)):
				continue
			var da = absf(wrapa((atan2(dx, dz) - a)))
			if da > (4 if (rt == "kickoff") else 1):
				continue
			var s = ((((((da * 12) + (absf((D - far)) * 0.1)) + (maxf(0, (1.9 - lane(b_, q_, p.t))) * 4)) - (minf(5, (near((1 - p.t), q_.x, q_.z))[1]) * 0.4)) + (7 if ((q_.x * d) > (L + 0.3)) else 0)) - (1.5 if ((kind == "through") and (q_.role == "FW")) else 0)) - (1.3 if (q_ == old) else 0)
			if s < bs:
				bs = s
				best = q_
	return best

func aimMate():
	var p = ctrl
	var i = inp
	if (((rs.tk != p) or (rs.type == "pen")) or (rs.type == "shoot")) if (phase == "restart") else (owner != p):
		pp = null
		return null
	var q_ = pickPass(p, (atan2(i.x, i.z) if (Vector2(i.x, i.z).length() > 0.3) else p.a), "pass", 0, (rs.type if (phase == "restart") else ""))
	pp = {"p": p, "q": q_} if q_ else null
	return q_

func pickMate(p, a, cone, want, f = func(): return 0):
	var b_ = b
	var best = null
	var bs = 1000000000
	for q_ in team(p.t):
		if (q_ != p) and (q_.role != "GK"):
			var dx = q_.x - b_.x
			var dz = q_.z - b_.z
			var D = Vector2(dx, dz).length()
			var da = absf(wrapa((atan2(dx, dz) - a)))
			if ((D < 3) or (D > 52)) or (da > cone):
				continue
			var s = ((da * 10) + (absf((D - want)) * 0.16)) + f.call(q_)
			if s < bs:
				bs = s
				best = q_
	return best

func special(p, kind, pow, type, side, a, d):
	var b_ = b
	var lane_ = func(q_): return (maxf(0, (2 - lane(b_, q_, p.t))) * 2)
	var fw = func(m): return (-2 if (m.role == "FW") else 0) - (1.5 if m.is_("fast") else 0.0)
	var hd_ = func(m): return -3.0 if m.is_("head") and m.x * d > PL - 24 else 0.0
	var q_ = null
	if kind == "pass":
		if type == "lob":
			q_ = pickMate(p, a, 1.1, 22, hd_)
			if q_:
				lobTo(p, ((q_.x + q_.vx) + (d * 2)), (q_.z + q_.vz), q_)
			else:
				lobTo(p, (b_.x + (sin(a) * 22)), (b_.z + (cos(a) * 22)), null)
			return "كورة عالية"
		if type == "onetwo":
			q_ = pickMate(p, a, 1.5, 10, lane_)
			if not q_:
				return null
			passTo(p, q_)
			o2 = {"p": p, "q": q_, "t": t}
			return "هات وخد"
		if type == "wide":
			side = -signf(b_.z) if -signf(b_.z) else 1
			q_ = pickMate(p, atan2((d * 0.35), side), 1.15, 32)
			if not q_:
				return null
			lobTo(p, ((q_.x + (q_.vx * 1.4)) + (d * 2)), (q_.z + (q_.vz * 1.4)), q_)
			return "قلب اللعب"
		if type == "fast":
			q_ = pickMate(p, a, 1, 18, lane_)
			if not q_:
				return null
			passTo(p, q_, 0, null, 1, 1)
			return "باص صاروخي"
	else:
		if kind == "through":
			if type == "lob":
				q_ = pickMate(p, a, 1.2, 20, fw)
				if not q_:
					return null
				lobTo(p, ((q_.x + (q_.vx * 1.3)) + (d * (6 + (pow * 6)))), (q_.z + (q_.vz * 1.3)), q_, 1.25)
				return "بينية عالية"
			if type == "heel":
				q_ = pickMate(p, (p.a + PI), 1.3, 8, lane_)
				if not q_:
					return null
				passTo(p, q_)
				return "كعب"
			if type == "fast":
				q_ = pickMate(p, a, 1.1, 18, func(m): return (fw.call(m) + lane_.call(m)))
				if not q_:
					return null
				passTo(p, q_, (5 + (pow * 7)), null, 1, 1)
				return "بينية سريعة"
			if type == "curl":
				q_ = pickMate(p, a, 1.2, 18, fw)
				if not q_:
					return null
				passTo(p, q_, (6 + (pow * 7)))
				side = signf((q_.z - b_.z)) if signf((q_.z - b_.z)) else 1
				var v = Vector2(b_.vx, b_.vz).length()
				var D = Vector2(((q_.x + (d * 8)) - b_.x), (q_.z - b_.z)).length()
				var T_ = minf(2, (D / float((v * 0.72))))
				var gc = (side * d) * 4.5
				var dl = ((((-0.5 * gc) * T_) * T_) / float(D)) * 0.8
				var c = cos(dl)
				var n = sin(dl)
				var vx = b_.vx
				b_.vx = (vx * c) - (b_.vz * n)
				b_.vz = (vx * n) + (b_.vz * c)
				b_.gc = gc
				predict()
				return "بينية ملفوفة"
	return null

func aim(i, m, rt, d):
	var b_ = b
	if m < 0.25:
		return 0 if rt else (-signf(b_.z) * 1.6)
	var full = clampf((i.z * 3.4), -3.3, 3.3)
	if cfg.aS == 2:
		return full
	var raw = clampf((b_.z + (((i.z / float(i.x)) * d) * (PL - (b_.x * d)))), -14, 14) if ((i.x * d) > 0.1) else (signf(i.z) * 14)
	return ((full * 0.6) + (clampf(raw, -6, 6) * 0.4)) if cfg.aS else raw

func swap(dir = null):
	var b_ = b
	var c = ctrl
	var g = -T[u].dir * PL
	var o_ = owner
	if phase != "play" or lock or not c:
		return null
	var best = null
	var bs = 1000000000
	if (((not dir) and o_) and (o_.t == u)) and (o_ != c):
		best = o_
	else:
		for p in team(u):
			if (p == c) or (p.role == "GK"):
				continue
			var s = null
			if dir:
				var dx = p.x - c.x
				var dz = p.z - c.z
				var D = Vector2(dx, dz).length()
				var a = absf(wrapa((atan2(dx, dz) - atan2(dir.x, dir.z))))
				if a > 1.15:
					continue
				s = (D * 0.35) + (a * 14)
			else:
				var lx = g - b_.x
				var lz = -b_.z
				var L = Vector2(lx, lz).length() if Vector2(lx, lz).length() else 1
				var k = clampf(((((p.x - b_.x) * lx) + ((p.z - b_.z) * lz)) / float((L * L))), 0, 1)
				var off = Vector2(((p.x - b_.x) - (lx * k)), ((p.z - b_.z) - (lz * k))).length()
				s = ((off * 1.1) + (Vector2((p.x - b_.x), (p.z - b_.z)).length() * 0.7)) + (9 if (k <= 0) else 0)
			if s < bs:
				bs = s
				best = p
	if best:
		ctrl = best
		swT = t + 1
	return best

func slide(p):
	var s = Vector2(p.vx, p.vz).length()
	var a = atan2(p.vx, p.vz) if (s > 1) else p.a
	p.a = a
	set_st(p, ST.SLIDE)
	p.hit = 0
	p.vx = sin(a) * 7.6
	p.vz = cos(a) * 7.6

func lane(b_, q_, t_):
	var dx = q_.x - b_.x
	var dz = q_.z - b_.z
	var L2 = ((dx * dx) + (dz * dz)) if ((dx * dx) + (dz * dz)) else 1
	var m = 9
	for o_ in P:
		if (o_.t != t_) and (not o_.out):
			var k = clampf(((((o_.x - b_.x) * dx) + ((o_.z - b_.z) * dz)) / float(L2)), 0, 1)
			if k < 0.06:
				continue
			var d = Vector2(((o_.x - b_.x) - (dx * k)), ((o_.z - b_.z) - (dz * k))).length() - (k * 0.6)
			if d < m:
				m = d
	return m

func bestPass(p, force):
	var d = T[p.t].dir
	var b_ = b
	var L = offLine(p.t)
	var best = null
	var bs = -99 if force else 0.6
	for q_ in team(p.t):
		if q_ != p:
			var D = Vector2((q_.x - b_.x), (q_.z - b_.z)).length()
			if (((D < 4) or (D > 38)) or ((q_.role == "GK") and ((not force) and (R() < 0.8)))) or ((q_.x * d) > (L + (0.9 if R() < 0.1 else 0.2))):
				continue
			var ln = lane(b_, q_, p.t)
			var _t11 = near((1 - p.t), q_.x, q_.z)
			var op = _t11[1]
			var gain_ = (q_.x - b_.x) * d
			var s = ((((((minf(ln, 3) * 1.1) + (minf(op, 6) * 0.26)) + (gain_ * 0.095)) - (absf((D - 14)) * 0.03)) + (R() * 0.7)) - (2.4 if (ln < 1.3) else 0)) - 2.5
			if s > bs:
				bs = s
				best = q_
	ps = bs
	return best

func ownerAI(p, dt):
	var d = T[p.t].dir
	var b_ = b
	var q_ = q(p.t)
	var gx = d * PL
	if (dr and (p == P[8])) and (dr.st < 2):
		return stop(p, dt)
	p.hold += dt
	p.think -= dt
	if p.role == "GK":
		stop(p, dt)
		p.a += (wrapa(((d * 1.57) - p.a)) * dt) * 6
		if p.hold > 1.5:
			var c = bestPass(p, true)
			if c and (ps > 0.9):
				wind(p, func(): return passTo(p, c))
			else:
				wind(p, func(): return lobTo(p, (d * 6), ((R() - 0.5) * 40), null), 0.16, 2)
		return
	var gd = Vector2((gx - p.x), p.z).length()
	var _t12 = near((1 - p.t), p.x, p.z)
	var op = _t12[0]
	var od = _t12[1]
	if p.think <= 0:
		var cl = ctrl
		if ((((((p.t == u) and cl) and (cl != p)) and cl.calling) and (p.hold > 0.25)) and (lane(b_, cl, p.t) > 0.7)) and ((cl.x * d) < (offLine(p.t) + 0.2)):
			return wind(p, func(): return passTo(p, cl))
		p.think = (0.2 + (R() * 0.2)) / float(q_)
		var ang = absf(p.z) / float((absf((gx - p.x)) + 0.1))
		var ln = lane(b_, {"x": gx, "z": 0}, p.t)
		var ws = ((((0.98 if (gd < 12) else (0.82 if (gd < 19) else (0.52 if (gd < 25) else 0.2))) * maxf(1, q_)) * (1.25 if (ln > 1) else 0.6)) * (0.6 + (p.sho / 150.0))) * (1.7 if p.is_("power") and gd > 18 else 1.0) if ((gd < 29) and (ang < 1.7)) else 0
		if R() < ws:
			var gk = gkOf((1 - p.t))
			var sd = -signf(gk.z) if (gk and (absf((gk.z - (p.z * 0.2))) > 0.3)) else (-1 if (R() < 0.5) else 1)
			var ty = ("curl" if (gd > 15) else ("chip" if (gk and (absf(gk.x) < (PL - 4.5))) else "low")) if (R() < (0.65 if p.is_("curl") and gd > 14 else 0.3)) else ""
			if p.is_("power") and gd > 18 and R() < 0.6: ty = "power"
			var az = sd * (1.5 + (R() * 1.9))
			var pw = (0.28 + (R() * 0.42)) + (0.12 if (gd > 18) else 0)
			return wind(p, func(): return doShot(p, az, pw, false, ty, ((sd * d) if (ty == "curl") else 0)), 0.19, 1)
		if (((od < 2.2) and (p.sp > 2)) and (p.skT <= 0)) and (R() < ((0.2 * q_) * (1.6 if (p.role == "FW") else 1) * (1.9 if p.is_("drib") else 1.0))):
			var w = wrapa((atan2((op.x - p.x), (op.z - p.z)) - p.a))
			if (absf(w) < 1.5) and skill("", p):
				return
		var wing = (absf(p.z) > 17) and ((p.x * d) > 34)
		if wing and (R() < (0.6 if p.is_("cross") else 0.4)):
			var hm = afind(team(p.t), func(m): return m != p and m.is_("head") and m.x * d > PL - 22 and absf(m.z) < 14)
			if hm: return wind(p, func(): return lobTo(p, clampf(hm.x * d + 2.0, PL - 13, PL - 6) * d, hm.z * 0.7, hm), 0.16, 2)
			return wind(p, func(): return lobTo(p, (d * (PL - 8)), ((-signf(p.z) * R()) * 3), null), 0.16, 2)
		var c_1 = bestPass(p, false)
		if c_1 and (((od < 3) and (R() < ((0.42 * q_) + (ps * 0.16)))) or (((p.hold > 0.9) and (ps > 1)) and (R() < (0.1 + (ps * 0.13))))):
			var lead = 6 if (((c_1.role == "FW") and (R() < (0.35 * q_))) and (ps > 1.2)) else 0
			return wind(p, func(): return passTo(p, c_1, lead))
		if ((od < 1.8) and ((p.x * d) < -25)) and (R() < 0.35):
			return wind(p, func(): return lobTo(p, (p.x + (d * 35)), (p.z * 0.6), null), 0.16, 2)
	var dx = (gx * 0.97) - p.x
	var dz = ((p.z * 0.75) if (absf((p.x - gx)) > 22) else 0) - p.z
	var D = Vector2(dx, dz).length() if Vector2(dx, dz).length() else 1
	dx = dx / float(D)
	dz = dz / float(D)
	for o_ in P:
		if (o_.t != p.t) and (not o_.out):
			var ex = p.x - o_.x
			var ez = p.z - o_.z
			var e = Vector2(ex, ez).length()
			if (e < 5) and (e > 0.01):
				var ah = 1 if (((o_.x - p.x) * d) > -0.5) else 0.35
				var w_2 = (((5 - e) / 5.0) * 1.15) * ah
				dx += ((ex / float(e)) * w_2) * 0.3
				dz += (ez / float(e)) * w_2
	if absf(p.z) > (PW - 3):
		dz -= signf(p.z) * 1
	D = Vector2(dx, dz).length() if Vector2(dx, dz).length() else 1
	var v = vmax(p, (((od > 2.4) or ((p.x * d) > 12)) and (p.stam > 0.25))) * 0.97
	acc(p, ((dx / float(D)) * v), ((dz / float(D)) * v), dt)

func laneCover(p, o_, d):
	var b_ = b
	var m = null
	var v = -1000000000
	for q_ in P:
		if (((q_.t == o_.t) and (q_ != o_)) and (not q_.out)) and (q_.role != "GK"):
			var D = Vector2((q_.x - b_.x), (q_.z - b_.z)).length()
			if (D < 5) or (D > 24):
				continue
			var k = (-q_.x * d) - (D * 0.4)
			if k > v:
				v = k
				m = q_
	return [((b_.x + ((m.x - b_.x) * 0.42)) - (d * 1.2)), (b_.z + ((m.z - b_.z) * 0.42))] if m else [(b_.x - (d * 5)), (b_.z * 0.8)]

func gkAI(p, dt):
	cx(p.t)
	var d = T[p.t].dir
	var b_ = b
	var gx = -d * PL
	var s = shot
	if s and (s.p.t != p.t):
		s.t += dt
		if p.st == ST.SAVE:
			return stop(p, dt)
		var c = cross(p.x) if ((not s.rolled) and ((b_.vx * (p.x - b_.x)) > 0)) else null
		if c and (not s.dv):
			var rt = (0.235 - (p.gk * 0.0012)) - (((q(p.t) - 1) * 0.1) if o.ai[p.t] else 0)
			var dv = 4.2 + (p.gk * 0.014)
			var dz = c.z - p.z
			var need = absf(dz)
			var sd = signf(dz) if signf(dz) else 1
			var dive = func(z, y):
				s.dv = 1
				var g = signf((z - p.z)) if signf((z - p.z)) else 1
				p.sd = g
				set_st(p, ST.DIVE, ((1 if ((-sin(p.a) * g) >= 0) else -1) * (1 + clampf((y / 2.6), 0, 0.98))))
				p.dz = (p.z + (g * 0.12)) if (absf((z - p.z)) < 1.15) else (z - (g * 1.12))
				p.dv = dv
			if s.pen:
				var g = signf(c.z) if (R() < (0.46 + (p.gk * 0.002))) else (0 if (R() < 0.25) else -signf(c.z))
				if (p.t == u) and (absf(inp.z) > 0.3):
					g = signf(inp.z)
				s.dv = 1
				if g:
					dive.call((g * clampf(absf(c.z), 1.4, 3.3)), c.y)
					p.dv = dv + 0.8
				return
			if s.get("fk2") and p.t == u and absf(inp.z) > 0.35 and s.t > 0.1:
				var g2 = signf(inp.z)
				var right: bool = g2 == signf(c.z - p.z) and absf(c.z) < GW + 0.6
				dive.call(c.z if right else (p.z + g2 * 2.2), c.y if right else 1.0)
				p.dv = dv + 0.9
				return
			var on = (absf(c.z) < (GW + 0.45)) and (c.y < (GH + 0.35))
			if (not on) or (s.t < rt):
				p.vx *= 0.9
				p.vz *= 0.86
				return face(p, b_.x, b_.z, dt)
			if (c.t > 1.1) and (s.type == "chip"):
				go(p, (gx + (d * 0.4)), clampf(c.z, -3.4, 3.4), true, dt, true)
				return face(p, b_.x, b_.z, dt)
			if need < 0.6:
				p.vx *= 0.85
				p.vz += (clampf((dz * 6), -3, 3) - p.vz) * minf(1, (dt * 12))
				if c.t < 0.24:
					s.dv = 1
					set_st(p, ST.SAVE, clampf((c.y / 2.6), 0, 1))
				return face(p, b_.x, b_.z, dt)
			if c.t > ((0.2 + (maxf(0, (need - 1.15)) / float(dv))) + 0.1):
				p.vx *= 0.85
				p.vz += ((sd * minf(3.3, (need * 5))) - p.vz) * minf(1, (dt * 11))
				return face(p, b_.x, b_.z, dt)
			return dive.call(c.z, c.y)
		stop(p, dt)
		face(p, b_.x, b_.z, dt)
		return
	var inBox = (((b_.x - gx) * d) < 15) and (absf(b_.z) < 18)
	if ((not owner) and inBox) and (not (recv and (recv.t == p.t))):
		var me = reach(p)
		var _t13 = near((1 - p.t), b_.x, b_.z)
		var o_ = _t13[0]
		if (not o_) or (me[2] < (reach(o_)[2] + 0.05)):
			return go(p, me[0], me[1], true, dt, true)
	if (((p.t == u) and (tac.gk > t)) and (not (owner and (owner.t == p.t)))) and (((b_.x - gx) * d) < 34):
		return go(p, b_.x, b_.z, true, dt, true)
	var D = Vector2((b_.x - gx), b_.z).length() if Vector2((b_.x - gx), b_.z).length() else 1
	var own = owner
	var k = clampf((D * 0.11), 0.7, 8)
	if ((own and (own.t != p.t)) and (D < 17)) and ((near(p.t, (own.x - (d * 2)), own.z, p))[1] > 3):
		k = minf((D * 0.42), 6.5)
	var tx = gx + (((b_.x - gx) / float(D)) * k)
	var tz = clampf(((b_.z / float(D)) * k), -3.1, 3.1)
	go(p, tx, tz, (D < 20), dt)
	if p.sp < 3.5:
		face(p, b_.x, b_.z, dt)

func fieldAI(p, dt):
	var b_ = b
	var o_ = owner
	var d = T[p.t].dir
	if o2 and (o2.p == p):
		var L = offLine(p.t)
		var tx = minf(((p.x * d) + 10), maxf((L - 0.4), ((p.x * d) - 0.5)))
		return go(p, (tx * d), (p.z * 0.96), true, dt, true)
	if (p == recv) and (not o_):
		var r = reach(p)
		return go(p, r[0], r[1], (r[2] > 0.5), dt, true)
	if (not o_) and (p == chase[p.t]):
		var r_1 = reach(p)
		return go(p, r_1[0], r_1[1], true, dt, true)
	if o_ and (o_.t != p.t):
		var k = pressers[p.t].find(p)
		if (k == 0) and (o_.role != "GK"):
			var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
			return go(p, (b_.x + (o_.vx * 0.25)), (b_.z + (o_.vz * 0.25)), (D > 2.5), dt, true)
		if (k == 1) and (o_.role != "GK"):
			if ((p.t == u) and (tac.press > t)) or sty[p.t] == 2:
				return go(p, (b_.x + (o_.vx * 0.3)), (b_.z + (o_.vz * 0.3)), true, dt, true)
			var lc = laneCover(p, o_, d)
			return go(p, lc[0], lc[1], true, dt)
	if ((((o_ and (o_.t == p.t)) and runs) and runs[p.t]) and (runs[p.t].p == p)) and (runs[p.t].t > t):
		var L_2 = offLine(p.t)
		return go(p, (minf(((p.x * d) + 9), (L_2 + runs[p.t].m)) * d), (p.z + ((-1 if (p.z > 0) else 1) * 2)), true, dt, true)
	if o_ and o_.t == p.t and sup.has(p):
		var g_ = sup[p]
		return go(p, g_[0], g_[1], (Vector2(g_[0] - p.x, g_[1] - p.z).length() > 5), dt)
	var s = shape(p, (o_.t if o_ else poss))
	if (o_ and (o_.t != p.t)) and (p.role != "FW"):
		var m = null
		var md = 11 if (p.role == "DF") else 8
		for q_ in P:
			if (((q_.t != p.t) and (not q_.out)) and (q_ != o_)) and (q_.role != "GK"):
				var D_3 = Vector2((q_.x - s[0]), (q_.z - s[1])).length()
				if D_3 < md:
					md = D_3
					m = q_
		if m:
			var gx = -d * PL
			var D_4 = Vector2((gx - m.x), m.z).length() if Vector2((gx - m.x), m.z).length() else 1
			s[0] = (s[0] * 0.35) + ((m.x + (((gx - m.x) / float(D_4)) * 1.8)) * 0.65)
			s[1] = (s[1] * 0.35) + ((m.z - ((m.z / float(D_4)) * 1.8)) * 0.65)
	if (o_ and (o_.t == p.t)) and (p != o_):
		var D_5 = Vector2((p.x - o_.x), (p.z - o_.z)).length()
		if (p.role != "DF") and (D_5 < 26):
			if (not p.off) or (p.offT < t):
				p.offT = t + 0.5
				var best = 0
				var bv = -9
				for k_6 in [0, -5, 5, -9, 9]:
					var q_7 = {"x": s[0], "z": clampf((s[1] + k_6), (-PW + 2), (PW - 2))}
					var v = (minf(3, lane(b_, q_7, p.t)) + (minf(5, (near((1 - p.t), q_7.x, q_7.z))[1]) * 0.5)) - (absf(k_6) * 0.09)
					if v > bv:
						bv = v
						best = k_6
				p.off = best if best else 0.001
			s[1] = clampf((s[1] + p.off), (-PW + 2), (PW - 2))
	else:
		p.off = 0
	go(p, s[0], s[1], (Vector2((s[0] - p.x), (s[1] - p.z)).length() > 12), dt)
	if p.sp < 1:
		face(p, b_.x, b_.z, dt)

func userMove(p, dt):
	if p == recv and not owner and phase == "play" and b.y > 0.9 and idle(p) and Vector2(T[p.t].dir * PL - b.x, b.z).length() < 34 and Vector2(T[p.t].dir * PL - p.x, p.z).length() < 24: # اللاعب بيطلع للعرضية لوحده
		var h_ = reach(p)
		if inp.x * (h_[0] - p.x) + inp.z * (h_[1] - p.z) > -0.8: return go(p, h_[0], h_[1], true, dt, true)
	var i = inp
	var m = minf(1, Vector2(i.x, i.z).length())
	var b_ = b
	var o_ = owner
	var st = m > 0.12
	p.calling = false
	if (p.st == ST.JOCK) and (not i.jock):
		set_st(p, 0)
	var spr = (p.stam > 0.05) if i.run else i.run
	if spr and (p.sp > 4):
		p.stam = maxf(0, (p.stam - ((dt * (0.018 if p.is_("motor") else 0.034)) * (1.5 - (p.sta / 110.0)))))
	if (p.role == "GK") and (o_ == p):
		if st:
			p.a += (wrapa((atan2(i.x, i.z) - p.a)) * dt) * 5
		stop(p, dt)
		p.hold += dt
		if p.hold > 5:
			act(p, "pass", 0.6)
		return
	p.hold = (p.hold + dt) if (o_ == p) else 0
	if ((o_ != p) and (recv == p)) and (rT < 2.6):
		var r = meet(p, (i.x / float(m)) if st else 0, (i.z / float(m)) if st else 0, m)
		var dx = r[0] - p.x
		var dz = r[1] - p.z
		var D = Vector2(dx, dz).length() if Vector2(dx, dz).length() else 1
		var c = (((dx * i.x) + (dz * i.z)) / float((D * m))) if st else 1
		var mine = last == p
		var s0 = in0
		var nw = st if mine else (((Vector2(s0.x, s0.z).length() < 0.3) or (absf(wrapa((atan2(i.x, i.z) - atan2(s0.x, s0.z)))) > 0.8)) if (s0 if st else st) else (s0 if st else st))
		if not (nw and ((c < -0.1) if mine else ((((m > 0.8) and (D > 2)) and (c < -0.4)) and (rT > 0.45)))):
			var bx = b_.x - p.x
			var bz = b_.z - p.z
			var near_ = Vector2(bx, bz).length()
			# السرعة على قد المسافة والوقت، فبيوصل مع الكورة من غير فرملة
			var need = D / maxf(r[2], 0.12)
			var top = vmax(p, i.run or (r[2] < 0.35) or need > vmax(p, false))
			var sp_ = minf(top, need * 1.06)
			if st and near_ < 1.6 and D > 0.25: sp_ = maxf(sp_, minf(top, vmax(p, i.run) * 0.7 * m))
			if D < 0.55 and not st:
				stop(p, dt)
			else:
				var ux = dx / D
				var uz = dz / D
				if st:
					var k_ = clampf(1.0 - (near_ / 1.5), 0.0, 0.6) if D < 0.8 else 0.0
					ux = lerpf(ux, i.x / float(m), k_)
					uz = lerpf(uz, i.z / float(m), k_)
					var l_ = maxf(0.2, Vector2(ux, uz).length())
					ux /= l_
					uz /= l_
				acc(p, ux * sp_, uz * sp_, dt)
			if near_ < 7.0 and p.sp < 3.2: turn(p, (atan2(i.x, i.z) if st and near_ < 2.0 else atan2(bx, bz)), dt, 7)
			return
	var foe = ((o_.t != p.t) if o_ else o_) if ((o_.t != p.t) if o_ else o_) else ((recv.t != p.t) if (recv if (not o_) else (not o_)) else (recv if (not o_) else (not o_)))
	var sd = tac.side
	if (((sd and (sd.p == p)) and (sd.t > t)) and foe) and (not st):
		var gx = -T[p.t].dir * PL
		var L = Vector2((gx - b_.x), b_.z).length() if Vector2((gx - b_.x), b_.z).length() else 1
		var tx = b_.x + (((gx - b_.x) / float(L)) * 4.5)
		var tz = b_.z - ((b_.z / float(L)) * 4.5)
		if sd.n == "cut":
			tx = (b_.x + (((gx - b_.x) / float(L)) * 1.5)) + (sd.w.x * 2)
			tz = (b_.z - ((b_.z / float(L)) * 1.5)) + (sd.w.z * 2)
		return go(p, tx, tz, true, dt, true)
	if (i.jock and foe) and (p.role != "GK"):
		return jockey(p, m, dt)
	if i.run and (o_ != p):
		if o_ and (o_.t == p.t):
			p.calling = true
			if not st:
				stop(p, dt)
				face(p, b_.x, b_.z, dt)
				return
		else:
			var tx_1 = null
			var tz_2 = null
			if o_:
				var D_3 = Vector2((b_.x - p.x), (b_.z - p.z)).length()
				var T_ = minf(0.9, (D_3 / float(vmax(p, true))))
				tx_1 = b_.x + ((o_.vx * T_) * 0.8)
				tz_2 = b_.z + ((o_.vz * T_) * 0.8)
			else:
				var r_4 = reach(p)
				tx_1 = r_4[0]
				tz_2 = r_4[1]
			var dx_5 = tx_1 - p.x
			var dz_6 = tz_2 - p.z
			var D_7 = Vector2(dx_5, dz_6).length() if Vector2(dx_5, dz_6).length() else 1
			dx_5 = dx_5 / float(D_7)
			dz_6 = dz_6 / float(D_7)
			if st:
				var kz = 0.6 if p.gr > 0.04 else (0.45 if D_7 < 3.0 else 0.28) # قريب منه: يلزق فيه أكتر
				dx_5 = (dx_5 * kz) + ((i.x / float(m)) * (1 - kz))
				dz_6 = (dz_6 * kz) + ((i.z / float(m)) * (1 - kz))
				var l = Vector2(dx_5, dz_6).length() if Vector2(dx_5, dz_6).length() else 1
				dx_5 = dx_5 / float(l)
				dz_6 = dz_6 / float(l)
			var v = vmax(p, spr) * 1.03
			if D_7 > 0.2:
				acc(p, (dx_5 * v), (dz_6 * v), dt)
			else:
				stop(p, dt)
			return
	if not st:
		if o_ == p:
			if shield(p, dt, 0, 0):
				return
			if p.st == ST.SHIELD:
				set_st(p, 0)
			var D_8 = Vector2((b_.x - p.x), (b_.z - p.z)).length()
			if D_8 > 0.8:
				return go(p, b_.x, b_.z, (D_8 > 1.5), dt)
		stop(p, dt)
		if o_ != p:
			face(p, b_.x, b_.z, dt)
		else:
			if i.run:
				p.hold = 0
		return
	var q_ = clampf(((m - 0.12) / 0.74), 0, 1)
	var J = vmax(p, false)
	var v_9 = (((J * 0.55) + ((vmax(p, true) - (J * 0.55)) * q_)) if spr else (0.9 + ((J - 0.9) * pow(q_, 1.35)))) * (0.95 if (o_ == p) else 1.02)
	if ((o_ == p) and ((p.shT > 0) or ((not spr) and (q_ < 0.5)))) and shield(p, dt, (((i.x / float(m)) * v_9) * 0.8), (((i.z / float(m)) * v_9) * 0.8)):
		return
	if p.st == ST.SHIELD:
		set_st(p, 0)
	acc(p, ((i.x / float(m)) * v_9), ((i.z / float(m)) * v_9), dt)

func shield(p, dt, vx, vz):
	if ((p.role == "GK") or p.w) or (not ((p.st == 0) or (p.st == ST.SHIELD))):
		return false
	var _t14 = near((1 - p.t), p.x, p.z)
	var o_ = _t14[0]
	var D = _t14[1]
	if ((not o_) or (D > (7 if (p.shT > 0) else (2.7 if (p.st == ST.SHIELD) else 2.1)))) or (p.sp > (6 if (p.shT > 0) else 3.4)):
		return false
	if p.st == 0:
		set_st(p, ST.SHIELD)
	var dx = vx - p.vx
	var dz = vz - p.vz
	var L = Vector2(dx, dz).length()
	var A = 11 * dt
	var k = (A / float(L)) if (L > A) else 1
	p.vx += dx * k
	p.vz += dz * k
	turn(p, atan2((p.x - o_.x), (p.z - o_.z)), dt, 7)
	return true

func cover(p, o_):
	var b_ = b
	var bx = b_.x - o_.x
	var bz = b_.z - o_.z
	var ox = o_.x - p.x
	var oz = o_.z - p.z
	return ((bx * ox) + (bz * oz)) / float(((Vector2(bx, bz).length() if Vector2(bx, bz).length() else 1) * (Vector2(ox, oz).length() if Vector2(ox, oz).length() else 1)))

func jockey(p, m, dt):
	var i = inp
	var b_ = b
	var o_ = owner if owner else b_
	if p.st == 0:
		set_st(p, ST.JOCK)
	if p.st != ST.JOCK:
		return
	var dx = null
	var dz = null
	var v = null
	if m > 0.12:
		dx = i.x / float(m)
		dz = i.z / float(m)
		v = 2 + (m * 2.6)
	else:
		var g = -T[p.t].dir * PL
		var L = Vector2((g - b_.x), b_.z).length() if Vector2((g - b_.x), b_.z).length() else 1
		var tx = b_.x + (((g - b_.x) / float(L)) * 2.3)
		var tz = b_.z - ((b_.z / float(L)) * 2.3)
		dx = tx - p.x
		dz = tz - p.z
		var D = Vector2(dx, dz).length() if Vector2(dx, dz).length() else 1
		dx = dx / float(D)
		dz = dz / float(D)
		v = minf(4.2, (D * 2))
	var k = minf(1, (dt * 8))
	p.vx += ((dx * v) - p.vx) * k
	p.vz += ((dz * v) - p.vz) * k
	face(p, o_.x, o_.z, (dt * 1.6))

func firstTouch(p):
	var b_ = b
	var iv = Vector2((b_.vx - p.vx), (b_.vz - p.vz)).length()
	var me = (p == ctrl) and (not o.ai[p.t])
	var i = inp
	var m = minf(1, Vector2(i.x, i.z).length()) if me else 0
	var sp = Vector2(p.vx, p.vz).length()
	var from = absf(wrapa((atan2((b_.x - p.x), (b_.z - p.z)) - p.a)))
	var blind = clampf(((from - 1.4) / 1.4), 0, 1)
	var dx = sin(p.a)
	var dz = cos(p.a)
	var v = (sp * 1.02) + (0.7 if (sp > 2) else 0)
	if m > 0.25:
		dx = i.x / float(m)
		dz = i.z / float(m)
		v = maxf(sp * 1.06, (1.8 + (m * (5.4 if i.run else 3.3))))
	var heavy = clampf(((((iv - 12) * 0.028) * (1.7 - (p.ctl / 100.0))) + ((blind * iv) * 0.016)), 0, 0.34) * (0.45 if p.is_("drib") else 1.0)
	var e = (gauss() * heavy) * 1.4
	var c = cos(e)
	var s = sin(e)
	var ox = b_.vx
	var oz = b_.vz
	p.kf = -1 if ((((b_.x - p.x) * cos(p.a)) - ((b_.z - p.z) * sin(p.a))) > 0) else 1
	b_.vx = ((((dx * c) - (dz * s)) * v) * (1 - heavy)) + ((ox * heavy) * 0.62)
	b_.vz = ((((dz * c) + (dx * s)) * v) * (1 - heavy)) + ((oz * heavy) * 0.62)
	b_.vy = minf(b_.vy, 0) * 0.15
	b_.gc = 0
	p.tc = (0.24 + (heavy * 0.3)) if (heavy > 0.3) else (0.15 if (m > 0.25) else 0.08)
	ft = {"p": p, "x": b_.vx, "z": b_.vz, "t": t, "heavy": heavy}
	if (p.st == 0) or (p.st == ST.SHIELD):
		set_st(p, ST.TRAP, p.kf)
	emit("trap", {"p": p, "v": iv, "heavy": heavy})

func gain(p):
	cx(p.t)
	var b_ = b
	var pr = last
	if ((offs and offs.has(p)) and pr) and (pr.t == p.t):
		emit("offside", {"p": p})
		lines[0 if T[p.t].dir > 0 else 1].st = 31
		lines[0 if T[p.t].dir > 0 else 1].sT = 0.0
		lines[0 if T[p.t].dir > 0 else 1].until = t + 2.6
		sig(24, 1.2)
		offs = null
		return dead("free", (1 - p.t), p.x, p.z)
	if ((pr and (pr.t == p.t)) and (pr != p)) and (passBy == pr):
		T[p.t].st.ok += 1
		p.assist = pr
		emit("ok", {"p": pr})
	else:
		if pr != p:
			p.assist = null
	passBy = null
	offs = null
	if p.role != "GK":
		firstTouch(p)
	p.gT = t
	p.ba = null
	owner = p
	last = p
	var rc = recv == p
	recv = null
	shot = null
	poss = p.t
	p.hold = 0
	p.think = 0.12 + (R() * 0.2)
	b_.cv = 0
	if (p.t == u) and ((cfg.auto or (not ctrl)) or (rc and (ctrl == p))):
		ctrl = p
	if p.role == "GK":
		set_st(p, ST.HOLD)
	var f = buf
	buf = null
	if (((f and (p == ctrl)) and ((t - f.t) < 1.1)) and (f.kind == "shoot")) and (b_.y > 0.45):
		_w = true
		act(p, f.kind, f.pow, f.type, f.side)
		_w = false
	else:
		if (f and (p == ctrl)) and ((t - f.t) < 1.1):
			act(p, f.kind, f.pow, f.type, f.side)

func touches():
	var b_ = b
	var sp = Vector2(b_.vx, b_.vz).length()
	var best = null
	var bd = 9
	for p in P:
		if (p == rbp) and (b_.y > 0.9):
			continue
		if ((((p == recv) and (b_.y > 1.15)) and (b_.vy < 2)) and (Vector2(((T[p.t].dir * PL) - b_.x), b_.z).length() > 15)) and ((near((1 - p.t), b_.x, b_.z))[1] > 1.5):
			continue
		if ((((p.out or (p.cd > 0)) or (p.st == ST.FALL)) or (p.st == ST.DIVE)) or ((p == last) and ((t - kt) < 0.4))) or ((((((sp > 11) and recv) and (recv.t == p.t)) and (p != recv)) and (p.role != "GK")) and (rT < 1.2)):
			continue
		if shot and p.t != shot.p.t and p.role != "GK" and b_.y > (1.98 if p.st == ST.HEAD else 1.78):
			continue
		var d = Vector2((b_.x - p.x), (b_.z - p.z)).length()
		var r = 1.1 if (p.role == "GK") else (1 if (p == recv) else (1.2 if (p.st == ST.JOCK) else (0.62 if ((recv and (recv.t != p.t)) and (sp > 6)) else 0.78)))
		if shot and p.t != shot.p.t and p.role != "GK": r = 0.42
		var air_: bool = p.is_("head") and b_.y > 1.25
		if air_: r = maxf(r, 1.25)
		if ((d < r) and (d * (0.55 if air_ else 1.0) < bd)) and (b_.y < (2.5 if (p.role == "GK") else (2.7 if air_ else 2.25))):
			bd = d * (0.55 if air_ else 1.0)
			best = p
	if not best:
		return
	var p_1 = best
	cx(p_1.t)
	var d_2 = T[p_1.t].dir
	if p_1.role == "GK":
		var own = -d_2 * PL
		if (((b_.x - own) * d_2) < 16.5) and (absf(b_.z) < 20):
			if shot and (shot.p.t != p_1.t):
				return
			if sp < 21:
				p_1.gkc = 1
				return gain(p_1)
	if shot and (shot.p.t == p_1.t):
		return
	if b_.y > 1.25 and not (shot and shot.p.t != p_1.t):
		var gd = Vector2(((d_2 * PL) - b_.x), b_.z).length()
		p_1.cd = 0.5
		recvOK(p_1)
		if (offs and offs.has(p_1)) and (last.t == p_1.t):
			return gain(p_1)
		if gd < (18 if p_1.is_("head") else 15):
			if p_1.is_("head"): emit("tr", {"p": p_1, "n": "head"})
			var u_ = p_1.t == u
			return doShot(p_1, ((inp.z * 3) if (u_ and (absf(inp.z) > 0.25)) else ((R() - 0.5) * 5.5)), (0.25 + (R() * 0.5)), true)
		var a = atan2(d_2, ((R() - 0.5) * 1.6))
		var pw = 11 if ((p_1.x * d_2) < -20) else 6
		kick(p_1, (sin(a) * pw), (4 if (pw > 8) else 1), (cos(a) * pw), ST.HEAD)
		recv = null
		return
	rbp = null
	var fast = ((sp > 17) and (p_1 != recv)) or (shot and shot.p.t != p_1.t and sp > 11)
	if fast:
		p_1.cd = 0.45
		if R() < (0.95 if wall.has(p_1) else 0.62):
			var D = Vector2((b_.x - p_1.x), (b_.z - p_1.z)).length() if Vector2((b_.x - p_1.x), (b_.z - p_1.z)).length() else 0.1
			var off = (R() - 0.5) * 0.9
			var na = atan2((b_.x - p_1.x), (b_.z - p_1.z)) + off
			var nx = sin(na)
			var nz = cos(na)
			var vn = (b_.vx * nx) + (b_.vz * nz)
			if vn < 0:
				b_.vx -= (1.45 * vn) * nx
				b_.vz -= (1.45 * vn) * nz
			b_.vx = (b_.vx * 0.5) + (p_1.vx * 0.4)
			b_.vz = (b_.vz * 0.5) + (p_1.vz * 0.4)
			b_.vy = (absf(b_.vy) * 0.3) + (R() * 2.5)
			b_.cv = 0
			last = p_1
			kt = t
			shot = null
			recv = null
			offs = null
			predict()
			emit("block", {"p": p_1})
		return
	gain(p_1)

func recvOK(p):
	if (last and (last.t == p.t)) and (passBy == last):
		T[p.t].st.ok += 1
		p.assist = last
		passBy = null

# الواقف بالكورة والخصم لازق فيه بيخسرها: الضغط بيزيد مع الوقت
var still := 0.0
var still_o = null
func relax(dt): # أثر الالتحام بيروح لما يبعدوا
	var o_ = owner
	for p in P:
		if p.brk > 0: p.brk = maxf(0.0, p.brk - dt * 0.9)
		if p.gr > 0 and (not o_ or p.t == o_.t or not idle(p) or Vector2(p.x - o_.x, p.z - o_.z).length() > 1.7): p.gr = maxf(0.0, p.gr - dt * (0.6 if o_ and p.t != o_.t else 4.0))
		if p.st == 0 and p.ex != 0: p.ex = move_toward(p.ex, 0.0, dt * 3.0)

func duels(dt):
	var o_ = owner
	var b_ = b
	if o_ != still_o:
		still_o = o_
		still = 0.0
	if o_:
		if Vector2(o_.vx, o_.vz).length() < 1.6 and o_.ev <= 0: still += dt * (.5 if o_.st == ST.SHIELD else 1.0)
		else: still = maxf(0.0, still - dt * 2.5)
	var prs := clampf(still - .9, 0.0, 4.0)
	if (not o_) or ((o_.role == "GK") and (o_.st == ST.HOLD)):
		return
	for p in P:
		cx(p.t)
		if (((p.t == o_.t) or p.out) or (p.cd > 0)) or ((p.role == "GK") and (Vector2((b_.x - p.x), (b_.z - p.z)).length() > 1.3)):
			continue
		var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
		if (((p.st == ST.POKE) and p.poke) and (p.sT > 0.07)) and (D < 1.4):
			var man = p.poke >= 2
			var clr = p.poke == 3
			var cv = cover(p, o_)
			var gap = Vector2((b_.x - o_.x), (b_.z - o_.z)).length()
			var Q = (pokeQ(p, o_) * ((1 - (cv * 0.75)) if (cv > 0.3) else (1.15 if (cv < -0.2) else 1))) + clampf(((gap - 0.9) * 0.45), 0, 0.5)
			var beh = absf(wrapa((p.a - o_.a))) < 0.6
			p.poke = 0
			var ok = clampf((((((0.16 if man else 0.06) + (Q * (0.66 if man else 0.48))) + (((p.def - (o_.pac * 0.4)) - (o_.phy * 0.5)) * 0.006)) - (0.45 if (o_.ev > 0) else 0)) - (0.18 if ((o_.st == ST.SHIELD) and (cv > 0.3)) else 0)) + (0.14 if p.is_("wall") else 0.0), 0.02, 0.95)
			if R() < ok:
				steal(p, o_, clr)
			else:
				if R() < (0.42 if beh else 0.15) * strict:
					foul(p, o_)
				else:
					p.vx *= 0.5
					p.vz *= 0.5
					p.pkT = 0.55
					emit("miss", {"p": p})
			return
		if D > 1.35 and D < 2.7 and o_.sp > 4.4 and idle(p) and p.role != "GK" and p.sp > 3.6 and not (p.t == u and p == ctrl) and o_.ev <= 0 and R() < (0.5 if p.yel == 0 else 0.1) * dt: # زحلقة من المدافع
			p.vx = (b_.x + o_.vx * 0.3) - p.x
			p.vz = (b_.z + o_.vz * 0.3) - p.z
			slide(p)
			continue
		var D2 = Vector2(o_.x - p.x, o_.z - p.z).length()
		if (not idle(p)) or (D > 1.15 + prs * .22 and D2 > 1.4):
			continue
		if grapple(p, o_, D, prs, dt): return

func grapple(p, o_, D, prs, dt) -> bool: # التحام كتف في كتف: اللي يفضل لازق وأقوى ياخد الكورة
	var b_ = b
	var cv = cover(p, o_)
	var gap = Vector2(b_.x - o_.x, b_.z - o_.z).length()
	var user = (not o.ai[p.t]) and (p == ctrl)
	var side = (0.65 if cv > 0.3 else (1.2 if cv < -0.2 else 1.0)) * (1.0 + clampf((gap - 0.9) * 0.9, 0, 1.2)) # من ورا أصعب، ولو الكورة بعدت عنه أسهل
	var strg = clampf(1.0 + ((p.phy + p.def) - (o_.phy + o_.ctl)) * 0.008, 0.6, 1.5)
	var rate_ = side * strg * (0.12 if o_.ev > 0 else 1.0) * (0.6 if o_.st == ST.SHIELD else 1.0)
	if p.is_("strong"): rate_ *= 1.2
	if p.is_("wall"): rate_ *= 1.25
	if o_.is_("strong"): rate_ *= 0.7
	if o_.is_("drib"): rate_ *= 0.85
	if p.role == "GK": rate_ *= 4.0
	elif user: rate_ *= 2.7 if inp.run else (0.9 if inp.jock else 0.35)
	elif o.ai[p.t]: rate_ = rate_ * 2.6 * pow(q(p.t), 2) * (1.0 + prs * 1.1) + prs * .22
	else: rate_ *= 2.0
	var was = p.gr
	p.gr = p.gr + rate_ * dt * (0.6 + R() * 0.8)
	if p.st == 0 and D < 1.5 and p.role != "GK":
		var sd_ = signf((o_.x - p.x) * cos(p.a) - (o_.z - p.z) * sin(p.a))
		p.ex = move_toward(p.ex, (sd_ if sd_ else 1.0) * clampf(0.35 + p.gr, 0.0, 1.0), dt * 6.0)
		if o_.st == 0:
			var s2 = signf((p.x - o_.x) * cos(o_.a) - (p.z - o_.z) * sin(o_.a))
			o_.ex = move_toward(o_.ex, (s2 if s2 else 1.0) * clampf(0.25 + p.gr * 0.8, 0.0, 1.0), dt * 6.0)
		if not (o_.ev > 0): o_.brk = maxf(o_.brk, minf(0.42, 0.14 + p.gr * 0.3))
	if user and inp.run and o.ai[o_.t] and p.gr > 0.06 and o_.think < 0.1 and R() < 0.9: o_.think = 0.1 # مزنوق، مش عارف يمرر براحته
	if was < 0.3 and p.gr >= 0.3 and user: emit("bump", {"p": o_, "v": 3.0, "soft": 1})
	if p.gr > 0.25 and not tr and R() < dt * clampf(0.16 + ((o_.phy + o_.ctl) - (p.phy + p.def)) * 0.006, 0.03, 0.5): # قاومه وزقّه
		p.gr = 0.0
		p.cd = 0.45
		set_st(p, ST.STUM, (-1 if R() < 0.5 else 1))
		emit("bump", {"p": p, "v": 4.0})
		return false
	if not tr and p.role != "GK" and R() < dt * (0.5 if cv > 0.3 else 0.16) * strict * (0.3 if p.yel else 1.0):
		p.gr = 0.0
		foul(p, o_)
		return true
	if p.gr >= 1.0:
		p.gr = 0.0
		set_st(p, ST.POKE)
		p.poke = 0
		steal(p, o_)
		return true
	return false
func grips(t_: int) -> Array: # [التحام لاعبي، أخطر ضغط عليّا] للدايرة اللي على الشاشة
	var c = ctrl if hum.is_empty() or t_ == u else hum[t_].ctrl
	var g := 0.0
	if owner:
		for p in P: if p.t != owner.t and p.gr > g: g = p.gr
	return [c.gr if c and owner and owner.t != c.t else 0.0, g if c and owner == c else 0.0]

func steal(p, o_, clr = null):
	if p.is_("wall"): emit("tr", {"p": p, "n": "wall"})
	var b_ = b
	o_.cd = 0.75
	if o_.st == 0:
		set_st(o_, ST.STUM, (-1 if (R() < 0.5) else 1))
	emit("tackle", {"p": p})
	exc = maxf(exc, 0.4)
	if clr:
		var d = T[p.t].dir
		owner = null
		last = p
		kt = t
		p.cd = 0.3
		b_.vx = d * 13
		b_.vz = (1 if (b_.z > 0) else -1) * (3 + (R() * 3))
		b_.vy = 5
		recv = null
		offs = null
		predict()
		emit("kick", {"v": 15, "p": p, "n": "clear"})
	else:
		if R() < (0.88 if p == ctrl and not o.ai[p.t] else 0.68):
			last = p
			gain(p)
		else:
			var a = p.a + ((R() - 0.5) * 1.6)
			owner = null
			last = p
			kt = t
			p.cd = 0.15
			b_.vx = sin(a) * 7
			b_.vz = cos(a) * 7
			b_.vy = 0
			recv = null
			offs = null
			predict()

func foul(p, o_, hard = null):
	hurt(o_, 2.6 if hard else 1.0)
	set_st(o_, ST.FALL)
	T[p.t].st.foul += 1
	var d = T[o_.t].dir
	var x = o_.x
	var z = o_.z
	var box = ((x * d) > (PL - 16.5)) and (absf(z) < 20.15)
	if adv == null and not box and not hard and not tr and phase == "play" and (x * d) > -12.0:
		var q_ = near(o_.t, b.x, b.z, o_) # زميله أقرب للكورة: العب
		var e_ = near(1 - o_.t, b.x, b.z, p)
		if q_[0] and q_[1] < 9.0 and q_[1] + 1.0 < e_[1]:
			adv = {"t": t, "team": o_.t, "p": p, "x": x, "z": z}
			owner = null
			recv = q_[0]
			rT = 0
			p.cd = 1.2
			o_.cd = 1.5
			kt = t
			sig(22, 1.8)
			emit("adv", {"p": p, "team": o_.t})
			return
	whistle_foul(p, o_.t, hard, box, x, z)

func hurt(p, k := 1.0) -> void: # وقعة جامدة: بيكمّل وهو بيعرج لحد ما يتبدّل
	if tr or p.role == "GK" or p.has_meta("inj") or R() > hurtR * k: return
	p.set_meta("inj", true)
	p.stam = 0.12
	emit("injury", {"p": p})

func sig(st_: int, sec: float, ex_ = 0) -> void: # إشارة الحكم
	ref.st = st_
	ref.sT = 0.0
	ref.until = t + sec
	ref.ex = ex_

func whistle_foul(p, tm, hard, box, x, z):
	cx(p.t)
	var d = T[tm].dir
	adv = null
	emit("foul", {"p": p})
	var card := false
	if tr:
		pass
	else:
		if (hard and (R() < 0.62 * strict)) or (R() < 0.24 * strict * (0.4 if p.yel else 1.0)):
			card = true
			p.yel += 1
			T[p.t].st.yel += 1
			var red = (p.yel > 1) if (p.yel > 1) else ((R() < 0.12) if hard else false)
			emit("card", {"p": p, "red": red})
			cards.append({"p": p.p, "t": p.t, "red": red, "m": minute()})
			if red:
				T[p.t].st.red += 1
	ref.go = [x - d * 2.2, z + (2.0 if z < 0 else -2.0)]
	sig(23 if card else (25 if box else 21), 2.6 if card else 2.0, 1 if card and cards[-1].red else 0)
	ref.a = atan2(d, 0.0) if not card else atan2(p.x - ref.x, p.z - ref.z)
	if box:
		dead("pen", tm, (d * (PL - 11)), 0, (3.0 if card else 2.2))
	else:
		dead("free", tm, clampf(x, -PL + 1, PL - 1), clampf(z, -PW + 1, PW - 1), (2.8 if card else 1.6))
	if not tr and phase == "dead":
		if card: scnGo("red" if cards[-1].red else "yellow", p, tm, x, z, p.yel > 1 and cards[-1].red)
		elif box: scnGo("pen", p, tm, x, z)
		elif (hard or R() < 0.42) and absf(x) < PL - 3: scnGo("talk", p, tm, x, z)
	exc = maxf(exc, (1 if box else 0.5))

# ---------- مشهد الحكم: صفارة، كارت، اعتراض ----------
func scnGo(k: String, p, tm: int, x: float, z: float, second := false) -> void:
	var e: float = T[tm].dir
	var s := -1.0 if z > 0 else 1.0
	var c := Vector2(clampf(x, -PL + 7, PL - 7), clampf(z + s * 3.0, -PW + 4, PW - 4))
	var v = null # اللي اتضرب
	for q_ in P: if q_.t == tm and q_.st == ST.FALL and not q_.out: v = q_
	var act := {p: [c.x + e * 1.75, c.y]}
	var near_ := func(t_: int, n: int) -> Array:
		var l: Array = P.filter(func(q_): return q_.t == t_ and q_ != p and q_ != v and not q_.out and q_.role != "GK" and not q_.has_meta("inj"))
		l.sort_custom(func(a, b_): return Vector2(a.x - c.x, a.z - c.y).length() < Vector2(b_.x - c.x, b_.z - c.y).length())
		return l.slice(0, n)
	var ms: Array = near_.call(p.t, {"talk": 1, "yellow": 2, "red": 3, "pen": 3}[k])
	var spot := [[1.55, 1.35], [0.45, -1.75], [2.7, 0.9]]
	for i in ms.size(): act[ms[i]] = [c.x + e * spot[i][0], c.y + s * spot[i][1]]
	var fr: Array = near_.call(tm, 0 if k == "talk" else 1) # زميل المضروب بيطلب الكارت
	for q_ in fr: act[q_] = [c.x - e * 1.5, c.y + s * 1.5]
	var sec: float = {"talk": 3.4, "yellow": 6.6, "red": 9.6, "pen": 5.6}[k] + (2.2 if second else 0.0)
	scn = {"k": k, "p": p, "v": v, "ms": ms, "fr": fr, "act": act, "x": c.x, "z": c.y, "e": e, "s": s, "t": 0.0, "T": sec, "second": second}
	for q_ in act: # البعيد بيقرّب برّه الكادر، علشان المشهد ميطولش
		var g := Vector2(act[q_][0], act[q_][1])
		var h := Vector2(q_.x, q_.z)
		if q_ != p and h.distance_to(g) > 11.0:
			h = g + (h - g).normalized() * 11.0
			q_.x = h.x
			q_.z = h.y
	var rp := Vector2(ref.x, ref.z)
	var far := 4.5 if k == "talk" else 8.0
	if rp.distance_to(c) > far:
		rp = c + (rp - c).normalized() * far
		ref.x = rp.x
		ref.z = rp.y
	dT = sec
	emit("scene", {"k2": k, "p": p, "v": v, "ms": ms, "x": c.x, "z": c.y, "e": e, "s": s, "T": sec, "second": second})
func scnSet(p, st_: int, ex_ = 0) -> void:
	if p.st != st_: set_st(p, st_, ex_)
func scnStep(dt) -> void:
	var S: Dictionary = scn
	S.t += dt
	var t_: float = S.t
	var red: bool = S.k == "red"
	var off_ := 99.0 # امتى المطرود يمشي
	if red: off_ = 8.4 if S.second else 6.2
	for q_ in S.act:
		if q_.st in [ST.FALL, ST.SLIDE, ST.POKE, ST.STUM] and q_.sT < (1.5 if q_.st == ST.FALL else 0.6) and t_ < 1.6:
			stop(q_, dt)
			continue
		var g: Array = S.act[q_]
		var me: bool = q_ == S.p
		if me and t_ > off_: # ماشي لبرّه راسه في الأرض
			scnSet(q_, 8)
			var w := Vector2(S.e * 0.75, -S.s).normalized() * 1.5
			q_.vx = lerpf(q_.vx, w.x, minf(1, dt * 4))
			q_.vz = lerpf(q_.vz, w.y, minf(1, dt * 4))
			turn(q_, atan2(w.x, w.y), dt, 6)
			continue
		var D := Vector2(g[0] - q_.x, g[1] - q_.z).length()
		if D > 0.35 and not S.has(q_): go(q_, g[0], g[1], D > 4.0, dt, D > 2.0)
		else:
			S[q_] = 1
			stop(q_, dt)
		if D < 3.0: face(q_, S.rx if S.has("rx") else S.x, S.rz if S.has("rz") else S.z, dt)
		if D > 2.2: scnSet(q_, 0)
		elif me:
			var r_ := 4.3 if S.second else 2.5 # لحظة الكارت الأخير
			if S.k in ["talk", "pen"]: scnSet(q_, 26 if t_ < 2.0 else 27)
			elif t_ < r_: scnSet(q_, 26)
			elif t_ < r_ + 1.5: scnSet(q_, 29)
			else: scnSet(q_, 27)
		elif S.fr.has(q_): scnSet(q_, 28 if t_ < 2.6 else 0)
		else:
			var i_: int = S.ms.find(q_)
			scnSet(q_, 29 if red and i_ == 2 else (27 if (i_ + int(t_ / 1.7)) % 2 == 0 else 26))
	var v = S.v
	if v and v.st == ST.FALL and not S.act.has(v): # ماسك رجله لحد قرب النهاية
		if v.sT > 0.75 and t_ < S.T - 1.5: v.sT = 0.75 + 0.05 * sin(t_ * 5.0)
func scnEnd() -> void:
	if not scn: return
	var S: Dictionary = scn
	scn = null
	for q_ in S.act: if q_.st in [0, 8, 26, 27, 28, 29]: set_st(q_, 0)
	for q_ in P: if q_.st == ST.FALL: set_st(q_, 0)
	ref.st = 0
	if S.k == "red":
		var p = S.p
		p.out = true
		p.x = 999
		for h in hum: if h.get("ctrl") == p: h.ctrl = null
		if ctrl == p: ctrl = null
func scnRef(dt) -> void: # الحكم جوه المشهد
	var S: Dictionary = scn
	var r = ref
	var t_: float = S.t
	r.sT += dt
	var D := Vector2(S.x - r.x, S.z - r.z).length()
	var v := clampf(D * 2.6, 0, 7.2) if D > 0.25 else 0.0
	r.sp += (v - r.sp) * minf(1, dt * 7)
	if D > 0.05:
		r.x += (S.x - r.x) / D * minf(D, r.sp * dt)
		r.z += (S.z - r.z) / D * minf(D, r.sp * dt)
	S.rx = r.x
	S.rz = r.z
	r.ph += 0 if r.sp < 0.25 else 6.283185 * dt / float(gait(r.sp).T)
	var to := atan2(S.x - r.x, S.z - r.z) if D > 1.2 else atan2(S.p.x - r.x, S.p.z - r.z)
	var st_ := 0
	var ex_ := 0
	if t_ < 0.9: st_ = 24
	elif S.k == "talk":
		if t_ > 1.0: st_ = 32 if t_ < 2.3 else 21
		if t_ >= 2.3: to = atan2(S.e, 0.0)
	elif S.k == "pen":
		if t_ > 1.3 and t_ < 3.3:
			st_ = 25
			to = atan2(S.e, 0.0)
		elif t_ >= 3.3: st_ = 32
	elif S.second:
		st_ = 0 if t_ < 1.7 else (33 if t_ < 2.1 else (23 if t_ < 3.7 else (33 if t_ < 4.2 else (23 if t_ < 6.6 else 32))))
		ex_ = 1 if t_ >= 3.7 else 0
	else:
		st_ = 0 if t_ < 1.7 else (33 if t_ < 2.2 else (23 if t_ < 4.4 else 32))
		ex_ = 1 if S.k == "red" else 0
	if r.st != st_:
		r.st = st_
		r.sT = 0.0
	r.ex = ex_
	r.until = t + 0.1
	r.a += wrapa(to - r.a) * minf(1, dt * 8)

func slides():
	var b_ = b
	var o_ = owner
	for p in P:
		if ((p.st == ST.SLIDE) and (not p.hit)) and (p.sT < 0.6):
			if ((Vector2((b_.x - p.x), (b_.z - p.z)).length() < 1.15) and (b_.y < 0.8)) and (not (o_ and (o_.role == "GK"))):
				p.hit = 1
				if o_ and (o_.t == p.t):
					continue
				var beh = (absf(wrapa((p.a - o_.a))) < 0.7) if o_ else o_
				if o_ and (R() < (0.5 if beh else 0.16)):
					return foul(p, o_, beh)
				if o_:
					o_.cd = 0.9
					if R() < 0.6:
						set_st(o_, ST.FALL)
				owner = null
				recv = null
				last = p
				kt = t
				p.cd = 0.3
				shot = null
				b_.vx = sin(p.a) * 9
				b_.vz = cos(p.a) * 9
				b_.vy = 1
				offs = null
				predict()
				emit("tackle", {"p": p})
			else:
				if (o_ and (o_.t != p.t)) and (Vector2((o_.x - p.x), (o_.z - p.z)).length() < 0.75):
					p.hit = 1
					if R() < 0.75:
						return foul(p, o_, true)

func ballStep(dt):
	var b_ = b
	var o_ = owner
	var px = b_.x
	var py = b_.y
	var pz = b_.z
	if o_:
		if (o_.role == "GK") and (o_.st == ST.HOLD):
			var k = minf(1, (dt * 18))
			b_.x += (((o_.x + (sin(o_.a) * 0.34)) - b_.x) * k) + ((o_.vx * dt) * (1 - k))
			b_.z += (((o_.z + (cos(o_.a) * 0.34)) - b_.z) * k) + ((o_.vz * dt) * (1 - k))
			b_.y += (1.08 - b_.y) * k
			b_.vx = o_.vx
			b_.vz = o_.vz
			b_.vy = 0
		else:
			dribble(o_, dt)
		if not owner:
			return
	else:
		phys(b_, dt)
		var s = shot
		if s and (not s.rolled):
			var g = gkOf((1 - s.p.t))
			var d = T[s.p.t].dir
			if (g and (((g.x - px) * d) >= -0.2)) and (((g.x - b_.x) * d) <= 0.35):
				save(g, s)
	if (not o_) and frameHit(px, py, pz):
		return
	var ax = absf(b_.x)
	var az = absf(b_.z)
	var sx = signf(b_.x)
	if ((ax > (PL + BR)) and (az < GW)) and (b_.y < GH):
		return goal((0 if (sx > 0) else 1))
	if phase == "pens":
		if ((ax > (PL + BR)) or (shot == null)) or (Vector2(b_.vx, b_.vz).length() < 1):
			penEnd(false)
		return
	if ax > (PL + BR):
		var att = 0 if (sx > 0) else 1
		var lt = last.t if last else (1 - att)
		if lt == att:
			dead("goalkick", (1 - att), (sx * (PL - 5.5)), (5 if (b_.z > 0) else -5))
		else:
			T[att].st.corner += 1
			emit("corner", {"team": att})
			dead("corner", att, (sx * (PL - 0.3)), (signf((b_.z if b_.z else 1)) * (PW - 0.3)))
		return
	if az > (PW + BR):
		dead("throw", (1 - (last.t if last else 0)), clampf(b_.x, (-PL + 1), (PL - 1)), (signf(b_.z) * PW), 0.7)

func frameHit(px, py, pz):
	var b_ = b
	var r = 0.06 + BR
	var dx = b_.x - px
	var dy = b_.y - py
	var dz = b_.z - pz
	if (minf(absf(px), absf(b_.x)) > (PL + 1.2)) or (maxf(absf(px), absf(b_.x)) < (PL - 0.3)):
		return false
	var first_ = func(ox, oy, vx, vy):
		var A = (vx * vx) + (vy * vy)
		var B = (ox * vx) + (oy * vy)
		var C = ((ox * ox) + (oy * oy)) - (r * r)
		if A < 1e-9:
			return -1
		if C < 0:
			return 0 if (B < 0) else -1
		var D = (B * B) - (A * C)
		if D < 0:
			return -1
		var t_ = (-B - sqrt(D)) / float(A)
		return t_ if ((t_ >= 0) and (t_ <= 1)) else -1
	var X = signf(b_.x) * PL
	var T_ = 2
	var n = null
	var bar = 0
	for s in [-1, 1]:
		var Z = s * (GW + 0.06)
		var t_ = first_.call((px - X), (pz - Z), dx, dz)
		if ((t_ >= 0) and (t_ < T_)) and ((py + (dy * t_)) < (GH + 0.12)):
			T_ = t_
			n = [(((px + (dx * t_)) - X) / float(r)), 0, (((pz + (dz * t_)) - Z) / float(r))]
			bar = 0
	var t_1 = first_.call((px - X), ((py - GH) - 0.06), dx, dy)
	if ((t_1 >= 0) and (t_1 < T_)) and (absf((pz + (dz * t_1))) < (GW + 0.12)):
		T_ = t_1
		n = [(((px + (dx * t_1)) - X) / float(r)), ((((py + (dy * t_1)) - GH) - 0.06) / float(r)), 0]
		bar = 1
	if not n:
		return false
	var vn = ((b_.vx * n[0]) + (b_.vy * n[1])) + (b_.vz * n[2])
	b_.x = (px + (dx * T_)) + (n[0] * 0.004)
	b_.y = maxf(BR, ((py + (dy * T_)) + (n[1] * 0.004)))
	b_.z = (pz + (dz * T_)) + (n[2] * 0.004)
	if vn < 0:
		var k = 1.62 * vn
		b_.vx -= k * n[0]
		b_.vy -= k * n[1]
		b_.vz -= k * n[2]
	b_.gc = 0
	b_.cv = b_.gc
	predict()
	if (not woodT) or ((t - woodT) > 0.5):
		emit("post", {"bar": bar})
		exc = 1
	woodT = t
	if shot:
		shot.rolled = 1
	return true

func dribble(o_, dt):
	cx(o_.t)
	var b_ = b
	var rx = b_.x - o_.x
	var rz = b_.z - o_.z
	var D = Vector2(rx, rz).length()
	var sp = Vector2(o_.vx, o_.vz).length()
	var T2 = 6.283185
	if o_.ba == null:
		o_.ba = atan2(rx, rz) if (D > 0.05) else o_.a
	if D > 3.2:
		owner = null
		recv = o_
		rT = 0
		kt = t - 1
		o_.ba = null
		predict()
		return
	var da = wrapa((o_.a - o_.ba))
	var m = (11 if (o_.st == ST.PLANT) else 8.5) * dt
	o_.ba = wrapa((o_.ba + clampf((da * minf(1, (dt * 13))), -m, m)))
	var u_ = o_.ph / float(T2)
	u_ -= floori(u_)
	var w = (2 * u_) - 0.84
	w -= floori(w)
	var tap = (w < (o_.bw if o_.bw else 0)) and (sp > 1.2)
	o_.bw = w
	var mv = clampf(((sp - 0.5) / 1.2), 0, 1)
	var cl = 0.7 if (o_.close > 0) else 1
	var lo_ = (0.4 + (sp * 0.016)) * cl
	var hi = lo_ + ((mv * (0.05 + (sp * (0.075 if (o_.burst > 0) else 0.042)))) * cl)
	var L = lo_ + ((((hi - lo_) * 4) * w) * (1 - w)) * (0.62 if o_.is_("drib") else 1.0)
	var lat = (0.07 * mv) * cos((T2 * (u_ - 0.92)))
	var k = 15
	if (o_.st == ST.SKILL) and o_.sm:
		var q_ = o_.sT / 0.42
		var s = o_.sm.s
		var n = o_.sm.n
		k = 20
		if n == "step":
			L = 0.5
			lat = 0
		else:
			if n == "drag":
				L = (0.5 - q_) if (q_ < 0.5) else 0.22
				lat = 0
			else:
				if n == "spin":
					L = 0.36
					lat = (s * 0.16) * sin((minf(1, q_) * 3.14))
				else:
					L = 0.46
					lat = s * ((-0.34 * sin(((q_ / 0.42) * 1.57))) if (q_ < 0.42) else 0.3)
	else:
		if o_.drag > 0:
			L = 0.26
			lat = 0
		else:
			if o_.st == ST.SHIELD:
				L = 0.48
				lat = 0
	if o_.w:
		var t_ = maxf(0.03, o_.w.t)
		var X = 0.42
		var lx = -(o_.kf if o_.kf else 1) * 0.09
		var sx = sin(o_.a)
		var sz = cos(o_.a)
		b_.vx = o_.vx + ((((lx * sz) + (sx * X)) - rx) / float(t_))
		b_.vz = o_.vz + ((((sz * X) - (lx * sx)) - rz) / float(t_))
		b_.x += b_.vx * dt
		b_.z += b_.vz * dt
	else:
		var s_1 = sin(o_.ba)
		var c = cos(o_.ba)
		var ex = (((s_1 * L) + (c * lat)) - rx) * k
		var ez = (((c * L) - (s_1 * lat)) - rz) * k
		var e = Vector2(ex, ez).length()
		if e > 8:
			ex *= 8.0 / e
			ez *= 8.0 / e
		var q_2 = minf(1, (dt * 24))
		b_.vx += ((o_.vx + ex) - b_.vx) * q_2
		b_.vz += ((o_.vz + ez) - b_.vz) * q_2
		b_.x += b_.vx * dt
		b_.z += b_.vz * dt
	if b_.y > BR:
		b_.vy = minf(b_.vy, 1.5) - (G * dt)
		b_.y += b_.vy * dt
		if b_.y <= BR:
			b_.y = BR
			b_.vy = (-b_.vy * 0.25) if (b_.vy < -2.5) else 0
			if b_.vy:
				b_.y += 0.001
	else:
		b_.y = BR
		b_.vy = 0
	b_.top = 0
	b_.gc = b_.top
	b_.cv = b_.gc
	if tap:
		emit("tap", {"v": (2 + (sp * 0.5)), "p": o_})

func save(g, s):
	var b_ = b
	var dive = g.st == ST.DIVE
	var sd = (g.sd if g.sd else 1) if dive else (signf((b_.z - g.z)) if signf((b_.z - g.z)) else 1)
	var r = (b_.z - g.z) * sd
	var sp = Vector3(b_.vx, b_.vy, b_.vz).length()
	s.rolled = 1
	if ((((r < -0.4) or (r > 1.45)) or (b_.y > 2.7)) or (g.sT < 0.09)) if dive else ((r > 0.72) or (b_.y > 2.55)):
		return
	var sk_ = ((q(g.t) - 1) * 0.3) if o.ai[g.t] else clampf(((1 - q((1 - g.t))) * 0.3), -0.04, 0.12)
	var tip = (r > 1.12) if dive else dive
	var p = clampf(((((((0.955 + ((g.gk - 78) * 0.005)) - (maxf(0, (sp - 20)) * 0.02)) - (0.13 if tip else 0)) - (0.1 if (s.d < 8) else 0)) + sk_) + ((-0.45 * clampf((((PL - absf(g.x)) - 1) / 5.0), 0, 1)) if ((s.type == "chip") and (not dive)) else ((-0.6 if dive else 0.1) if (s.type == "panenka") else 0))), 0.1, 0.97)
	if g.is_("hands"): p = minf(0.97, p + 0.05)
	if (s.get("fk") or s.get("fk2")) and not s.pen and s.p.is_("fk"): p -= 0.13
	if s.get("fk") and not s.pen: p -= 0.36 * clampf((absf(b_.z) - 1.4) / 1.6, 0.0, 1.0)
	if s.pen: p -= 0.34
	if R() > p:
		if R() < 0.4:
			b_.vx *= 0.72
			b_.vz += sd * 1.5
			b_.vy = (absf(b_.vy) * 0.5) + 1
			b_.cv = 0
			emit("touchgk", {"p": g})
		return
	var d = T[g.t].dir
	T[g.t].st.saves += 1
	emit("save", {"p": g})
	if g.is_("hands"): emit("tr", {"p": g, "n": "hands"})
	exc = maxf(exc, 0.85)
	last = g
	kt = t
	g.cd = 0.5
	b_.top = 0
	b_.cv = b_.top
	if phase == "pens":
		shot = null
		b_.vx *= -0.25
		b_.vz = (b_.vz * 0.4) + (sd * 2)
		return
	shot = null
	if (not tip) and ((sp < 16) or ((sp < 23) and (R() < ((0.12 if dive else 0.4) + (g.gk * 0.0035))))):
		g.cd = 0
		gain(g)
		if dive:
			var ex = g.ex
			set_st(g, ST.DIVE, ex)
			g.sT = 0.35
			g.caught = 1
		return
	recv = null
	if tip and ((absf(b_.z) > 2) or (b_.y > 1.9)):
		var over = (b_.y > 2) and (R() < 0.6)
		b_.vx *= 0.5
		b_.vz = (b_.vz * 0.4) if over else (sd * maxf(4, (((GW + 0.9) - absf(b_.z)) / 0.25)))
		b_.vy = 5.5 if over else (1 + (R() * 2))
	else:
		var wide = clampf((r / 1.1), 0, 1)
		b_.vx = d * (2 + (sp * (0.2 - (0.07 * wide))))
		b_.vz = (sd * (1.8 + (wide * (2 + (sp * 0.16))))) + (R() - 0.5)
		b_.vy = 0.8 + (clampf((b_.y - 0.6), 0, 1.6) * 1.7)
	predict()

func goal(t_):
	if phase == "pens":
		return penEnd(true)
	if phase != "play":
		return
	var L = lsh
	var s = shot.p if shot else (L.p if ((((last and (last.t != t_)) and L) and (L.p.t == t_)) and ((t - L.t) < 2.5)) else last)
	var own = (not s) or (s.t != t_)
	var as_ = s.assist if ((((not own) and s.assist) and (s.assist.t == t_)) and (s.assist != s)) else null
	T[t_].score += 1
	var g = {"t": t_, "p": (s.p if s else null), "pi": P.find(s), "own": own, "as_": (as_.p if as_ else null), "m": minute()}
	goals.append(g)
	phase = "goal"
	gT = 0
	gBy = near(t_, b.x, b.z)[0] if own else s
	gTeam = t_
	recv = null
	owner = recv
	offs = null
	shot = null
	exc = 1
	var k = int((R() * 3))
	joyK = k
	for p in P:
		if not p.out:
			p.cor = [(T[t_].dir * (PL - 6)), (signf((gBy.z if gBy.z else 1)) * (PW - 5))]
	emit("goal", g)

func goalStep(dt):
	var b_ = b
	gT += dt
	b_.vy -= G * dt
	b_.x += b_.vx * dt
	b_.y += b_.vy * dt
	b_.z += b_.vz * dt
	b_.vx *= 1 - (dt * 2.5)
	b_.vz *= 1 - (dt * 2.5)
	if absf(b_.x) > (PL + 1.75):
		b_.x = signf(b_.x) * (PL + 1.75)
		b_.vx *= -0.12
	if absf(b_.z) > (GW - 0.15):
		b_.z = signf(b_.z) * (GW - 0.15)
		b_.vz *= -0.2
	if b_.y > 2.2:
		b_.vy = minf(b_.vy, 0)
	if b_.y < BR:
		b_.y = BR
		b_.vy *= -0.4
	var s = gBy
	for p in P:
		if p.out:
			continue
		if ((p.st != 0) and (p.st != ST.JOY)) and (p.st != ST.SAD):
			continue
		if (p.t == gTeam) and (p.role != "GK"):
			if p == s:
				if joyK == 3 and p.st == ST.JOY: # زحلقة على الركب
					p.vx *= 1.0 - dt * 1.5
					p.vz *= 1.0 - dt * 1.5
				elif joyK >= 4 and p.st == ST.JOY: stop(p, dt)
				elif gT < 3.3:
					go(p, p.cor[0], p.cor[1], true, dt, true)
					if (gT > 0.9) and (p.st == 0):
						set_st(p, ST.JOY, joyK)
				else:
					stop(p, dt)
			else:
				if Vector2((p.x - s.x), (p.z - s.z)).length() > 2.2:
					go(p, s.x, s.z, true, dt, true)
				else:
					stop(p, dt)
					if p.st == 0:
						set_st(p, ST.JOY, 1)
		else:
			stop(p, dt)
			if ((p.st == 0) and (gT > 0.4)) and (p.t != gTeam):
				set_st(p, ST.SAD)
	if gT > 6.4:
		afterGoal()

func afterGoal():
	if phase != "goal":
		return
	if tr:
		return train(tr)
	setPiece("kickoff", (1 - gTeam), 0, 0)
	exc = 0.5

func sub(i, j, tm = -1):
	var T_ = T[u if tm < 0 else tm]
	var p = P[i]
	cx(p.t)
	if (((not T_) or (T_.subs >= 5)) or (not T_.bench[j])) or p.out:
		return false
	var n = mk(T_.bench[j], p.t, p.i)
	n.x = p.x
	n.z = p.z
	n.a = p.a
	n.role = p.role
	n.bx = p.bx
	n.bz = p.bz
	asplice(T_.bench, j, 1)
	T_.subs += 1
	P[i] = n
	for k in ["owner", "recv", "ctrl", "last", "gBy", "passBy"]:
		if self[k] == p:
			self[k] = n
	if rs and (rs.tk == p):
		rs.tk = n
	if shot and (shot.p == p):
		shot = null
	return true

func startPens():
	phase = "restart"
	pk = 1
	pt = 0 if (R() < 0.5) else 1
	penNext()

func penNext():
	setPiece("shoot", pt, (T[pt].dir * (PL - 11)), 0)

func penEnd(ok):
	if phase != "pens":
		return
	T[pt].pens.append((1 if ok else 0))
	emit(("pengoal" if ok else "penmiss"), {"team": pt})
	exc = 1
	phase = "penwait"
	dT = 1.7
	shot = null
	var _t15 = amap(T, func(t_): return t_.pens, 1)
	var a = _t15[0]
	var b_ = _t15[1]
	var s = func(l): return l.reduce(func(x, y): return (x + y), 0)
	var A = s.call(a)
	var B = s.call(b_)
	var ra = maxf(0, (5 - a.size()))
	var rb = maxf(0, (5 - b_.size()))
	penDone = ((a.size() == b_.size()) and (A != B)) if ((a.size() >= 5) and (b_.size() >= 5)) else ((A > (B + rb)) or (B > (A + ra)))

func minute():
	return minf((floori(clock) + 1), [0, 45, 90, 105, 120][half])

func second():
	half += 1
	clock = [0, 0, 45, 90, 105][half]
	add = R() if (half > 2) else (1 + (R() * 2))
	for p in P:
		p.stam = minf(1, (p.stam + (0.12 if (half > 2) else 0.25)))
	setPiece("kickoff", (first if jsmod(half, 2) else (1 - first)), 0, 0)

func setForm(t_, slots):
	for p in P:
		if p.t == t_:
			var s = slots[p.i]
			p.role = s[0]
			p.bx = s[1]
			p.bz = s[2]

func step(dt): # المحرك بيلف على الفريقين، ولازم يرجع لصاحب الجهاز بعد كل خطوة
	step_(dt)
	cx(0)
func step_(dt):
	if lock: ctrl = null if lock.out else lock
	winds(dt)
	t += dt
	exc += (((0.22 + (maxf(0, (absf(b.x) - 28)) * 0.016)) - exc) * dt) * 0.45
	for p in P:
		if not p.out:
			p.sT += dt
			p.cd -= dt
			p.ev -= dt
			p.skT -= dt
			p.drag -= dt
			p.pkT -= dt
			p.burst -= dt
			p.close -= dt
			p.shT -= dt
	var ph = phase
	if (ph == "half") or (ph == "full"):
		return
	if ph == "restart":
		restartStep(dt)
	else:
		if ph == "dead":
			dT -= dt
			phys(b, dt)
			if absf(b.x) > (PL + 4):
				b.vx *= 0.8
			if absf(b.z) > (PW + 4):
				b.vz *= 0.8
			for p_1 in P:
				if not p_1.out and not (scn and scn.act.has(p_1)):
					stop(p_1, dt)
			if scn: scnStep(dt)
			if dT <= 0:
				scnEnd()
				var n = next
				if tr:
					return train(tr)
				if timeUp():
					return
				setPiece(n.type, n.team, n.x, n.z)
		else:
			if ph == "goal":
				goalStep(dt)
			else:
				if ph == "penwait":
					dT -= dt
					phys(b, dt)
					if absf(b.x) > (PL + 1.7):
						b.x = signf(b.x) * (PL + 1.7)
						b.vx = 0
					if dT <= 0:
						if penDone:
							phase = "full"
							emit("full")
						else:
							pt = 1 - pt
							penNext()
				else:
					if ph == "pens":
						var g = gkOf((1 - pt))
						if shot:
							shot.pen = 1
						if g.st == 0:
							gkAI(g, dt)
						ballStep(dt)
					else:
						if ph == "play":
							playStep(dt)
	bodies(dt)
	officials(dt)

func officials(dt):
	var r = ref
	var b_ = b
	var side_ := -1.0 if b_.z > 0 else 1.0
	var tx = clampf((b_.x - (6.5 * (T[poss].dir))), -44, 44)
	var tz = clampf((b_.z + (8 * side_)), -28, 28)
	if phase == "dead" and r.go:
		tx = r.go[0]
		tz = r.go[1]
	elif phase != "dead": r.go = null
	if scn and phase == "dead":
		scnRef(dt)
		return linesmen(dt)
	if r.st and t > r.until:
		r.st = 0
	r.sT += dt
	var D = Vector2((tx - r.x), (tz - r.z)).length()
	var v = clampf((D - 1), 0, 6.8)
	if r.st == 23 or r.st == 21 or r.st == 25: v = minf(v, 1.2 if r.sT > 0.5 else 5.0)
	r.sp += ((v - r.sp) * dt) * 4
	if D > 0.5:
		r.x += (((tx - r.x) / float(D)) * r.sp) * dt
		r.z += (((tz - r.z) / float(D)) * r.sp) * dt
	if not (r.st in [21, 23, 25]):
		r.a += (wrapa(((atan2((tx - r.x), (tz - r.z)) if (r.sp > 2.5) else atan2((b_.x - r.x), (b_.z - r.z))) - r.a)) * dt) * 5
	r.ph += 0 if (r.sp < 0.25) else ((6.283185 * dt) / float(gait(r.sp).T))
	linesmen(dt)
func linesmen(dt):
	for k in 2: # مساعد على كل خط ماشي مع آخر مدافع
		var l = lines[k]
		var d_ := 1 - 2 * k
		var x_ = clampf(offLine(0 if T[0].dir == d_ else 1), 0, PL) * d_
		if l.st and t > l.get("until", 0.0): l.st = 0
		l.sT += dt
		var e = x_ - l.x
		var w = clampf(absf(e) * 1.6, 0, 6.5) if absf(e) > 0.35 and not l.st else 0.0
		l.sp += (w - l.sp) * minf(1.0, dt * 6)
		l.x += signf(e) * l.sp * dt
		var to := (PI * 0.5 * signf(e)) if l.sp > 3.2 else PI * k
		l.a += wrapa(to - l.a) * minf(1.0, dt * 7)
		l.ph += 0 if (l.sp < 0.25) else ((6.283185 * dt) / float(gait(l.sp).T))

func timeUp():
	if tr:
		return false
	var end = [0, 45, 90, 105, 120][half]
	if clock < (end + add):
		return false
	var eq = T[0].score == T[1].score
	if (half == 1) or (half == 3):
		phase = "half"
		emit("half")
	else:
		if ((half == 2) and o.ko) and eq:
			phase = "half"
			emit("extra")
		else:
			if (half == 4) and eq:
				emit("pens")
				startPens()
			else:
				phase = "full"
				emit("full")
	return true

func turnDrill(dt):
	var D = dr
	var p = P[9]
	var k = P[8]
	var q_ = P[13]
	var T_ = t - D.t
	if D.st == 0:
		ctrl = p
		if (T_ > 0.9) and (not k.w):
			wind(k, func(): return passTo(k, p), 0.13)
			D.st = 1
		return
	if (((D.st == 1) and (owner == p)) and ft) and (ft.p == p):
		var dx = q_.x - p.x
		var dz = q_.z - p.z
		var L = Vector2(dx, dz).length() * (Vector2(ft.x, ft.z).length() if Vector2(ft.x, ft.z).length() else 1)
		D.away = ((((ft.x * dx) + (ft.z * dz)) / float(L)) < 0.35) or (Vector2(dx, dz).length() > 4)
		D.st = 2
		D.t2 = t
	if D.st == 2:
		if shot and (shot.p == p):
			D.on = shot.on
			D.st = 3
			D.t3 = t
			emit("drill", {"ok": (D.on if D.away else D.away), "away": D.away, "on": D.on})
		else:
			if owner and (owner.t != p.t):
				D.st = 3
				D.t3 = t
				emit("drill", {"ok": false, "lost": 1})
	if ((D.st == 3) and ((t - D.t3) > 2.4)) or (T_ > 14):
		train("turn")

func playStep(dt):
	if dr:
		turnDrill(dt)
		if phase != "play":
			return
	var b_ = b
	var o_ = owner
	clock += dt * rate
	rT = (rT if rT else 0) + dt
	if (((not shot) and (not (o_ and (absf(b_.x) > 34)))) or clock > [0, 45, 90, 105, 120][half] + add + 3.0) and timeUp():
		return
	T[poss].st.poss += dt
	k4 = (k4 if k4 else 0) + 1
	if (not o_) and (jsmod(k4, 4) == 0):
		predict()
	if (not chase) or (jsmod(k4, 8) == 0):
		chase = [null, null]
		pressers = [null, null]
		for t_ in [0, 1]:
			cx(t_)
			var best = null
			var bt = 99
			var l = []
			for p in P:
				if ((p.t == t_) and (not p.out)) and (p.role != "GK"):
					var D = Vector2((b_.x - p.x), (b_.z - p.z)).length()
					l.append([(D + (4 if (((p.x - b_.x) * T[t_].dir) > 1) else 0)), p])
					if (not o_) and ((p != last) or ((t - kt) > 0.6)):
						var r = reach(p)[2]
						if r < bt:
							bt = r
							best = p
			chase[t_] = null if (((((best and last) and (last.t != t_)) and recv) and (recv.t != t_)) and ((t - kt) < maxf(0.42, (1.3 - (0.65 * q(t_)))))) else best
			asort(l, func(a, c): return (a[0] - c[0]))
			pressers[t_] = (afilter((amap(l, func(x): return x[1], 1)), func(p_101): return ((t_ != u) or (p_101 != ctrl)), 1)).slice(0, 2)
			if t_ == u:
				pressers[t_].push_front(null)
		for t_ in [0, 1]:
			if not o.ai[t_] and cfg.auto and not lock:
				cx(t_)
				autoSwitch(o_)
		depth(o_)
		support(o_)
	if adv:
		var lost_: bool = (owner and owner.t != adv.team) or absf(b_.x) > PL or absf(b_.z) > PW
		if lost_ and t - adv.t < 2.2:
			var a_ = adv
			return whistle_foul(a_.p, a_.team, null, false, a_.x, a_.z)
		if t - adv.t > 2.2: adv = null
	if recv and (rT > 3.5):
		recv = null
	if o2:
		var q_ = o2
		var T_ = t - q_.t
		if ((((T_ > 4.5) or q_.p.out) or q_.q.out) or (owner and (owner.t != q_.p.t))) or (owner == q_.p):
			o2 = null
	for p_1 in P:
		cx(p_1.t)
		if p_1.w:
			if p_1 == owner:
				stop(p_1, (dt * 0.25))
			continue
		if ((p_1.out or (p_1.st == ST.SLIDE)) or (p_1.st == ST.FALL)) or (p_1.st == ST.DIVE):
			continue
		if p_1.st == ST.SKILL:
			skillStep(p_1, dt)
			continue
		if ((p_1.st == ST.POKE) and (p_1.sT < 0.3)) and (p_1 == ctrl):
			continue
		if (p_1.t == u) and (p_1 == ctrl):
			userMove(p_1, dt)
		else:
			if p_1 == owner:
				ownerAI(p_1, dt)
			else:
				if p_1.role == "GK":
					gkAI(p_1, dt)
				else:
					fieldAI(p_1, dt)
		if phase != "play":
			return
		p_1.stam = clampf((p_1.stam - ((((((0.003 if p_1.is_("motor") else 0.0055) * (1.45 - (p_1.sta / 125.0))) if (p_1.sp > 6.2) else (0.0008 if (p_1.sp > 3) else -0.0026)) * dt) * rate) * 2)), 0.12, 1)
	ballStep(dt)
	if phase != "play":
		return
	relax(dt)
	if not owner:
		touches()
	else:
		duels(dt)
	if phase == "play":
		slides()

func support(o_): # أقرب اتنين يقفوا في مكان مفتوح على بعد باصة قصيرة
	sup = {}
	if not o_ or o_.role == "GK": return
	var d = T[o_.t].dir
	var l = afilter(team(o_.t), func(p): return p != o_ and p.role != "GK" and not (runs and runs[o_.t] and runs[o_.t].p == p and runs[o_.t].t > t))
	asort(l, func(a, c): return Vector2(a.x - o_.x, a.z - o_.z).length() - Vector2(c.x - o_.x, c.z - o_.z).length())
	var L = offLine(o_.t)
	var used := []
	for p in l.slice(0, 2):
		if p.role == "DF" and (p.x * d) > 5.0: continue
		var best = null
		var bv := -99.0
		for a_ in [0.5, -0.5, 1.1, -1.1, 1.75, -1.75, 2.5, -2.5]:
			for D in [9.0, 13.0]:
				var c = {"x": o_.x + cos(a_) * D * d, "z": o_.z + sin(a_) * D}
				if absf(c.z) > PW - 2 or absf(c.x) > PL - 3 or c.x * d > L - 0.4: continue
				var v = minf(3.0, lane(b, c, p.t)) * 1.4 + minf(6.0, near(1 - p.t, c.x, c.z)[1]) * 0.55 + cos(a_) * 0.6 - Vector2(c.x - p.x, c.z - p.z).length() * 0.2
				for w in used: v -= maxf(0.0, 9.0 - Vector2(w.x - c.x, w.z - c.z).length()) * 0.6
				if v > bv:
					bv = v
					best = c
		if best:
			used.append(best)
			sup[p] = [best.x, best.z]

func depth(o_):
	if (not o_) or (t < (runT if runT else 0)):
		return
	runT = t + 1.1
	var d = T[o_.t].dir
	var L = offLine(o_.t)
	if ((PL - L) < 14) or ((o_.x * d) < -30):
		return
	var best = null
	var bs = 0
	for p in team(o_.t):
		if ((p != o_) and ((p.role == "FW") or (p.role == "MF"))) and ((p.x * d) < (L - 0.5)):
			var D = Vector2((p.x - o_.x), (p.z - o_.z)).length()
			if (D < 8) or (D > 34):
				continue
			var v = ((near((1 - o_.t), (p.x + (d * 7)), p.z))[1] + (2 if (p.role == "FW") else 0)) + (R() * 2) + (3.5 if p.is_("fast") else 0.0)
			if v > bs:
				bs = v
				best = p
	if best and (bs > 5):
		if not runs:
			runs = [null, null]
		runs[o_.t] = {"p": best, "t": (t + 1.5), "m": (0.7 if R() < 0.16 else -0.35)}

func autoSwitch(o_):
	var u_ = u
	var c = ctrl
	var b_ = b
	var d = T[u_].dir
	if ((o_ and (o_.t == u_)) or (recv and (recv.t == u_))) or ((c and (not c.out)) and ((c.st == ST.SLIDE) or (c.st == ST.POKE))):
		return
	var moved = o_ != lo
	lo = o_
	var tg = o_ if o_ else recv
	var loose = (not o_) and (not recv)
	var cost = func(p):
		var r = (reach(p)[2] * 7) if loose else Vector2((p.x - (tg.x - (d * 1.5))), (p.z - tg.z)).length()
		return (r + (5 if ((not loose) and (((p.x - tg.x) * d) > 0.5)) else 0)) + (12 if (p.st == ST.FALL) else 0)
	var n = null
	var bs = 1000000000
	for p in team(u_):
		if p.role != "GK":
			var k = cost.call(p)
			if k < bs:
				bs = k
				n = p
	if (not n) or (n == c):
		return
	var gap = (cost.call(c) - bs) if ((c and (not c.out)) and (c.role != "GK")) else 99
	var hold = inp.run if inp.run else inp.jock
	var wait = t - swT
	if ((gap > 40) or ((moved and (gap > (7 if hold else 4.5))) and (wait > 0.8))) or ((wait > 1.8) and (gap > (11 if hold else 7))):
		ctrl = n
		swT = t
		emit("auto", {"p": n})

func bodies(dt):
	var P_ = P
	for p in P_:
		if p.out:
			continue
		var s = p.st
		var T_ = p.sT
		if (((((((((((s == ST.KICK) and (T_ > 0.42)) or ((s == ST.HEAD) and (T_ > 0.6))) or ((s == ST.POKE) and (T_ > 0.45))) or ((s == ST.SLIDE) and (T_ > 1.05))) or ((s == ST.FALL) and (T_ > 1.5))) or ((s == ST.SKILL) and (T_ > 0.42))) or ((s == ST.STUM) and (T_ > 0.6))) or ((s == ST.DIVE) and (T_ > 1.25))) or (((s == ST.THROW) and (p.ex == 1)) and (T_ > 0.5))) or ((s == ST.SAVE) and (T_ > 0.5))) or ((s == ST.HOLD) and (owner != p)):
			var c = (s == ST.DIVE) and (owner == p)
			set_st(p, (ST.HOLD if c else 0))
		if ((s == ST.PLANT) and ((T_ > 0.34) or ((T_ > 0.12) and (p.sp < 1)))) or ((s == ST.TRAP) and (T_ > 0.3)):
			set_st(p, 0)
		if (s == ST.SLIDE) or (s == ST.FALL):
			var k = maxf(0, (1 - (dt * ((0.8 if (T_ < 0.35) else 5) if (s == ST.SLIDE) else 4))))
			p.vx *= k
			p.vz *= k
		if s == ST.DIVE:
			p.vx *= 1 - (dt * 6)
			p.vz = (clampf(((p.dz - p.z) * 9), -p.dv, p.dv) * clampf((T_ / 0.12), 0.35, 1)) if (T_ < 0.55) else (p.vz * (1 - (dt * 8)))
		p.x += p.vx * dt
		p.z += p.vz * dt
		p.sp = Vector2(p.vx, p.vz).length()
		p.ph += 0 if (p.sp < 0.25) else ((6.283185 * dt) / float(gait(p.sp).T))
		if p.kT > 0:
			p.kT -= dt
			turn(p, p.ka, dt, 16)
		p.x = clampf(p.x, (-PL - 2.5), (PL + 2.5))
		p.z = clampf(p.z, (-PW - 2), (PW + 2))
	for i in int(P_.size()):
		for j in range((i + 1), P_.size()):
			var a = P_[i]
			var c_1 = P_[j]
			if a.out or c_1.out:
				continue
			var dx = c_1.x - a.x
			var dz = c_1.z - a.z
			var D = (dx * dx) + (dz * dz)
			if (D < 0.42) and (D > 0.00001):
				var d = sqrt(D)
				var k_2 = ((0.65 - d) / float(d)) * minf(1, (dt * 14))
				var w = clampf((0.5 + ((c_1.phy - a.phy) * 0.006)), 0.25, 0.75)
				var nx = dx / float(d)
				var nz = dz / float(d)
				var vn = ((c_1.vx - a.vx) * nx) + ((c_1.vz - a.vz) * nz)
				a.x -= (dx * k_2) * w
				a.z -= (dz * k_2) * w
				c_1.x += (dx * k_2) * (1 - w)
				c_1.z += (dz * k_2) * (1 - w)
				if vn < -2.6 and phase == "play" and a.t != c_1.t and a.st != ST.STUM and c_1.st != ST.STUM and (owner == a or owner == c_1 or not owner):
					var wk = a if a.phy + R() * 26 < c_1.phy + R() * 26 else c_1
					if (wk.st == 0 or wk.st == ST.SHIELD) and R() < 0.55:
						set_st(wk, ST.STUM, (-1 if R() < 0.5 else 1))
						emit("bump", {"p": wk, "v": -vn})
						var ot = c_1 if wk == a else a
						if owner == wk and wk.role != "GK" and ot.st != ST.SHIELD and not tr and R() < (0.3 if absf(wrapa(ot.a - wk.a)) < 0.9 else 0.1) * strict:
							foul(ot, wk, absf(wrapa(ot.a - wk.a)) < 0.7 and -vn > 5.0)
							if phase != "play": return
							continue
						if owner == wk and wk.ev <= 0 and R() < 0.45:
							wk.cd = 0.5
							owner = null
							last = wk
							kt = t - 1
							recv = null
							wk.ba = null
							predict()
				if vn < 0:
					var j_3 = -vn * 0.55
					a.vx -= (nx * j_3) * w
					a.vz -= (nz * j_3) * w
					c_1.vx += (nx * j_3) * (1 - w)
					c_1.vz += (nz * j_3) * (1 - w)

func frame(f = farr(FR_N)):
	var b_ = b
	f[0] = b_.x
	f[1] = b_.y
	f[2] = b_.z
	var k = 3
	for i in int(22):
		var p = P[i]
		f[k] = 999 if p.out else p.x
		f[(k + 1)] = p.z
		f[(k + 2)] = p.a
		f[(k + 3)] = p.st
		f[(k + 4)] = p.sT
		f[(k + 5)] = p.ph
		f[(k + 6)] = p.sp
		f[(k + 7)] = p.ex
		k += 8
	for r in [ref, lines[0], lines[1]]:
		f[k] = r.x
		f[(k + 1)] = r.z
		f[(k + 2)] = r.a
		f[(k + 3)] = r.st
		f[(k + 4)] = r.sT
		f[(k + 5)] = r.ph
		f[(k + 6)] = r.sp
		f[(k + 7)] = r.ex
		k += 8
	return f
