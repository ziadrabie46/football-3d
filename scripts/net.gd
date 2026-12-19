extends Node
# الماتش المباشر بين لاعبين: اتصال واحد بالسيرفر، وصاحب الأوضة بيحسب الماتش ويبعت الصورة 20 مرة في الثانية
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
# سرعة الاستجابة
var sn := 0 # رقم آخر مكان عصاية
var gs := 0 # آخر رقم وصل لصاحب الأوضة
var sent := {}
var lag := .2 # من حركة العصاية لحد ما تبان على الشاشة
var jit := .03
var base := INF
var bk: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
var dly := .1
var rtt := -1.0
var bad := 0.0
var gp_ := -1 # رعشة النت عند الضيف
var itv := .034 # المدة بين اللقطات
var lb := [0, 0.0, 0, 0] # للتشخيص: عدد، مجموع، أعلى، كام مرة اللقطات اتأخرت
var ping := -1 # بالملي ثانية، للعرض
var now := 0.0
var lu := 0.0
var hs: Array = [] # الحركة المتوقعة في آخر كام جزء من الثانية
var pv := Vector2.ZERO
var pa := 0.0
var po := Vector2.ZERO
var bo := Vector2.ZERO
var bw := 0.0
var pw := 0.0
var pc = null
var dp := Vector2.ZERO
# اتصال مباشر بين الجهازين (ماتش الأصحاب على الموقع بس)
var rtc = null
var cu = null # سريع، ممكن لقطة تقع
var cr = null # مضمون وبالترتيب
var pin := 0.0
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
	rh = randf_range(3, 5)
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
	p2p_off()
	if ws: ws.close()
	if ws2: ws2.close()
	remove_meta("hi"); remove_meta("h2"); req = {}
	ws = null; ws2 = null; ok = false; on = false; todo = null; room = {}; hold = false; wt = 0.0
func fail(s: String) -> void:
	info = s
	stop()
	info = s
	if M.scr == "room": M.go("room")
func cmd(f: String, a: Array) -> void: # مكان العصاية يسبق الزرار، علشان الباصة تروح للاتجاه الصح
	stick(true)
	up({"k": "c", "f": f, "a": a}, true)
func up(d: Dictionary, safe: bool) -> void:
	if direct():
		var c = cr if safe else cu
		c.write_mode = 0
		c.put_packet(JSON.stringify(d).to_utf8_buffer())
	else: tell(ws, {"a": "d", "d": d})
func stick(safe: bool) -> void:
	var i: Dictionary = M.G.m.inp
	var k := str([snappedf(i.x, .02), snappedf(i.z, .02), i.run, i.jock])
	if not safe and k == li and now - lu < .1: return
	li = k
	lu = now
	sn += 1
	sent[sn] = now
	sent.erase(sn - 90)
	up({"k": "i", "x": snappedf(-i.x, .02), "z": snappedf(-i.z, .02), "r": i.run, "j": i.jock, "s": sn, "g": ping, "q": roundi(jit * 1000)}, safe)

# ---------- الاتصال المباشر ----------
func direct() -> bool: return rtc != null and cu != null and cu.get_ready_state() == 1 and cr.get_ready_state() == 1
func p2p() -> void:
	p2p_off()
	if rank or not OS.has_feature("web") or not ClassDB.can_instantiate("WebRTCPeerConnection"): return
	var c = ClassDB.instantiate("WebRTCPeerConnection")
	if c.initialize({"iceServers": [{"urls": ["stun:stun.l.google.com:19302"]}]}) != OK: return
	rtc = c
	cu = c.create_data_channel("u", {"negotiated": true, "id": 1, "ordered": false, "maxRetransmits": 0})
	cr = c.create_data_channel("r", {"negotiated": true, "id": 2, "ordered": true})
	if not cu or not cr: return p2p_off()
	c.session_description_created.connect(func(t_: String, d_: String):
		if rtc != c: return
		c.set_local_description(t_, d_)
		tell(ws, {"a": "d", "d": {"k": "sdp", "t": t_, "s": d_}}))
	c.ice_candidate_created.connect(func(m_: String, i_: int, n_: String):
		if rtc == c: tell(ws, {"a": "d", "d": {"k": "ice", "m": m_, "i": i_, "n": n_}}))
func p2p_off() -> void:
	if rtc: rtc.close()
	rtc = null
	cu = null
	cr = null
	pin = 0.0
func p2p_poll(dt: float) -> void:
	if not rtc: return
	rtc.poll()
	var was := direct()
	for c in [cr, cu]:
		while c and c.get_available_packet_count():
			var p: PackedByteArray = c.get_packet()
			pin = 0.0
			if c.was_string_packet(): data(JSON.parse_string(p.get_string_from_utf8()))
			else: snap_in(p)
			if not rtc: return
	if was:
		pin += dt
		if pin > 1.2 and not hold and rdy[1] and M.G and M.G.mode == "play": # سكت: نرجع للسيرفر
			tell(ws, {"a": "d", "d": {"k": "srv"}})
			p2p_off()

func _process(dt: float) -> void:
	now += dt
	p2p_poll(dt)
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
	p2p_off()
	on = false
	get_tree().create_timer(.4).timeout.connect(func(): if not on and room.get("over", false): stop())
	room.over = true
func hold_(x: bool, s: String) -> void:
	if x and direct(): return # لسه متوصلين ببعض مباشرة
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
	rtt = -1.0; bad = 0.0; lb = [0, 0.0, 0, 0]; gs = 0; sn = 0; sent = {}; base = INF; jit = .03; dly = .1; lag = .2; ping = -1; hs = []; pc = null; pw = 0.0; bw = 0.0
	p2p()
	M.eco.net_start(d)
	if rtc and not guest: rtc.create_offer()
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
		"sdp":
			if rtc: rtc.set_remote_description(str(d.t), str(d.s))
		"ice":
			if rtc: rtc.add_ice_candidate(str(d.m), int(d.i), str(d.n))
		"srv": p2p_off()
		"i":
			if guest or not M.G or M.G.kind != "net" or int(d.get("s", gs + 1)) <= gs: return
			gs = int(d.get("s", 0))
			ping = int(d.get("g", -1))
			gp_ = int(d.get("q", 0))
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
func report() -> void: # أرقام سرعة النت بس، علشان أعرف أشخّص البطء
	if lb[0]: tell(ws, {"a": "log", "v": {"p": roundi(lb[1] / lb[0] * 1000), "x": lb[2], "w": lb[3], "j": roundi(jit * 1000), "d": direct(), "f": Engine.get_frames_per_second(), "r": M.res, "g": guest}})
func quit() -> void:
	tell(ws, {"a": "quit"})
	over([0, 3], "انسحبت من الماتش")
func stepped(m) -> void: # بعد كل خطوة عند صاحب الأوضة
	st_ += 1.0 / 60
	n += 1
	if m.ev.size(): push_ev(m.ev)
	var ev_: int = 2 if gp_ < 130 else 3 # نقلل لو النت مخنوق، مش لو بعيد
	if n % ev_ == 0 or m.ev.any(func(e): return e.k in ["half", "full"]): send()
func stopped() -> bool: return not rdy[1] or (not direct() and (hold or not ws))

# ---------- صاحب الأوضة بيبعت
func ix(p) -> int: return M.G.m.P.find(p) if p else -1
func pack(v, lv := 0):
	if v is Object: return ["P", ix(v)] if v in M.G.m.P else null
	if v is Callable or v is Signal or lv > 3: return null
	if v is Dictionary:
		for i in M.G.m.P.size(): if is_same(M.G.m.P[i].p, v): return ["D", i]
		if lv == 0 and not v.has("id"): return null
		var d := {}
		for k in v: if not k is Object: d[k] = pack(v[k], lv + 1)
		return d
	if v is Array: return v.map(func(x): return pack(x, lv + 1))
	return v
func unpack(v):
	var P: Array = M.G.m.P
	if v is Array:
		if v.size() == 2 and v[0] is String and v[0] in ["P", "D"]:
			if int(v[1]) < 0: return null
			var p = P[fl(int(v[1]))]
			return p if v[0] == "P" else p.p
		return v.map(func(x): return unpack(x))
	if v is Dictionary:
		var d := {}
		for k in v: d[k] = unpack(v[k])
		return d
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
	s.append(gs)
	s.append(m.grips(1))
	var safe := evs.size() > 0
	evs = []
	if direct():
		var c = cr if safe else cu
		c.write_mode = 1
		c.put_packet(b + var_to_bytes(s))
	elif ws and ws.get_ready_state() == WebSocketPeer.STATE_OPEN and (ws.get_current_outbound_buffered_amount() < 1400 or safe): ws.send(b + var_to_bytes(s) + PackedByteArray([1 if safe else 0]))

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
	if s.size() > 17 and sent.has(int(s[17])) and int(s[17]) != int(get_meta("ga", -1)): # رحلة رايح جاي فعلية
		set_meta("ga", int(s[17]))
		var r_: float = now - sent[int(s[17])]
		rtt = r_ if rtt < 0 else lerpf(rtt, r_, .12)
		ping = roundi(rtt * 1000)
		lb[0] += 1; lb[1] += r_; lb[2] = maxi(lb[2], roundi(r_ * 1000))
	var off := now - float(s[0]) # التأخير المتغيّر في وصول اللقطات
	if absf(off - base) > .45 or base == INF: bk = [off, off, off, off, now] # ساعة صاحب الأوضة وقفت (هدف، شوط): نبدأ القياس من جديد
	elif now - bk[4] > 1.2: bk = [off, off, bk[0], bk[1], now]
	bk[0] = minf(bk[0], off)
	bk[1] = maxf(bk[1], off)
	base = minf(bk[0], bk[2])
	jit = minf(maxf(bk[1], bk[3]) - base, .25)
	if q.size() and float(s[0]) > q[-1][0]: itv = lerpf(itv, minf(float(s[0]) - q[-1][0], .12), .08)
	dly = lerpf(dly, clampf(itv * 1.15 + jit * .9, .05, .28), .12)
	var x_ := [float(s[0]), f, s]
	var k_ := q.size()
	while k_ > 0 and q[k_ - 1][0] >= x_[0]: k_ -= 1
	if k_ < q.size() and (k_ == 0 or q[k_].size() > 3): # وصلت متأخرة: الأحداث بس هي المهمة
		if s[16].size():
			if q[-1].size() > 3:
				x_[1] = q[-1][1]
				var s2: Array = q[-1][2].duplicate()
				s2[16] = s[16]
				x_[2] = s2
				take(x_)
			else: q[-1][2][16] = s[16] + q[-1][2][16]
		return
	q.insert(k_, x_)
	if q.size() > 90: q.pop_front()
	rdy[1] = true
func play(dt: float) -> void:
	it += dt
	if not guest and M.G.mode in ["half", "full"] and it > .05: # الضيف محتاج يشوف آخر لقطة
		st_ += it
		it = 0.0
		send()
		return
	if not guest and M.G.mode == "play": it = 0.0 # كان بيتجمّع طول الشوط ويقفز بالساعة عند الضيف
	if M.G.mode != "play" and M.G.mode != "half": return
	if not guest: return
	if it > .03:
		it = 0.0
		stick(false)
	if q.is_empty(): return
	var last: float = q[-1][0]
	var tg := now - base - dly # ساعة هادية، علشان الحركة متسرّعش وتبطّأ مع كل لقطة
	if pt == 0.0 or absf(tg - pt) > .7: pt = minf(tg, last)
	if pt >= last and M.G.mode == "play" and now - float(get_meta("lw", 0.0)) > .5:
		set_meta("lw", now)
		lb[3] += 1
	pt = minf(last, pt + dt * clampf(1.0 + (tg - pt) * 1.6, .7, 1.35))
	if direct(): # الطريق المباشر وحش: نرجع للسيرفر
		bad = bad + dt if jit > .14 or rtt > .4 else maxf(0.0, bad - dt)
		if bad > 3.0:
			tell(ws, {"a": "d", "d": {"k": "srv"}})
			p2p_off()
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
	if s.size() > 17 and sent.has(int(s[17])):
		lag = lerpf(lag, clampf(now - sent[int(s[17])], .03, .6), .12)
		sent.erase(int(s[17]))
	m.clock = s[1]; m.half = s[2]; m.phase = s[3]; m.T[0].score = s[5]; m.T[1].score = s[4]
	m.owner = at.call(s[6]); m.recv = at.call(s[7]); m.ctrl = at.call(s[8])
	if s[9] != null: m.gTeam = 1 - int(s[9])
	if s.size() > 18: m.grp = s[18]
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
			if k == "team" or (k == "t" and e.k == "goal"): o[k] = 1 - int(v) if v != null else v
			elif k == "_st":
				m.T[0].st = v[1]
				m.T[1].st = v[0]
			else: o[k] = unpack(v)
		if o.k == "scene": for k in ["x", "z", "e", "s"]: o[k] = -float(o[k])
		if o.k == "goal": m.goals.append(o)
		m.ev.append(o)
	if m.ev.size(): M.events()

# ---------- لاعبك عند الضيف بيتحرك مع إيدك على طول، من غير ما يستنى الرد ----------
func predict(v: PackedFloat32Array, dt: float) -> void:
	var m = M.G.m
	var c = m.ctrl
	var i: Dictionary = m.inp
	var d := Vector2(i.x, i.z)
	var l := d.length()
	var j: int = 3 + m.P.find(c) * 8 if c else -1
	var ok_: bool = c != null and not c.out and m.phase == "play" and M.G.mode == "play" and int(v[j + 3]) in [0, 12, 14]
	if c != pc: # اللاعب اتبدّل: نبدأ من مكانه الحقيقي
		pc = c
		pw = 0.0
		if c: pa = v[j + 2]
	if c and c.role == "GK": ok_ = false
	var vs := Vector2(sin(v[j + 2]), cos(v[j + 2])) * v[j + 6] if c else Vector2.ZERO
	var want := vs
	var auto: bool = l <= .12 and (i.run or m.recv == c)
	if ok_ and not auto:
		want = Vector2.ZERO
		if l > .12:
			var J: float = m.vmax(c, false)
			var k := clampf((l - .12) / .74, 0, 1)
			want = d / l * ((J * .55 + (m.vmax(c, true) - J * .55) * k) if i.run and c.stam > .05 else (.9 + (J - .9) * pow(k, 1.35))) * (.95 if m.owner == c else 1.02)
			if m.recv == c and not m.owner: want = want.lerp(vs, .75)
		var foe: bool = m.owner != null and m.owner.t != c.t
		var tb := Vector2(v[0] - v[j], v[2] - v[j + 1])
		if i.jock and m.owner != c: want = d * (2.0 / maxf(l, .12) + 2.6) if l > .12 else vs # الرقابة: وشه للخصم
		elif i.run and foe and tb.length() > .3: # الضغط بيوجّهه للكورة لوحده زي عند صاحب الأوضة
			var z_ := .6 if tb.length() < 1.6 else (.45 if tb.length() < 3.0 else .28)
			want = ((tb.normalized() * z_ + d / l * (1.0 - z_)).normalized() if l > .12 else tb.normalized()) * m.vmax(c, c.stam > .05)
		elif i.run and not m.owner: want = want.lerp(vs, .6)
	if not ok_: want = vs
	pv = pv.move_toward(want, 15.0 * dt * (1.3 if want.length() < pv.length() else 1.0))
	hs.append([now, pv * dt])
	while hs.size() and now - hs[0][0] > lag: hs.pop_front()
	po = Vector2.ZERO
	for h in hs: po += h[1]
	po = (po * minf(1.0, .34 / maxf(lag, .05))).limit_length(2.6)
	pw = move_toward(pw, 1.0 if ok_ else 0.0, dt * 5.0)
	if not c: return
	var e := po * pw
	v[j] = clampf(v[j] + e.x, -M.Sim.PL - 3, M.Sim.PL + 3)
	v[j + 1] = clampf(v[j + 1] + e.y, -M.Sim.PW - 3, M.Sim.PW + 3)
	if pv.length() > .4 and ok_ and not auto and not (i.jock and m.owner != c): pa = lerp_angle(pa, atan2(pv.x, pv.y), 1.0 - exp(-dt * 13.0))
	else: pa = lerp_angle(pa, v[j + 2], 1.0 - exp(-dt * 8.0))
	dp = Vector2(v[j], v[j + 1])
	v[j + 2] = lerp_angle(v[j + 2], pa, pw)
	v[j + 6] = lerpf(v[j + 6], pv.length(), pw)
	var mine: bool = m.owner == c
	bw = move_toward(bw, 1.0 if mine else 0.0, dt * 6.0)
	if mine: bo = e
	v[0] += bo.x * bw
	v[2] += bo.y * bw
