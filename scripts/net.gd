extends Node
# الماتش المباشر بين لاعبين: اتصال واحد بالسيرفر، وصاحب الأوضة بيحسب الماتش ويبعت الصورة 20 مرة في الثانية
const DLY := .11
const RE := 235.0 # نجدد الاتصال قبل ما السيرفر يقفله
var M
var ws: WebSocketPeer = null
var ws2: WebSocketPeer = null
var ok := false # اتعرفنا على السيرفر
var todo = null # أول طلب بعد التعارف
var room := {}
var info := ""
var wt := 0.0
var age := 0.0
var age2 := 0.0
var on := false # ماتش شغال
var guest := false
var hold := false
var why := ""
var rdy := [false, false]
var lost := 0.0
var rt := 0.0
var n := 0
var evs: Array = []
var q: Array = [] # لقطات مستنية العرض عند الضيف
var pt := 0.0
var st_ := 0.0
var li := ""
var it := 0.0
var res = null
var rank := false
var team = null
var type := 1
var tic := ""
var req := {} # طلب الأوضة، بنعيده على اتصال جديد لحد ما نتجمع
var rh := 0.0
var tr := 0
var nx := 0.0 # ميعاد محاولة التجديد الجاية
var off_ := 0.0
func url() -> String: return str(M.eco.srv).replace("http", "ws") + "/api/g"
func mk() -> WebSocketPeer:
	var w := WebSocketPeer.new()
	w.inbound_buffer_size = 1 << 19
	w.outbound_buffer_size = 1 << 19
	w.max_queued_packets = 2048
	return w if w.connect_to_url(url()) == OK else null
func tell(w: WebSocketPeer, d: Dictionary) -> void:
	if w and w.get_ready_state() == WebSocketPeer.STATE_OPEN: w.send_text(JSON.stringify(d))
func hello(w: WebSocketPeer) -> void: tell(w, {"a": "auth", "tk": M.eco.S.acc.tk, "ds": M.eco.ds, "sq": M.eco.snap()})
func ask(d: Dictionary) -> void: # ابعت طلب، ولو مفيش اتصال افتحه الأول
	info = ""
	req = d
	tr = 0
	rh = randf_range(8, 13)
	if ws and ok:
		tell(ws, d)
		return
	todo = d
	if not ws:
		ws = mk()
		age = 0.0
		ok = false
		if not ws: fail("مفيش اتصال بالسيرفر")
func stop() -> void:
	if ws: ws.close()
	if ws2: ws2.close()
	remove_meta("hi"); remove_meta("h2"); req = {}
	ws = null; ws2 = null; ok = false; on = false; todo = null; room = {}; hold = false; wt = 0.0
func fail(s: String) -> void:
	info = s
	stop()
	info = s
	if M.scr == "room": M.go("room")
func cmd(f: String, a: Array) -> void: tell(ws, {"a": "d", "d": {"k": "c", "f": f, "a": a}})

func _process(dt: float) -> void:
	if room.size() and not on: wt += dt
	if ws2: renew(dt)
	elif room.size() and not on and ok and not room.get("over", false) and req.size(): # نتلم على نفس نسخة السيرفر
		rh -= dt
		if rh < 0:
			rh = randf_range(8, 13)
			ws2 = mk()
			age2 = 0.0
	if ws:
		ws.poll()
		age += dt
		var s := ws.get_ready_state()
		if s == WebSocketPeer.STATE_OPEN and not ok and not has_meta("hi"):
			set_meta("hi", 1)
			hello(ws)
		while ws and ws.get_available_packet_count():
			var p := ws.get_packet()
			if ws.was_string_packet(): got(JSON.parse_string(p.get_string_from_utf8()))
			else: snap_in(p)
		if not ws: return
		if s == WebSocketPeer.STATE_CLOSED or (s == WebSocketPeer.STATE_CONNECTING and age > 15.0):
			ws = null
			ok = false
			remove_meta("hi")
			if not on and tr > 0 and req.size(): # الأوضة على نسخة تانية: ندخل من جديد
				todo = req
				ws = mk()
				age = 0.0
				return
			if not on:
				fail("الاتصال وقع. جرّب تاني.")
				return
			lost = 0.0
			rt = 0.0
		elif on and not ws2:
			off_ = off_ + dt if hold else 0.0
			nx -= dt
			if (age > RE or off_ > 2.5) and nx < 0:
				nx = 3.0
				ws2 = mk()
				age2 = 0.0
	elif on: # رجوع بعد قطع
		lost += dt
		rt -= dt
		if lost > 42.0:
			over([0, 3], "النت فصل")
			return
		if rt <= 0:
			rt = 2.5
			ws = mk()
			age = 0.0
			todo = {"a": "re", "code": room.code, "tic": tic}
	if on and M.G and M.G.kind == "net": play(dt)
func renew(dt: float) -> void: # اتصال جديد جنب القديم، ولما يثبت نبدّل
	age2 += dt
	ws2.poll()
	var s := ws2.get_ready_state()
	if s == WebSocketPeer.STATE_OPEN and not has_meta("h2"):
		set_meta("h2", 1)
		hello(ws2)
	while ws2 and ws2.get_available_packet_count():
		var p := ws2.get_packet()
		if not ws2.was_string_packet(): continue
		var d = JSON.parse_string(p.get_string_from_utf8())
		if not on: # لسه في الأوضة: نفس الطلب على الاتصال الجديد
			if d.a == "in":
				var d2 := req.duplicate()
				if d2.a == "mk" and room.has("code"): d2.code = room.code
				tell(ws2, d2)
			elif d.a in ["room", "wait", "go"]:
				if ws: ws.close()
				ws = ws2
				ws2 = null
				ok = true
				age = 0.0
				remove_meta("h2")
				got(d)
				return
			elif d.a == "e": ws2.close()
			continue
		if d.a == "in": tell(ws2, {"a": "re", "code": room.code, "tic": tic, "soft": age < 280.0 and off_ < 2.5})
		elif d.a == "back":
			ws = ws2
			ws2 = null
			ok = true
			age = 0.0
			hold_(false, "")
			tell(ws, {"a": "d", "d": {"k": "rdy"}})
		elif d.a in ["lost", "e"]: ws2.close()
	if ws2 and (s == WebSocketPeer.STATE_CLOSED or age2 > 12.0):
		ws2 = null
	if not ws2: remove_meta("h2")
func got(d) -> void:
	if not d is Dictionary: return
	match str(d.get("a", "")):
		"in":
			ok = true
			if todo:
				tell(ws, todo)
				todo = null
		"e":
			var T := {"code": "الكود غلط أو الأوضة اتقفلت", "self": "الأوضة دي بتاعتك. ابعت الكود لصاحبك.", "auth": "سجّل دخولك من جديد"}
			if not on and d.e == "code" and req.get("a", "") == "jn" and tr < 12:
				tr += 1
				get_tree().create_timer(1.3).timeout.connect(func(): if ws and not on and tr > 0: ws.close())
				return
			if not on: fail(T.get(d.e, "حصلت مشكلة. جرّب تاني."))
		"wait":
			if not (M.scr == "room" and room.get("rank")): M.go("room")
			room = {"rank": true}
		"room":
			var same: bool = M.scr == "room" and str(room.get("l")) == str(d.get("l")) and room.get("code") == d.code
			room = d
			tr = 0
			if not same: M.go("room")
		"go": begin(d)
		"d": data(d.d)
		"peer":
			if room.get("over", false) or not M.G or M.G.done: return
			if int(d.on): tell(ws, {"a": "d", "d": {"k": "rdy"}})
			hold_(not int(d.on), "صاحبك فصل. مستنيينه 40 ثانية")
		"back": # رجعنا لنفس الماتش
			lost = 0.0
			hold_(false, "")
			tell(ws, {"a": "d", "d": {"k": "rdy"}})
		"lost": ws.close()
		"res":
			res = d
			var w: Dictionary = {"quit": "خصمك انسحب", "gone": "خصمك النت فصل عنده"}
			if M.G and M.G.kind == "net" and not M.G.done: over([int(d.sc[0]), int(d.sc[1])], w.get(d.why, ""))
			else: M.eco.net_res(d)
			if type == 1: bye()
		"team":
			team = d.sc
			M.eco.net_team(d.sc)
			bye()
func bye() -> void:
	on = false
	get_tree().create_timer(.4).timeout.connect(func(): if not on and room.get("over", false): stop())
	room.over = true
func hold_(x: bool, s: String) -> void:
	hold = x
	why = s
	if M.G: M.tip(s, 60.0 if x else 0.1)
func begin(d: Dictionary) -> void:
	room = {"code": d.code}
	tic = str(d.get("tic", ""))
	nx = 0.0
	off_ = 0.0
	if ws2: ws2.close()
	ws2 = null
	remove_meta("h2")
	guest = int(d.side) == 1
	rank = d.rank
	type = int(d.type)
	on = true
	hold = false
	rdy = [false, false]
	res = null
	team = null
	q = []
	evs = []
	n = 0
	pt = 0.0
	it = 0.0
	M.eco.net_start(d)
func ready_() -> void: # خلصت الدخلة عندي
	rdy[0] = true
	tell(ws, {"a": "d", "d": {"k": "rdy"}})
	if not rdy[1] and not hold: M.tip("مستنيين صاحبك يجهز", 60)
func data(d) -> void:
	if not d is Dictionary: return
	match str(d.get("k", "")):
		"rdy":
			rdy[1] = true
			if M.G and not hold: M.tip("", 0)
		"i":
			if guest or not M.G or M.G.kind != "net": return
			var m = M.G.m
			m.cx(1)
			m.inp.x = clampf(float(d.x), -1, 1)
			m.inp.z = clampf(float(d.z), -1, 1)
			m.inp.run = bool(d.r)
			m.inp.jock = bool(d.j) and m.sit() != "ball"
			m.cx(0)
		"c": if not guest: apply(str(d.f), d.a)
func apply(f: String, a: Array) -> void: # أوامر الضيف على ماتشي
	if not M.G or M.G.kind != "net" or M.G.mode != "play": return
	var m = M.G.m
	if f == "sty":
		m.sty[1] = clampi(int(a[0]), -1, 2)
		return
	m.cx(1)
	match f:
		"press": m.press(str(a[0]), clampf(float(a[1]), 0, 1), str(a[2]))
		"skill": m.skill(a[0])
		"flick": m.flick(str(a[0]), str(a[1]), {"x": float(a[2]), "z": float(a[3])})
		"tackle": m.tackle()
		"slideT": m.slideT()
		"swap": m.swap({"x": float(a[0]), "z": float(a[1])} if a.size() > 1 else null)
		"fkick": m.fkick(float(a[0]), float(a[1]), float(a[2]), clampf(float(a[3]), 0, 1))
		"joy": if m.gBy and m.gBy.t == 1: m.joy(int(a[0]))
	m.cx(0)
func over(sc: Array, s: String) -> void:
	var m = M.G.m
	m.T[0].score = sc[0]
	m.T[1].score = sc[1]
	if s != "": M.eco.netw = s
	on = false
	M.fulltime()
func quit() -> void:
	tell(ws, {"a": "quit"})
	over([0, 3], "انسحبت من الماتش")
func stepped(m) -> void: # بعد كل خطوة عند صاحب الأوضة
	st_ += 1.0 / 60
	n += 1
	if m.ev.size(): push_ev(m.ev)
	if n % 3 == 0 or m.ev.any(func(e): return e.k in ["half", "full"]): send()
func stopped() -> bool: return hold or not ws or not rdy[1]

# ---------- صاحب الأوضة بيبعت
func ix(p) -> int: return M.G.m.P.find(p) if p else -1
func pack(v):
	if v is Object: return ["P", ix(v)]
	if v is Dictionary:
		for i in M.G.m.P.size(): if is_same(M.G.m.P[i].p, v): return ["D", i]
		return null
	return v
func push_ev(L: Array) -> void:
	for e in L:
		var o := {}
		for k in e: o[k] = pack(e[k])
		if e.k in ["half", "full", "goal"]: o._st = [M.G.m.T[0].st, M.G.m.T[1].st]
		evs.append(o)
func send() -> void:
	var m = M.G.m
	var f: PackedFloat32Array = M.G.fb
	var b := PackedByteArray()
	b.resize(6 + 25 * 15)
	for i in 3: b.encode_half(i * 2, f[i])
	for i in 25:
		var j := 3 + i * 8
		var o := 6 + i * 15
		b.encode_half(o, f[j]); b.encode_half(o + 2, f[j + 1]); b.encode_half(o + 4, f[j + 2])
		b[o + 6] = clampi(roundi(f[j + 3]), 0, 255)
		b.encode_half(o + 7, f[j + 4]); b.encode_half(o + 9, fmod(f[j + 5], 628.3185307)); b.encode_half(o + 11, f[j + 6]); b.encode_half(o + 13, f[j + 7])
	var c2 = m.hum[1].ctrl if m.u == 0 else m.ctrl
	var s := [st_, m.clock, m.half, m.phase, m.T[0].score, m.T[1].score, ix(m.owner), ix(m.recv), ix(c2), m.gTeam, m.gT, ix(m.gBy), m.exc, c2.stam if c2 else 1.0, 0, M.G.mode == "half"]
	if m.rs: s[14] = [m.rs.type, m.rs.team, ix(m.rs.tk), m.rs.t, m.rs.tk != null and m.rs.tk.w != null]
	s.append(evs)
	evs = []
	if ws and ws.get_ready_state() == WebSocketPeer.STATE_OPEN and (ws.get_current_outbound_buffered_amount() < 60000 or s[-1].size()): ws.send(b + var_to_bytes(s))

# ---------- الضيف بيستلم ويعرض، والملعب عنده ملفوف 180 درجة علشان يبقى فريقه هو الأول
static func fl(i: int) -> int: return i if i < 0 else (i + 11) % 22
func snap_in(p: PackedByteArray) -> void:
	if not guest or p.size() < 382 or not M.G: return
	var s = bytes_to_var(p.slice(381))
	if not s is Array or s.size() < 17: return
	var f := PackedFloat32Array()
	f.resize(203)
	f[0] = -p.decode_half(0); f[1] = p.decode_half(2); f[2] = -p.decode_half(4)
	for i in 25:
		var o := 6 + i * 15
		var j := 3 + (fl(i) if i < 22 else i) * 8
		var x := p.decode_half(o)
		f[j] = x if x > 900 else -x
		f[j + 1] = -p.decode_half(o + 2); f[j + 2] = wrapf(p.decode_half(o + 4) + PI, -PI, PI); f[j + 3] = p[o + 6]
		f[j + 4] = p.decode_half(o + 7); f[j + 5] = p.decode_half(o + 9); f[j + 6] = p.decode_half(o + 11); f[j + 7] = p.decode_half(o + 13)
	q.append([float(s[0]), f, s])
	if q.size() > 60: q.pop_front()
	rdy[1] = true
func play(dt: float) -> void:
	it += dt
	if not guest and M.G.mode in ["half", "full"] and it > .05: # الضيف محتاج يشوف آخر لقطة
		st_ += it
		it = 0.0
		send()
		return
	if M.G.mode != "play" and M.G.mode != "half": return
	if not guest: return
	if it > .05: # مكان العصاية
		it = 0.0
		var i: Dictionary = M.G.m.inp
		var d := {"a": "d", "d": {"k": "i", "x": snappedf(-i.x, .02), "z": snappedf(-i.z, .02), "r": i.run, "j": i.jock}}
		var k := str(d)
		if k != li or randf() < .1: tell(ws, d)
		li = k
	if q.is_empty(): return
	var last: float = q[-1][0]
	if pt == 0.0 or last - pt > 1.2: pt = last - DLY
	pt = minf(last, pt + dt * clampf(1.0 + (last - DLY - pt) * 2.5, 0.0, 2.0))
	while q.size() > 1 and q[1][0] <= pt:
		q.pop_front()
		take(q[0])
		if not M.G or M.G.done: return
	if not has_meta("f0") or get_meta("f0") != q[0][0]:
		set_meta("f0", q[0][0])
		if q.size() == 1: take(q[0])
	if not M.G or M.G.done: return
	M.G.fa = q[0][1]
	M.G.fb = q[1][1] if q.size() > 1 else q[0][1]
	M.G.acc = clampf((pt - q[0][0]) / maxf(.001, q[1][0] - q[0][0]), 0, 1) / 60.0 if q.size() > 1 else 0.0
	M.G.k += 1
	if M.G.k % 2 == 0:
		M.G.rec.append(M.G.fa)
		if M.G.rec.size() > 330: M.G.rec.pop_front()
func take(x: Array) -> void:
	if x.size() > 3: return
	x.append(1)
	var m = M.G.m
	var s: Array = x[2]
	var P: Array = m.P
	var at := func(i): return P[fl(int(i))] if int(i) >= 0 else null
	m.clock = s[1]; m.half = s[2]; m.phase = s[3]; m.T[0].score = s[5]; m.T[1].score = s[4]
	m.owner = at.call(s[6]); m.recv = at.call(s[7]); m.ctrl = at.call(s[8])
	if s[9] != null: m.gTeam = 1 - int(s[9])
	m.gT = s[10]; m.gBy = at.call(s[11]); m.exc = s[12]
	if m.ctrl: m.ctrl.stam = s[13]
	if s[14] is Array:
		var r: Array = s[14]
		m.rs.type = r[0]; m.rs.team = 1 - int(r[1]); m.rs.tk = at.call(r[2]); m.rs.t = r[3]
		if m.rs.tk: m.rs.tk.w = {} if r[4] else null
	var f: PackedFloat32Array = x[1]
	m.b.x = f[0]; m.b.y = f[1]; m.b.z = f[2]
	for i in 22:
		P[i].out = f[3 + i * 8] > 900
		P[i].x = f[3 + i * 8]; P[i].z = f[4 + i * 8]; P[i].a = f[5 + i * 8]; P[i].st = int(f[6 + i * 8])
	if M.G.mode == "half" and not s[15]: # الشوط التاني بدأ
		M.resume()
		M.G.cut = true
	for e in s[16]:
		var o := {}
		for k in e:
			var v = e[k]
			if v is Array and v.size() == 2 and v[0] is String and v[0] in ["P", "D"]: o[k] = null if int(v[1]) < 0 else (P[fl(int(v[1]))] if v[0] == "P" else P[fl(int(v[1]))].p)
			elif k == "team" or (k == "t" and e.k == "goal"): o[k] = 1 - int(v) if v != null else v
			elif k == "_st":
				m.T[0].st = v[1]
				m.T[1].st = v[0]
			else: o[k] = v
		if o.k == "goal": m.goals.append(o)
		m.ev.append(o)
	if m.ev.size(): M.events()
