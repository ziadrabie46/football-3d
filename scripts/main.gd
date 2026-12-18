extends Node
# اللعبة: الشاشات والتحكم والكاميرا. المباراة نفسها في sim.gd
const Sim = preload("res://scripts/sim.gd")
const View = preload("res://scripts/view.gd")
const Pad = preload("res://scripts/pad.gd")
const Sound = preload("res://scripts/sound.gd")
const Store = preload("res://scripts/store.gd")
const D = preload("res://scripts/data.gd")
const BOOT := [["#17181a", "#f2f2f2"], ["#ff4a26", "#ffffff"], ["#f3f3ee", "#111111"], ["#1a6ed8", "#f6e04a"], ["#b9f227", "#15251a"], ["#e8b83a", "#ffffff"]]
const GLOVE := ["#f2f2f2", "#e5391f", "#1c9bd6", "#c6ff3a"]
const TYPE := {"shoot": {"up": "chip", "down": "low", "left": "curl", "right": "power"}, "pass": {"up": "lob", "down": "onetwo", "left": "fast", "right": "wide"}, "through": {"up": "lob", "down": "heel", "left": "curl", "right": "fast"}}
const SKD := {"up": "step", "down": "drag", "left": "spin", "right": "elas"}
const SHN := {"normal": "تسديدة", "power": "صاروخ", "chip": "ساقطة", "low": "زاحفة", "curl": "ملفوفة", "volley": "فولي", "head": "راسية", "panenka": "بانينكا"}
const YEL := Color("#ffd21f")
const DARK := Color("#05301f")
const BG := Color("#07402b")
var st := Store.new()
var S: Dictionary
var view: Node3D
var pad: Control
var snd: Node
var ui := CanvasLayer.new()
var root := Control.new()
var hud := Control.new()
var font: FontFile
var bold: FontFile
var crests: Array = []
var lab := {}
var G = null # المباراة الشغالة
var scr := "home"
var kind := "quick"
var t := 0.0
var foc := {}
var ce := Vector3.INF
var ct := Vector3.ZERO
var fw := Vector2(0, -1)
var keyf := {}

func _ready() -> void:
	st.load_all()
	S = st.S
	view = View.new()
	add_child(view)
	if not view.open_data():
		push_error("ملف assets/game.bin مش موجود")
		return
	view.build()
	snd = Sound.new()
	add_child(snd)
	font = view.font("font")
	bold = view.font("bold")
	for i in 8: crests.append(view.texture("crest%d.png" % i))
	add_child(ui)
	for c in [hud, root]:
		ui.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.layout_direction = Control.LAYOUT_DIRECTION_RTL
	root.theme = make_theme()
	hud.theme = root.theme
	pad = Pad.new()
	pad.font = bold
	pad.sit_now = func(): return G.m.sit() if G else "loose"
	hud.add_child(pad)
	pad.pressed.connect(on_down)
	pad.swiped.connect(on_swipe)
	pad.released.connect(on_up)
	pad.dropped.connect(func(k): if G and G.chg and G.chg.k == k: G.chg = null)
	make_hud()
	get_viewport().size_changed.connect(safe)
	safe()
	apply()
	go("home")

func safe() -> void: # نبعد عن النوتش وحواف الشاشة
	var a := Rect2(DisplayServer.get_display_safe_area())
	var w := Vector2(DisplayServer.window_get_size())
	var v: Vector2 = get_viewport().get_visible_rect().size
	if not OS.has_feature("mobile") or w.x < 1.0 or w.y < 1.0 or a.size.x < 1.0: a = Rect2(Vector2.ZERO, w)
	var k := v / w.max(Vector2.ONE)
	var l := clampf(a.position.x * k.x, 0.0, v.x * .12)
	var r := clampf((w.x - a.end.x) * k.x, 0.0, v.x * .12)
	var b := clampf((w.y - a.end.y) * k.y, 0.0, v.y * .08)
	for c in [hud, root]:
		c.offset_left = l
		c.offset_right = -r
		c.offset_bottom = -b

func make_theme() -> Theme:
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = 26
	var bx := func(c: Color, r := 12, pd := 14) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = c
		s.set_corner_radius_all(r)
		s.set_content_margin_all(pd)
		return s
	for k in [["normal", Color("#0f5a38")], ["hover", Color("#13693f")], ["pressed", Color("#ffd21f")], ["focus", Color(0, 0, 0, 0)], ["disabled", Color("#0a3b27")]]: th.set_stylebox(k[0], "Button", bx.call(k[1]))
	th.set_font("font", "Button", bold)
	th.set_color("font_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", DARK)
	th.set_color("font_hover_pressed_color", "Button", DARK)
	th.set_color("font_color", "Label", Color("#f4f7ee"))
	th.set_stylebox("panel", "PanelContainer", bx.call(Color(BG, .96), 18, 24))
	return th

# ---------- عناصر الواجهة ----------
func text(s: String, sz := 26, c := Color("#f4f7ee"), b := false) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", c)
	if b: l.add_theme_font_override("font", bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
func btn(s: String, f: Callable, main := false, sz := 26) -> Button:
	var b := Button.new()
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 66)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", sz)
	if main:
		var y := StyleBoxFlat.new()
		y.bg_color = YEL
		y.set_corner_radius_all(14)
		y.set_content_margin_all(14)
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, y)
		for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, DARK)
	b.pressed.connect(f)
	return b
func row(a: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	for x in a: h.add_child(x)
	return h
func opts(n: String, key: String, l: Array) -> VBoxContainer:
	var v := VBoxContainer.new()
	var la := text(n, 24, Color("#bfe0c4"), true)
	la.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(la)
	var g := ButtonGroup.new()
	var r := row([])
	for o in l:
		var b := btn(o[1], func():
			S.set[key] = o[0]
			apply()
			st.save(), false, 22)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = S.set[key] == o[0]
		r.add_child(b)
	v.add_child(r)
	return v
func crest(i: int, z := 64) -> TextureRect:
	var r := TextureRect.new()
	r.texture = crests[i]
	r.custom_minimum_size = Vector2(z, z)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return r
func clear() -> void:
	for c in root.get_children():
		root.remove_child(c)
		c.queue_free()
func panel(w: float, title := "", side := 0) -> VBoxContainer: # side: 0 وسط، 1 نص الشاشة اليمين
	clear()
	var p := PanelContainer.new()
	root.add_child(p)
	p.anchor_top = .04
	p.anchor_bottom = .96
	if side:
		p.anchor_left = 1.0 - w - .02
		p.anchor_right = .98
	else:
		p.anchor_left = .5 - w * .5
		p.anchor_right = .5 + w * .5
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 12)
	sc.add_child(v)
	if title != "": v.add_child(text(title, 38, Color.WHITE, true))
	return v

# ---------- الشاشات ----------
func go(s: String) -> void:
	scr = s
	hud.visible = false
	pad.on = false
	view.cup.visible = false
	snd.want = 0.0
	var k := Store.kit(S.me, "h")
	view.set_crowd(k.c1, k.c2, "#e8e8e2")
	view.recs.clear()
	call("scr_" + s)
func scr_home() -> void:
	var v := panel(.42, "", 1)
	root.get_child(0).anchor_top = .12
	root.get_child(0).anchor_bottom = .84
	var p := btn("العب", func():
		kind = "quick"
		start(), true, 52)
	p.custom_minimum_size.y = 120
	v.add_child(p)
	v.add_child(text("%s ضد %s" % [D.CLUBS[S.me].n, D.CLUBS[S.op].n], 24, Color("#bfe0c4")))
	v.add_child(btn("غيّر الفرق والأطقم والخطة", func():
		kind = "quick"
		go("pre")))
	v.add_child(row([btn("الكأس", go.bind("cup"), false, 30), btn("الدوري", go.bind("league"), false, 30)]))
	v.add_child(row([btn("الإعدادات", go.bind("settings"), false, 30), btn("التدريب", func():
		kind = "train"
		start(), false, 30)]))
func foe() -> int:
	var s = st.lg_next() if kind == "league" else (st.cup_tie() if kind == "cup" else [S.me, S.op])
	return s[1] if s[0] == S.me else s[0]
func scr_pre() -> void:
	var v := panel(.5, "قبل الماتش", 1)
	var o := foe()
	var step := func(w: String, d: int):
		while true:
			S[w] = (S[w] + d + 8) % 8
			if S.me != S.op: break
		st.save()
		go("pre")
	for w in [["me", S.me, "k1", "فريقك"], ["op", o, "k2", "الخصم"]]:
		v.add_child(text(w[3], 22, Color("#bfe0c4")))
		var n := text("%s  %d" % [D.CLUBS[w[1]].n, Store.rating(w[1])], 30, Color.WHITE, true)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var r := row([crest(w[1], 70), n])
		if kind == "quick":
			for q in [["‹", 1], ["›", -1]]:
				var b := btn(q[0], step.bind(w[0], q[1]), false, 34)
				b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				b.custom_minimum_size = Vector2(76, 66)
				r.add_child(b)
				if q[1] == -1: r.move_child(b, 0)
		v.add_child(r)
		var g := ButtonGroup.new()
		var kr := row([])
		for q in [["h", "أساسي"], ["a", "احتياطي"]]:
			var b := btn(q[1], func():
				S[w[2]] = q[0]
				st.save()
				go("pre"), false, 22)
			b.toggle_mode = true
			b.button_group = g
			b.button_pressed = S[w[2]] == q[0]
			kr.add_child(b)
		v.add_child(kr)
	v.add_child(forms(func(f):
		S.form = f
		st.save(), S.form))
	v.add_child(btn("ابدأ الماتش", start, true, 34))
	v.add_child(btn("رجوع", go.bind("home" if kind == "quick" else kind)))
func forms(f: Callable, cur: String) -> HBoxContainer:
	var r := row([])
	r.layout_direction = Control.LAYOUT_DIRECTION_LTR
	var g := ButtonGroup.new()
	for k in D.FORMS:
		var b := btn(k, f.bind(k), false, 20)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = cur == k
		r.add_child(b)
	return r
func scr_settings() -> void:
	var v := panel(.72, "الإعدادات")
	v.add_child(opts("مدة الماتش كله", "minute", [[3, "6 دقايق"], [4, "8 دقايق"], [5, "10 دقايق"], [8, "16 دقيقة"]]))
	v.add_child(opts("سرعة اللعب", "spd", [[0, "هادية"], [1, "عادية"], [2, "سريعة"]]))
	v.add_child(opts("الصعوبة", "diff", [[0, "سهل"], [1, "متوسط"], [2, "صعب"], [3, "محترف"]]))
	v.add_child(opts("الكاميرا", "cam", [[1, "جانبية"], [3, "ورا اللاعب"], [2, "ورا وعالية"]]))
	v.add_child(opts("بُعد الكاميرا", "zoom", [[0, "قريبة"], [1, "وسط"], [2, "بعيدة"]]))
	v.add_child(opts("مساعدة التمرير", "aP", [[2, "كاملة"], [1, "نص"], [0, "يدوي"]]))
	v.add_child(opts("حجم الأزرار", "pad", [[0, "صغير"], [1, "وسط"], [2, "كبير"]]))
	v.add_child(opts("الأزرار ناحية", "lefty", [[0, "اليمين"], [1, "الشمال"]]))
	v.add_child(opts("وقت الماتش", "time", [[0, "نهار"], [1, "غروب"], [2, "ليل"]]))
	v.add_child(opts("الجودة", "low", [[0, "عالية"], [1, "خفيفة"]]))
	v.add_child(opts("الصوت", "snd", [[1, "شغال"], [0, "مقفول"]]))
	v.add_child(opts("إعادة الأهداف", "rep", [[1, "شغالة"], [0, "مقفولة"]]))
	v.add_child(btn("كل الحركات", func(): moves(go.bind("settings"))))
	v.add_child(btn("رجوع", go.bind("home"), true))
func moves(back: Callable) -> void:
	var v := panel(.8, "كل الحركات")
	v.add_child(text("دوس على الزر واسحب. الاتجاهات بتظهر حواليه وإنت دايس.", 22, Color("#bfe0c4")))
	var T := {"shoot": "تسديد / تدخل", "pass": "تمرير / تبديل", "through": "بينية / رقابة", "run": "جري / ضغط", "skill": "مهارة / أوامر"}
	for k in T:
		v.add_child(text(T[k], 28, YEL, true))
		for q in [["ball", "معاك الكورة"], ["opp", "مش معاك"]]:
			var m = Pad.MV[q[0]][k]
			v.add_child(text("%s: فوق %s، تحت %s، شمال %s، يمين %s" % [q[1], m.up, m.down, m.left, m.right], 21))
	v.add_child(btn("تمام", back, true))
func pick(title: String, info: String, f: Callable) -> void:
	var v := panel(.7, title)
	v.add_child(text(info, 22, Color("#bfe0c4")))
	var g := GridContainer.new()
	g.columns = 2
	v.add_child(g)
	for i in 8:
		var b := btn("%s  %d" % [D.CLUBS[i].n, Store.rating(i)], func():
			S.me = i
			if S.op == i: S.op = (i + 1) % 8
			f.call()
			go(scr))
		b.icon = crests[i]
		b.expand_icon = true
		g.add_child(b)
	v.add_child(btn("رجوع", go.bind("home")))
func score_txt(a: int, b: int, g) -> String: return "%s   %s   %s" % [D.CLUBS[a].n, "%d : %d%s" % [int(g[0]), int(g[1]), ("  (%s)" % g[2]) if g.size() > 2 and g[2] != "" else ""] if g else "–", D.CLUBS[b].n]
func scr_league() -> void:
	if S.lg == null: return pick("الدوري", "8 أندية و7 جولات. اختار ناديك:", st.new_league)
	S.me = int(S.lg.me)
	var v := panel(.76, "الدوري")
	var f = st.lg_next()
	var T := st.table()
	if f:
		v.add_child(text("الجولة %d من 7: %s ضد %s" % [int(S.lg.r) + 1, D.CLUBS[f[0]].n, D.CLUBS[f[1]].n], 28, YEL, true))
		v.add_child(row([btn("العب الجولة", func():
			kind = "league"
			go("pre"), true), btn("حاكي النتيجة", func():
			st.lg_round(Store.sim_score(f[0], f[1]))
			go("league"))]))
	else: v.add_child(text("البطل: %s" % D.CLUBS[T[0].i].n, 32, YEL, true))
	var g := GridContainer.new()
	g.columns = 7
	g.add_theme_constant_override("h_separation", 22)
	for h in ["النادي", "لعب", "فوز", "تعادل", "خسارة", "فرق", "نقاط"]: g.add_child(text(h, 20, Color("#bfe0c4")))
	for r in T:
		var c := YEL if r.i == S.me else Color.WHITE
		var n := text(D.CLUBS[r.i].n, 22, c, r.i == S.me)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(n)
		for x in [r.p, r.w, r.d, r.l, r.f - r.a, r.t]: g.add_child(text(str(x), 22, c))
	v.add_child(g)
	if S.lg.res.size():
		v.add_child(text("آخر جولة", 24, Color("#bfe0c4")))
		for k in 4:
			var x = S.lg.fx[S.lg.res.size() - 1][k]
			v.add_child(text(score_txt(int(x[0]), int(x[1]), S.lg.res[-1][k]), 22))
	v.add_child(row([btn("دوري جديد", func():
		S.lg = null
		st.save()
		go("league")), btn("رجوع", go.bind("home"))]))
func scr_cup() -> void:
	if S.cup == null: return pick("الكأس", "8 أندية، والخسران يخرج. اختار ناديك:", st.new_cup)
	S.me = int(S.cup.me)
	var v := panel(.7, "الكأس")
	var ti = st.cup_tie()
	var last: Array = S.cup.rounds[-1]
	if last.size() == 1: v.add_child(text("البطل: %s" % D.CLUBS[int(last[0])].n, 34, YEL, true))
	elif ti:
		v.add_child(text("%s: %s ضد %s" % [Store.RN[S.cup.rounds.size() - 1], D.CLUBS[ti[0]].n, D.CLUBS[ti[1]].n], 28, YEL, true))
		v.add_child(btn("العب الماتش", func():
			kind = "cup"
			go("pre"), true))
	else:
		v.add_child(text("خرجت من الكأس", 28, YEL, true))
		v.add_child(btn("كمّل باقي البطولة", func():
			while S.cup.rounds[-1].size() > 1: st.cup_round()
			go("cup"), true))
	for i in range(S.cup.rounds.size() - 1, -1, -1):
		var r: Array = S.cup.rounds[i]
		if r.size() < 2: continue
		v.add_child(text(Store.RN[i], 24, Color("#bfe0c4")))
		for k in r.size() / 2: v.add_child(text(score_txt(int(r[k * 2]), int(r[k * 2 + 1]), S.cup.res[i][k] if i < S.cup.res.size() else null), 22))
	v.add_child(row([btn("كأس جديدة", func():
		S.cup = null
		st.save()
		go("cup")), btn("رجوع", go.bind("home"))]))

func spd() -> float: return [.84, .94, 1.08][S.set.spd]
func apply() -> void:
	snd.on = S.set.snd == 1
	view.set_time(S.set.time)
	view.low = S.set.low == 1
	get_viewport().scaling_3d_scale = .75 if view.low else 1.0
	pad.zoom = [.86, 1.0, 1.16][S.set.pad]
	pad.lefty = S.set.lefty == 1
	if G:
		G.m.rate = 90.0 / (S.set.minute * 2 * spd() * 60)
		G.m.cfg = {"aP": S.set.aP, "aS": 2, "auto": 1}

# ---------- المباراة ----------
func start() -> void:
	var tie = [S.me, S.op] if kind in ["quick", "train"] else (st.lg_next() if kind == "league" else st.cup_tie())
	var u: int = S.me
	var home: bool = tie[0] == u
	var o: int = tie[1] if home else tie[0]
	var ks := Store.kits(u, S.k1, o, S.k2 if kind == "quick" else "h")
	var K := [Store.kit(u, ks[0]), Store.kit(o, ks[1]), Store.kit(u, "g"), Store.kit(o, "g")]
	if Store.dist(K[2].c1, K[3].c1) < 90:
		K[3].c1 = "#e85a9b"
		K[3].so = "#e85a9b"
	var of: String = D.FORMS.keys()[o % 4]
	var m = Sim.new({"sides": [Store.side(u, S.form), Store.side(o, of)], "ai": [false, true], "q": [1.0, D.DIFF[S.set.diff].q], "minute": S.set.minute * 2 * spd(), "ko": kind == "cup"})
	G = {"m": m, "kind": kind, "u": u, "o": o, "home": home, "K": K, "form": S.form, "mode": "play", "acc": 0.0, "chg": null, "toast": 0.0, "fa": m.frame(), "fb": m.frame(), "cut": true, "fx": 0.0, "rec": [], "k": 0, "rp": null, "clipped": false, "done": false, "ls": "", "pt": 0, "tries": 0}
	looks()
	var h = K[0] if home else K[1]
	view.set_crowd(h.c1, h.c2, (K[1] if home else K[0]).c1)
	view.recs.clear()
	foc = {}
	ce = Vector3.INF
	apply()
	clear()
	hud.visible = true
	lab.sc.get_parent().visible = kind != "train"
	lab.train.visible = kind == "train"
	lab.n1.text = D.CLUBS[u if home else o].s
	lab.n2.text = D.CLUBS[o if home else u].s
	lab.c1.color = Color(h.c1)
	lab.c2.color = Color((K[1] if home else K[0]).c1)
	tip("", 0)
	snd.whistle(1)
	if kind == "train":
		m.train("free")
		m.ev.clear()
		G.fa = m.frame()
		G.fb = m.frame()
		tip("جرّب كل زر: دوسة وأربع سحبات", 4)
func looks() -> void:
	var L := []
	for p in G.m.P:
		var q: Dictionary = p.p.duplicate()
		q.pos = p.role
		L.append(view.look(q, G.K[(2 if p.role == "GK" else 0) + p.t], BOOT[(int(q.id) * 7) % 6], GLOVE[int(q.id) % 4]))
	L.append(view.look({"look": {"sk": 2, "hs": 1, "hc": 0, "bd": 0, "h": 1.0}, "num": 0, "pos": "MF"}, {"c1": "#d7ef3a" if minf(Store.dist("#16181c", G.K[0].c1), Store.dist("#16181c", G.K[1].c1)) < 110 else "#16181c", "c2": "#e8e8e8", "c3": "#16181c", "so": "#16181c", "pat": 0}))
	G.looks = L

func make_hud() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 0)
	bar.position = Vector2(20, 14)
	hud.add_child(bar)
	var cell := func(n: String, sz: int, bg: Color, fg: Color) -> Label:
		var l := text("", sz, fg, true)
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		l.add_theme_stylebox_override("normal", sb)
		l.custom_minimum_size.y = 52
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bar.add_child(l)
		lab[n] = l
		return l
	var strip := func(n: String):
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(12, 52)
		bar.add_child(r)
		lab[n] = r
	strip.call("c1")
	cell.call("n1", 24, DARK, Color.WHITE)
	cell.call("sc", 28, Color("#f4f7ee"), DARK)
	cell.call("n2", 24, DARK, Color.WHITE)
	strip.call("c2")
	cell.call("clk", 24, YEL, DARK)
	lab.tip = text("", 28, DARK, true)
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color("#f4f7ee")
	ts.set_corner_radius_all(8)
	ts.set_content_margin_all(10)
	ts.content_margin_left = 22
	ts.content_margin_right = 22
	lab.tip.add_theme_stylebox_override("normal", ts)
	lab.tip.anchor_left = .5
	lab.tip.anchor_right = .5
	lab.tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lab.tip.offset_top = 78
	hud.add_child(lab.tip)
	lab.name = text("", 19, DARK, true)
	var ns: StyleBoxFlat = ts.duplicate()
	ns.bg_color = YEL
	ns.set_content_margin_all(3)
	ns.content_margin_left = 10
	ns.content_margin_right = 10
	lab.name.add_theme_stylebox_override("normal", ns)
	hud.add_child(lab.name)
	var corner := HBoxContainer.new()
	corner.anchor_left = 1.0
	corner.anchor_right = 1.0
	corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	corner.offset_right = -20
	corner.offset_top = 14
	corner.add_theme_constant_override("separation", 10)
	hud.add_child(corner)
	for q in [["كاميرا", func():
		S.set.cam = {1: 3, 3: 2, 2: 1}[S.set.cam]
		st.save()
		tip({1: "جانبية", 2: "ورا وعالية", 3: "ورا اللاعب"}[S.set.cam], 1.2)], ["وقفة", pause]]:
		var b := btn(q[0], q[1], false, 22)
		b.custom_minimum_size = Vector2(120, 56)
		corner.add_child(b)
	lab.train = HBoxContainer.new()
	lab.train.position = Vector2(20, 14)
	for q in [["free", "لعب حر"], ["att", "هاجم وسدّد"], ["turn", "استلم ولف"], ["def", "دافع واقطع"]]:
		var b := btn(q[1], func():
			G.m.train(q[0])
			G.m.ev.clear()
			G.cut = true
			tip(q[1], 1.2), false, 20)
		b.custom_minimum_size = Vector2(150, 56)
		lab.train.add_child(b)
	hud.add_child(lab.train)
	lab.radar = Control.new()
	lab.radar.position = Vector2(20, 78)
	lab.radar.custom_minimum_size = Vector2(190, 118)
	lab.radar.draw.connect(draw_radar)
	hud.add_child(lab.radar)
func draw_radar() -> void:
	if not G: return
	var r: Control = lab.radar
	r.draw_rect(Rect2(0, 0, 190, 118), Color(.02, .2, .12, .75))
	r.draw_line(Vector2(95, 0), Vector2(95, 118), Color(1, 1, 1, .4), 1.5)
	for p in G.m.P:
		if p.out: continue
		var c := Color(G.K[p.t].c1)
		r.draw_circle(Vector2(95 + p.x * 1.75, 59 + p.z * 1.65), 5.0 if p == G.m.ctrl else 3.6, YEL if p == G.m.ctrl else (c if c.get_luminance() > .12 else Color(.75, .75, .75)))
	r.draw_circle(Vector2(95 + G.m.b.x * 1.75, 59 + G.m.b.z * 1.65), 3.0, Color.WHITE)
	if G.m.ctrl:
		r.draw_rect(Rect2(0, 122, 190, 8), Color(0, 0, 0, .5))
		r.draw_rect(Rect2(0, 122, 190 * G.m.ctrl.stam, 8), YEL)
func tip(s: String, sec := 2.0) -> void:
	lab.tip.text = s
	lab.tip.visible = s != ""
	if G: G.toast = sec
func nm(p) -> String: return " ".join(Array(str(p.n).split(" ")).slice(1)) if p else ""

func events() -> void:
	var m = G.m
	var L: Array = m.ev.duplicate()
	m.ev.clear()
	for e in L:
		match e.k:
			"tap": snd.hit("tap", e.v * 3)
			"trap": snd.hit("trap", e.v)
			"kick":
				snd.hit(e.get("n", "pass"), e.v)
				if G.get("rt"):
					G.rt = false
					tip("", 0)
				if e.get("p") and e.p.t == 0 and S.set.snd: Input.vibrate_handheld(18)
			"tackle":
				if e.p == m.ctrl: tip("قطعها!", .9)
			"miss":
				if e.p == m.ctrl: tip("فاتتك", .6)
			"shot": tip("%s من %s" % [SHN.get(e.n, "تسديدة"), nm(e.p.p)], 1.3)
			"pass": tip(e.n, .9)
			"skill":
				if e.p == m.ctrl: tip(e.n, .8)
			"save":
				tip("تصدّي من " + nm(e.p.p), 1.8)
				snd.play("trap")
			"post":
				tip("في العارضة!" if e.bar else "في القايم!", 2)
				snd.play("post")
			"offside":
				tip("تسلل", 1.8)
				snd.whistle()
			"foul":
				tip("فاول", 1.4)
				snd.whistle()
			"card":
				tip(("كارت أحمر: " if e.red else "كارت أصفر: ") + nm(e.p.p), 2.6)
			"goal":
				tip("جووول! %s %d'" % ["هدف عكسي" if e.own else nm(e.p), e.m], 3.4)
				snd.play("net")
				snd.whistle()
				Input.vibrate_handheld(90)
				view.hit = Vector4(m.b.x + signf(m.b.x) * 1.2, m.b.y, m.b.z, 1.1)
			"pengoal":
				tip("جوه!", 1.4)
				snd.play("net")
			"penmiss": tip("ضاعت!", 1.4)
			"pens": tip("ركلات الترجيح", 2.5)
			"drill":
				G.tries += 1
				if e.ok: G.pt += 1
				tip("%s  (%d من %d)" % ["نقطة!" if e.ok else "جرّب تاني", G.pt, G.tries], 2.2)
			"restart":
				var mine: bool = e.team == 0
				var T := {"kickoff": "اضغط تمرير علشان تبدأ", "throw": "تماس ليك: وجّه ومرّر", "corner": "ركنية ليك: مرّر جوه المنطقة", "goalkick": "ضربة مرمى ليك", "free": "ضربة حرة ليك", "pen": "ضربة جزاء! وجّه وطوّل على التسديد", "shoot": "وجّه وطوّل على التسديد"}
				var O := {"corner": "ركنية للخصم", "free": "ضربة حرة للخصم", "pen": "ضربة جزاء للخصم", "shoot": "وجّه الحارس يمين أو شمال"}
				G.rt = mine
				if mine: tip(T.get(e.type, ""), 9)
				elif O.has(e.type): tip(O[e.type], 2)
				G.cut = e.type != "throw"
			"half", "extra":
				snd.whistle(2)
				halftime("تعادل! هنلعب وقت إضافي" if e.k == "extra" else ("بين الشوطين" if m.half == 1 else "نص الوقت الإضافي"))
			"full":
				snd.whistle(3)
				fulltime()

func big(v: VBoxContainer) -> void:
	var m = G.m
	var a: int = m.T[0].score
	var b: int = m.T[1].score
	var l := [crest(G.u, 84), text("  %d - %d  " % [a, b] if G.home else "  %d - %d  " % [b, a], 54, Color.WHITE, true), crest(G.o, 84)]
	if not G.home: l = [crest(G.o, 84), l[1], crest(G.u, 84)]
	l[1].layout_direction = Control.LAYOUT_DIRECTION_LTR
	var r := row(l)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.layout_direction = Control.LAYOUT_DIRECTION_LTR
	v.add_child(r)
	if m.pk:
		var s := func(x): return x.pens.reduce(func(p, q): return p + q, 0)
		v.add_child(text("ركلات الترجيح %d : %d" % [s.call(m.T[0]), s.call(m.T[1])], 24, YEL))
	for g in m.goals: v.add_child(text("%d' %s%s" % [g.m, "هدف عكسي" if g.own else g.p.n, "، صناعة " + nm(g.as_) if g.get("as_") else ""], 21))
func stats(v: VBoxContainer) -> void:
	var a: Dictionary = G.m.T[0].st
	var b: Dictionary = G.m.T[1].st
	var p := roundi(a.poss / maxf(.01, a.poss + b.poss) * 100)
	var ac := func(x): return roundi(float(x.ok) / maxf(1, x.passes) * 100)
	for r in [["الاستحواذ %", p, 100 - p], ["التسديدات", a.shots, b.shots], ["على المرمى", a.on, b.on], ["التمريرات", a.passes, b.passes], ["دقة التمرير %", ac.call(a), ac.call(b)], ["التصديات", a.saves, b.saves], ["الركنيات", a.corner, b.corner], ["الأخطاء", a.foul, b.foul]]:
		var x := [text(str(r[1]), 24, YEL, true), text(r[0], 22), text(str(r[2]), 24, Color.WHITE, true)]
		if not G.home: x.reverse()
		for q in x: q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h := row(x)
		h.layout_direction = Control.LAYOUT_DIRECTION_LTR
		v.add_child(h)
func stop_play(mode: String) -> void:
	G.mode = mode
	pad.on = false
	pad.reset()
	G.chg = null
func resume() -> void:
	clear()
	G.mode = "play"
func leave() -> void:
	G = null
	clear()
	go(kind if kind in ["league", "cup"] else "home")
func pause() -> void:
	if not G or G.mode != "play": return
	stop_play("pause")
	var v := panel(.62, "وقفة")
	if G.kind != "train": big(v)
	v.add_child(btn("كمّل اللعب", resume, true, 32))
	v.add_child(row([btn("كل الحركات", func(): moves(func():
		G.mode = "play"
		pause())), btn("تبديلات", subs)]))
	if G.kind == "train": v.get_child(-1).get_child(1).visible = false
	else: v.add_child(forms(func(f):
		G.form = f
		G.m.setForm(0, D.FORMS[f]), G.form))
	v.add_child(opts("سرعة اللعب", "spd", [[0, "هادية"], [1, "عادية"], [2, "سريعة"]]))
	v.add_child(opts("بُعد الكاميرا", "zoom", [[0, "قريبة"], [1, "وسط"], [2, "بعيدة"]]))
	v.add_child(opts("الصوت", "snd", [[1, "شغال"], [0, "مقفول"]]))
	if G.kind != "train": stats(v)
	v.add_child(btn("اخرج" if G.kind in ["quick", "train"] else "انسحب (خسارة 3-0)", func():
		if G.kind == "league": st.lg_round([0, 3] if G.home else [3, 0])
		elif G.kind == "cup": st.cup_round({"g": [0, 3] if G.home else [3, 0], "w": G.o, "t": "انسحاب"})
		leave()))
func subs(out := -1) -> void:
	var v := panel(.7, "تبديلات")
	var T = G.m.T[0]
	v.add_child(text("فاضل %d. %s" % [5 - T.subs, "اختار اللي هيخرج" if out < 0 else "اختار اللي هينزل بدل " + nm(G.m.P[out].p)], 24, Color("#bfe0c4")))
	var g := GridContainer.new()
	g.columns = 2
	v.add_child(g)
	if out < 0:
		for i in 11:
			if not G.m.P[i].out: g.add_child(btn("%s  لياقة %d%%" % [nm(G.m.P[i].p), int(G.m.P[i].stam * 100)], subs.bind(i), false, 21))
	else:
		for j in T.bench.size(): g.add_child(btn("%s  %d" % [T.bench[j].n, Store.ovr(T.bench[j])], func():
			G.m.sub(out, j)
			looks()
			subs(), false, 21))
	v.add_child(btn("رجوع", func():
		if G.mode == "half": halftime(G.title)
		else:
			G.mode = "play"
			pause(), true))
func halftime(s: String) -> void:
	stop_play("half")
	G.title = s
	var v := panel(.62, s)
	big(v)
	v.add_child(btn("كمّل الماتش", func():
		G.m.second()
		G.cut = true
		resume(), true, 32))
	v.add_child(btn("تبديلات", subs))
	stats(v)
func fulltime() -> void:
	if G.done: return
	G.done = true
	stop_play("full")
	var m = G.m
	var a: int = m.T[0].score
	var b: int = m.T[1].score
	var w := signi(a - b)
	if m.pk:
		var s := func(x): return x.pens.reduce(func(p, q): return p + q, 0)
		w = 1 if s.call(m.T[0]) > s.call(m.T[1]) else -1
	var sc := [a, b] if G.home else [b, a]
	var x := ""
	if G.kind == "league":
		st.lg_round(sc)
		var T := st.table()
		for i in 8:
			if T[i].i == S.me: x = "مركزك دلوقتي %d" % (i + 1) if int(S.lg.r) < 7 else ("إنت بطل الدوري!" if i == 0 else "الدوري خلص، وإنت في المركز %d" % (i + 1))
	elif G.kind == "cup":
		st.cup_round({"g": sc, "w": G.u if w > 0 else G.o, "t": "ترجيح" if m.pk else ""})
		x = "خرجت من الكأس" if w < 0 else ("إنت بطل الكأس!" if S.cup.rounds[-1].size() == 1 else "اتأهلت!")
	var v := panel(.62, "كسبت!" if w > 0 else ("خسرت المرة دي" if w < 0 else "تعادل"))
	big(v)
	if x != "": v.add_child(text(x, 28, YEL, true))
	v.add_child(btn("كمّل", leave, true, 32))
	if G.kind == "quick": v.add_child(btn("ماتش تاني", start))
	stats(v)

# ---------- التحكم ----------
func world(d: Vector2) -> Vector2: return Vector2(-fw.y * d.x - fw.x * d.y, fw.x * d.x - fw.y * d.y)
func xz(v: Vector2) -> Dictionary: return {"x": v.x, "z": v.y}
func key_vec() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): v.x += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): v.x -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): v.y += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): v.y -= 1
	return v.limit_length(1.0)
func read_input() -> void:
	var v: Vector2 = pad.stick if pad.held("stick") else key_vec()
	var w := world(v)
	var i = G.m.inp
	i.x = w.x
	i.z = w.y
	i.run = pad.held("run") != null or Input.is_key_pressed(KEY_SHIFT)
	i.jock = (pad.held("through") != null or Input.is_key_pressed(KEY_K)) and G.m.sit() != "ball"
func on_down(k: String, f: Dictionary) -> void:
	if G and G.mode == "play" and f.sit == "ball" and k in ["pass", "through", "shoot"] and G.m.phase != "pens": G.chg = {"k": k, "t": 0.0}
func on_swipe(k: String, dir: String, v: Vector2, f: Dictionary) -> void:
	if not G or G.mode != "play": return
	read_input()
	var m = G.m
	var n = null
	if k == "skill" and m.sit() == "ball": n = m.skill(SKD[dir])
	elif k == "pass":
		if f.sit == "ball": return
		var p = m.swap(xz(world(v)))
		n = nm(p.p) if p else null
	else: n = m.flick(k, dir, xz(world(Pad.V4[dir])))
	if n: tip(n, .8)
func on_up(k: String, f: Dictionary, sec: float) -> void:
	if not G or G.mode != "play": return
	read_input()
	var m = G.m
	if G.chg and G.chg.k == k:
		G.chg = null
		if m.sit() == "ball":
			var ty: String = TYPE[k][f.dir] if f.dir != "" else ""
			var pw := clampf(sec / .95, .35 if ty != "" and k == "shoot" else .08, 1.0)
			m.press(k, maxf(pw, .6) if ty == "power" else pw, ty)
		return
	if k == "skill":
		var n = m.skill("") if m.sit() == "ball" else m.flick("run", "left", {"x": 1.0, "z": 0.0})
		if n: tip(n, .8)
		return
	if f.sit == "ball" or m.sit() == "ball": return
	if k == "pass": m.swap()
	elif k == "shoot": m.tackle()
func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or e.echo or not G: return
	if e.keycode == KEY_ESCAPE and e.pressed: return pause()
	if G.mode != "play": return
	var K := {KEY_J: "pass", KEY_K: "through", KEY_L: "shoot", KEY_SPACE: "skill"}
	if not K.has(e.keycode): return
	var k: String = K[e.keycode]
	if e.pressed:
		keyf[k] = {"k": k, "sit": G.m.sit(), "dir": "", "t": Time.get_ticks_msec()}
		on_down(k, keyf[k])
	elif keyf.has(k):
		var f = keyf[k]
		keyf.erase(k)
		var v := key_vec()
		if k == "skill" and G.m.sit() == "ball" and v.length() > .3: on_swipe(k, Pad.dir4(v), v, f)
		else: on_up(k, f, (Time.get_ticks_msec() - f.t) / 1000.0)
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_WM_GO_BACK_REQUEST:
		if G and G.mode == "play": pause()

# ---------- كل فريم ----------
static func blend(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array:
	var f := b.duplicate()
	if absf(b[0] - a[0]) + absf(b[2] - a[2]) < 4.0:
		for j in 3: f[j] = lerpf(a[j], b[j], k)
	for j in range(3, f.size(), 8):
		if absf(b[j] - a[j]) < 2.5 and absf(b[j + 1] - a[j + 1]) < 2.5:
			f[j] = lerpf(a[j], b[j], k)
			f[j + 1] = lerpf(a[j + 1], b[j + 1], k)
		f[j + 2] = lerp_angle(a[j + 2], b[j + 2], k)
		if a[j + 3] == b[j + 3] and b[j + 4] >= a[j + 4]: f[j + 4] = lerpf(a[j + 4], b[j + 4], k)
		f[j + 5] = lerpf(a[j + 5], b[j + 5], k)
		f[j + 6] = lerpf(a[j + 6], b[j + 6], k)
	return f
func eye(e: Vector3, tg: Vector3, f: float, dt: float, k: float) -> void:
	if ce == Vector3.INF:
		ce = e
		ct = tg
	var a := 1.0 - exp(-dt * k)
	ce = ce.lerp(e, a)
	ct = ct.lerp(tg, a)
	view.look_from(ce, ct, f)
func draw_frame(f: PackedFloat32Array, dt: float, live := true) -> void:
	view.rig.fdt = clampf(dt, .001, .1)
	var b := Vector3(f[0], f[1], f[2])
	view.rig.BP = b
	view.set_ball(b)
	for i in 23:
		var j := 3 + i * 8
		if f[j] > 900: view.men[i].s.visible = false
		else: view.draw_man(i, i, live, f[j], f[j + 1], f[j + 2], G.looks[i], roundi(f[j + 3]), f[j + 4], f[j + 5], f[j + 6], f[j + 7], t)
func _process(dt: float) -> void:
	t += dt
	if not view.rig: return
	dt = clampf(dt, .0005, .1)
	if not G: return hero(dt)
	var m = G.m
	if G.mode == "replay": return replay(dt)
	pad.on = G.mode == "play"
	lab.radar.visible = G.kind != "train"
	if G.mode == "play":
		read_input()
		var tf = pad.held("shoot")
		if tf and tf.sit != "ball" and not tf.used and Time.get_ticks_msec() - tf.t > 230 and tf.far < 10:
			if m.sit() != "ball": m.tackle()
			tf.used = true
		if G.chg:
			G.chg.t += dt
			if m.sit() != "ball": G.chg = null
		pad.power = G.chg.t / .95 if G.chg else -1.0
		G.acc = minf(G.acc + dt * spd(), .12)
		while G and G.acc >= 1.0 / 60 and G.mode == "play":
			G.acc -= 1.0 / 60
			m.step(1.0 / 60)
			G.fa = G.fb
			G.fb = m.frame()
			if m.ev.size(): events()
			G.k += 1
			if G.k % 2 == 0:
				G.rec.append(G.fb)
				if G.rec.size() > 260: G.rec.pop_front()
		if G.cut: G.fa = G.fb
		if m.phase == "goal" and m.gT > 2.6 and not G.clipped:
			G.clipped = true
			if S.set.rep and G.kind != "train":
				stop_play("replay")
				G.rp = {"f": G.rec.slice(maxi(0, G.rec.size() - 225), G.rec.size() - 42), "t": 0.0, "p": 0}
				ce = Vector3.INF
				tip("إعادة: المس الشاشة علشان تعدّيها", 9)
				return
		if m.phase != "goal": G.clipped = false
		pad.sit = m.sit()
		if G.toast > 0:
			G.toast -= dt
			if G.toast <= 0: tip("", 0)
		var s := [m.T[0], m.T[1]] if G.home else [m.T[1], m.T[0]]
		lab.sc.text = "%d - %d" % [s[0].score, s[1].score]
		var e: int = [0, 45, 90, 105, 120][m.half]
		lab.clk.text = "ترجيح" if m.pk else ("%d+%d" % [e, ceili(m.clock - e)] if m.clock > e else "%d:%02d" % [int(m.clock), int(fmod(m.clock, 1.0) * 60)])
	var v := blend(G.fa, G.fb, clampf(G.acc * 60, 0, 1))
	if G.cut:
		G.cut = false
		ce = Vector3.INF
		foc = {}
	camera(v, dt)
	draw_frame(v, dt)
	snd.want = .1 + m.exc * .42
	view.excite(m.exc)
	marks(v)
	lab.radar.queue_redraw()
func at(v: PackedFloat32Array, p) -> Vector3:
	var j: int = 3 + G.m.P.find(p) * 8
	return Vector3(v[j], 0, v[j + 1])
func camera(v: PackedFloat32Array, dt: float) -> void:
	var m = G.m
	var rt = m.rs if m.phase == "restart" else null
	var pen: bool = (rt != null and rt.type in ["pen", "shoot"]) or m.phase in ["pens", "penwait"]
	var far := Vector2(m.recv.x - m.b.x, m.recv.z - m.b.z).length() if not m.owner and m.recv and m.phase == "play" else 0.0
	var want := 0.0 if m.owner or m.phase != "play" else clampf(maxf(0, v[1] - 2) * .035 + maxf(0, far - 18) * .011, 0, .22)
	G.fx += (want - G.fx) * (1 - exp(-dt * 1.8))
	if m.phase == "goal" and m.gT > .7 and m.gBy:
		var s := at(v, m.gBy)
		var q: float = m.gT * .4
		var d: int = m.T[m.gTeam].dir
		return eye(Vector3(s.x - cos(q) * 6 * d, 2.1, s.z - (signf(s.z) if s.z else 1.0) * 4.5), s + Vector3(0, 1.1, 0), .6, dt, 3.5)
	if pen:
		var d: int = m.T[m.pt if m.pk else (m.rs.team if m.rs else 0)].dir
		fw = Vector2(d, 0)
		return eye(Vector3(d * (Sim.PL - 18.5), 2.9, 0), Vector3(d * Sim.PL, 1, 0), .62, dt, 6)
	# مربوطة بالكورة بنابض هادي، واتجاهها ثابت
	var o = m.owner
	var own := 0
	if o: own = 1 if o.t == 0 else -1
	elif m.recv: own = 1 if m.recv.t == 0 else -1
	var z: float = [.82, 1.0, 1.22][S.set.zoom] * (1 + G.fx * 1.3)
	var tx := clampf(v[0] + (3.5 if own > 0 else (-2.5 if own < 0 else 0.0)) + (o.vx * .45 if o else clampf(m.b.vx * .18, -4, 4)), -47, 47)
	var tz := clampf(v[2] + (o.vz * .3 if o else clampf(m.b.vz * .15, -3, 3)), -33, 33)
	if foc.is_empty(): foc = {"x": tx, "z": tz, "vx": 0.0, "vz": 0.0, "b": 0.0}
	var side: bool = S.set.cam == 1
	var w := 3.4 if side else 3.9
	var h := minf(dt, .05)
	for q in [["x", "vx", tx], ["z", "vz", tz]]:
		foc[q[1]] += (-2 * w * foc[q[1]] - w * w * (foc[q[0]] - q[2])) * h
		foc[q[0]] += foc[q[1]] * h
	if side:
		fw = Vector2(0, -1)
		eye(Vector3(foc.x * .99, 8.6 * z, foc.z * .88 + 19.5 * z), Vector3(foc.x, .2, foc.z * .93 + 1.6), .5, dt, 60)
	else:
		fw = Vector2(1, 0)
		var bk := clampf(foc.x - at(v, m.ctrl).x - 7, 0, 11) if m.ctrl and not m.ctrl.out else 0.0
		foc.b += (bk - foc.b) * (1 - exp(-dt * 1.6))
		var lowc: bool = S.set.cam == 3
		var R: float = (12.5 if lowc else 18.0) * z + foc.b
		eye(Vector3(foc.x - R, (5.6 if lowc else 13.5) * z + foc.b * .35, foc.z * .92), Vector3(foc.x + (7 if lowc else 8), .5, foc.z * .96), .72 if lowc else .62, dt, 60)
func marks(v: PackedFloat32Array) -> void:
	view.marks_begin()
	var m = G.m
	var c = m.ctrl
	lab.name.visible = false
	if c and not c.out and m.phase != "goal" and G.mode == "play":
		var p := at(v, c)
		var h: float = c.p.look.h
		view.mark("ring", p + Vector3(0, .03, 0), 1.0, YEL)
		view.mark("tri", p + Vector3(0, 2.1 * h + sin(t * 5) * .04, 0), 1.0, YEL)
		if m.inp.run and m.sit() == "opp" and m.owner: view.mark("ring", at(v, m.owner) + Vector3(0, .03, 0), 1.05, Color("#ff7a1c"))
		var am = m.aimMate()
		var b := Vector3(v[0], .03, v[2])
		if am:
			var r := at(v, am)
			view.mark("ring", r + Vector3(0, .03, 0), 1.05 + sin(t * 6) * .06, Color.WHITE)
			view.mark("tri", r + Vector3(0, 2.1 * am.p.look.h, 0), .8, Color.WHITE)
			var n := mini(14, int(Vector2(r.x - b.x, r.z - b.z).length() / 1.6))
			for j in range(1, n): view.mark("ring", b.lerp(r + Vector3(0, .03, 0), float(j) / n), .16, Color.WHITE)
		if G.chg and G.chg.k == "shoot":
			var a := atan2(m.inp.x, m.inp.z) if Vector2(m.inp.x, m.inp.z).length() > .3 else float(c.a)
			for j in range(1, 6): view.mark("ring", b + Vector3(sin(a), 0, cos(a)) * j * 1.3, .38 - j * .035, Color("#ff7a1c"))
		var q := p + Vector3(0, 2.4 * h, 0)
		if not view.cam.is_position_behind(q) and not (m.phase == "restart" and G.toast > 0):
			lab.name.text = "%d %s" % [c.p.num, nm(c.p)]
			lab.name.visible = true
			lab.name.position = view.cam.unproject_position(q) - hud.position - Vector2(lab.name.size.x * .5, lab.name.size.y)
	view.marks_end()
func replay(dt: float) -> void:
	var r = G.rp
	var n: int = r.f.size() - 1
	r.t += dt * 30 * (.45 if r.p else (.62 if r.t > n - 75 else 1.0))
	if r.t >= n or n < 3:
		if r.p or n < 3: return end_replay()
		r.p = 1
		r.t = maxf(0, n - 80)
		ce = Vector3.INF
	var i := int(r.t)
	var f := blend(r.f[i], r.f[mini(n, i + 1)], r.t - i)
	var s := signf(f[0]) if f[0] else 1.0
	if r.p: eye(Vector3(s * (Sim.PL + 9), 4.6, f[2] * .3), Vector3(f[0], .9, f[2]), .5, dt, 5)
	else: eye(Vector3(f[0] - s * 3, 4.2, f[2] + 13), Vector3(f[0] + s * 2, 1, f[2]), .55, dt, 5)
	view.marks_begin()
	view.marks_end()
	lab.name.visible = false
	draw_frame(f, dt * .6)
func end_replay() -> void:
	G.rp = null
	tip("", 0)
	G.m.afterGoal()
	G.mode = "play"
	G.cut = true
	G.fb = G.m.frame()
	G.fa = G.fb
func _input(e: InputEvent) -> void:
	if G and G.mode == "replay" and ((e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed)): end_replay()

# ---------- خلفية القوائم ----------
func hero(dt: float) -> void:
	var sw := sin(t * .25) * .35
	view.rig.fdt = dt
	view.rig.BP = Vector3(.42, .13, .62)
	view.marks_begin()
	view.marks_end()
	view.excite(.25)
	var k := "%d%s%d%s%s%d" % [S.me, S.k1, S.op, S.k2, scr, hash(kind)]
	if not has_meta("hk") or get_meta("hk") != k:
		set_meta("hk", k)
		var mk := func(c: int, i: int, kt: String):
			var p = D.CLUBS[c].squad[Store.auto_xi(c, "4-3-3")[i]]
			return view.look(p, Store.kit(c, "g" if p.pos == "GK" else kt), BOOT[(int(p.id) * 7) % 6])
		if scr == "pre":
			var o := foe()
			var ks := Store.kits(S.me, S.k1, o, S.k2 if kind == "quick" else "h")
			set_meta("hl", [mk.call(S.me, 9, ks[0]), mk.call(o, 9, ks[1])])
		else: set_meta("hl", [mk.call(S.me, 9, S.k1), mk.call(S.me, 10, S.k1), mk.call(S.me, 0, "h")])
	var L: Array = get_meta("hl")
	var P := [[-.62, 0.0, .28], [.62, 0.0, -.28]] if L.size() == 2 else [[0.0, .25, 0.0], [-.95, -.35, .22], [.95, -.35, -.22]]
	for i in L.size(): view.draw_man(i, "h%d" % i, false, P[i][0], P[i][1], P[i][2], L[i], 20, 0.0, float(i), 0.0, 0.0, t)
	view.hide_from(L.size())
	view.set_ball(Vector3(.42, .13, .62), .13, L.size() == 3)
	view.look_from(Vector3(sw, 1.25, 4.5), Vector3(0, .98, 0), .62, .42 if scr in ["home", "pre"] else 0.0, 0.0)
