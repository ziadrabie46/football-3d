extends Node
# ناديك: الحساب والعملات والبكجات والمدربين وأنواع اللعب
const D = preload("res://scripts/data.gd")
const Store = preload("res://scripts/store.gd")
const Modes = preload("res://scripts/modes.gd")
const YEL := Color("#ffd21f")
const GRY := Color("#b9c6c9")
const RATS := ["pac", "ctl", "pas", "sho", "def", "sta"]
const TIER := [["برونزي", "#a8683a", 60], ["فضي", "#9fb0b8", 150], ["دهبي", "#e2b022", 500], ["أسطورة", "#8f4be0", 1800]]
const PACKS := [["بكج البداية", 500, [70, 26, 3.5, .5], "لاعيبة تكمّل بيهم فريقك"], ["بكج المحترفين", 1500, [32, 50, 16, 2], "فضي أغلبه وفرصة دهبي"], ["بكج النجوم", 4000, [0, 48, 43, 9], "فضي أو أعلى، وأكبر فرصة لأسطورة"]]
const COACH := [["رمزي الحريف", "4-3-3", "att"], ["سامح الديب", "4-4-2", "def"], ["أيوب النمر", "4-2-3-1", "pos"], ["فتحي الصخرة", "5-3-2", "def"], ["مراد السريع", "4-3-3", "run"], ["جابر الدماغ", "3-5-2", "pos"], ["حلمي الجناح", "4-4-2", "run"], ["إدوارد ستون", "4-2-3-1", "att"], ["باولو فيرتي", "3-5-2", "def"], ["كارلوس مينا", "4-3-3", "pos"]]
const STYN := {"att": ["هجومي", "التسديد +3 والسرعة +1"], "def": ["دفاعي", "الدفاع +3 والتحمل +1"], "pos": ["استحواذ", "التمرير +3 والتحكم +1"], "run": ["ضغط وسرعة", "السرعة +3 والتحمل +1"]}
const STYB := {"att": {"sho": 3, "pac": 1}, "def": {"def": 3, "sta": 1, "gk": 1}, "pos": {"pas": 3, "ctl": 1}, "run": {"pac": 3, "sta": 1}}
const GOALS := [["كسّب ماتش", "win", 1, 350], ["سجّل 3 أهداف", "goal", 3, 300], ["العب ماتشين", "play", 2, 250], ["متدخلش فيك أهداف", "clean", 1, 400], ["افتح بكج", "pack", 1, 200], ["العب ماتش تنافسي", "rank", 1, 400], ["سجّل هدفين في ماتش واحد", "two", 1, 300], ["العب مع صاحبك أونلاين", "friend", 1, 500]]
const WEEK := [["أسبوع الهدافين", "سجّل 15 هدف", "goal", 15], ["أسبوع الانتصارات", "كسّب 7 ماتشات", "win", 7], ["أسبوع الحيطة", "اخرج بشباك نضيفة 4 مرات", "clean", 4], ["أسبوع التنافسي", "العب 5 ماتشات تنافسي", "rank", 5]]
const GIFT := [200, 300, 400, 500, 700, 900, 1500]
const RKN := [["هاوي", 0], ["ناشئ", 100], ["محترف", 250], ["نجم", 450], ["بطل", 700], ["أسطورة", 1000]]
const E := {"name": "الاسم من 3 لـ16 حرف أو رقم، من غير مسافات", "pass": "الباسورد 6 حروف على الأقل", "taken": "الاسم ده متاخد. جرّب اسم تاني.", "bad": "الاسم أو الباسورد غلط", "slow": "محاولات كتير. استنى شوية.", "full": "السيرفر مليان دلوقتي", "auth": "سجّل دخولك من جديد", "net": "مفيش نت، أو السيرفر مش راد", "code": "الكود غلط", "fullroom": "الدوري ده كمل 8"}
var M
var S: Dictionary
var srv := ""
var ds := "g"
var P = null # بيانات النادي
var rk := {"rp": 0, "w": 0, "d": 0, "l": 0}
var inn := false
var base: Array
var keep := {}
var cr0: Array = []
var lib := [] # كل اللاعيبة: [مفتاح، قوة، درجة]
var cur := {}
var dirty := -1.0
var msg := ""
var form := {"u": "", "p": "", "p2": "", "new": true}
var busy := false
var got := []
var top = null
var lg = null
var lgi := 0
var netw := ""
var tab := "all"
var card := -1
var lres: Label = null
func setup() -> void:
	S = M.S
	ds = "r" if FileAccess.file_exists("res://assets/clubs.json") else "g"
	srv = "https://football-3d-xi.vercel.app"
	if OS.has_feature("web"):
		var o := str(JavaScriptBridge.eval("location.hostname+'|'+location.origin"))
		srv = o.split("|")[1] if o.begins_with("127.") or o.begins_with("localhost") or "vercel.app" in o.split("|")[0] else ""
	if OS.get_environment("FB_SRV") != "": srv = OS.get_environment("FB_SRV")
	if not S.eco is Dictionary: S.eco = {}
	for c in D.CLUBS.size(): for i in D.CLUBS[c].squad.size(): lib.append(["%d/%d" % [c, i], Store.ovr(D.CLUBS[c].squad[i]), 0])
	lib.sort_custom(func(a, b): return a[1] < b[1])
	for i in lib.size():
		var k := float(i) / lib.size()
		lib[i][2] = 3 if k >= .94 else (2 if k >= .74 else (1 if k >= .38 else 0))
	if S.acc is Dictionary: P = S.eco.get(id_())
func online() -> bool: return srv != "" and S.acc is Dictionary and S.acc.get("tk", "") != ""
func id_() -> String: return str(S.acc.u).to_lower()
func tier(k: String) -> int:
	for x in lib: if x[0] == k: return x[2]
	return 0

# ---------- السيرفر
func api(d: Dictionary, cb: Callable) -> void:
	if srv == "":
		cb.call({"e": "net"})
		return
	var h := HTTPRequest.new()
	h.timeout = 15.0
	add_child(h)
	d.ds = ds
	if S.acc is Dictionary and not d.has("p"): d.tk = S.acc.get("tk", "")
	h.request_completed.connect(func(r, c, _h, b):
		h.queue_free()
		var j = JSON.parse_string(b.get_string_from_utf8()) if r == HTTPRequest.RESULT_SUCCESS and c == 200 else null
		cb.call(Store.whole(j) if j is Dictionary else {"e": "net"}))
	if h.request(srv + "/api/g", ["content-type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(d)) != OK:
		h.queue_free()
		cb.call({"e": "net"})
func touch(now := false) -> void: # حفظ على الجهاز فورًا، وعلى السيرفر بعد شوية
	if P == null: return
	if inn: P.lu = Store.lu.get(str(M.S.me))
	P.v = int(P.get("v", 0)) + 1
	S.eco[id_()] = P
	M.st.save()
	dirty = .3 if now else 18.0
func _process(dt: float) -> void:
	if dirty > 0:
		dirty -= dt
		if dirty <= 0 and online() and P: api({"a": "save", "prof": P, "sq": snap()}, func(r): if r.get("old"): take(r.me))
func _notification(w: int) -> void: # قبل ما اللعبة تتقفل نبعت اللي مستني
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and dirty > 0: dirty = .01
func take(m) -> void: # بيانات السيرفر: الأحدث يكسب
	if not m is Dictionary: return
	rk = {"rp": int(m.rp), "w": int(m.w), "d": int(m.d), "l": int(m.l)}
	S.acc.u = m.n
	if m.prof is Dictionary and (P == null or int(m.prof.v) > int(P.v)):
		P = m.prof
		S.eco[id_()] = P
		if inn: build()
	M.st.save()
func resume() -> void: # أول ما اللعبة تفتح
	if online(): api({"a": "get"}, func(r):
		if r.has("me"): take(r.me)
		elif r.get("e") == "auth": S.acc.tk = ""
		if M.scr == "home" and not M.G: M.go("home"))
func sign_(new: bool) -> void:
	if busy: return
	form.u = str(form.u).strip_edges()
	if form.u.length() < 3 or " " in form.u:
		say_(E.name)
		return
	if str(form.p).length() < 6:
		say_(E.pass)
		return
	if new and form.p != form.p2:
		say_("الباسورد مش زي بعضه في المرتين")
		return
	if srv == "":
		device(new)
		return
	busy = true
	say_("لحظة واحدة")
	api({"a": "reg" if new else "in", "u": form.u, "p": form.p}, func(r):
		busy = false
		if r.has("e"):
			say_(E.get(r.e, "حصلت مشكلة. جرّب تاني."))
			return
		S.acc = {"u": r.me.n, "tk": r.tk}
		enter_acc()
		take(r.me)
		M.go("home"))
func device(new: bool) -> void: # مفيش سيرفر في النسخة دي: حساب على الجهاز
	var k := str(form.u).to_lower()
	var L: Dictionary = S.get("loc", {})
	if new and L.has(k):
		say_(E.taken)
		return
	if not new and (not L.has(k) or L[k].h != (str(form.p) + L[k].s).sha256_text()):
		say_(E.bad)
		return
	if new:
		var s := str(randi()) + str(randi())
		L[k] = {"n": form.u, "s": s, "h": (str(form.p) + s).sha256_text()}
		S.loc = L
	S.acc = {"u": L[k].n, "tk": ""}
	enter_acc()
	M.go("home")
func enter_acc() -> void:
	form.p = ""
	form.p2 = ""
	msg = ""
	P = S.eco.get(id_())
	M.st.save()
func logout() -> void:
	if online() and P: api({"a": "save", "prof": P, "sq": snap()}, func(_r): pass)
	leave()
	S.acc = null
	P = null
	M.st.save()
	M.go("home")
func say_(s: String) -> void:
	msg = s
	M.go("acc")

# ---------- النادي
func new_club(c: int) -> void:
	P = {"v": 0, "c": c, "co": 2000, "cards": [], "kids": {}, "lu": null, "ch": [], "ca": -1, "dy": {"d": 0, "s": 0}, "o": {"d": 0, "n": {}, "c": []}, "w": {"k": 0, "n": {}, "c": 0}, "fr": [1, 0, 0], "cup": null, "lg": null, "st": [0, 0, 0], "qe": 0}
	var sq: Array = D.CLUBS[c].squad
	for q in [["GK", 2, 0], ["DF", 6, 1], ["MF", 5, 2], ["FW", 4, 1]]: # 4 من النادي والباقي ناشئين
		var l := range(sq.size()).filter(func(i): return sq[i].pos == q[0])
		l.sort_custom(func(a, b): return Store.ovr(sq[a]) < Store.ovr(sq[b]))
		for i in l.slice(0, q[2]): P.cards.append(["%d/%d" % [c, i], 0])
		for i in q[1] - mini(q[2], l.size()): P.cards.append([kid(q[0]), 0])
	S.eco[id_()] = P
	if inn: leave()
	enter()
	touch(true)
func kid(pos: String) -> String:
	var k := "y/%d" % (randi() % 1000000)
	var b := randi_range(62, 70)
	var p := {"n": "%s %s" % [Modes.KF.pick_random(), Modes.KL.pick_random()], "num": randi_range(30, 60), "pos": pos, "foot": "R", "look": {"sk": randi() % 5, "hs": randi() % 5, "hc": randi() % 3, "bd": 0, "h": 1.0}, "gk": b if pos == "GK" else 20, "id": 5000 + randi() % 900, "kid": 1}
	for q in RATS: p[q] = b + randi_range(-4, 4)
	P.kids[k] = p
	return k
func raw(k: String): # اللاعب الأصلي
	if k.begins_with("y/"): return P.kids.get(k)
	var a := k.split("/")
	var L: Array = base if inn else D.CLUBS
	var c := int(a[0])
	return L[c].squad[int(a[1])] if c < L.size() and int(a[1]) < L[c].squad.size() else null
func coaches() -> Array: return D.CLUBS[0].get("coaches", base[0].get("coaches", COACH) if inn else COACH)
func cprice(i: int) -> int: return 1800 + (i * 7 % 5) * 900
func made(i: int) -> Dictionary: # اللاعب بعد التطوير والمدرب
	var p: Dictionary = raw(P.cards[i][0]).duplicate()
	var up := int(P.cards[i][1])
	var co = coaches()[int(P.ca)] if int(P.ca) >= 0 else null
	for r in RATS + ["gk"]:
		if r == "gk" and p.pos != "GK": continue
		var b: int = STYB[co[2]].get(r, 0) if co else 0
		p[r] = clampi(int(p[r]) + up + b, 10, 99)
	p.key = "c%d" % i
	return p
func enter() -> void:
	if inn or P == null: return
	M.modes.leave()
	M.star.leave()
	inn = true
	base = D.CLUBS
	cr0 = M.crests.duplicate()
	keep = {"me": M.S.me, "op": M.S.op, "lu": Store.lu}
	build()
func build() -> void:
	var c := int(P.c) % base.size()
	P.cards = P.cards.filter(func(x): return raw(str(x[0])) != null)
	var L := base.duplicate()
	var q: Dictionary = base[c].duplicate()
	for k in ["xi", "be", "doc", "src", "vs", "form"]: q.erase(k)
	var used := []
	q.squad = []
	for i in P.cards.size():
		var p := made(i)
		while used.has(int(p.get("num", 0))) or int(p.get("num", 0)) < 1: p.num = int(p.get("num", 0)) % 99 + 1
		used.append(int(p.num))
		q.squad.append(p)
	L[c] = q
	D.CLUBS = L
	M.S.me = c
	var l := {}
	if P.lu is Dictionary and P.lu.xi.size() == 11 and P.lu.xi.all(func(i): return int(i) < q.squad.size()): l[str(c)] = P.lu
	Store.lu = l
	if l.is_empty(): best()
	q.str = Store.rating(c)
func best() -> void: # أحسن تشكيلة، وبخطة المدرب لو موجود
	var c: int = M.S.me
	var f: String = coaches()[int(P.ca)][1] if int(P.ca) >= 0 else (Store.lu[str(c)].f if Store.lu.has(str(c)) else "4-3-3")
	if not D.FORMS.has(f): f = "4-3-3"
	var x := Store.pick_xi(c, f)
	var r := range(D.CLUBS[c].squad.size()).filter(func(i): return not x.has(i))
	r.sort_custom(func(a, b): return Store.ovr(D.CLUBS[c].squad[a]) > Store.ovr(D.CLUBS[c].squad[b]))
	var be := []
	for i in r: if D.CLUBS[c].squad[i].pos == "GK" and be.is_empty(): be.append(i)
	for i in r: if be.size() < 9 and not be.has(i): be.append(i)
	Store.lu[str(c)] = {"f": f, "xi": x, "be": be, "n": D.CLUBS[c].squad.size()}
	P.lu = Store.lu[str(c)]
func leave() -> void:
	if not inn: return
	if P: P.lu = Store.lu.get(str(M.S.me))
	inn = false
	D.CLUBS = base
	M.crests = cr0
	Store.lu = keep.lu
	M.S.me = keep.me
	M.S.op = keep.op
func power() -> int: return Store.rating(M.S.me) if inn else 0
func snap() -> Dictionary: # نسخة من فريقي تتبعت للخصم
	enter()
	var c: int = M.S.me
	var k: Dictionary = D.CLUBS[c]
	var l := Store.line(c)
	var cut := func(i):
		var p: Dictionary = k.squad[i].duplicate()
		for z in ["key", "inj", "kid"]: p.erase(z)
		return p
	return {"n": k.n, "s": k.s, "c": c, "h": k.h, "a": k.a, "g": k.g, "f": l.f, "o": power(), "xi": l.xi.map(cut), "be": l.be.slice(0, 7).map(cut)}
static func okp(p) -> bool: return p is Dictionary and p.has_all(["n", "num", "pos", "look", "gk", "id"] + RATS) and p.look is Dictionary and p.look.has_all(["sk", "hs", "hc", "bd", "h"])
func foe(sq) -> int: # نركّب فريق الخصم مكان نادي تاني مؤقتًا
	sq = Store.whole(sq)
	if not sq is Dictionary or not sq.get("xi") is Array or sq.xi.size() != 11 or not sq.xi.all(okp) or not D.FORMS.has(sq.get("f", "")): return (int(M.S.me) + 1) % base.size()
	wipe_()
	var own := int(sq.get("c", 0)) % base.size()
	var o := own if own != M.S.me else (own + 1) % base.size()
	M.crests[o] = cr0[own]
	var q := {"n": sq.n, "s": sq.s, "h": sq.h, "a": sq.a, "g": sq.g, "id": o, "form": sq.f, "squad": sq.xi + sq.get("be", []).filter(okp), "xi": range(11)}
	for p in q.squad:
		p.look.sk = clampi(int(p.look.sk), 0, 5); p.look.hs = clampi(int(p.look.hs), 0, 6); p.look.hc = clampi(int(p.look.hc), 0, 5); p.look.h = clampf(p.look.h, .9, 1.1)
		if not p.has("foot"): p.foot = "R"
	q.be = range(11, q.squad.size())
	D.CLUBS[o] = q
	Store.lu.erase(str(o))
	q.str = Store.rating(o)
	return o
func even(c: int, want: int) -> int: # نادي الكمبيوتر بقوة قريبة من قوتك
	var d := Store.rating(c) - clampi(want, 55, 99)
	if d <= 0: return c
	var q: Dictionary = base[c].duplicate()
	q.squad = q.squad.map(func(p):
		var z: Dictionary = p.duplicate()
		for r in RATS + ["gk"]: if r != "gk" or z.pos == "GK": z[r] = maxi(30, int(z[r]) - d)
		return z)
	D.CLUBS[c] = q
	q.str = Store.rating(c)
	return c
func wipe_() -> void: # نرجّع الأندية اللي اتغيّرت للماتش اللي فات
	for i in base.size(): if i != M.S.me: D.CLUBS[i] = base[i]
	M.crests = cr0.duplicate()
func bot(i: int) -> int: # نادي من اللعبة بيلعب بيه الكمبيوتر
	var n := base.size()
	var c := (i % n + n) % n
	return c if c != M.S.me else (c + 1) % n
func botm(i: int, w: int) -> int:
	wipe_()
	return even(bot(i), power() + w)

# ---------- اليوم والأسبوع والعملات
static func day() -> int: return int((Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60) / 86400)
static func week() -> int: return int((day() + 3) / 7)
func days() -> void:
	if int(P.o.d) != day(): P.o = {"d": day(), "n": {}, "c": []}
	if int(P.w.k) != week(): P.w = {"k": week(), "n": {}, "c": 0}
func goals3() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = day() * 77
	var l: Array = range(8) if online() else [0, 1, 2, 3, 4, 6]
	var o := []
	for i in 3: o.append(l.pop_at(r.randi() % l.size()))
	return o
func add(k: String, n := 1) -> void:
	days()
	P.o.n[k] = int(P.o.n.get(k, 0)) + n
	P.w.n[k] = int(P.w.n.get(k, 0)) + n
func x2() -> bool: return (day() + 4) % 7 in [5, 6] # السبت والحد: عملات دوبل
func news() -> int: # هدايا مستنية
	if P == null: return 0
	days()
	var n := 0 if int(P.dy.d) == day() else 1
	for i in goals3(): if int(P.o.n.get(GOALS[i][1], 0)) >= GOALS[i][2] and not P.o.c.has(i): n += 1
	var w: Array = WEEK[week() % 4]
	if int(P.w.n.get(w[2], 0)) >= w[3] and not int(P.w.c): n += 1
	return n
func give(tiers: Array) -> Array: # سحب كارت حسب النسب
	var u := randf() * 100.0
	var t := 0
	for i in 4:
		if u < tiers[i]:
			t = i
			break
		u -= tiers[i]
		t = i
	var l := lib.filter(func(x): return x[2] == t)
	return l.pick_random()
func open_pack(i: int) -> void:
	if int(P.fr[i]) > 0: P.fr[i] = int(P.fr[i]) - 1
	elif int(P.co) >= PACKS[i][1]: P.co = int(P.co) - PACKS[i][1]
	else: return
	got = []
	for j in 3:
		var x := give(PACKS[i][2])
		var at := -1
		for z in P.cards.size(): if P.cards[z][0] == x[0]: at = z
		if at < 0:
			P.cards.append([x[0], 0])
			got.append([x, "جديد"])
		elif int(P.cards[at][1]) < 5:
			P.cards[at][1] = int(P.cards[at][1]) + 1
			got.append([x, "مكرر: قوته زادت لـ+%d" % P.cards[at][1]])
		else:
			P.co = int(P.co) + TIER[x[2]][2]
			got.append([x, "مكرر: خدت %d عملة" % TIER[x[2]][2]])
	got.sort_custom(func(a, b): return a[0][1] > b[0][1])
	add("pack")
	build()
	touch()
	M.snd.react("goal" if got[0][0][2] >= 2 else "clap", .9, .1)
	M.go("open")

# ---------- بداية ونهاية الماتشات
func play(c: Dictionary) -> void:
	cur = c
	netw = ""
	lres = null
	M.S.op = c.op
	M.kind = "eco"
	M.start()
func ai(d: int) -> void: # ضد الكمبيوتر: خصم قريب من قوتك
	if M.S.set.tut == 0:
		M.go("first")
		return
	wipe_()
	play({"m": "ai", "diff": d, "op": even(bot(randi()), power() + [-5, -1, 3, 7][d]), "t": "ضد الكمبيوتر، %s" % D.DIFF[d].n})
func diff() -> int: return clampi(int(rk.rp) / 150, 0, 3)
func net_start(d: Dictionary) -> void:
	enter()
	var o := foe(d.op.sq)
	cur = {"m": "net", "op": o, "t": "تنافسي: إنت ضد %s" % d.op.n if d.rank else ("جماعي: إنت ضد %s" % d.op.n if int(d.type) == 2 else "إنت ضد %s" % d.op.n), "foe": d.op.n, "rank": d.rank, "wet": int(d.seed) % 6 == 0}
	M.S.op = o
	netw = ""
	lres = null
	M.kind = "net"
	M.start()
func finish(a: int, b: int, w: int) -> String:
	var o := ""
	var c := 0
	add("play")
	add("goal", a)
	if a >= 2: add("two")
	if w > 0: add("win")
	if b == 0 and w >= 0: add("clean")
	P.st[0 if w > 0 else (1 if w == 0 else 2)] = int(P.st[0 if w > 0 else (1 if w == 0 else 2)]) + 1
	match cur.m:
		"ai": c = [250, 400, 600, 850][cur.diff]
		"rank":
			c = 500
			add("rank")
			api({"a": "rank", "r": w}, ranked)
		"net":
			c = 700 if cur.rank else 500
			add("rank" if cur.rank else "friend")
			o = netw
			M.net.tell(M.net.ws, {"a": "end", "sc": [a, b]})
		"day":
			c = 400
			if w > 0 and int(P.qe) != day():
				P.qe = day()
				P.fr[0] = int(P.fr[0]) + 1
				o = "كسبت قمة اليوم: بكج هدية!"
		"cup": o = cup_end(a, b, w); c = 350
		"lg": o = lg_end(a, b); c = 400
	c = roundi(c * (1.0 if w > 0 else (.5 if w == 0 else .3))) + mini(a, 5) * 40
	if x2(): c *= 2
	P.co = int(P.co) + c
	touch()
	return (o + "\n" if o != "" else "") + "+%d عملة%s" % [c, " (دوبل آخر الأسبوع)" if x2() else ""]
func ranked(r: Dictionary) -> void:
	if not r.has("me"): return
	take(r.me)
	note_("نقط التنافسي: %s%d، وبقيت %d" % ["+" if r.g > 0 else "", r.g, rk.rp])
func note_(s: String) -> void:
	if is_instance_valid(lres): lres.text += "\n" + s
func net_res(r: Dictionary) -> void:
	if cur.get("rank"):
		var g := int(r.g)
		rk.rp = maxi(0, int(rk.rp) + g)
		note_("نقط التنافسي: %s%d، وبقيت %d" % ["+" if g > 0 else "", g, rk.rp])
	elif M.net.type == 2: note_("مستنيين ماتش زميلك يخلص")
func net_team(s: Array) -> void:
	var a := int(s[0])
	var b := int(s[1])
	note_("مجموع الفريقين: فريقك %d، وهم %d. %s" % [a, b, "فريقك كسب!" if a > b else ("فريقك خسر" if a < b else "تعادل")])
func cup_end(a: int, b: int, w: int) -> String:
	var r := int(P.cup.r)
	if w < 0:
		P.cup = null
		return "خرجت من البطولة"
	P.cup.r = r + 1
	if r == 2:
		P.cup = null
		P.co = int(P.co) + 2500
		P.fr[1] = int(P.fr[1]) + 1
		M.G.trophy = "cupw"
		return "بطل البطولة! +2500 عملة وبكج المحترفين"
	P.co = int(P.co) + [500, 1000][r]
	return "اتأهلت لـ%s! +%d عملة" % [["نصف النهائي", "النهائي"][r], [500, 1000][r]]
func lg_end(a: int, b: int) -> String:
	if lg.get("loc"):
		lg.slots[0].res[str(cur.vs)] = [a, b]
		P.lg = lg
	else:
		lg.slots[lgi].res[str(cur.vs)] = [a, b]
		api({"a": "lgr", "id": lg.id, "vs": cur.vs, "gf": a, "ga": b}, func(r): if r.has("l"): lg = r.l)
	return "الدوري: لعبت %d من 7" % lg.slots[lgi].res.size()

# ---------- الشاشات
func head(v: VBoxContainer) -> void:
	var f := func(t: String, s: String, c: Color) -> VBoxContainer:
		var b := VBoxContainer.new()
		b.add_theme_constant_override("separation", -4)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_child(M.text(t, 18, GRY))
		b.add_child(M.text(s, 30, c, true))
		return b
	v.add_child(M.row([M.crest(M.S.me, 58), f.call(str(S.acc.u), D.CLUBS[M.S.me].s, Color.WHITE), f.call("قوة فريقك", str(power()), YEL), f.call("عملاتك", str(int(P.co)), YEL)]))
func big(t: String, s: String, f: Callable, main := false) -> Button: # زرار بسطر شرح
	var b: Button = M.btn("", f, main)
	b.custom_minimum_size.y = 88
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(M.text(t, 27, M.DARK if main else Color.WHITE, true))
	var l: Label = M.para(s, 18, Color("#3a3210") if main else GRY)
	v.add_child(l)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_right = -10
	return b
func back(v: VBoxContainer, to := "home") -> void: v.add_child(M.btn("رجوع", M.go.bind(to), false, 24))
func scr_acc() -> void:
	var v: VBoxContainer = M.panel(.56, "كورة 3D")
	v.add_child(M.tabs([[true, "حساب جديد"], [false, "عندي حساب"]], form.new, func(x):
		form.new = x
		msg = ""
		M.go("acc")))
	if msg != "": v.add_child(M.para(msg, 23, YEL))
	var fl := func(t: String, k: String, sec: bool) -> void:
		var l: Label = M.text(t, 22, GRY, true)
		l.custom_minimum_size.x = 170
		var e: LineEdit = M.field(form[k], func(x): form[k] = x, 64 if sec else 16)
		e.secret = sec
		e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD if sec else LineEdit.KEYBOARD_TYPE_DEFAULT
		v.add_child(M.row([l, e]))
	fl.call("اسم المستخدم", "u", false)
	fl.call("الباسورد", "p", true)
	if form.new: fl.call("الباسورد تاني", "p2", true)
	v.add_child(M.btn("اعمل الحساب" if form.new else "ادخل", func(): sign_(form.new), true, 32))
	v.add_child(M.para("اكتب باسورد مش مستخدمه في حتة تانية. مفيش إيميل، فلو نسيته مش هينفع يرجع." if form.new else "ادخل بنفس الاسم والباسورد من أي جهاز وهتلاقي فريقك.", 19))
	if srv == "": v.add_child(M.para("النسخة دي من غير سيرفر: حسابك هيتحفظ على الجهاز ده بس، والأونلاين مش شغال فيها.", 19, YEL))
func scr_newc() -> void:
	var v: VBoxContainer = M.panel(.8, "اختار ناديك")
	v.add_child(M.para("هتبدأ بطقم النادي و4 من لاعيبته ومعاهم ناشئين، وتجمع النجوم بالعملات والبكجات.", 22))
	var g := GridContainer.new()
	g.columns = 4
	for i in D.CLUBS.size():
		var b: Button = M.btn("", func():
			new_club(i)
			M.go("power"))
		b.custom_minimum_size.y = 110
		var x := VBoxContainer.new()
		x.alignment = BoxContainer.ALIGNMENT_CENTER
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		x.add_child(M.crest(i, 58))
		x.add_child(M.text(D.CLUBS[i].n, 19, Color.WHITE, true))
		b.add_child(x)
		x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		g.add_child(b)
	v.add_child(g)
func scr_power() -> void:
	var v: VBoxContainer = M.panel(.46, "فريقك جاهز", 1)
	v.add_child(M.text("قوتك دلوقتي", 24, GRY))
	v.add_child(M.text(str(power()), 110, YEL, true))
	v.add_child(M.para("الرقم ده متوسط قوة الـ11 الأساسيين. كل لاعب أحسن تجيبه أو مدرب تتعاقد معاه بيرفعه.", 22))
	v.add_child(M.para("معاك 2000 عملة وبكج هدية.", 24, Color.WHITE))
	v.add_child(M.btn("افتح البكج الهدية", func(): open_pack(0), true, 32))
func scr_home() -> void:
	if not S.acc is Dictionary:
		M.go("acc")
		return
	if P == null:
		M.go("newc")
		return
	enter()
	var lh := hash(str(Store.lu.get(str(M.S.me))))
	if has_meta("lh") and get_meta("lh") != lh: touch()
	set_meta("lh", lh)
	var v: VBoxContainer = M.panel(.47, "", 1)
	head(v)
	v.add_child(big("العب", "دوري، بطولة، تنافسي، مع صاحبك، أو ضد الكمبيوتر", M.go.bind("modes"), true))
	v.add_child(M.row([big("فريقي", "التشكيلة والتبديل", func(): M.open_line(M.S.me)), big("لاعيبتي", "%d لاعب" % P.cards.size(), M.go.bind("cards"))]))
	var fr := int(P.fr[0]) + int(P.fr[1]) + int(P.fr[2])
	v.add_child(M.row([big("البكجات", "معاك %d هدية" % fr if fr else "هات لاعيبة جديدة", M.go.bind("packs")), big("المدربين", coaches()[int(P.ca)][0] if int(P.ca) >= 0 else "اتعاقد مع مدرب", M.go.bind("coach"))]))
	var n := news()
	v.add_child(M.row([big("الفعاليات", "%d هدية مستنياك" % n if n else "مهام وهدايا", M.go.bind("event"), n > 0), big("الترتيب", "رتبتك: %s" % rname(), M.go.bind("top"))]))
	v.add_child(M.row([M.btn("أوضاع تانية", M.go.bind("more"), false, 23), M.btn("الإعدادات", M.go.bind("settings"), false, 23)]))
func rname() -> String:
	var s: String = RKN[0][0]
	for r in RKN: if int(rk.rp) >= r[1]: s = r[0]
	return s
func scr_modes() -> void:
	enter()
	var v: VBoxContainer = M.panel(.86, "هتلعب إيه؟")
	var on := online()
	var lk := func(f: Callable) -> Callable: return f if on else func(): M.go("needacc")
	v.add_child(M.row([big("تنافسي أونلاين", "ضد لاعب حقيقي، وكل فوز يرفع رتبتك", lk.call(func(): rank_q()), true), big("1 ضد 1 مع صاحبك", "اعمل أوضة وابعتله الكود", lk.call(M.go.bind("friend")))]))
	v.add_child(M.row([big("جماعي 2 ضد 2", "كل واحد يلعب ماتش، ومجموع الأهداف يحسم", lk.call(M.go.bind("group"))), big("دوري أونلاين", "8 فرق، 7 ماتشات، وجوايز للأوائل", M.go.bind("olg"))]))
	v.add_child(M.row([big("بطولة أونلاين", "3 ماتشات خروج مغلوب لحد الكاس", M.go.bind("ocup")), big("قمة اليوم", "كسّبها تاخد بكج هدية" if int(P.qe) != day() else "كسبتها النهارده، ارجع بكرة", day_match)]))
	v.add_child(M.text("ضد الكمبيوتر", 24, GRY, true))
	v.add_child(M.row(range(4).map(func(i): return big(D.DIFF[i].n, "%d عملة للفوز" % [250, 400, 600, 850][i], ai.bind(i)))))
	back(v)
func scr_needacc() -> void:
	var v: VBoxContainer = M.panel(.5, "محتاج حساب أونلاين")
	v.add_child(M.para("النسخة دي شغالة من غير سيرفر. افتح اللعبة من موقعها أو من تطبيق الآيفون وسجّل هناك." if srv == "" else "سجّل خروج وادخل تاني والنت شغال.", 24))
	back(v, "modes")
func day_match() -> void:
	var l := range(base.size()).filter(func(i): return i != M.S.me)
	wipe_()
	play({"m": "day", "diff": 1, "op": even(l[day() % l.size()], power() + 4), "t": "قمة اليوم"})
func rank_q() -> void:
	M.net.stop()
	M.net.room = {"rank": true}
	M.net.wt = 0.0
	M.net.ask({"a": "q"})
	M.go("room")
func rank_ai() -> void:
	M.net.stop()
	api({"a": "rivals", "n": 5}, func(r):
		var l: Array = r.get("l", [])
		var d := diff()
		if l.is_empty():
			play({"m": "rank", "diff": d, "op": botm(randi(), 2), "t": "تنافسي"})
			return
		var x: Dictionary = l.pick_random()
		play({"m": "rank", "diff": d, "op": foe(x.sq), "t": "تنافسي: فريق %s" % x.n}))
func join_row(v: VBoxContainer, f: Callable) -> void:
	var c := {"c": ""}
	var e: LineEdit = M.field("", func(x): c.c = x, 5)
	e.placeholder_text = "اكتب الكود"
	v.add_child(M.row([e, M.btn("ادخل", func(): if str(c.c).strip_edges().length() == 5: f.call(str(c.c).strip_edges().to_upper()))]))
func scr_friend() -> void:
	var v: VBoxContainer = M.panel(.56, "1 ضد 1 مع صاحبك")
	if M.net.info != "": v.add_child(M.para(M.net.info, 23, YEL))
	v.add_child(big("اعمل أوضة", "هيطلعلك كود من 5 حروف تبعته لصاحبك", func(): mk_room(1), true))
	v.add_child(M.text("أو معاك كود؟", 22, GRY))
	join_row(v, func(c): jn_room(c))
	v.add_child(M.para("كل واحد بيلعب بفريقه اللي جمعه. ودي، من غير تأثير على رتبتك.", 20))
	back(v, "modes")
func scr_group() -> void:
	var v: VBoxContainer = M.panel(.56, "جماعي 2 ضد 2")
	if M.net.info != "": v.add_child(M.para(M.net.info, 23, YEL))
	v.add_child(M.para("4 لاعيبة في أوضة واحدة. أول اتنين فريق، وتاني اتنين فريق. بيتلعب ماتشين في نفس الوقت، والفريق اللي مجموع أهدافه أكتر يكسب.", 21))
	v.add_child(big("اعمل أوضة", "ابعت الكود لـ3 صحابك", func(): mk_room(2), true))
	join_row(v, func(c): jn_room(c))
	back(v, "modes")
func mk_room(t: int) -> void:
	M.net.stop()
	M.net.room = {"type": t}
	M.net.ask({"a": "mk", "type": t})
	M.go("room")
func jn_room(c: String) -> void:
	M.net.stop()
	M.net.room = {"code": c}
	M.net.ask({"a": "jn", "code": c})
	M.go("room")
func scr_room() -> void:
	var R: Dictionary = M.net.room
	var v: VBoxContainer = M.panel(.56, "تنافسي" if R.get("rank") else "الأوضة")
	if M.net.info != "":
		v.add_child(M.para(M.net.info, 26, YEL))
		back(v, "modes")
		return
	if R.get("rank"):
		v.add_child(M.para("بندوّرلك على لاعب حقيقي. لو مفيش حد فاتح دلوقتي، العب ضد فريق لاعب تاني والكمبيوتر هو اللي بيحركه، وبنقط أقل.", 23))
		v.add_child(M.btn("العب ضد فريق لاعب تاني", rank_ai, true, 28))
	elif R.has("l"):
		v.add_child(M.text("كود الأوضة", 22, GRY))
		v.add_child(M.text(str(R.code), 72, YEL, true))
		var T := int(R.type) == 2
		for i in (4 if T else 2):
			v.add_child(M.text(("%s: " % ("الفريق الأول" if i < 2 else "الفريق التاني") if T else "") + (str(R.l[i]) if i < R.l.size() else "مستنيين لاعب"), 25, Color.WHITE if i < R.l.size() else GRY, i < R.l.size()))
		v.add_child(M.para("ابعت الكود لصحابك. الماتش بيبدأ لوحده أول ما الأوضة تكمل.", 21))
	else: v.add_child(M.para("بنتصل بالسيرفر", 26))
	v.add_child(M.btn("الغي", func():
		M.net.stop()
		M.go("modes")))
func scr_ocup() -> void:
	enter()
	var v: VBoxContainer = M.panel(.56, "بطولة أونلاين")
	if P.cup == null:
		v.add_child(M.para("3 ماتشات خروج مغلوب ضد فرق لاعيبة تانية، والكمبيوتر بيحركها. لو مفيش لاعيبة كفاية بنكمّل بأندية اللعبة.", 22))
		v.add_child(M.para("الجوايز: 500 ثم 1000 ثم 2500 عملة وبكج المحترفين.", 22, Color.WHITE))
		v.add_child(M.btn("اشترك بـ300 عملة", func():
			if int(P.co) < 300: return
			P.co = int(P.co) - 300
			api({"a": "rivals", "n": 3}, func(r):
				var l: Array = r.get("l", []).filter(func(x): return x.sq is Dictionary)
				while l.size() < 3: l.append({"bot": randi() % base.size()})
				l.sort_custom(func(a, b): return int(a.sq.o if a.has("sq") else 0) < int(b.sq.o if b.has("sq") else 0))
				P.cup = {"r": 0, "l": l}
				touch()
				M.go("ocup")), int(P.co) >= 300, 28))
	else:
		var r := int(P.cup.r)
		for i in 3:
			var x: Dictionary = P.cup.l[i]
			v.add_child(M.text("%s: %s%s" % [Store.RN[i], x.n + "، " + x.sq.n if x.has("sq") else D.CLUBS[bot(int(x.bot))].n, "  (كسبت)" if i < r else ""], 25, YEL if i == r else (GRY if i < r else Color.WHITE), i == r))
		v.add_child(M.btn("العب " + Store.RN[r], func():
			var x: Dictionary = P.cup.l[r]
			play({"m": "cup", "diff": clampi(diff() + r - 1, 0, 3), "ko": true, "op": foe(x.sq) if x.has("sq") else botm(int(x.bot), r * 2 - 1), "t": "بطولة أونلاين، " + Store.RN[r]}), true, 30))
	back(v, "modes")
func lg_load(d: Dictionary) -> void:
	busy = true
	api(d, func(r):
		busy = false
		msg = E.get(r.e, "حصلت مشكلة") if r.has("e") else ""
		if r.has("l"):
			lg = r.l
			lgi = int(r.i)
			P.lg = {"id": lg.id}
			touch()
		elif r.get("e") == "code" and d.a == "lgg": P.lg = null
		if M.scr == "olg": M.go("olg"))
func lg_local() -> void:
	lg = {"loc": 1, "id": "", "end": 0, "seed": randi() % 999999, "slots": [{"n": S.acc.u, "res": {}}]}
	for i in range(1, 8): lg.slots.append({"bot": i})
	lgi = 0
	P.lg = lg
	touch()
	M.go("olg")
func lg_op(i: int) -> int: return bot(int(lg.seed) + i * 3)
func lg_table() -> Array:
	var pl: int = lg.slots[lgi].res.size()
	var T := []
	for i in 8:
		var s: Dictionary = lg.slots[i]
		var t := {"i": i, "n": s.n if s.has("n") else D.CLUBS[lg_op(i)].n, "p": 0, "t": 0, "g": 0}
		var L: Array = []
		if s.has("n"): L = s.res.values()
		else:
			var r := RandomNumberGenerator.new()
			r.seed = int(lg.seed) * 31 + i
			for j in pl: L.append([r.randi() % 4, r.randi() % 3])
		for q in L:
			t.p += 1
			t.g += int(q[0]) - int(q[1])
			t.t += 3 if q[0] > q[1] else (1 if q[0] == q[1] else 0)
		T.append(t)
	T.sort_custom(func(a, b): return a.t > b.t if a.t != b.t else (a.g > b.g if a.g != b.g else a.i < b.i))
	return T
func scr_olg() -> void:
	enter()
	var v: VBoxContainer = M.panel(.76, "دوري أونلاين")
	if P.lg is Dictionary and lg == null:
		if P.lg.get("loc"): lg = P.lg
		elif not busy: lg_load({"a": "lgg", "id": P.lg.id})
	if msg != "": v.add_child(M.para(msg, 22, YEL))
	if lg == null:
		if busy: v.add_child(M.para("بنحمّل الدوري", 24))
		else:
			v.add_child(M.para("8 أماكن، وكل واحد يلعب 7 ماتشات ضد فرق الباقيين والكمبيوتر بيحركها. الأماكن الفاضية بتتملي بأندية اللعبة.", 22))
			v.add_child(M.para("الجوايز: الأول 4000 عملة وبكج النجوم، التاني 2000، التالت 1000.", 22, Color.WHITE))
			if online():
				v.add_child(big("ادخل دوري مفتوح", "مع أي لاعيبة تانية", func(): lg_load({"a": "lgj"}), true))
				v.add_child(M.btn("اعمل دوري لصحابي بكود", func(): lg_load({"a": "lgj", "mk": 1}), false, 25))
				join_row(v, func(c): lg_load({"a": "lgj", "code": c}))
			else: v.add_child(M.btn("ابدأ الدوري", lg_local, true, 30))
		back(v, "modes")
		return
	if lg.get("priv"): v.add_child(M.text("كود الدوري: %s" % lg.id, 28, YEL, true))
	var mine: Dictionary = lg.slots[lgi].res
	var T := lg_table()
	for k in 8:
		var t: Dictionary = T[k]
		v.add_child(M.row(["%d" % (k + 1), t.n, "لعب %d" % t.p, "فرق %d" % t.g, "%d نقطة" % t.t].map(func(x):
			var l: Label = M.text(x, 21, YEL if t.i == lgi else Color.WHITE, t.i == lgi)
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			return l)))
	if mine.size() >= 7:
		var pl := 0
		for k in 8: if T[k].i == lgi: pl = k
		v.add_child(M.btn("خد جايزتك وابدأ موسم جديد", func():
			P.co = int(P.co) + [4000, 2000, 1000, 400, 400, 400, 400, 400][pl]
			if pl == 0: P.fr[2] = int(P.fr[2]) + 1
			lg = null
			P.lg = null
			touch()
			M.go("olg"), true, 28))
	else:
		for i in 8:
			if i == lgi or mine.has(str(i)): continue
			var s: Dictionary = lg.slots[i]
			v.add_child(M.btn("العب ضد %s" % (s.n if s.has("n") else D.CLUBS[lg_op(i)].n), func(): play({"m": "lg", "vs": i, "diff": clampi(diff(), 0, 3), "op": foe(s.sq) if s.get("sq") is Dictionary else botm(int(lg.seed) + i * 3, i % 4 - 2), "t": "دوري أونلاين"}), mine.size() == 0 and i == (1 if lgi == 0 else 0), 24))
	back(v, "modes")
func pcard(k: String, o: int, s: String, z := 1.0) -> PanelContainer: # كارت لاعب
	var p = raw(k)
	var t := tier(k)
	var b := PanelContainer.new()
	var x := StyleBoxFlat.new()
	x.bg_color = Color(TIER[t][1]).darkened(.35)
	x.border_color = Color(TIER[t][1]).lightened(.25)
	x.set_border_width_all(3)
	x.set_corner_radius_all(14)
	x.set_content_margin_all(10)
	b.add_theme_stylebox_override("panel", x)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(M.text(str(o), int(52 * z), Color.WHITE, true))
	v.add_child(M.text("%s، %s" % [D.POSN[p.pos], TIER[t][0]], 18, Color("#e8eef0")))
	if not k.begins_with("y/"):
		var c: TextureRect = M.crest(0, int(52 * z))
		c.texture = cr0[int(k.split("/")[0])]
		v.add_child(c)
	v.add_child(M.para(p.n, 22, Color.WHITE))
	v.add_child(M.para(s, 17, YEL))
	b.add_child(v)
	return b
func scr_packs() -> void:
	enter()
	var v: VBoxContainer = M.panel(.86, "")
	head(v)
	var r: HBoxContainer = M.row([])
	for i in 3:
		var q: Array = PACKS[i]
		var b := VBoxContainer.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_constant_override("separation", 8)
		b.add_child(M.text(q[0], 30, Color(TIER[i + 1][1]).lightened(.2), true))
		b.add_child(M.para(q[3], 19))
		b.add_child(M.text("3 لاعيبة", 21, Color.WHITE))
		for t in 4: if q[2][t] > 0: b.add_child(M.text("%s  %s%%" % [TIER[t][0], str(q[2][t])], 20, Color(TIER[t][1]).lightened(.3)))
		var fr := int(P.fr[i])
		var can: bool = fr > 0 or int(P.co) >= q[1]
		var o: Button = M.btn("افتح هدية (%d)" % fr if fr else "%d عملة" % q[1], open_pack.bind(i), can, 25)
		o.disabled = not can
		b.add_child(o)
		r.add_child(b)
	v.add_child(r)
	v.add_child(M.para("النسب دي لكل لاعب في البكج. العملات بتيجي من اللعب بس، ومفيش شراء بفلوس. اللاعب المكرر بيزوّد قوة اللي عندك لحد +5.", 19))
	back(v)
func scr_open() -> void:
	var v: VBoxContainer = M.panel(.74, "فتحت البكج!")
	v.add_child(M.row(got.map(func(g): return pcard(g[0][0], g[0][1], g[1], 1.1))))
	v.add_child(M.text("قوة فريقك %d، ومعاك %d عملة" % [power(), int(P.co)], 24, Color.WHITE))
	v.add_child(M.row([M.btn("حط أحسن تشكيلة", func():
		best()
		build()
		touch()
		M.open_line(M.S.me), true, 26), M.btn("البكجات", M.go.bind("packs"), false, 26), M.btn("الرئيسية", M.go.bind("home"), false, 26)]))
func two_(a: Control, b: Control) -> HBoxContainer:
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return M.row([a, b])
func scr_cards() -> void:
	enter()
	var v: VBoxContainer = M.panel(.8, "لاعيبتي")
	v.add_child(M.tabs([["all", "الكل"], ["GK", "حراس"], ["DF", "دفاع"], ["MF", "وسط"], ["FW", "هجوم"]], tab, func(x):
		tab = x
		card = -1
		M.go("cards")))
	var l := Store.line(M.S.me)
	var I := range(P.cards.size()).filter(func(i): return tab == "all" or raw(P.cards[i][0]).pos == tab)
	I.sort_custom(func(a, b): return Store.ovr(made(a)) > Store.ovr(made(b)))
	if card >= 0 and card < P.cards.size():
		var k: String = P.cards[card][0]
		var pr: int = TIER[tier(k)][2]
		var p := made(card)
		v.add_child(two_(pcard(k, Store.ovr(p), "تطوير +%d" % P.cards[card][1], .8), M.para("\n".join(RATS.map(func(r): return "%s  %d" % [D.RAT[r], p[r]])), 22, Color.WHITE)))
		if l.xi.has(card): v.add_child(M.para("أساسي في تشكيلتك، طلّعه منها الأول لو عايز تبيعه.", 20))
		elif P.cards.size() > 16: v.add_child(M.btn("بيعه بـ%d عملة" % pr, func(): sell(card), false, 23))
	var g := GridContainer.new()
	g.columns = 2
	for i in I:
		var p := made(i)
		var b: Button = M.btn("%d  %s  (%s%s)" % [Store.ovr(p), p.n, D.POSN[p.pos], "، أساسي" if l.xi.has(i) else ""], func():
			card = i
			M.go("cards"), i == card, 21)
		b.custom_minimum_size.y = 54
		if i != card: b.add_theme_color_override("font_color", Color(TIER[tier(P.cards[i][0])][1]).lightened(.45))
		g.add_child(b)
	v.add_child(g)
	back(v)
func sell(i: int) -> void:
	P.co = int(P.co) + TIER[tier(P.cards[i][0])][2]
	var l: Dictionary = Store.lu[str(M.S.me)] if Store.lu.has(str(M.S.me)) else Store.line(M.S.me)
	l.be = l.be.filter(func(x): return int(x) != i).map(func(x): return int(x) - 1 if int(x) > i else int(x))
	l.xi = l.xi.map(func(x): return int(x) - 1 if int(x) > i else int(x))
	P.cards.remove_at(i)
	P.lu = l
	card = -1
	build()
	touch()
	M.go("cards")
func scr_coach() -> void:
	enter()
	var v: VBoxContainer = M.panel(.8, "")
	head(v)
	v.add_child(M.para("المدرب بيزوّد قدرات فريقك كله، و«أحسن تشكيلة» بتتبني على خطته.", 21))
	var g := GridContainer.new()
	g.columns = 2
	var L := coaches()
	for i in L.size():
		var own: bool = P.ch.has(i)
		var on: bool = int(P.ca) == i
		var b := big("%s  %s" % [L[i][0], L[i][1]], "%s: %s%s" % [STYN[L[i][2]][0], STYN[L[i][2]][1], "، شغال معاك" if on else ("، دوس يمسك الفريق" if own else "، بـ%d عملة" % cprice(i))], func():
			if not P.ch.has(i):
				if int(P.co) < cprice(i): return
				P.co = int(P.co) - cprice(i)
				P.ch.append(i)
			P.ca = i
			build()
			best()
			build()
			touch()
			M.go("coach"), on)
		b.disabled = not own and int(P.co) < cprice(i)
		g.add_child(b)
	v.add_child(g)
	back(v)
func scr_event() -> void:
	enter()
	days()
	var v: VBoxContainer = M.panel(.72, "الفعاليات")
	if x2(): v.add_child(M.text("آخر الأسبوع: العملات دوبل!", 25, YEL, true))
	var s := int(P.dy.s) % 7 if int(P.dy.d) >= day() - 1 else 0
	if int(P.dy.d) != day():
		v.add_child(big("هدية النهارده: %d عملة" % GIFT[s], "اليوم %d من 7. تعالى كل يوم والهدية بتكبر." % (s + 1), func():
			P.co = int(P.co) + GIFT[s]
			P.dy = {"d": day(), "s": s + 1}
			if s == 6: P.fr[1] = int(P.fr[1]) + 1
			touch()
			M.go("event"), true))
	else: v.add_child(M.para("خدت هدية النهارده. اليوم %d من 7، والسابع معاه بكج المحترفين." % int(P.dy.s), 21))
	v.add_child(M.text("مهام النهارده", 25, GRY, true))
	for i in goals3():
		var q: Array = GOALS[i]
		var n := mini(q[2], int(P.o.n.get(q[1], 0)))
		var done: bool = P.o.c.has(i)
		var b: Button = M.btn("%s  (%d من %d)  %s" % [q[0], n, q[2], "خدتها" if done else "%d عملة" % q[3]], func():
			P.o.c.append(i)
			P.co = int(P.co) + q[3]
			touch()
			M.go("event"), n >= q[2] and not done, 24)
		b.disabled = done or n < q[2]
		v.add_child(b)
	var w: Array = WEEK[week() % 4]
	var wn := mini(w[3], int(P.w.n.get(w[2], 0)))
	v.add_child(M.text("فعالية الأسبوع: " + w[0], 25, GRY, true))
	var wb: Button = M.btn("%s  (%d من %d)  %s" % [w[1], wn, w[3], "خدتها" if int(P.w.c) else "2500 عملة وبكج النجوم"], func():
		P.w.c = 1
		P.co = int(P.co) + 2500
		P.fr[2] = int(P.fr[2]) + 1
		touch()
		M.go("event"), wn >= w[3] and not int(P.w.c), 24)
	wb.disabled = int(P.w.c) == 1 or wn < w[3]
	v.add_child(wb)
	back(v)
func scr_top() -> void:
	var v: VBoxContainer = M.panel(.66, "ترتيب التنافسي")
	v.add_child(M.text("رتبتك: %s، ومعاك %d نقطة" % [rname(), int(rk.rp)], 26, YEL, true))
	if not online(): v.add_child(M.para("الترتيب محتاج حساب أونلاين.", 22))
	elif top == null:
		v.add_child(M.para("بنحمّل الترتيب", 22))
		api({"a": "top"}, func(r):
			if not r.has("l"): return
			top = r
			if M.scr == "top": M.go("top")
			top = null)
	else:
		v.add_child(M.text("إنت رقم %d من %d" % [top.i, top.t], 22, GRY))
		for i in top.l.size():
			var x: Dictionary = top.l[i]
			v.add_child(M.row([str(i + 1), x.n, "%d نقطة" % x.rp, "فوز %d" % x.w].map(func(z):
				var l: Label = M.text(z, 23, YEL if x.n == S.acc.u else Color.WHITE, true)
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				return l)))
	back(v)
func scr_more() -> void:
	leave()
	var v: VBoxContainer = M.panel(.7, "أوضاع تانية")
	v.add_child(M.para("دي بالأندية الأصلية، ومالهاش علاقة بفريقك وعملاتك.", 21))
	var q := func(k: String): return func():
		leave()
		M.go(k)
	v.add_child(M.row([big("ماتش سريع", "اختار أي فريقين", func():
		leave()
		M.kind = "quick"
		M.go("pre")), big("لاعبين على نفس الجهاز", "دراع أو كيبورد للتاني", q.call("duo"))]))
	v.add_child(M.row([big("المدرب", "موسم كامل وانتقالات", q.call("car")), big("نجم واحد", "لاعب من الدكة للنجومية", q.call("star"))]))
	v.add_child(M.row([big("الدوري", "8 أندية، من غير نت", q.call("league")), big("الكأس", "خروج مغلوب", q.call("cup"))]))
	v.add_child(M.row([big("تحديات اليوم", "مواقف صعبة", q.call("chal")), big("ألبوم أهدافك", "اتفرج على أهدافك", q.call("alb"))]))
	v.add_child(M.row([big("التدريب", "جرّب الزراير والمهارات", func():
		leave()
		M.kind = "train"
		M.start()), big("عدّل الفرق", "أسماء وأشكال وأطقم", func():
		leave()
		M.ed = M.S.me
		M.go("edit"))]))
	back(v)
func acc_row(v: VBoxContainer) -> void: # في الإعدادات
	if not S.acc is Dictionary: return
	v.add_child(M.row([M.text("حسابك: %s%s" % [S.acc.u, "" if online() else " (على الجهاز ده)"], 24, Color.WHITE, true), M.btn("سجّل خروج", logout, false, 22)]))
