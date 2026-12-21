extends Node
# اللعبة: الشاشات والتحكم والكاميرا. المباراة نفسها في sim.gd
const Sim = preload("res://scripts/sim.gd")
const View = preload("res://scripts/view.gd")
const Pad = preload("res://scripts/pad.gd")
const Sound = preload("res://scripts/sound.gd")
const Store = preload("res://scripts/store.gd")
const D = preload("res://scripts/data.gd")
const Talk = preload("res://scripts/talk.gd")
const Show = preload("res://scripts/show.gd")
const Fk = preload("res://scripts/fk.gd")
const Gp = preload("res://scripts/gp.gd")
const Modes = preload("res://scripts/modes.gd")
const Star = preload("res://scripts/star.gd")
const Tut = preload("res://scripts/tut.gd")
const Album = preload("res://scripts/album.gd")
const Eco = preload("res://scripts/eco.gd")
const Net = preload("res://scripts/net.gd")
const NetSim = preload("res://scripts/netsim.gd")
const Ui = preload("res://scripts/ui.gd")
const ECO := ["home", "acc", "newc", "power", "modes", "needacc", "friend", "group", "room", "ocup", "olg", "packs", "open", "cards", "coach", "event", "top", "more"]
const CYAN := Color("#37d6ff")
const JOYS := {"up": 3, "left": 0, "right": 4, "down": 5}
const STY := {0: "متوازن", 1: "هجوم", 2: "ضغط عالي", -1: "دفاع"}
const Board = preload("res://scripts/board.gd")
const MON := ["يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو", "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]
const BOOT := [["#17181a", "#f2f2f2"], ["#ff4a26", "#ffffff"], ["#f3f3ee", "#111111"], ["#1a6ed8", "#f6e04a"], ["#b9f227", "#15251a"], ["#e8b83a", "#ffffff"]]
const GLOVE := ["#f2f2f2", "#e5391f", "#1c9bd6", "#c6ff3a"]
const TYPE := {"shoot": {"up": "chip", "down": "low", "left": "curl", "right": "power"}, "pass": {"up": "lob", "down": "onetwo", "left": "fast", "right": "wide"}, "through": {"up": "lob", "down": "heel", "left": "curl", "right": "fast"}}
const SKD := {"up": "step", "down": "drag", "left": "spin", "right": "elas"}
const SHN := {"normal": "تسديدة", "power": "صاروخ", "chip": "ساقطة", "low": "زاحفة", "curl": "ملفوفة", "volley": "فولي", "head": "راسية", "panenka": "بانينكا"}
const YEL := Color("#ff7a26")
const DARK := Color("#0d1518")
const ORANGE := Color("#ff7a26")
const BG := Color("#0c1417")
var st := Store.new()
var S: Dictionary
var view: Node3D
var pad: Control
var snd: Node
var show: Control # لوحات البث: الدخلة والهدف والإعادة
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
var ed := 0 # النادي اللي بيتعدّل
var edp := 0
var lc := 0 # النادي اللي تشكيلته مفتوحة
var lsel := -1 # رقم اللاعب المختار في قايمة النادي
var ltab := "be"
var lnote := ""
var pickw := "me"
var fk: Control
var gp: Node
var eco: Node
var paper := false # القوايم ورق فاتح، وشاشة الماتش غامقة
var accent := Color("#1d5c3a") # لون ناديك
var sbp: StyleBoxFlat
var net: Node
var modes = Modes.new()
var chal := 0
var star = Star.new()
var tut = null
var coach := false # طور المدرب: الفريقين بيلعبوا لوحدهم وإنت على الخط
var alb: Control
var jt := {} # بداية سحبة الاحتفال
var fkc = null # كاميرا الضربة الثابتة
var fps := [0.0, 0]
var res := 1.0
var focbox := ReferenceRect.new()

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
	snd.setup(view)
	font = view.font("font")
	bold = view.font("bold")
	for i in D.CLUBS.size():
		if D.CLUBS[i].has("crest"):
			var im := Image.new()
			im.load_png_from_buffer(Marshalls.base64_to_raw(D.CLUBS[i].crest))
			crests.append(ImageTexture.create_from_image(im))
		else: crests.append(view.texture("crest%d.png" % i))
	add_child(ui)
	show = Show.new()
	show.M = self
	ui.add_child(show)
	show.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	show.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in [hud, root]:
		ui.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.layout_direction = Control.LAYOUT_DIRECTION_RTL
	hud.layout_direction = Control.LAYOUT_DIRECTION_LTR # علشان لغة الموبايل ما تقلبش أماكن اللعب
	show.layout_direction = Control.LAYOUT_DIRECTION_LTR
	root.theme = make_theme()
	hud.theme = root.theme
	pad = Pad.new()
	pad.font = bold
	pad.sit_now = func(): return G.m.sit() if G else "loose"
	hud.add_child(pad)
	pad.pressed.connect(on_down)
	pad.touched.connect(func(): if G: G.cutaway = null)
	pad.swiped.connect(on_swipe)
	pad.released.connect(on_up)
	pad.dropped.connect(func(k): if G and G.chg and G.chg.k == k: G.chg = null)
	make_hud()
	fk = Fk.new()
	fk.M = self
	hud.add_child(fk)
	fk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gp = Gp.new()
	gp.M = self
	add_child(gp)
	modes.M = self
	star.M = self
	eco = Eco.new()
	eco.M = self
	add_child(eco)
	eco.setup()
	net = Net.new()
	net.M = self
	add_child(net)
	alb = Album.new()
	alb.M = self
	alb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(alb)
	focbox.editor_only = false
	focbox.border_color = Color.WHITE
	focbox.border_width = 4.0
	focbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focbox.visible = false
	ui.add_child(focbox)
	get_viewport().size_changed.connect(safe)
	safe()
	apply()
	go("home")
	eco.resume()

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
	for k in [["normal", Ui.CARD], ["hover", Color("#213239")], ["pressed", ORANGE], ["focus", Color(0, 0, 0, 0)], ["disabled", Ui.DEEP]]:
		var sb: StyleBoxFlat = bx.call(k[1], 10)
		if k[0] in ["normal", "hover", "disabled"]:
			sb.set_border_width_all(2)
			sb.border_color = Ui.EDGE
		if k[0] == "pressed": sbp = sb
		th.set_stylebox(k[0], "Button", sb)
	th.set_font("font", "Button", bold)
	for k in ["font_color", "font_hover_color"]: th.set_color(k, "Button", Ui.INK)
	th.set_color("font_disabled_color", "Button", Color("#56676e"))
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_hover_pressed_color", "Button", Color.WHITE)
	th.set_color("font_color", "Label", Color("#f4f7ee"))
	var pn: StyleBoxFlat = bx.call(Ui.PAPER, 16, 22)
	pn.set_border_width_all(2)
	pn.border_color = Color("#22333b")
	pn.shadow_color = Color(0, 0, 0, .45)
	pn.shadow_size = 18
	th.set_stylebox("panel", "PanelContainer", pn)
	return th

# ---------- عناصر الواجهة ----------
static var rx: RegEx
static func fx(s: String) -> String: # 3-0 و4-3-3 ما تتقلبش جوه السطر العربي
	if not rx: rx = RegEx.create_from_string("\\d+(?:-\\d+)+")
	return rx.sub(s, "\u2066$0\u2069", true) if "-" in s else s
static func ink(c: Color) -> Color: # ألوان الكلام على اللوحات الغامقة
	if c == YEL: return Color("#ff8c42")
	if c.get_luminance() < .3: return Ui.INK if c.s < .35 else c.lightened(.55)
	return c
func text(s: String, sz := 26, c := Color("#f4f7ee"), b := false) -> Label:
	var l := Label.new()
	l.text = fx(s)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", ink(c) if paper else c)
	if b: l.add_theme_font_override("font", bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
func btn(s: String, f: Callable, main := false, sz := 26) -> Button:
	var b := Button.new()
	b.text = fx(s)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 66)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", sz)
	if not paper: for k in ["font_color", "font_hover_color"]: b.add_theme_color_override(k, Color.WHITE)
	if main:
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, slant(ORANGE if k != "pressed" else Color("#d95a12")))
		for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Color.WHITE)
	b.pressed.connect(f)
	return b
static func slant(c: Color) -> StyleBoxFlat: # زرار مايل زي ألعاب الكورة
	var y := StyleBoxFlat.new()
	y.bg_color = c
	y.set_corner_radius_all(6)
	y.set_content_margin_all(14)
	y.content_margin_left = 30
	y.content_margin_right = 30
	y.skew = Vector2(.22, 0)
	y.shadow_color = Color(0, 0, 0, .35)
	y.shadow_size = 6
	y.shadow_offset = Vector2(0, 3)
	return y
func glass(b: Button) -> void: # زرار غامق فوق الملعب
	for x in ["normal", "hover", "pressed"]:
		var sb := Ui.box(Color(.04, .08, .1, .8) if x != "pressed" else ORANGE, 10, 0 if x == "pressed" else 2, Color(1, 1, 1, .12))
		b.add_theme_stylebox_override(x, sb)
	for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, Color.WHITE)
func row(a: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	for x in a: h.add_child(x)
	return h
func opts(n: String, key: String, l: Array) -> VBoxContainer:
	var v := VBoxContainer.new()
	var la := text(n, 24, Color("#b9c6c9"), true)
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
	paper = true
	var p := PanelContainer.new()
	root.add_child(p)
	p.anchor_top = .04
	p.anchor_bottom = .96
	if side:
		p.anchor_left = .02
		p.anchor_right = w + .02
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
	if title != "":
		paper = false
		var tl := text(title, 34, Color.WHITE, true)
		paper = true
		var tb := Ui.box(Color(0, 0, 0, 0), 0)
		tb.set_content_margin_all(6)
		tb.border_width_bottom = 3
		tb.border_color = ORANGE
		tl.add_theme_stylebox_override("normal", tb)
		v.add_child(tl)
	return v

# ---------- الشاشات ----------
func go(s: String) -> void:
	scr = s
	focbox.visible = false
	if s in ["home", "chal", "alb"]:
		modes.leave()
		star.leave()
	if eco.P and s in ECO: eco.enter()
	elif not s in ECO and not s in ["settings", "line", "padedit", "first"]: eco.leave()
	alb.close()
	pad.edit = false
	tut = null
	lab.skip.visible = false
	fkc = null
	snd.rain = false
	view.set_place(S.set.place, false)
	view.set_time(S.set.time)
	hud.visible = false
	show.clear()
	view.calm()
	snd.sing = 0.0
	snd.hush()
	pad.on = false
	view.cup.visible = false
	snd.want = 0.0
	var k := Store.kit(ed if s in ["edit", "editp"] else S.me, "h")
	var ok := Store.kit(S.op, "h")
	view.set_crowd(k.c1, k.c2, ok.c1, ok.c2)
	tint(k)
	view.recs.clear()
	if s in ["car", "carm", "cart", "chal", "cara", "carc"]: modes.call("scr_" + s)
	elif s in ["star", "startab"]: star.call("scr_" + s)
	elif s == "alb": alb.scr_alb()
	elif s in ECO: eco.call("scr_" + s)
	else: call("scr_" + s)
func tint(k: Dictionary) -> void: # لون النادي على القوايم
	var a := Color(k.c1)
	if a.get_luminance() > .5 or (a.s < .12 and a.v > .5): a = Color(k.c2) if Color(k.c2).get_luminance() < .45 else Color("#1d5c3a")
	if a.get_luminance() > .3: a = a.darkened(.25)
	if a.v < .16: a = Color("#23282b")
	accent = a
	if sbp: sbp.bg_color = ORANGE
func first_go() -> void: # أول ماتش: خصم قريب من قوتك
	if eco.P:
		eco.enter()
		eco.ai(0)
		return
	kind = "quick"
	start()
func scr_first() -> void:
	var v := panel(.5, "أول مرة تلعب؟")
	v.add_child(para("دقيقة واحدة تعلّمك الأربع زراير والمهارات وإنت بتلعب.", 26))
	v.add_child(btn("علّمني", func(): tut_start(), true, 38))
	v.add_child(btn("ادخل الماتش على طول", func():
		S.set.tut = 1
		st.save()
		first_go()))
func tut_start() -> void:
	kind = "train"
	start()
	tut = Tut.new()
	tut.M = self
	lab.train.visible = false
	lab.skip.visible = true
	tut.begin()
func tut_end(done: bool) -> void:
	S.set.tut = 1
	st.save()
	tut = null
	lab.skip.visible = false
	if not G: return
	stop_play("pause")
	G = null
	var v := panel(.5, "جاهز!" if done else "ماشي")
	v.add_child(para("تقدر ترجع للشرح من الإعدادات في أي وقت.", 24))
	v.add_child(btn("ابدأ ماتش", func():
		first_go(), true, 36))
	v.add_child(btn("القايمة", go.bind("home")))
func scr_duo() -> void:
	var v := panel(.62, "لاعبين على نفس الجهاز")
	var n := Input.get_connected_joypads().size()
	v.add_child(para("إنت بتلعب بـ%s، وصاحبك بدراع بلايستيشن أو إكس بوكس متوصّل بالجهاز. دراعين؟ كل واحد بدراعه." % D.CLUBS[S.me].n, 24))
	v.add_child(text("دراعات متوصّلة دلوقتي: %d" % n, 28, YEL if n else Color("#ff9d7a"), true))
	if n == 0: v.add_child(para("وصّل الدراع من إعدادات البلوتوث، ودوس أي زرار فيه، وبعدها «شوف تاني».", 22))
	v.add_child(btn("%s ضد %s" % [D.CLUBS[S.me].n, D.CLUBS[S.op].n], func():
		kind = "quick"
		go("pre")))
	v.add_child(btn("شوف تاني", go.bind("duo")))
	v.add_child(btn("ابدأ", func():
		if Input.get_connected_joypads().is_empty() and not OS.has_feature("pc") and not OS.is_debug_build(): return
		kind = "duo"
		start(), n > 0, 34))
	v.add_child(btn("رجوع", go.bind("home")))
func scr_padedit() -> void: # أماكن الزراير وأحجامها
	clear()
	hud.visible = true
	for k in ["tip", "name", "own", "radar", "corner", "train"]: lab[k].visible = false
	lab.sc.get_parent().visible = false
	pad.on = true
	pad.edit = true
	pad.sit = "ball"
	pad.modulate.a = 1.0
	if pad.pick == "": pad.pick = "run"
	var h := row([])
	root.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	h.offset_left = 30
	h.offset_right = -30
	h.offset_top = 14
	h.offset_bottom = 76
	var sz := func(d: float):
		pad.lay[pad.pick][2] = clampf(pad.lay[pad.pick][2] + d, 70, 190)
	h.add_child(text("اسحب الزرار لمكانه", 24, Color.WHITE, true))
	h.add_child(btn("كبّره", sz.bind(8.0), false, 24))
	h.add_child(btn("صغّره", sz.bind(-8.0), false, 24))
	h.add_child(btn("رجّع الأصلي", func():
		pad.set_lay({})
		S.pad = {}
		st.save(), false, 24))
	h.add_child(btn("احفظ", func():
		S.pad = pad.lay.duplicate(true)
		st.save()
		go("settings"), true, 26))
func foe() -> int:
	var s = modes.tie() if kind == "car" else star.tie() if kind == "star" else st.lg_next() if kind == "league" else (st.cup_tie() if kind == "cup" else [S.me, S.op])
	return s[1] if s[0] == S.me else s[0]
func scr_pre() -> void:
	var v := panel(.5, "قبل الماتش", 1)
	var o := foe()
	var step := func(w: String, d: int):
		while true:
			S[w] = posmod(S[w] + d, D.CLUBS.size())
			if S.me != S.op: break
		st.save()
		go("pre")
	for w in [["me", S.me, "k1", "فريقك"], ["op", o, "k2", "الخصم"]]:
		v.add_child(text(w[3], 22, Color("#b9c6c9")))
		var n := btn("%s  %d" % [D.CLUBS[w[1]].n, Store.rating(w[1])], func():
			if kind != "quick": return
			pickw = w[0]
			go("clubs"), false, 30)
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
		kr.add_child(btn("التشكيلة", func(): open_line(w[1]), false, 22))
		v.add_child(kr)
	if kind == "car" and coach: v.add_child(para("إنت المدرب: الفريق بيلعب لوحده، وإنت بتغيّر الخطة والسرعة وبتعمل التبديلات.", 21, Color("#ff7a26")))
	v.add_child(btn("ابدأ الماتش", start, true, 34))
	v.add_child(btn("رجوع", go.bind("home" if kind == "quick" else kind)))
func scr_clubs() -> void:
	var v := panel(.94, "اختار " + ("فريقك" if pickw == "me" else "الخصم"))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for i in D.CLUBS.size():
		var b := btn("%s\n%d" % [D.CLUBS[i].n, Store.rating(i)], func():
			var other := "op" if pickw == "me" else "me"
			if S[other] == i: S[other] = S[pickw]
			S[pickw] = i
			st.save()
			go("pre"), i == S[pickw], 23)
		b.icon = crests[i]
		b.expand_icon = true
		b.custom_minimum_size = Vector2(0, 92)
		b.add_theme_constant_override("icon_max_width", 64)
		g.add_child(b)
	v.add_child(btn("رجوع", go.bind("pre")))

# ---------- التشكيلة: رسمة الملعب، الدكة، وباقي الفريق
static func num(p) -> String: return str(int(p.num)) if int(p.num) > 0 else "" # رقم مش موثّق = فاضي
static func role(p) -> String: return "" if p.get("nopos", false) else D.POSN[p.pos]
func day(d: String) -> String:
	var a := d.split("-")
	return "%d %s %s" % [int(a[2]), MON[int(a[1]) - 1], a[0]] if a.size() == 3 else d
func open_line(c: int) -> void:
	lc = c
	lsel = -1
	ltab = "be"
	lnote = ""
	go("line")
func two(title: String) -> Array: # ملعب على الشمال وقايمة على اليمين
	clear()
	paper = true
	var p := PanelContainer.new()
	root.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.anchor_left = .015
	p.anchor_right = .985
	p.anchor_top = .025
	p.anchor_bottom = .975
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_LTR
	h.add_theme_constant_override("separation", 18)
	p.add_child(h)
	var bo := Board.new()
	bo.M = self
	bo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bo.size_flags_stretch_ratio = 1.0
	h.add_child(bo)
	var v := VBoxContainer.new()
	v.layout_direction = Control.LAYOUT_DIRECTION_RTL
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_stretch_ratio = .98
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)
	if title != "": v.add_child(text(title, 30, Color.WHITE, true))
	return [bo, v]
func para(s: String, z := 19, c := Color("#b9c6c9")) -> Label:
	var l := text(s, z, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 100
	return l
func tabs(l: Array, cur, f: Callable) -> HBoxContainer:
	var g := ButtonGroup.new()
	var r := row([])
	for q in l:
		var b := btn(q[1], f.bind(q[0]), false, 23)
		b.custom_minimum_size.y = 54
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = cur == q[0]
		r.add_child(b)
	return r
func people(v: VBoxContainer) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 6)
	sc.add_child(l)
	return l
func man(p, f: Callable, on := false, extra := "") -> Button:
	var b := btn("", f, on, 22)
	b.custom_minimum_size.y = 58
	var r := row([text(num(p), 24, DARK if on else YEL, true), text(p.n + ("   ★ " + D.trs(p) if p.get("tr", []).size() else ""), 23, DARK if on else Color.WHITE, true), text(extra if extra != "" else "%s  %d" % [role(p), Store.ovr(p)], 20, DARK if on else Color("#b9c6c9"))])
	r.get_child(0).custom_minimum_size.x = 46
	r.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.get_child(1).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.offset_left = 12
	r.offset_right = -12
	b.name = "m%d" % int(p.id)
	return b
func scr_line() -> void:
	var c: Dictionary = D.CLUBS[lc]
	var sq: Array = c.squad
	var l := Store.line(lc)
	var a := two("")
	var bo = a[0]
	var v: VBoxContainer = a[1]
	var k := Store.kit(lc, "h")
	bo.slots = D.FORMS[l.f]
	bo.kit = k
	bo.gk = Store.kit(lc, "g")
	bo.men = l.xi.map(func(i): return {"n": nm(sq[i]), "num": num(sq[i])})
	bo.sel = l.xi.find(lsel) if lsel >= 0 else -1
	bo.picked.connect(func(s): line_tap(int(l.xi[s])))
	var t := text("%s  %d" % [c.n, Store.rating(lc)], 28, Color.WHITE, true)
	v.add_child(row([crest(lc, 52), t]))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var mine: bool = Store.lu.has(str(lc))
	if mine: v.add_child(para("دي تشكيلتك إنت. تقدر ترجّع الأصلية من تحت."))
	elif c.get("doc", false): v.add_child(para("تشكيلة آخر ماتش في الدوري: ضد %s، %s، النتيجة %s" % [c.vs, day(c.date), c.score]))
	elif c.has("src"): v.add_child(para("مفيش كشف موثّق لآخر ماتش، فدي تشكيلة مختارة من قايمة النادي."))
	if lsel >= 0:
		var p: Dictionary = sq[lsel]
		v.add_child(para("%s%s  %s\nاختار لاعب من القايمة أو من الملعب يبدّل معاه." % [num(p) + "  " if num(p) != "" else "", p.n, role(p)], 22, YEL))
	elif lnote != "": v.add_child(para(lnote, 21, YEL))
	else: v.add_child(para("دوس على لاعب في الملعب، وبعدها على اللي ييجي مكانه.", 20, Color.WHITE))
	var rest: Array = range(sq.size()).filter(func(i): return not l.xi.has(i) and not l.be.has(i))
	if rest.size():
		v.add_child(tabs([["be", "الدكة (%d)" % l.be.size()], ["rest", "باقي الفريق (%d)" % rest.size()]], ltab, func(x):
			ltab = x
			go("line")))
	else: ltab = "be"
	var lst := people(v)
	for i in (l.be if ltab == "be" else rest): lst.add_child(man(sq[i], line_tap.bind(i), i == lsel, "مصاب (%d)" % int(sq[i].inj) if int(sq[i].get("inj", 0)) > 0 else ""))
	if c.has("src"): lst.add_child(para("المصدر: %s\nآخر تحديث للبيانات: %s" % [c.src, day(c.upd)], 16))
	v.add_child(forms(func(f):
		var n := Store.line(lc)
		n.xi = Store.auto_xi(lc, f)
		n.f = f
		st.keep_line(lc, n)
		lsel = -1
		go("line"), l.f))
	var bt := row([btn("تمام", func():
		lsel = -1
		lnote = ""
		go("car" if kind == "car" else "pre"), true, 26)])
	if mine: bt.add_child(btn("رجّع الأصلية", func():
		st.keep_line(lc, null)
		lsel = -1
		lnote = ""
		go("line"), false, 22))
	v.add_child(bt)
func line_tap(i: int) -> void:
	var sq: Array = D.CLUBS[lc].squad
	lnote = ""
	if int(sq[i].get("inj", 0)) > 0 and not Store.line(lc).xi.has(i):
		lnote = "%s مصاب." % nm(sq[i])
		return go("line")
	if lsel < 0 or lsel == i:
		lsel = -1 if lsel == i else i
		return go("line")
	var l := Store.line(lc)
	if not l.xi.has(i) and not l.xi.has(lsel) and l.be.has(i) == l.be.has(lsel): # اتنين من نفس القايمة: غيّر الاختيار
		lsel = i
		return go("line")
	for q in [[i, lsel], [lsel, i]]: # الحارس مكانه للحراس بس
		var s: int = l.xi.find(q[0])
		if s >= 0 and (D.FORMS[l.f][s][0] == "GK") != (sq[q[1]].pos == "GK"):
			lsel = -1
			lnote = "مكان الحارس بيتبدل مع حارس بس."
			return go("line")
	for a in [l.xi, l.be]:
		for j in a.size():
			if a[j] == i: a[j] = lsel
			elif a[j] == lsel: a[j] = i
	st.keep_line(lc, l)
	lnote = "تم: %s بدل %s" % [nm(sq[lsel]), nm(sq[i])] if l.xi.has(lsel) else "تم: %s بدل %s" % [nm(sq[i]), nm(sq[lsel])]
	lsel = -1
	go("line")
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
	eco.acc_row(v)
	v.add_child(opts("مدة الماتش كله", "minute", [[3, "6 دقايق"], [4, "8 دقايق"], [5, "10 دقايق"], [8, "16 دقيقة"]]))
	v.add_child(opts("سرعة اللعب", "spd", [[0, "هادية"], [1, "عادية"], [2, "سريعة"]]))
	v.add_child(opts("الصعوبة", "diff", [[0, "سهل"], [1, "متوسط"], [2, "صعب"], [3, "محترف"]]))
	v.add_child(opts("الكاميرا", "cam", [[1, "جانبية"], [3, "ورا اللاعب"], [2, "ورا وعالية"]]))
	v.add_child(opts("بُعد الكاميرا", "zoom", [[0, "قريبة"], [1, "وسط"], [2, "بعيدة"]]))
	v.add_child(opts("مساعدة التمرير", "aP", [[2, "كاملة"], [1, "نص"], [0, "يدوي"]]))
	v.add_child(opts("حجم الأزرار", "pad", [[0, "صغير"], [1, "وسط"], [2, "كبير"]]))
	v.add_child(opts("سحبة المهارة", "sw", [[0, "قصيرة"], [1, "وسط"], [2, "طويلة"]]))
	v.add_child(row([btn("مكان الزراير وحجمها", go.bind("padedit"), false, 24), btn("شرح الزراير في دقيقة", tut_start, false, 24)]))
	v.add_child(opts("الأزرار ناحية", "lefty", [[0, "اليمين"], [1, "الشمال"]]))
	v.add_child(opts("وقت الماتش", "time", [[0, "نهار"], [1, "غروب"], [2, "ليل"]]))
	v.add_child(opts("الجو", "rain", [[0, "ناشف"], [1, "مطر"], [2, "على حسب الحظ"]]))
	v.add_child(opts("الملعب", "place", [[0, "كبير"], [1, "وسط"], [2, "ملعب الحي"]]))
	v.add_child(opts("جودة الرسم", "q", [[0, "خفيفة"], [1, "وسط"], [2, "عالية"], [3, "خارقة"]]))
	v.add_child(opts("الصوت", "snd", [[1, "شغال"], [0, "مقفول"]]))
	v.add_child(opts("المعلق", "talk", [[1, "شغال"], [0, "مقفول"]]))
	v.add_child(opts("إعادة الأهداف", "rep", [[1, "شغالة"], [0, "مقفولة"]]))
	v.add_child(btn("كل الحركات", func(): moves(go.bind("settings"))))
	v.add_child(btn("رجوع", go.bind("home"), true))
func moves(back: Callable) -> void:
	var v := panel(.8, "كل الحركات")
	v.add_child(text("دوس على الزر واسحب. الاتجاهات بتظهر حواليه وإنت دايس.", 22, Color("#b9c6c9")))
	var T := {"shoot": "تسديد / تدخل", "pass": "تمرير / تبديل", "through": "بينية / رقابة", "run": "جري ومهارات / ضغط"}
	for k in T:
		v.add_child(text(T[k], 28, YEL, true))
		for q in [["ball", "معاك الكورة"], ["opp", "مش معاك"]]:
			var m = Pad.MV[q[0]][k]
			v.add_child(text("%s: فوق %s، تحت %s، شمال %s، يمين %s" % [q[1], m.up, m.down, m.left, m.right], 21))
	v.add_child(btn("تمام", back, true))
# ---------- محرر الفرق: كل حاجة بتتحفظ على الجهاز بس
func field(v: String, f: Callable, n := 24) -> LineEdit:
	var l := LineEdit.new()
	l.text = v
	l.max_length = n
	l.alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(0, 62)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_override("font", bold)
	l.add_theme_font_size_override("font_size", 26)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#f4f7ee")
	sb.set_corner_radius_all(10)
	sb.set_border_width_all(2)
	sb.border_color = Color("#9aa39d")
	sb.set_content_margin_all(10)
	for k in ["normal", "focus"]: l.add_theme_stylebox_override(k, sb)
	l.add_theme_color_override("font_color", DARK)
	l.add_theme_color_override("caret_color", DARK)
	l.add_theme_color_override("font_placeholder_color", Color("#7a868a"))
	l.text_changed.connect(f)
	l.text_submitted.connect(func(_s): l.release_focus())
	return l
func swatches(cur: String, f: Callable) -> HBoxContainer:
	var r := row([])
	r.add_theme_constant_override("separation", 6)
	for c in ["#ffffff", "#15171a", "#c8201f", "#7a1226", "#e8641b", "#f4c81e", "#2f9e44", "#0b5d3b", "#57b6ea", "#1f4fae", "#141f52", "#6b2fa0", "#e85a9b"]:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(30, 50)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(c)
		sb.set_corner_radius_all(8)
		var on := Store.dist(c, cur) < 12
		sb.set_border_width_all(5 if on else 1)
		sb.border_color = YEL if on else Color(1, 1, 1, .3)
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, sb)
		b.pressed.connect(f.bind(c))
		r.add_child(b)
	return r
func small(s: String) -> Label:
	var l := text(s, 21, Color("#b9c6c9"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l
func scr_edit() -> void:
	var c: Dictionary = D.CLUBS[ed]
	var v := panel(.6, "عدّل الفرق واللاعيبة", 1)
	var top := row([crest(ed, 62), field(c.n, func(s): put_ed("n", s), 18), field(c.s, func(s): put_ed("s", s), 6)])
	top.get_child(2).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top.get_child(2).custom_minimum_size.x = 96
	for q in [["‹", -1], ["›", 1]]:
		var b := btn(q[0], func():
			ed = posmod(ed + q[1], D.CLUBS.size())
			go("edit"), false, 34)
		b.custom_minimum_size = Vector2(54, 62)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		top.add_child(b)
	v.add_child(top)
	for q in [["التيشيرت", 0], ["اللون التاني", 1], ["الشورت", 2]]:
		v.add_child(small(q[0]))
		v.add_child(swatches(c.h[q[1]], func(x):
			put_ed("h%d" % q[1], x)
			if q[1] == 0: put_ed("h3", x)
			go("edit")))
	v.add_child(small("شكل التيشيرت"))
	var g := ButtonGroup.new()
	var pr := row([])
	for q in [[0, "سادة"], [1, "مخطط"], [2, "أفقي"], [4, "نصين"], [5, "شريط"], [7, "مربعات"]]:
		var b := btn(q[1], func():
			put_ed("h4", q[0])
			go("edit"), false, 19)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = int(c.h[4]) == q[0]
		pr.add_child(b)
	v.add_child(pr)
	v.add_child(small("دوس على أي لاعب تغيّر اسمه ورقمه وشكله وقدراته"))
	var gr := GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 10)
	gr.add_theme_constant_override("v_separation", 10)
	for i in c.squad.size():
		var p: Dictionary = c.squad[i]
		gr.add_child(btn("%s  %s  (%s %d)" % [num(p), p.n, D.POSN[p.pos], Store.ovr(p)], func():
			edp = i
			go("editp"), false, 20))
	v.add_child(gr)
	v.add_child(btn("رجّع الفريق زي ما كان", func():
		st.ed_reset(ed)
		go("edit"), false, 22))
	v.add_child(btn("تمام", go.bind("home"), true))
func put_ed(k: String, x) -> void:
	st.ed_set(ed, -1, k, x)
	if has_meta("hk"): remove_meta("hk")
func put_p(k: String, x) -> void:
	st.ed_set(ed, edp, k, x)
	if has_meta("hk"): remove_meta("hk")
func scr_editp() -> void:
	var p: Dictionary = D.CLUBS[ed].squad[edp]
	var v := panel(.56, "", 1)
	var nl := text(num(p), 34, YEL, true)
	nl.custom_minimum_size.x = 64
	var nr := row([field(p.n, func(s): put_p("n", s))])
	for q in [["−", -1], ["+", 1]]:
		var b := btn(q[0], func():
			var x := posmod(int(nl.text) - 1 + q[1], 99) + 1
			nl.text = str(x)
			put_p("num", x), false, 30)
		b.custom_minimum_size = Vector2(60, 62)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		nr.add_child(b)
		if q[1] < 0: nr.add_child(nl)
	v.add_child(nr)
	v.add_child(row([btn("رجوع للفريق", go.bind("edit"), true, 24), btn("اللي بعده", func():
		edp = (edp + 1) % D.CLUBS[ed].squad.size()
		go("editp"), false, 24)]))
	var one := func(title: String, key: String, l: Array, cur: int):
		v.add_child(small(title))
		var g := ButtonGroup.new()
		var r := row([])
		r.add_theme_constant_override("separation", 6)
		for i in l.size():
			var b := btn(l[i] if not str(l[i]).begins_with("#") else "", func():
				put_p(key, i), false, 18)
			b.toggle_mode = true
			b.button_group = g
			b.button_pressed = cur == i
			if str(l[i]).begins_with("#"):
				for k in ["normal", "hover", "pressed"]:
					var sb := StyleBoxFlat.new()
					sb.bg_color = Color(l[i])
					sb.set_corner_radius_all(8)
					sb.border_color = YEL
					sb.set_border_width_all(5 if k == "pressed" else 0)
					b.add_theme_stylebox_override(k, sb)
			r.add_child(b)
		v.add_child(r)
	one.call("البشرة", "look.sk", D.SKINS, int(p.look.sk))
	one.call("الشعر", "look.hs", ["أصلع", "قصير", "أفرو", "موهوك", "ديل", "كعكة", "فيد"], int(p.look.hs))
	one.call("لون الشعر", "look.hc", D.HAIRC, int(p.look.hc))
	one.call("الدقن", "look.bd", ["من غير", "كاملة", "سكسوكة", "خفيفة"], int(p.look.bd))
	one.call("شكل الوش", "look.fc", range(View.FACE.size()).map(func(i): return str(i + 1)), int(p.look.get("fc", -1)))
	one.call("الجسم", "look.bl", ["رفيع", "عادي", "قوي"], int(p.look.get("bl", -1)))
	one.call("الكم", "look.ls", ["قصير", "طويل"], int(p.look.get("ls", -1)))
	one.call("وشم", "look.tt", ["من غير", "دراع شمال", "دراع يمين"], int(p.look.get("tt", -1)))
	var sl := func(title: String, key: String, lo: float, hi: float, cur: float, stp := 1.0):
		var l := text(title, 22)
		l.custom_minimum_size.x = 130
		var n := text(str(int(cur)) if stp == 1.0 else "%d سم" % roundi(cur * 182), 22, YEL, true)
		n.custom_minimum_size.x = 92
		var s := HSlider.new()
		s.min_value = lo
		s.max_value = hi
		s.step = stp
		s.value = cur
		s.custom_minimum_size = Vector2(0, 46)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.value_changed.connect(func(x):
			n.text = str(int(x)) if stp == 1.0 else "%d سم" % roundi(x * 182)
			put_p(key, int(x) if stp == 1.0 else x))
		v.add_child(row([l, s, n]))
	sl.call("الطول", "look.h", .9, 1.1, p.look.h, .005)
	for k in (["gk", "pas", "pac"] if p.pos == "GK" else ["pac", "sho", "pas", "ctl", "def", "sta"]): sl.call(D.RAT.get(k, "الحراسة"), k, 30, 99, p[k])
func pick(title: String, info: String, f: Callable, back := true) -> void:
	var v := panel(.7, title)
	v.add_child(text(info, 22, Color("#b9c6c9")))
	var g := GridContainer.new()
	g.columns = 2 if D.CLUBS.size() < 10 else 4
	g.add_theme_constant_override("h_separation", 10)
	v.add_child(g)
	for i in D.CLUBS.size():
		var b := btn("%s  %d" % [D.CLUBS[i].n, Store.rating(i)], func():
			S.me = i
			if S.op == i: S.op = (i + 1) % D.CLUBS.size()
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
	for h in ["النادي", "لعب", "فوز", "تعادل", "خسارة", "فرق", "نقاط"]: g.add_child(text(h, 20, Color("#b9c6c9")))
	for r in T:
		var c := YEL if r.i == S.me else Color.WHITE
		var n := text(D.CLUBS[r.i].n, 22, c, r.i == S.me)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(n)
		for x in [r.p, r.w, r.d, r.l, r.f - r.a, r.t]: g.add_child(text(str(x), 22, c))
	v.add_child(g)
	if S.lg.res.size():
		v.add_child(text("آخر جولة", 24, Color("#b9c6c9")))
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
		v.add_child(text(Store.RN[i], 24, Color("#b9c6c9")))
		for k in r.size() / 2: v.add_child(text(score_txt(int(r[k * 2]), int(r[k * 2 + 1]), S.cup.res[i][k] if i < S.cup.res.size() else null), 22))
	v.add_child(row([btn("كأس جديدة", func():
		S.cup = null
		st.save()
		go("cup")), btn("رجوع", go.bind("home"))]))

func spd() -> float: return [.84, .94, 1.08][S.set.spd]
func top_res() -> float: # دقة الرسم حسب الجودة وشاشة الجهاز
	var h := maxf(1.0, float(get_window().size.y if get_window().size.x > get_window().size.y else get_window().size.x))
	return [clampf(620.0 / h, .45, 1.0), clampf(960.0 / h, .7, 1.0), 1.0, 1.0][S.set.q]
func apply() -> void:
	snd.on = S.set.snd == 1
	snd.talk = S.set.talk == 1
	if not snd.on or not snd.talk: snd.hush()
	view.set_time(S.set.time)
	view.set_quality(S.set.q)
	res = top_res()
	get_viewport().scaling_3d_scale = res
	view.set_ball_style(S.set.ball)
	pad.zoom = [.86, 1.0, 1.16][S.set.pad]
	pad.lefty = S.set.lefty == 1
	pad.thr = [15.0, 24.0, 38.0][S.set.sw]
	pad.set_lay(S.pad)
	if G:
		G.m.rate = G.get("rate", 90.0 / (S.set.minute * 2 * spd() * 60))
		G.m.cfg = {"aP": S.set.aP, "aS": 2, "auto": 1}

# ---------- المباراة ----------
func start() -> void:
	var cd: Dictionary = Modes.CH[chal] if kind == "chal" else {}
	var opn: int = S.op
	if cd.get("top", false):
		for i in D.CLUBS.size():
			if i != S.me and (opn == S.me or Store.rating(i) > Store.rating(opn)): opn = i
	if kind == "car": modes.fit()
	if kind == "star":
		star.enter()
		star.build()
		var fr: Dictionary = star.from()
		if fr.size(): cd = {"from": fr, "star": 1}
	var en: bool = kind in ["eco", "net"]
	var tie = ([opn, S.me] if kind == "net" and net.guest else [S.me, opn]) if en else [S.me, opn] if kind in ["quick", "train", "chal", "fk", "duo"] else (modes.tie() if kind == "car" else star.tie() if kind == "star" else (st.lg_next() if kind == "league" else st.cup_tie()))
	var wet: bool = eco.cur.get("wet", false) if kind == "net" else cd.get("wet", false) or (kind != "chal" and (S.set.rain == 1 or (S.set.rain == 2 and randf() < .22)))
	var u: int = S.me
	var home: bool = tie[0] == u
	var o: int = tie[1] if home else tie[0]
	var ks := Store.kits(u, S.k1, o, S.k2 if kind == "quick" else "h")
	var K := [Store.kit(u, ks[0]), Store.kit(o, ks[1]), Store.kit(u, "g"), Store.kit(o, "g")]
	if Store.dist(K[2].c1, K[3].c1) < 90:
		K[3].c1 = "#e85a9b"
		K[3].so = "#e85a9b"
	var uf := Store.form_of(u)
	var of := Store.form_of(o)
	var hst: bool = kind == "net" and not net.guest
	var m = (NetSim if kind == "net" and net.guest else Sim).new({"sides": [Store.side(u, uf), Store.side(o, of)], "ai": [coach and kind == "car", kind != "duo" and not hst], "q": [1.0, 1.0 if kind == "net" or (coach and kind == "car") else D.DIFF[eco.cur.diff if kind == "eco" else S.set.diff].q], "minute": 5.0 if kind == "net" else S.set.minute * 2 * spd(), "ko": kind in ["cup", "duo"] or (kind == "eco" and eco.cur.get("ko", false)) or (kind == "car" and modes.is_cup()), "wet": wet}.merged({"from": cd.from} if cd.has("from") else {}))
	G = {"m": m, "kind": kind, "u": u, "o": o, "home": home, "K": K, "form": uf, "mode": "play", "acc": 0.0, "chg": null, "toast": 0.0, "fa": m.frame(), "fb": m.frame(), "cut": true, "scn": null, "fx": 0.0, "rec": [], "k": 0, "rp": null, "clipped": false, "done": false, "ls": "", "pt": 0, "tries": 0, "cutaway": null, "shot": null, "it": 0.0, "slow": 0.0, "sc": {}, "rs": null, "quiet": 0.0, "sq": [], "lo": null, "nt": 3.0, "ais": 58.0, "cd": cd, "fkn": cd.get("fk", 0), "fok": 0, "fw": -1.0, "fkm": kind == "fk" or cd.has("fk"), "clips": [], "hk": [], "cht": 9.0, "chd": [], "hot": {}, "svs": {}, "ct": {}, "prs": -99.0, "sd": [0.0, "", -99.0], "trail": [false, false], "st": null, "fkt": 0.0, "hurt": null, "sq1": null, "out0": []}
	if kind in ["quick", "car", "league", "cup", "duo"]: m.hurtR = .055
	G.coach = coach and kind == "car"
	G.cspd = 1
	G.ctk = 0.0
	if kind == "net":
		G.rate = 90.0 / 300.0
		if net.guest: m.net = net
	if kind == "star":
		for p in m.P: if p.p.get("key", "") == "star": m.lock = p
		m.ctrl = m.lock
		G.st = {"g": 0, "a": 0, "so": 0, "tk": 0, "ps": 0, "ms": 0, "b0": int(m.T[1].score)}
	if kind == "fk": G.fkn = 9999
	m.sty[1] = cd.get("op", 0)
	if cd.get("ten", false):
		m.P[8].out = true
		m.P[8].x = 999
	G.ais = maxf(58.0, m.clock + 9.0)
	if cd.has("from"): G.rate = (93.5 - cd.from.m) / (150.0 if kind == "chal" else 90.0 / m.rate * (93.5 - cd.from.m) / 90.0 * 1.25)
	view.set_place(cd.get("place", S.set.place), wet)
	snd.rain = wet
	looks()
	var h = K[0] if home else K[1]
	var aw = K[1] if home else K[0]
	view.set_crowd(h.c1, h.c2, aw.c1, aw.c2)
	view.calm()
	view.recs.clear()
	foc = {}
	ce = Vector3.INF
	apply()
	clear()
	paper = false
	hud.visible = true
	lab.sc.get_parent().visible = kind != "train"
	lab.train.visible = kind == "train"
	lab.n1.text = D.CLUBS[u].s # فريقك الأول دايمًا
	lab.n2.text = D.CLUBS[o].s
	lab.c1.color = Color(K[0].c1)
	lab.c2.color = Color(K[1].c1)
	tip("", 0)
	set_sty(0)
	if kind == "chal" or kind == "fk":
		snd.whistle()
		if cd.get("pens", false): m.startPens()
		elif G.fkn:
			next_fk()
		G.fa = m.frame()
		G.fb = G.fa
		G.cut = true
		if cd.size(): tip("%s: %s" % [cd.n, cd.s[1]], 3.5)
	elif kind != "train": intro()
	else: snd.whistle()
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
	for i in 3: L.append(ref_look(G.K, i))
	G.looks = L
func ref_look(K: Array, x_: int):
	return (view.look({"look": {"sk": 2 + x_ % 2, "hs": 1, "hc": 0, "bd": 0, "h": 1.0}, "num": 0, "pos": "MF"}, {"c1": "#d7ef3a" if minf(Store.dist("#16181c", K[0].c1), Store.dist("#16181c", K[1].c1)) < 110 else "#16181c", "c2": "#e8e8e8", "c3": "#16181c", "so": "#16181c", "pat": 0}))

func make_hud() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 0)
	bar.layout_direction = Control.LAYOUT_DIRECTION_LTR
	hud.add_child(bar)
	bar.position = Vector2(20, 14)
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
	cell.call("n1", 24, Color(.05, .09, .11, .9), Color.WHITE)
	cell.call("sc", 28, ORANGE, Color.WHITE)
	cell.call("n2", 24, Color(.05, .09, .11, .9), Color.WHITE)
	strip.call("c2")
	cell.call("clk", 24, Color(.05, .09, .11, .9), Color.WHITE)
	cell.call("png", 20, DARK, Color.WHITE)
	lab.tip = text("", 28, Color.WHITE, true)
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(.05, .09, .11, .9)
	ts.border_width_bottom = 3
	ts.border_color = ORANGE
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
	lab.talk = text("", 23, DARK, true)
	var tk_: StyleBoxFlat = ts.duplicate()
	tk_.bg_color = Color.WHITE
	tk_.set_corner_radius_all(14)
	tk_.set_content_margin_all(7)
	tk_.content_margin_left = 16
	tk_.content_margin_right = 16
	lab.talk.add_theme_stylebox_override("normal", tk_)
	lab.talk.visible = false
	hud.add_child(lab.talk)
	lab.own = text("", 18, Color.WHITE, true)
	var os: StyleBoxFlat = ns.duplicate()
	os.bg_color = Color(.03, .07, .08, .78)
	lab.own.add_theme_stylebox_override("normal", os)
	hud.add_child(lab.own)
	var corner := HBoxContainer.new()
	corner.anchor_left = 1.0
	corner.anchor_right = 1.0
	corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	corner.offset_right = -20
	corner.offset_top = 14
	corner.add_theme_constant_override("separation", 10)
	hud.add_child(corner)
	lab.corner = corner
	for q in [["كاميرا", func():
		S.set.cam = {1: 3, 3: 2, 2: 1}[S.set.cam]
		st.save()
		tip({1: "جانبية", 2: "ورا وعالية", 3: "ورا اللاعب"}[S.set.cam], 1.2)], ["متوازن", func(): style(0)], ["وقفة", pause]]:
		var b := btn(q[0], q[1], false, 22)
		b.custom_minimum_size = Vector2(104, 50)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, .06, .03, .4)
		sb.set_corner_radius_all(10)
		for x in ["normal", "hover"]: b.add_theme_stylebox_override(x, sb)
		corner.add_child(b)
		if q[0] == "متوازن":
			b.custom_minimum_size.x = 128
			lab.sty = b
	lab.train = HBoxContainer.new()
	lab.train.layout_direction = Control.LAYOUT_DIRECTION_LTR
	for q in [["free", "لعب حر"], ["att", "هاجم وسدّد"], ["turn", "استلم ولف"], ["def", "دافع واقطع"], ["fk", "ضربات حرة"]]:
		var b := btn(q[1], func():
			if q[0] == "fk":
				kind = "fk"
				start()
				return
			G.m.train(q[0])
			G.m.ev.clear()
			G.cut = true
			tip(q[1], 1.2), false, 20)
		b.custom_minimum_size = Vector2(150, 56)
		glass(b)
		lab.train.add_child(b)
	hud.add_child(lab.train)
	coach_bar()
	lab.train.position = Vector2(20, 14)
	lab.skip = btn("تخطّي الشرح", func(): tut_end(false), false, 22)
	glass(lab.skip)
	hud.add_child(lab.skip)
	lab.skip.position = Vector2(20, 14)
	lab.skip.visible = false
	lab.radar = Control.new()
	lab.radar.anchor_left = .43
	lab.radar.anchor_right = .43
	lab.radar.anchor_top = 1.0
	lab.radar.anchor_bottom = 1.0
	lab.radar.offset_left = -95
	lab.radar.offset_top = -140
	lab.radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lab.radar.draw.connect(draw_radar)
	hud.add_child(lab.radar)
func set_sty(x: int) -> void:
	if not G: return
	G.m.sty[0] = x
	if G.kind == "net" and net.guest: net.cmd("sty", [x])
	lab.sty.text = STY[x]
func style(d: int) -> void: # 0 اللي بعدها، 1 أجرأ، -1 أأمن
	if not G or G.mode != "play": return
	var o := [-1, 0, 1, 2]
	var i := o.find(G.m.sty[0])
	set_sty(o[(i + 1) % 4] if d == 0 else o[clampi(i + d, 0, 3)])
	say("sty%d" % G.m.sty[0], null, 1, 1.4)
func show_focus(b: Control) -> void:
	focbox.visible = true
	var r := b.get_global_rect().grow(5)
	focbox.position = r.position
	focbox.size = r.size
func next_fk() -> void: # ضربة حرة جديدة في مكان مختلف
	if G.kind == "chal" and G.fkn <= 0:
		G.done = false
		return fulltime()
	G.fkn -= 1
	var D := randf_range(18.5, 27.0)
	var a := randf_range(-.75, .75)
	var m = G.m
	m.phase = "play"
	m.clock = maxf(1.0, m.clock)
	m.owner = null
	m.setPiece("free", 0, m.T[0].dir * (Sim.PL - cos(a) * D), sin(a) * D)
	m.ev.clear()
	G.fw = -1.0
	G.cut = true
	fkc = null
	if G.kind == "chal": tip("فاضل %d" % (G.fkn + 1), 1.2)
func fk_flow(dt: float) -> bool: # تدريب وتحدي الضربات الحرة: كل محاولة لوحدها
	if not G.fkm: return false
	var m = G.m
	if G.fw >= 0:
		G.fw -= dt
		if G.fw < 0: next_fk()
		return true
	if m.phase == "restart" and m.rs.type == "free": return true
	if m.phase == "goal": G.fw = 1.9
	elif m.phase != "play" or not m.shot: G.fw = 1.3
	return true
func celebrate(dir: String) -> void:
	if G and G.m.phase == "goal" and G.m.gBy and G.m.gBy.t == 0 and G.m.gT < 3.6:
		G.m.joy(JOYS[dir])
		if not G.joyed and not snd.speaking(): say("cel", null, 1, 0.0)
		G.joyed = true
func skip_scene() -> void:
	if G.mode == "replay": end_replay()
	elif G.mode == "intro" and G.it > .6: end_intro()
func draw_radar() -> void:
	if not G: return
	var r: Control = lab.radar
	r.draw_rect(Rect2(0, 0, 190, 118), Color(0, .08, .04, .34))
	r.draw_rect(Rect2(0, 0, 190, 118), Color(1, 1, 1, .3), false, 1.5)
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
	lab.tip.text = fx(s)
	lab.tip.visible = s != ""
	if G: G.toast = sec
func feat(p, n: String, talk := true) -> void: # ميزة اللاعب بانت في اللعبة: اسمها جنب اسمه، والمعلق يقولها
	if not G or not D.TR.has(n): return
	G.trp = [p, n, t + 1.8]
	if talk and t - G.get("trs", -9.0) > 6.0 and randf() < (.8 if n in ["head", "hands"] else .5):
		G.trs = t
		say("t_" + n, p, 2, 0.0)
func nm(p) -> String: # اسم الشهرة، أو اسم العيلة
	if not p: return ""
	if p.has("sn"): return str(p.sn)
	var a := str(p.n).strip_edges().split(" ", false)
	return " ".join(a.slice(1)) if a.size() > 1 else str(p.n)

# المعلق: سطر على الشاشة وكليبات مسجّلة بصوت بشري
func clips(a: Array, p, team := 0) -> Array: return a.map(func(x): return name_clip(p) if x == "P" else (tc(team) if x == "T" else x))
func tc(team: int) -> String: return "T:" + str(D.CLUBS[G.u if team == 0 else G.o].get("key", ""))
func loud(p) -> String: # اسمه بالصريخ بعد الهدف
	var k := name_clip(p)
	return "N" + k.substr(1) if snd.has("N" + k.substr(1)) and k.begins_with("n:") else k
func score_clips() -> Array: # «النتيجة اتنين واحد لصالح ...»
	var a: int = G.m.T[0].score
	var b: int = G.m.T[1].score
	var q: Array = Talk.line("score")[1].duplicate()
	q.append("r%d%d" % [maxi(a, b), mini(a, b)])
	if a != b: q += Talk.line("for")[1] + [tc(0 if a > b else 1)]
	return q
func chat(m) -> bool: # كلام على الماتش كله، مش على الكورة بس
	var a: int = m.T[0].score
	var b: int = m.T[1].score
	var c: float = m.clock
	var pool_ := []
	var mn := int(round(c / 5.0)) * 5
	if mn < 75 and mn % 15 != 0 and mn != 10: mn = -9
	if absf(c - mn) < 1.0 and snd.has("m%d" % mn) and G.get("smn", -1) != mn:
		G.smn = mn
		snd.say(Talk.line("min")[1] + ["m%d" % mn] + (score_clips() if a + b > 0 or mn >= 60 else []), 1)
		return true
	if c > 80 and absi(a - b) <= 1: pool_ += ["final", "final", "tight"]
	elif a == b: pool_ += ["nil"] if a == 0 else ["tight"]
	elif absi(a - b) >= 3: pool_ += ["easy"]
	elif c > 55: pool_ += ["behind"]
	if absi(a - b) <= 1 and c > 30: pool_.append("tight")
	pool_.append("crowd")
	pool_.append("build")
	var t0: float = m.T[0].st.poss
	var t1: float = m.T[1].st.poss
	if t0 + t1 > 60 and maxf(t0, t1) / (t0 + t1) > .58: pool_.append("poss")
	var best = null
	for p in G.hot: if best == null or G.hot[p] > G.hot[best]: best = p
	if best and not best.out and G.hot[best] >= 4: pool_.append("hot")
	var tir = null
	for p in m.P: if p.role != "GK" and not p.out and p.stam < .3 and (tir == null or p.stam < tir.stam): tir = p
	if tir: pool_.append("tired")
	pool_ = pool_.filter(func(k): return not k in G.chd)
	if pool_.is_empty():
		G.chd.clear()
		return false
	var k: String = pool_[randi() % pool_.size()]
	G.chd.append(k)
	if G.chd.size() > 4: G.chd.pop_front()
	say(k, best if k == "hot" else (tir if k == "tired" else null), 1, 0.0, 0 if t0 > t1 else 1)
	return true
func name_clip(p) -> String: # اللي مالوش تسجيل باسمه ليه لقب
	if p and p.get("key", "") == "star": return "star"
	if snd.has("n:" + nm(p)): return "n:" + nm(p)
	if p and p.has("kid"): return "youth"
	return "n:" + nm(p)
func say(k: String, p = null, pr := 1, sec := 1.8, team := -1) -> void:
	if G.kind == "train": return
	var tt: int = p.t if p else (team if team >= 0 else 0)
	var s := Talk.line(k, {"p": nm(p.p) if p else "", "t": D.CLUBS[G.u if tt == 0 else G.o].n})
	if sec > 0 and s[0] != "": tip(s[0], sec)
	snd.say(clips(s[1], p.p if p else null, tt), pr)
func follow(dt: float) -> void: # ينطق اسم اللي معاه الكورة كل كام ثانية
	var m = G.m
	G.nt -= dt
	var o = m.owner
	if m.phase != "play": return
	G.cht -= dt
	if o: # هجمة مرتدة: خدوها من ورا وجريوا بيها
		var ax: float = o.x * m.T[o.t].dir
		if G.ct.get("t", -1) != o.t: G.ct = {"t": o.t, "x": ax, "at": t}
		elif not G.ct.has("ok") and t - G.ct.at < 5.0 and G.ct.x < -4 and ax - G.ct.x > 24:
			G.ct.ok = true
			return say("counter", null, 2, 0.0)
	if o and o.tr.has("fast") and o.sp > 7.6 and o.x * m.T[o.t].dir > -18:
		G.fst = G.get("fst", 0.0) + dt
		if G.fst > 1.0 and t - G.get("fsa", -99.0) > 14.0:
			G.fsa = t
			feat(o, "fast")
	else: G.fst = 0.0
	if snd.speaking(): return
	var gr: Array = m.grips(0)
	if maxf(gr[0], gr[1]) > .55 and t - G.prs > 55.0:
		G.prs = t
		return say("press", null, 1, 0.0)
	if G.cht <= 0 and (not o or o.x * m.T[o.t].dir < 24):
		G.cht = randf_range(5.0, 9.0)
		if chat(m): return
	if not o or o == G.lo: return
	G.lo = o
	if G.nt > 0: return
	G.nt = randf_range(.7, 1.8)
	if o == m.lock and randf() < .3: return say("stars", o, 1, 0.0)
	var near: bool = o.x * m.T[o.t].dir > 26
	say("gk" if o.role == "GK" and randf() < .5 else ("danger" if near and randf() < .6 else "name"), o, 0, 0.0)
func is_home(tt: int) -> bool: return (tt == 0) == G.home
# ---------- مشهد الحكم ----------
const ARG := ["لمست الكورة يا حكم!", "ده تمثيل!", "ولا لمسته!", "هو اللي وقع لوحده!", "كل دي قسوة؟", "بص على الإعادة!"]
const ASK := ["كارت يا حكم!", "ده ضربه!", "كل مرة كده!"]
func scene_go(e: Dictionary) -> void:
	if G.kind == "train": return
	G.cutaway = null
	G.foul = null
	fkc = null
	foc = {}
	G.scn = e
	e.u = 0.0
	e.shot = -1
	e.say_ = [ARG[randi() % ARG.size()], ARG[(randi() % 3 + 3) % ARG.size()], ASK[randi() % ASK.size()]]
	tip("", 0)
	if e.k2 != "talk" and G.kind != "net": get_tree().create_timer(.9).timeout.connect(func(): if G and G.scn == e: tip("المس الشاشة علشان تعدّي", 1.6))
func scene_skip() -> void:
	if not G or not G.scn or G.kind == "net" or G.scn.u < .9 or not G.m.scn: return
	if G.scn.k2 in ["yellow", "red"] and not G.scn.get("card"): scene_card(G.m.scn.k == "red")
	G.m.dT = 0.0
func scene_card(red: bool, two := false) -> void:
	var e = G.scn
	e.card = 2 if red else 1
	var p = e.p
	show.put("card", {"red": red, "i": G.u if p.t == 0 else G.o, "n": "%s  %s" % [num(p.p), nm(p.p)], "sub": "طرد! كمّلوا ناقصين" if red and not two else ("تاني إنذار: طرد!" if red else "إنذار")}, 3.0)
	say("second_y" if two or (red and e.second) else ("red" if red else "yellow"), p, 3, 0.0)
	snd.react("boo" if is_home(p.t) else "clap", .9, .3)
func scene_tick(dt: float) -> void:
	var e = G.scn
	var m = G.m
	e.u += dt * (1.0 if G.kind == "net" else spd())
	var done: bool = m.phase != "dead" or e.u > e.T + 1.5
	if G.kind != "net" and m.scn == null: done = true
	if done:
		G.scn = null
		lab.talk.visible = false
		ce = Vector3.INF
		return
	var two: bool = e.second
	if e.k2 in ["yellow", "red"]:
		if e.u > 2.35 and not e.get("card"): scene_card(e.k2 == "red" and not two)
		if two and e.u > 4.4 and e.card == 1: scene_card(true, true)
	if not e.get("ten") and e.k2 == "red" and e.u > 6.4 + (2.0 if two else 0.0):
		e.ten = true
		say("ten", null, 2, 0.0)
	if not e.get("arg") and e.k2 != "talk" and e.u > (3.2 if e.k2 == "pen" else 4.9):
		e.arg = true
		say("argue", null, 2, 0.0)
	if not e.get("w2") and e.u > 2.9:
		e.w2 = true
		snd.react("boo", .7, .2)
func scene_cam(v: PackedFloat32Array, dt: float) -> void:
	var e = G.scn
	var c := Vector3(e.x, 0, e.z)
	var ex := Vector3(e.e, 0, 0)
	var sz := Vector3(0, 0, e.s)
	var late: float = 2.0 if e.second else 0.0
	var i := 0
	match str(e.k2):
		"talk": i = 5
		"pen": i = 0 if e.u < 1.2 else (1 if e.u < 3.3 else 2)
		_:
			i = 0 if e.u < 1.5 else (1 if e.u < 3.6 + late else 2)
			if e.k2 == "red" and e.u > 6.0 + late: i = 3
	var cut: bool = i != e.shot
	e.shot = i
	if cut: ce = Vector3.INF
	var rf := Vector3(v[3 + 22 * 8], 0, v[4 + 22 * 8])
	var of := at(v, e.p)
	match i:
		0: eye(c - sz * 6.0 - ex * 3.2 + Vector3(0, 1.15, 0), (c - sz * 1.6 + ex * .4) + Vector3(0, .85, 0), .62, dt, 3.0) # مكان الفاول والحكم جاي
		1: eye(c + ex * (3.9 - e.u * .1) + sz * -2.5 + Vector3(0, 1.45, 0), rf + Vector3(0, 1.58, 0) + ex * .35 + sz * .2, .56, dt, 5.0) # من ورا اللاعب على الحكم والكارت
		2: eye(c - ex * 2.5 - sz * 1.25 + Vector3(0, 1.75, 0), of + ex * .4 + sz * .25 + Vector3(0, 1.4, 0), .52, dt, 4.0) # وشوش المعترضين
		3: eye(of + Vector3(e.e * .75, 0, -e.s).normalized() * 3.6 + Vector3(0, 1.05, 0) + ex * .6, of + Vector3(0, 1.15, 0), .56, dt, 6.0) # ماشي لبرّه
		5: eye(c - sz * 4.6 + ex * (.9 + e.u * .1) + Vector3(0, 1.5, 0), c + ex * .85 + Vector3(0, 1.2, 0), .52, dt, 4.0)
	talk_tag(v, i)
func talk_tag(v: PackedFloat32Array, i: int) -> void: # كلام اللاعيبة فوق راسهم
	var e = G.scn
	var l: Label = lab.talk
	var who = null
	var s := ""
	var late: float = 2.0 if e.second else 0.0
	if i == 5 and e.u > 1.0 and e.u < 3.0: who = e.p; s = e.say_[0]
	elif i == 2:
		var w: float = e.u - (3.3 if e.k2 == "pen" else 3.6 + late)
		if w < 1.5: who = e.p; s = e.say_[0]
		elif e.ms.size(): who = e.ms[0]; s = e.say_[1]
	elif i == 1 and e.u < 2.2 and e.ms.size() and e.k2 == "pen": who = e.ms[0]; s = "بنلتي إيه بس!"
	l.visible = false
	if who == null or who.out: return
	var q := at(v, who) + Vector3(0, 2.02 * who.p.look.h, 0)
	if view.cam.is_position_behind(q): return
	l.text = s
	l.reset_size()
	l.visible = true
	l.position = view.cam.unproject_position(q) - hud.position - Vector2(l.size.x * .5, l.size.y)
	l.position.x = clampf(l.position.x, 8, maxf(8, hud.size.x - l.size.x - 8))
	l.position.y = maxf(l.position.y, 62)
func close_up(p, sec := 1.6) -> void: # لقطة قريبة والكورة واقفة
	if p and not p.out and G.kind != "train" and G.mode == "play": G.cutaway = {"p": p, "t": sec, "T": sec}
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
				G.cutaway = null
				if G.get("rt"):
					G.rt = false
					tip("", 0)
				if e.get("p") and e.p.t == 0 and S.set.snd: Input.vibrate_handheld(18)
			"tackle":
				if G.st and e.p == m.lock: G.st.tk += 1
				if e.p == m.ctrl or m.R() < .5: say("tackle", e.p, 2, 1.0 if e.p == m.ctrl else 0.0)
				if is_home(e.p.t): snd.react("clap", .35, .1)
			"miss":
				if G.st and e.p == m.lock: G.st.ms += 1
				if e.p == m.ctrl: tip("فاتتك", .6)
			"shot":
				G.hot[e.p] = G.hot.get(e.p, 0) + 1
				G.sd = [float(e.d), str(e.n), t]
				if G.st and e.p == m.lock and m.shot and m.shot.on: G.st.so += 1
				G.shot = {"p": e.p, "t": t, "live": true}
				if G.kind == "train": tip("%s من %s" % [SHN.get(e.n, "تسديدة"), nm(e.p.p)], 1.3)
				var tk_ := ""
				if e.n == "curl" and e.p.tr.has("curl"): tk_ = "curl"
				elif m.shot and m.shot.get("fk2", m.shot.get("fk", 0)) and e.p.tr.has("fk"): tk_ = "fk"
				elif e.n != "head" and e.n != "chip" and e.p.tr.has("power") and float(e.d) > 17: tk_ = "power"
				if tk_ != "": feat(e.p, tk_, false)
				say("t_" + tk_ if tk_ != "" and randf() < .6 else {"power": "power", "chip": "chip", "head": "headsh"}.get(e.n, "shot"), e.p, 2, 1.3)
			"pass": tip(e.n, .9)
			"tr": feat(e.p, str(e.n))
			"skill":
				if e.p == m.ctrl: tip(e.n, .8)
				G.hot[e.p] = G.hot.get(e.p, 0) + 1
				if m.R() < .6: say("skill", e.p, 2, 0.0)
				if is_home(e.p.t): snd.react("clap", .4, .1)
			"save":
				G.svs[e.p] = G.svs.get(e.p, 0) + 1
				say("save2" if G.svs[e.p] >= 3 and randf() < .5 else "save", e.p, 3, 1.9)
				snd.play("trap", 1.1)
				if G.shot: G.shot.live = false
				snd.react("clap" if is_home(e.p.t) else "ooh", .85, .35)
				view.shake = .35
			"post":
				say("bar" if e.bar else "post", null, 3, 2.2)
				snd.play("post")
				snd.react("ooh", 1.0, .5)
				if G.shot: G.shot.live = false
				view.shake = .8
				Input.vibrate_handheld(40)
			"offside":
				say("offside", null, 2)
				snd.whistle("foul")
			"adv":
				say("adv", null, 2, 1.6)
				snd.react("boo", .4, .1)
			"ok":
				if G.st and e.p == m.lock: G.st.ps += 1
			"injury":
				G.hk.append(e.p.p.get("key", ""))
				say("injury", e.p, 3, 2.4)
				snd.react("ooh", .7, .4)
				if e.p.t == 0 and G.kind != "star": G.hurt = e.p
				elif e.p.t == 1 and G.kind != "duo": # الخصم بيبدّل المصاب
					for n in m.T[1].bench:
						if n.pos == e.p.p.pos:
							G.sq1 = [1, e.p, n]
							break
			"bump":
				snd.hit("trap", 6 if e.get("soft") else 10)
				if not e.get("soft"): view.shake = maxf(view.shake, .12)
			"scene": scene_go(e)
			"foul":
				if G.kind == "net" or m.scn == null or m.scn.k in ["talk", "pen"]: say("foul", e.p, 2, 1.5)
				snd.whistle("hard" if m.scn and m.scn.k != "talk" else "foul")
				snd.react("boo", .6 if is_home(e.p.t) else .9, .25)
				G.foul = e.p
			"card":
				G.foul = e.p
			"goal": scored(e)
			"pengoal":
				say("pin", null, 2, 1.4)
				snd.play("net")
				snd.react("goal" if is_home(e.team) else "ooh", .8)
			"penmiss":
				say("pout", null, 2, 1.4)
				snd.react("ooh", 1.0)
			"pens": say("pens", null, 3, 2.5)
			"drill":
				G.tries += 1
				if e.ok: G.pt += 1
				tip("%s  (%d من %d)" % ["نقطة!" if e.ok else "جرّب تاني", G.pt, G.tries], 2.2)
			"restart":
				var mine: bool = e.team == 0 and (m.lock == null or m.rs.tk == m.lock)
				if e.type == "free" and m.wall.size() >= 3: get_tree().create_timer(1.1).timeout.connect(func(): if G and G.m == m and m.phase == "restart": say("wall", null, 1, 0.0))
				var T := {"kickoff": "اضغط تمرير علشان تبدأ", "throw": "تماس ليك: وجّه ومرّر", "corner": "ركنية ليك: مرّر جوه المنطقة", "goalkick": "ضربة مرمى ليك", "free": "ضربة حرة ليك", "pen": "", "shoot": ""}
				var O := {"shoot": "حرّك حارسك، وارميه ناحية الكورة", "pen": "حرّك حارسك، وارميه ناحية الكورة"}
				if e.type == "free" and not mine and Vector2(m.T[1].dir * Sim.PL - m.b.x, m.b.z).length() < 31: O.free = "حرّك حارسك، وارميه ناحية الكورة"
				G.rt = mine
				var sh = G.shot if G.shot and t - G.shot.t < 5.0 else null
				if e.type == "goalkick" and sh and sh.live:
					say("wide", sh.p, 2, 1.8)
					snd.react("ooh", .85, .4)
				elif e.type == "pen": say("pen", null, 3, 3.0, e.team)
				elif e.type == "corner": say("corner", null, 1, 1.8, e.team)
				elif e.type == "throw" and m.R() < .4: say("throw", null, 1, 0.0, e.team)
				elif e.type == "goalkick" and m.R() < .5: say("gkick", null, 1, 0.0, e.team)
				if e.type == "pen": get_tree().create_timer(2.6).timeout.connect(func(): if G and G.m == m and m.phase == "restart": say("penwait", null, 1, 0.0))
				if mine: tip(T.get(e.type, ""), 9)
				elif O.has(e.type): tip(O[e.type], 2.6)
				if e.type in ["corner", "goalkick"] and sh: close_up(sh.p)
				elif e.type in ["free", "pen"] and G.get("foul"): close_up(G.foul, 1.5)
				G.foul = null
				G.shot = null
				G.cut = e.type != "throw"
			"half", "extra":
				snd.whistle("half")
				if e.k == "half": snd.say(Talk.line("half")[1] + score_clips(), 3)
				else: say("extra", null, 3, 0.0)
				halftime("تعادل! هنلعب وقت إضافي" if e.k == "extra" else ("بين الشوطين" if m.half == 1 else "نص الوقت الإضافي"))
			"full":
				snd.whistle("full")
				var w := signi(m.T[0].score - m.T[1].score)
				fulltime()
				var fin: String = G.get("trophy", "")
				if G.kind != "train": snd.say(Talk.line("full")[1] + score_clips() + Talk.line(fin if fin != "" else (("bigwin" if absi(m.T[0].score - m.T[1].score) >= 4 else "win") if w > 0 or (G.kind == "duo" and w != 0) else ("lose" if w < 0 else "draw")))[1], 4)
func scored(e: Dictionary) -> void:
	var m = G.m
	var tm: int = m.gTeam
	var mine: bool = tm == 0
	var k: Dictionary = G.K[tm]
	var a: int = m.T[tm].score
	var b: int = m.T[1 - tm].score
	var n := 0
	for g in m.goals:
		if g.p == e.p and not g.own: n += 1
	tip("اسحب واحتفل: فوق ركب، شمال طيارة، يمين رقصة، تحت تحية" if mine and not e.own and not gp.live() else "", 3.0)
	G.joyed = false
	if G.fkm: G.fok += 1
	G.cutaway = null
	var key := "goal" if mine else "goal_against"
	if e.own: key = "own"
	elif n >= 3: key = "three"
	elif G.fkt and t - G.fkt < 3.0: key = "fkgoal"
	elif a == b: key = "eq"
	elif a - b == 1 and G.trail[tm]: key = "back"
	elif int(e.m) >= 85 and a - b == 1: key = "late"
	elif n == 2: key = "two"
	elif int(e.m) <= 5 and a + b == 1: key = "early"
	elif t - G.sd[2] < 3.0 and G.sd[1] == "head": key = "headg"
	elif t - G.sd[2] < 3.0 and G.sd[0] > 23: key = "farg"
	elif G.st and e.p.get("key", "") == "star": key = "stargoal"
	if G.st and not e.own and mine:
		if e.p.get("key", "") == "star": G.st.g += 1
		elif e.get("as_") and e.as_.get("key", "") == "star": G.st.a += 1
	snd.play("net")
	snd.whistle()
	if a < b: G.trail[tm] = true
	if b < a: G.trail[1 - tm] = true
	if not e.own and int(e.get("pi", -1)) >= 0: G.hot[m.P[e.pi]] = G.hot.get(m.P[e.pi], 0) + 3
	var q4: Array = []
	if key in ["goal", "goal_against", "headg", "two"] and not e.own and int(e.get("pi", -1)) >= 0:
		var gt_: Array = m.P[e.pi].tr
		if t - G.sd[2] < 3.0 and G.sd[1] == "head" and gt_.has("head"): key = "t_head"
		elif G.sd[0] < 17 and G.sd[1] != "head" and gt_.has("finish") and randf() < .7: key = "t_finish"
	if key == "own": q4 = Talk.line("own")[1].duplicate()
	elif mine or G.kind == "duo": # جووول، اسمه، وبعدين الحكاية
		q4 = Talk.line("goal")[1] + [loud(e.p)] + Talk.line("gt" if key == "goal" else key)[1]
		if key == "goal" and e.get("as_") and randf() < .5: q4 += clips(Talk.line("assist")[1], e.as_)
	else: q4 = [loud(e.p)] + Talk.line("ga" if key in ["goal_against", "farg", "headg", "two", "early"] else key)[1]
	q4 += score_clips()
	get_tree().create_timer(.35).timeout.connect(func(): if G: snd.say(q4, 4))
	snd.react("goal" if is_home(tm) else "ooh", 1.15, .75)
	if not is_home(tm): snd.react("goal", .35, .6) # جمهور الضيف
	snd.song = "chant1"
	G.sing = 22.0 if is_home(tm) else 0.0
	Input.vibrate_handheld(120)
	view.hit = Vector4(m.b.x + signf(m.b.x) * 1.2, m.b.y, m.b.z, 1.1)
	view.shake = 1.0
	if G.kind == "train": return
	view.cheer(signf(m.b.x), k.c1, k.c2)
	G.slow = .8
	var x: String = "هدف عكسي" if e.own else ("صناعة " + nm(e.as_) if e.get("as_") else D.CLUBS[G.u if mine else G.o].n)
	if n > 1 and not e.own: x = "الهدف رقم %d ليه في الماتش" % n
	var sc := [m.T[0].score, m.T[1].score]
	var plate := {"c": Color(k.c1), "c2": Color(k.c2), "i": G.u if mine else G.o, "n": "%s  %d'" % [nm(e.p), e.m], "sub": x, "s": "%d - %d" % sc}
	get_tree().create_timer(.6).timeout.connect(func(): if G and G.mode == "play" and G.m == m: show.put("goal", plate, 4.6)) # الأول نشوف الكورة وهي بتهز الشبكة
func wipe_colors() -> Array:
	if not G: return [Color("#0c1417"), YEL, Color("#0d1518"), S.me]
	var w: int = G.m.gTeam if G.m.phase == "goal" or G.mode == "replay" else 0
	return [Color(G.K[w].c1), Color(G.K[w].c2), Color(G.K[w].c1).darkened(.35), G.u if w == 0 else G.o]

# ---------- دخلة الماتش: الاستاد من فوق، الصفّين، وبعدين السنتر
const IT: Array[float] = [3.6, 9.2, 10.6]
func intro() -> void:
	G.mode = "intro"
	G.it = 0.0
	hud.visible = false
	pad.on = false
	var q := []
	for s in [0, 1]:
		var c: int = [G.u, G.o][s]
		q.append({"i": c, "n": D.CLUBS[c].n, "c": Color(G.K[s].c1), "r": Store.rating(c), "f": G.form if s == 0 else Store.form_of(c), "xi": range(11).map(func(i): return [num(G.m.P[s * 11 + i].p), nm(G.m.P[s * 11 + i].p)])})
	G.q = q
	var sub := "ماتش ودي"
	if G.kind == "car": sub = "الكأس، " + modes.cup_name() if modes.is_cup() else "وضع المدرب، الجولة %d" % (int(S.car.r) + 1)
	elif G.kind == "star": sub = "مشوار %s، الجولة %d" % [S.star.p.n, int(S.star.r) + 1]
	elif G.kind == "duo": sub = "صاحبين قصاد بعض"
	elif G.kind in ["eco", "net"]: sub = eco.cur.t
	elif G.kind == "league": sub = "الدوري، الجولة %d من 7" % (int(S.lg.r) + 1)
	elif G.kind == "cup": sub = "الكأس، %s" % Store.RN[S.cup.rounds.size() - 1]
	show.put("title", {"a": q[0], "b": q[1], "sub": sub}, IT[0])
	snd.song = "chant1"
	G.sing = 16.0
	snd.react("goal", .4, 0.0)
	var q2: Array = Talk.line("start")[1] + Talk.line("face")[1] + [tc(0)] + Talk.line("vs")[1] + [tc(1)]
	if G.kind == "duo": q2 += Talk.line("duo")[1]
	elif G.kind == "net": q2 += Talk.line("net")[1]
	elif m_cup(): q2 += Talk.line("cupm")[1]
	elif G.kind == "car": q2 += Talk.line("car")[1]
	elif G.m.wet: q2 += Talk.line("rain")[1]
	snd.say(q2, 3)
func m_cup() -> bool: return G.kind == "cup" or (G.kind == "car" and modes.is_cup())
func end_intro() -> void:
	if not G or G.mode != "intro": return
	G.mode = "wait"
	show.drop()
	show.wipe(func():
		if not G: return
		G.mode = "play"
		G.cut = true
		hud.visible = true
		lab.tip.visible = false
		snd.whistle()
		say("kick", null, 2, 1.4)
		if G.kind == "net": net.ready_())
func intro_frame(dt: float) -> void:
	var was: float = G.it
	if G.mode == "intro": G.it += dt
	var x: float = G.it
	if was < IT[0] and x >= IT[0]: show.put("line", {"a": G.q[0], "b": G.q[1]}, IT[1] - IT[0])
	var m = G.m
	view.rig.fdt = dt
	view.rig.BP = Vector3(0, .13, 3)
	view.set_ball(Vector3(0, .13, 0))
	for i in 22:
		if G.m.P[i].out: continue
		var mine: bool = i < 11
		var px: float = (-1.7 - (i % 11) * 1.05) * (1.0 if mine else -1.0)
		view.draw_man(i, "n%d" % i, false, px, -1.5, 0.0, G.looks[i], 0, 0.0, float(i) * 1.7, 0.0, 0.0, t)
	for i in 3: view.draw_man(22 + i, "n%d" % (22 + i), false, [0.0, -.75, .75][i], -1.2, 0.0, G.looks[22 + i], 0, 0.0, 4.0 + i, 0.0, 0.0, t)
	view.marks_begin()
	view.marks_end()
	view.excite(.75)
	snd.want = .34
	snd.sing = .5
	if x < IT[0]:
		var k := x / IT[0]
		var an := lerpf(.95, .35, k)
		view.look_from(Vector3(sin(an) * 58, lerpf(30, 17, k), cos(an) * 50), Vector3(lerpf(-8, 0, k), lerpf(3, 1, k), -8), .85)
	elif x < IT[1]:
		var k := (x - IT[0]) / (IT[1] - IT[0])
		var a := Vector3(lerpf(-13.5, 13.5, k), 1.5, 4.0)
		view.look_from(a, Vector3(a.x + lerpf(1.6, -1.6, k), 1.42, -1.5), .62)
	else:
		var k := clampf((x - IT[1]) / (IT[2] - IT[1]), 0, 1)
		view.look_from(Vector3(0, lerpf(3, 9, k), lerpf(13, 27, k)), Vector3(0, 1.1, -3), .5)
		if k >= 1: end_intro()

func big(v: VBoxContainer) -> void:
	var m = G.m
	var a: int = m.T[0].score
	var b: int = m.T[1].score
	var l := [crest(G.u, 84), text("  %d - %d  " % [a, b], 54, Color.WHITE, true), crest(G.o, 84)]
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
		for q in x: q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h := row(x)
		h.layout_direction = Control.LAYOUT_DIRECTION_LTR
		var bar := Control.new() # شريطين: فريقك برتقاني والخصم أخضر، من النص لبرّه
		bar.custom_minimum_size.y = 10
		var fa := float(r[1])
		var fb := float(r[2])
		bar.draw.connect(func():
			var w := bar.size.x * .5 - 6
			var tot := maxf(1.0, fa + fb)
			bar.draw_style_box(Ui.box(Color(1, 1, 1, .08), 4), Rect2(0, 0, bar.size.x, 10))
			bar.draw_style_box(Ui.box(ORANGE, 4), Rect2(w + 6 - w * fa / tot * 2.0 * .5 - 0.0, 0, maxf(0.0, w * fa / tot), 10) if false else Rect2(w - w * minf(1.0, fa / tot * 1.0), 0, w * minf(1.0, fa / tot), 10))
			bar.draw_style_box(Ui.box(Color("#2fa05a"), 4), Rect2(w + 12, 0, w * minf(1.0, fb / tot), 10)))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		vb.add_child(h)
		vb.add_child(bar)
		v.add_child(vb)
func stop_play(mode: String) -> void:
	G.mode = mode
	lab.talk.visible = false
	pad.on = false
	pad.reset()
	G.chg = null
func resume() -> void:
	clear()
	G.menu = false
	G.mode = "play"
func leave() -> void:
	G = null
	clear()
	if kind == "net": net.stop()
	go({"cup": "ocup", "lg": "olg", "rank": "modes", "net": "modes"}.get(eco.cur.m, "home") if kind in ["eco", "net"] else kind if kind in ["league", "cup", "car", "chal", "star"] else "home")
func pause() -> void:
	if not G or G.mode != "play": return
	if G.kind == "net": # الأونلاين مبيقفش
		G.menu = true
		var nv := panel(.5, "الماتش شغال")
		big(nv)
		nv.add_child(btn("كمّل اللعب", func():
			G.menu = false
			clear(), true, 32))
		nv.add_child(btn("انسحب (خسارة 3-0)", net.quit))
		return
	stop_play("pause")
	var v := panel(.62, "وقفة")
	if G.kind != "train": big(v)
	v.add_child(btn("كمّل اللعب", resume, true, 32))
	v.add_child(row([btn("كل الحركات", func(): moves(func():
		G.mode = "play"
		pause())), btn("تبديلات", subs)]))
	if G.kind in ["train", "star"]: v.get_child(-1).get_child(1).visible = false
	if not G.kind in ["train", "star"]: v.add_child(forms(func(f):
		G.form = f
		G.m.setForm(0, D.FORMS[f]), G.form))
	v.add_child(opts("سرعة اللعب", "spd", [[0, "هادية"], [1, "عادية"], [2, "سريعة"]]))
	v.add_child(opts("بُعد الكاميرا", "zoom", [[0, "قريبة"], [1, "وسط"], [2, "بعيدة"]]))
	v.add_child(opts("الصوت", "snd", [[1, "شغال"], [0, "مقفول"]]))
	if G.kind != "train": stats(v)
	v.add_child(btn("اخرج" if G.kind in ["quick", "train", "chal", "fk", "duo"] else "انسحب (خسارة 3-0)", func():
		if G.kind == "league": st.lg_round([0, 3] if G.home else [3, 0])
		elif G.kind == "eco": eco.finish(0, 3, -1)
		elif G.kind == "car": modes.note = modes.played([0, 3] if G.home else [3, 0], [], [])
		elif G.kind == "star": star.note = star.finish([0, 3] if G.home else [3, 0], {"g": 0, "a": 0, "so": 0, "tk": 0, "ps": 0, "ms": 4, "b0": 0}, G.m)
		elif G.kind == "cup": st.cup_round({"g": [0, 3] if G.home else [3, 0], "w": G.o, "t": "انسحاب"})
		leave()))
func subs(out := -1) -> void: # نفس رسمة الملعب، والتبديل بينزل في أول وقفة
	var m = G.m
	var T = m.T[0]
	var a := two("")
	var bo = a[0]
	var v: VBoxContainer = a[1]
	var wait := {} # مكان اللاعب ← البديل المستني
	for q in G.sq: wait[q.o.i] = q.n
	bo.slots = range(11).map(func(i): return [m.P[i].role, m.P[i].bx, m.P[i].bz])
	bo.kit = G.K[0]
	bo.gk = G.K[2]
	bo.men = range(11).map(func(i): return null if m.P[i].out else {"n": nm(wait[i] if wait.has(i) else m.P[i].p), "num": num(wait[i] if wait.has(i) else m.P[i].p), "sub": "1" if wait.has(i) else ""})
	bo.sel = out
	bo.picked.connect(func(i): subs(-1 if i == out else i))
	var left: int = 5 - T.subs - G.sq.size()
	v.add_child(text("التبديلات: فاضل %d" % left, 28, Color.WHITE, true))
	if out >= 0:
		var p = m.P[out]
		v.add_child(para("%s%s  %s  لياقة %d%%" % [num(p.p) + "  " if num(p.p) != "" else "", p.p.n, role(p.p), int(p.stam * 100)], 23, YEL))
		if wait.has(out):
			v.add_child(btn("الغي التبديل", func():
				G.sq = G.sq.filter(func(q): return q.o.i != out)
				subs(), false, 22))
	else: v.add_child(para("دوس على اللي هيخرج في الملعب، وبعدها على البديل." if G.sq.is_empty() else "هينزلوا في أول وقفة: " + "، ".join(G.sq.map(func(q): return "%s بدل %s" % [nm(q.n), nm(q.o.p)])), 21, Color.WHITE))
	var lst := people(v)
	for n in T.bench:
		if G.sq.any(func(q): return q.n == n): continue
		lst.add_child(man(n, func():
			if out < 0 or left <= 0: return
			if (m.P[out].role == "GK") != (n.pos == "GK"): return
			G.sq = G.sq.filter(func(q): return q.o.i != out)
			G.sq.append({"o": m.P[out], "n": n})
			subs()))
	v.add_child(btn("تمام", func():
		if G.mode == "half": halftime(G.title)
		elif G.coach: resume()
		else:
			G.mode = "play"
			pause(), true))
func do_subs() -> void: # أول ما اللعب يقف: البديل ينزل باسمه ورقمه، والتحكم يروح له
	var m = G.m
	if G.kind == "train" or m.scn or not (m.phase in ["restart", "dead"] or G.mode == "half"): return
	var L: Array = G.sq.map(func(q): return [0, q.o, q.n])
	G.sq = []
	if G.sq1:
		if m.T[1].subs < 5: L.append(G.sq1)
		G.sq1 = null
	if m.clock >= G.ais and m.T[1].subs < 5 and G.kind != "duo": # الخصم بيغيّر التعبان
		G.ais += 9.0
		var t_ = null
		for p in m.P:
			if p.t == 1 and not p.out and p.role != "GK" and (t_ == null or p.stam < t_.stam): t_ = p
		for n in m.T[1].bench:
			if t_ and n.pos == t_.p.pos:
				L.append([1, t_, n])
				break
	if L.is_empty(): return
	var names := []
	var last = null
	for q in L:
		var i: int = m.P.find(q[1])
		var j: int = m.T[q[0]].bench.find(q[2])
		if i < 0 or j < 0 or not m.sub(i, j, q[0]): continue
		if q[0] == 0: G.out0.append(q[1].p.get("key", ""))
		last = m.P[i]
		names.append("%s بدل %s" % [nm(q[2]), nm(q[1].p)])
	if not last: return
	looks()
	G.fb = m.frame()
	G.fa = G.fb
	G.rec.clear()
	if G.mode == "play": close_up(last, 2.2)
	say("subin", last, 2, 0.0)
	show.put("sub", {"c": Color(G.K[last.t].c1), "i": G.u if last.t == 0 else G.o, "n": "%s  %s" % [num(last.p), nm(last.p)], "sub": "، ".join(names)}, 3.4)
func halftime(s: String) -> void:
	stop_play("half")
	G.menu = false
	G.title = s
	var v := panel(.62, s)
	big(v)
	if G.kind == "net":
		v.add_child(para("الشوط التاني بيبدأ لوحده بعد ثواني", 24, YEL))
		if not net.guest: get_tree().create_timer(7.0).timeout.connect(func():
			if not G or G.kind != "net" or G.mode != "half": return
			G.m.second()
			G.cut = true
			resume()
			snd.whistle()
			say("second", null, 2, 1.5))
		return stats(v)
	v.add_child(btn("كمّل الماتش", func():
		do_subs()
		G.m.second()
		G.cut = true
		resume()
		snd.whistle()
		say("second", null, 2, 1.5), true, 32))
	if G.kind != "star": v.add_child(btn("تبديلات", subs))
	if G.coach and not G.get("talk", false): # كلمة المدرب في غرفة اللبس
		var a: int = G.m.T[0].score
		var b: int = G.m.T[1].score
		v.add_child(small("كلمتك للاعيبة في غرفة اللبس"))
		var r := row([])
		for q in [["هدوء وتركيز", 0, .05, "اللاعيبة نزلوا هاديين"], ["هجوم يا رجالة!", 1, .02, "نزلوا ناويين يهاجموا"], ["اقفلوا الماتش", -1, .03, "نزلوا يقفلوا ورا"]]:
			r.add_child(btn(q[0], func():
				G.talk = true
				set_sty(q[1])
				for p in G.m.P: if p.t == 0: p.stam = minf(1.0, p.stam + q[2] + (.03 if (q[1] == 1 and a < b) or (q[1] == -1 and a > b) else 0.0))
				halftime(G.title)
				tip(q[3], 2.0), false, 22))
		v.add_child(r)
	stats(v)
func coach_bar() -> void: # شريط المدرب تحت: الخطة والسرعة والتبديلات، ونصيحة المساعد
	lab.cbar = HBoxContainer.new()
	lab.cbar.anchor_left = 1.0
	lab.cbar.anchor_right = 1.0
	lab.cbar.anchor_top = 1.0
	lab.cbar.anchor_bottom = 1.0
	lab.cbar.offset_right = -20
	lab.cbar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lab.cbar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	lab.cbar.offset_bottom = -14
	lab.cbar.add_theme_constant_override("separation", 8)
	lab.cst = []
	for q in [[-1, "دفاع"], [0, "متوازن"], [1, "هجوم"], [2, "ضغط عالي"]]:
		var b := btn(q[1], func():
			if not G or G.mode != "play": return
			set_sty(q[0])
			say("sty%d" % q[0], null, 1, 1.4)
			coach_paint(), false, 21)
		b.custom_minimum_size = Vector2(150 if q[0] == 2 else 118, 56)
		b.set_meta("v", q[0])
		lab.cst.append(b)
		lab.cbar.add_child(b)
	var sp := btn("السرعة ×1", func():
		if not G: return
		G.cspd = {1: 2, 2: 4, 4: 1}[int(G.cspd)]
		coach_paint(), false, 21)
	sp.custom_minimum_size = Vector2(156, 56)
	lab.cspd = sp
	lab.cbar.add_child(sp)
	var sb := btn("تبديلات", func():
		if not G or G.mode != "play": return
		stop_play("pause")
		subs(), false, 21)
	sb.custom_minimum_size = Vector2(120, 56)
	lab.cbar.add_child(sb)
	for b in lab.cbar.get_children(): glass(b)
	var kids: Array = lab.cbar.get_children()
	kids.reverse()
	for i in kids.size(): lab.cbar.move_child(kids[i], i) # الدفاع على اليمين
	hud.add_child(lab.cbar)
	lab.cbar.visible = false
	lab.ctip = btn("", func():
		if not G or G.mode != "play" or not lab.ctip.has_meta("i"): return
		stop_play("pause")
		subs(int(lab.ctip.get_meta("i"))), false, 21)
	glass(lab.ctip)
	lab.ctip.anchor_left = 1.0
	lab.ctip.anchor_right = 1.0
	lab.ctip.anchor_top = 1.0
	lab.ctip.anchor_bottom = 1.0
	lab.ctip.offset_right = -20
	lab.ctip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lab.ctip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	lab.ctip.offset_bottom = -84
	lab.ctip.visible = false
	hud.add_child(lab.ctip)
func coach_paint() -> void:
	if not G: return
	for b in lab.cst:
		var on: bool = int(b.get_meta("v")) == int(G.m.sty[0])
		var y := Ui.box(Color("#ff7a26") if on else Color(0, .06, .03, .72), 12)
		for x in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(x, y)
		for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, Color("#10202a") if on else Color.WHITE)
	lab.cspd.text = "السرعة ×%d" % int(G.cspd)
func coach_tick(dt: float) -> void: # مساعد المدرب: بيقولك مين تعبان أو مين واخد إنذار
	G.ctk -= dt
	if G.ctk > 0: return
	G.ctk = 1.0
	coach_paint()
	var m = G.m
	var left: int = 5 - m.T[0].subs - G.sq.size()
	var w = null
	var why := ""
	if left > 0 and m.T[0].bench.size():
		for p in m.P:
			if p.t != 0 or p.out or G.sq.any(func(q): return q.o == p): continue
			if p.stam < .42 and (w == null or p.stam < w.stam):
				w = p
				why = "تعبان، لياقته %d%%" % int(p.stam * 100)
		if w == null and m.clock > 50:
			for p in m.P: if p.t == 0 and not p.out and p.yel > 0 and p.role != "GK" and not G.sq.any(func(q): return q.o == p): 
				w = p
				why = "واخد إنذار، ممكن يتطرد"
	lab.ctip.visible = w != null
	if w:
		lab.ctip.text = "المساعد: %s %s\nدوس هنا علشان تغيّره" % [nm(w.p), why]
		lab.ctip.set_meta("i", m.P.find(w))
func fulltime() -> void:
	if G.done: return
	G.done = true
	if G.kind == "net": net.report()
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
	elif G.kind == "car":
		var gl := []
		for g in m.goals: if g.t == 0 and not g.own and g.p: gl.append(g.p.get("key", ""))
		var cupm: bool = modes.is_cup()
		modes.note = modes.played(sc, m.P.filter(func(p): return p.t == 0).map(func(p): return p.p.get("key", "")), gl, (G.u if w > 0 else G.o) if w != 0 else -1, G.hk.filter(func(k): return m.P.any(func(p): return p.t == 0 and p.p.get("key", "") == k) or G.out0.has(k)))
		x = modes.note
		if cupm and x.begins_with("إنت بطل"): G.trophy = "cupw"
		elif not cupm and modes.over() and modes.place() == 1: G.trophy = "chmp"
	elif G.kind == "star": x = star.finish(sc, G.st, m)
	elif G.kind in ["eco", "net"]: x = eco.finish(a, b, w)
	elif G.kind == "duo": x = "%s كسب!" % D.CLUBS[G.u if w > 0 else G.o].n
	elif G.kind == "chal":
		var n: int = modes.stars(chal, G)
		x = "★".repeat(n) + "☆".repeat(3 - n) + ("  " + G.cd.s[n - 1] if n else "  جرّب تاني")
	elif G.kind == "cup":
		st.cup_round({"g": sc, "w": G.u if w > 0 else G.o, "t": "ترجيح" if m.pk else ""})
		x = "خرجت من الكأس" if w < 0 else ("إنت بطل الكأس!" if S.cup.rounds[-1].size() == 1 else "اتأهلت!")
	var v := panel(.62, G.cd.n if G.kind == "chal" else "انتهى الماتش" if G.kind == "duo" else "كسبت!" if w > 0 else ("خسرت المرة دي" if w < 0 else "تعادل"))
	big(v)
	if x != "":
		v.add_child(para(x, 26, YEL))
		eco.lres = v.get_child(-1)
	v.add_child(btn("كمّل", leave, true, 32))
	for q in G.clips: # الأهداف اللي ينفع تتحفظ
		var kb := btn("احفظ هدف %s  %d' في الألبوم" % [q.n, q.m], func(): pass, false, 23)
		kb.pressed.connect(func():
			if kb.disabled: return
			kb.text = "اتحفظ" if alb.keep(q.f, q) else "محصلش حفظ، المساحة مش مسموحة"
			kb.disabled = true)
		v.add_child(kb)
	if G.kind in ["quick", "chal", "duo"]: v.add_child(btn("ماتش تاني" if G.kind != "chal" else "جرّب تاني", start))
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
	var v: Vector2 = pad.stick if pad.held("stick") else ((key_vec() if G.kind != "duo" else Vector2.ZERO) + gp.left()).limit_length(1.0)
	var w := world(v)
	var i = G.m.inp
	i.x = w.x
	i.z = w.y
	i.run = pad.held("run") != null or (Input.is_key_pressed(KEY_SHIFT) and G.kind != "duo") or gp.run()
	i.jock = (pad.held("through") != null or (Input.is_key_pressed(KEY_K) and G.kind != "duo") or gp.jock()) and G.m.sit() != "ball"
func on_down(k: String, f: Dictionary) -> void:
	if G and G.mode == "play" and f.sit == "ball" and k in ["pass", "through", "shoot"] and G.m.phase != "pens": G.chg = {"k": k, "t": 0.0}
func on_swipe(k: String, dir: String, v: Vector2, f: Dictionary) -> void:
	if not G or G.mode != "play": return
	read_input()
	var m = G.m
	var n = null
	if k in ["skill", "run"] and m.sit() == "ball": n = m.skill(SKD[dir])
	elif k == "pass":
		if f.sit == "ball": return
		var p = m.swap(xz(world(v)))
		n = nm(p.p) if p else null
	else: n = m.flick(k, dir, xz(world(Pad.V4[dir])))
	if n and not tut: tip(n, .8)
	if tut and n and k in ["run", "skill"]: tut.did("skill")
func on_up(k: String, f: Dictionary, sec: float) -> void:
	if not G or G.mode != "play": return
	read_input()
	var m = G.m
	if G.chg and G.chg.k == k:
		G.chg = null
		if m.sit() == "ball":
			if tut: tut.did(k)
			if m.phase == "restart" and m.rs.type == "free" and k == "shoot": G.fkt = t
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
	if not K.has(e.keycode) or G.kind == "duo": return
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
func draw_frame(f: PackedFloat32Array, dt: float, live := true, LK = null) -> void:
	if LK == null: LK = G.looks
	view.rig.fdt = clampf(dt, .001, .1)
	var b := Vector3(f[0], f[1], f[2])
	view.rig.BP = b
	view.set_ball(b)
	for i in 25:
		var j := 3 + i * 8
		if f[j] > 900: view.men[i].s.visible = false
		else: view.draw_man(i, i, live, f[j], f[j + 1], f[j + 2], LK[i], roundi(f[j + 3]), f[j + 4], f[j + 5], f[j + 6], f[j + 7], t)
	view.props(roundi(f[3 + 22 * 8 + 3]), f[3 + 22 * 8 + 7] > .5)
func _process(dt: float) -> void:
	t += dt
	if not view.rig: return
	quality(dt)
	gp.tick(dt)
	fk.tick(dt)
	dt = clampf(dt, .0005, .1)
	if not G:
		if alb.A: return alb.frame(dt)
		if scr == "padedit": pad.queue_redraw()
		return hero(dt)
	var m = G.m
	if G.mode in ["intro", "wait"]: return intro_frame(dt)
	if G.mode == "replay": return replay(dt)
	live_hud(G.mode == "play" and m.phase != "goal" or G.kind == "train")
	if G.mode == "play":
		read_input()
		if G.kind == "duo": gp.duo(dt)
		if tut: tut.tick(dt)
		if not G or G.mode != "play": return
		if G.hurt and m.phase in ["dead", "restart"] and m.T[0].subs < 5 and not m.P.has(G.hurt): G.hurt = null
		if G.hurt and m.phase in ["dead", "restart"] and not G.cutaway and not G.scn: # المصاب لازم يتبدّل
			var hi: int = m.P.find(G.hurt)
			G.hurt = null
			if hi >= 0 and m.T[0].subs + G.sq.size() < 5 and m.T[0].bench.size():
				stop_play("pause")
				return subs(hi)
		var tf = pad.held("shoot")
		if tf and tf.sit != "ball" and not tf.used and Time.get_ticks_msec() - tf.t > 230 and tf.far < 10:
			if m.sit() != "ball": m.tackle()
			tf.used = true
		if G.chg:
			G.chg.t += dt
			if m.sit() != "ball": G.chg = null
		pad.power = G.chg.t / .95 if G.chg else -1.0
		G.slow = maxf(0.0, G.slow - dt)
		if G.kind == "net" and (net.guest or net.stopped()):
			if net.guest and m.ev.size(): events()
		else: G.acc = minf(G.acc + dt * (1.0 if G.kind == "net" else spd()) * (.35 if G.slow > 0 else 1.0) * G.cspd, .12 * G.cspd)
		if G.coach: coach_tick(dt)
		while G and G.acc >= 1.0 / 60 and G.mode == "play" and not (G.kind == "net" and (net.guest or net.stopped())):
			G.acc -= 1.0 / 60
			m.step(1.0 / 60)
			G.fa = G.fb
			G.fb = m.frame()
			if G.kind == "net": net.stepped(m)
			if m.ev.size(): events()
			if G and G.mode == "play" and G.kind != "net" and m.phase in ["restart", "dead"] and (G.sq.size() or m.clock >= G.ais): do_subs()
			G.k += 1
			if G.k % 2 == 0:
				G.rec.append(G.fb)
				if G.rec.size() > 330: G.rec.pop_front()
		if G.cut: G.fa = G.fb
		if m.phase == "goal" and m.gT > 4.7 and not G.clipped:
			G.clipped = true
			if m.gTeam == 0 or G.kind == "duo":
				var e2: int = G.rec.size() - int(30 * (m.gT - 1.5))
				var g2: Dictionary = m.goals[-1]
				var s2 := [m.T[0].score, m.T[1].score]
				if not G.fkm and G.kind != "train": G.clips.append({"f": G.rec.slice(maxi(0, e2 - 135), maxi(4, e2)), "n": nm(g2.p) if g2.p else "", "m": g2.m, "sc": "%d - %d" % s2})
			if S.set.rep and not G.kind in ["train", "net"] and not G.fkm:
				var e: int = G.rec.size() - int(30 * (m.gT - .95))
				var clip: Array = G.rec.slice(maxi(0, e - 135), maxi(3, e))
				show.drop()
				show.wipe(func():
					if not G or G.mode != "play": return
					stop_play("replay")
					G.rp = {"f": clip, "t": 0.0, "p": 0}
					ce = Vector3.INF
					tip("", 0)
					show.put("rep", {"c": Color(G.K[m.gTeam].c1)}))
		if m.phase != "goal": G.clipped = false
		pad.sit = m.sit()
		fk_flow(dt)
		if not G or G.mode != "play": return
		if m.clock > 70 and G.k % 120 == 0 and not G.cd.has("op") and not G.kind in ["duo", "net"]:
			var df: int = m.T[1].score - m.T[0].score
			m.sty[1] = (2 if m.clock > 80 else 1) if df < 0 else (-1 if df > 0 else 0)
		follow(dt)
		if G.toast > 0:
			G.toast -= dt
			if G.toast <= 0: tip("", 0)
		var s := [m.T[0], m.T[1]]
		lab.sc.text = "%d - %d" % [s[0].score, s[1].score]
		var e: int = [0, 45, 90, 105, 120][m.half]
		lab.png.visible = G.kind == "net" and net.ping >= 0
		if lab.png.visible and G.k % 30 == 0:
			lab.png.text = "%d ms" % net.ping
			lab.png.add_theme_color_override("font_color", Color("#8fe07a") if net.ping < 180 else (YEL if net.ping < 320 else Color("#ff8a70")))
		lab.clk.text = "ترجيح" if m.pk else ("%d+%d" % [e, ceili(m.clock - e)] if m.clock > e else "%d:%02d" % [int(m.clock), int(fmod(m.clock, 1.0) * 60)])
	var v := blend(G.fa, G.fb, clampf(G.acc * 60, 0, 1))
	if G.cut:
		G.cut = false
		ce = Vector3.INF
		foc = {}
	if G.kind == "net" and net.guest: net.predict(v, dt)
	camera(v, dt)
	draw_frame(v, dt)
	if G.scn: # اللي واقف قدام الكاميرا يختفي
		for i in 22:
			if Vector2(v[3 + i * 8] - view.cam.position.x, v[4 + i * 8] - view.cam.position.z).length() < 1.9: view.men[i].s.visible = false
		scene_tick(dt)
	if G.cutaway:
		G.cutaway.t -= dt
		if G.cutaway.t <= 0 or m.phase == "play":
			G.cutaway = null
			ce = Vector3.INF
	G.sing = G.get("sing", 0.0) - dt
	if G.sing < -14.0:
		G.sing = randf_range(14, 26)
		snd.song = "chant2" if snd.song == "chant1" else "chant1"
	snd.want = .2 + m.exc * .55
	snd.sing = (.26 + m.exc * .3) if G.sing > 0 and G.mode == "play" else 0.0
	view.excite(1.0 if m.phase == "goal" else clampf(.12 + m.exc * .9 + (.2 if G.sing > 0 else 0.0), 0, 1))
	marks(v)
	lab.radar.queue_redraw()
	pad.modulate.a = move_toward(pad.modulate.a, .0 if G.scn else (.15 if G.cutaway else 1.0), dt * 5)
	if G.cutaway or G.scn: lab.radar.visible = false
func quality(dt: float) -> void: # لو الموبايل بيسخن أو بيبطّأ ننزّل دقة الرسم لوحدها
	if not G or G.mode != "play": return
	fps[0] += dt
	fps[1] += 1
	if fps[0] < 2.5: return
	var f: float = fps[1] / fps[0]
	fps = [0.0, 0]
	if f < 44 and res > .5: res = maxf(.5, res - .1)
	elif f > 57 and res < top_res(): res = minf(top_res(), res + .04)
	if absf(get_viewport().scaling_3d_scale - res) > .01: get_viewport().scaling_3d_scale = res
func at(v: PackedFloat32Array, p) -> Vector3:
	var j: int = 3 + G.m.P.find(p) * 8
	return Vector3(v[j], 0, v[j + 1])
func camera(v: PackedFloat32Array, dt: float) -> void:
	var m = G.m
	var rt = m.rs if m.phase == "restart" else null
	if rt and rt.type == "free" and fkc == null and Vector2(m.T[rt.team].dir * Sim.PL - m.b.x, m.b.z).length() < 34 and not (rt.team == 0 and fk.skip) and not G.cutaway and not G.scn:
		var q := Vector3(m.T[rt.team].dir * Sim.PL, 0, 0)
		var bb := Vector3(m.b.x, 0, m.b.z)
		var dd := (q - bb).normalized()
		fkc = {"e": bb - dd * 6.8 + Vector3(0, 2.5, 0) + dd.cross(Vector3.UP) * .9, "g": q + Vector3(0, 1.1, 0), "t": 1.1}
		ce = Vector3.INF
	if fkc:
		if m.phase != "restart" and not m.shot: fkc.t -= dt
		if fkc.t <= 0 or (m.phase == "restart" and (m.rs.type != "free" or (m.rs.team == 0 and fk.skip))) or (m.phase == "goal" and m.gT > .7):
			fkc = null
			ce = Vector3.INF
			foc = {}
		elif not G.cutaway:
			fw = Vector2(signf(fkc.g.x), 0)
			return eye(fkc.e, fkc.g, .66, dt, 8)
	var pen: bool = (rt != null and rt.type in ["pen", "shoot"]) or m.phase in ["pens", "penwait"]
	var far := Vector2(m.recv.x - m.b.x, m.recv.z - m.b.z).length() if not m.owner and m.recv and m.phase == "play" else 0.0
	var want := 0.0 if m.owner or m.phase != "play" else clampf(maxf(0, v[1] - 2) * .035 + maxf(0, far - 18) * .011, 0, .22)
	G.fx += (want - G.fx) * (1 - exp(-dt * 1.8))
	if m.phase == "goal" and m.gT > .75 and m.gBy:
		var s := at(v, m.gBy)
		var d: int = m.T[m.gTeam].dir
		var zz: float = signf(s.z) if s.z else 1.0
		if m.gT < 3.3: # ماشيين قدام اللي سجّل وهو بيجري
			var a: float = v[3 + m.P.find(m.gBy) * 8 + 2] + .42 * -d * zz
			return eye(s + Vector3(sin(a), 0, cos(a)) * (6.4 - m.gT * .35) + Vector3(0, 1.0, 0), s + Vector3(0, .82, 0), .6, dt, 6.5)
		if G.get("gc") != m.gTeam + m.T[m.gTeam].score * 2: # قطعة على المدرج
			G.gc = m.gTeam + m.T[m.gTeam].score * 2
			ce = Vector3.INF
		return eye(s + Vector3(-d * 11.0, 2.2 + (m.gT - 3.3) * .8, -zz * 7.0), s + Vector3(d * 4.0, 3.2, zz * 3.0), .8, dt, 9.0)
	if G.scn: return scene_cam(v, dt)
	if G.cutaway:
		var p = G.cutaway.p
		var s := at(v, p)
		var a: float = v[3 + m.P.find(p) * 8 + 2] + .45
		var q: float = 1.0 - G.cutaway.t / G.cutaway.T
		view.look_from(s + Vector3(sin(a), 0, cos(a)) * lerpf(3.9, 3.2, q) + Vector3(0, 1.62, 0), s + Vector3(0, 1.36 * p.p.look.h, 0), .5)
		return
	if pen:
		var d: int = m.T[m.pt if m.pk else (m.rs.team if m.rs else 0)].dir
		fw = Vector2(d, 0)
		return eye(Vector3(d * (Sim.PL - 18.5), 2.9, 0), Vector3(d * Sim.PL, 1, 0), .62, dt, 6)
	# مربوطة بالكورة بنابض هادي، واتجاهها ثابت
	var o = m.owner
	var own := 0
	if o: own = 1 if o.t == 0 else -1
	elif m.recv: own = 1 if m.recv.t == 0 else -1
	var z: float = [.84, 1.0, 1.2][S.set.zoom] * (1 + G.fx * .9) * (1.0 - .1 * smoothstep(26, 42, absf(v[0])))
	var tx := clampf(v[0] + (3.5 if own > 0 else (-2.5 if own < 0 else 0.0)) + (o.vx * .45 if o else clampf(m.b.vx * .18, -4, 4)), -47, 47)
	var tz := clampf(v[2] + (o.vz * .3 if o else clampf(m.b.vz * .15, -3, 3)), -33, 33)
	if m.lock and not m.lock.out: # الكاميرا تفضل شايفة النجم
		var sp := at(v, m.lock)
		tx = clampf(lerpf(tx, sp.x, .42), sp.x - 24, sp.x + 24)
		tz = lerpf(tz, sp.z, .42)
	if foc.is_empty(): foc = {"x": tx, "z": tz, "vx": 0.0, "vz": 0.0, "b": 0.0}
	var side: bool = S.set.cam == 1 or G.kind == "duo" or (G.coach and S.set.cam == 3)
	var w := 3.4 if side else 3.9
	var h := minf(dt, .05)
	for q in [["x", "vx", tx], ["z", "vz", tz]]:
		foc[q[1]] += (-2 * w * foc[q[1]] - w * w * (foc[q[0]] - q[2])) * h
		foc[q[0]] += foc[q[1]] * h
	if side:
		fw = Vector2(0, -1)
		eye(Vector3(foc.x * .93, 12.6 * z, foc.z * .74 + 35.0 * z), Vector3(foc.x, 1.1, foc.z * .9 - .6), .43, dt, 60)
	else:
		fw = Vector2(1, 0)
		var bk := clampf(foc.x - at(v, m.ctrl).x - 7, 0, 11) if m.ctrl and not m.ctrl.out else 0.0
		foc.b += (bk - foc.b) * (1 - exp(-dt * 1.6))
		var lowc: bool = S.set.cam == 3
		var R: float = (12.5 if lowc else 18.0) * z + foc.b
		eye(Vector3(foc.x - R, (5.6 if lowc else 13.5) * z + foc.b * .35, foc.z * .92), Vector3(foc.x + (6.0 if lowc else 4.5), .5, foc.z * .96), .72 if lowc else .62, dt, 60)
func marks(v: PackedFloat32Array) -> void:
	view.marks_begin()
	var m = G.m
	var c = m.ctrl
	lab.name.visible = false
	lab.own.visible = false
	var ow = m.owner
	if ow and ow != c and not ow.out and m.phase != "goal" and G.mode == "play" and not G.cutaway and not G.scn: tag(lab.own, at(v, ow) + Vector3(0, 2.15 * ow.p.look.h, 0), ow)
	if c and not c.out and m.phase != "goal" and G.mode == "play" and not G.cutaway and not G.scn and not fk.on:
		var p := at(v, c)
		var h: float = c.p.look.h
		view.mark("ring", p + Vector3(0, .03, 0), 1.0, YEL)
		view.mark("tri", p + Vector3(0, 2.1 * h + sin(t * 5) * .04, 0), 1.0, YEL)
		var gr: Array = m.grips(0)
		if m.inp.run and m.sit() == "opp" and m.owner: # الدايرة بتقفل عليه كل ما تقرّب تاخدها
			view.mark("ring", at(v, m.owner) + Vector3(0, .03, 0), lerpf(1.55, .55, clampf(gr[0], 0, 1)), Color("#ff7a1c").lerp(Color("#ff2a1c"), clampf(gr[0], 0, 1)))
			if not S.set.get("prt", 0) and G.kind != "train":
				S.set.prt = 1
				tip("خليك لازق فيه: الدايرة تقفل والكورة تبقى ليك", 4.0)
		elif gr[1] > .12: view.mark("ring", p + Vector3(0, .035, 0), lerpf(1.7, .7, clampf(gr[1], 0, 1)), Color("#ff2a1c"))
		if not m.hum.is_empty() and m.hum[1].ctrl and not m.hum[1].ctrl.out: # اللاعب التاني
			var p2 := at(v, m.hum[1].ctrl)
			view.mark("ring", p2 + Vector3(0, .03, 0), 1.0, CYAN)
			view.mark("tri", p2 + Vector3(0, 2.1 * m.hum[1].ctrl.p.look.h + sin(t * 5) * .04, 0), 1.0, CYAN)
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
			tag(lab.name, q, c)
	view.marks_end()
func tag(l: Label, q: Vector3, p) -> void:
	if view.cam.is_position_behind(q): return
	var tp = G.get("trp")
	l.text = ("%s  %s" % [num(p.p), nm(p.p)]).strip_edges()
	if tp and tp[0] == p and t < tp[2]: l.text += fx("  ★ " + D.TR[tp[1]][0])
	l.reset_size()
	l.visible = true
	l.position = view.cam.unproject_position(q) - hud.position - Vector2(l.size.x * .5, l.size.y)
	l.position.x = clampf(l.position.x, 4, maxf(4, hud.size.x - l.size.x - 4))
func live_hud(on: bool) -> void: # الأزرار والرادار بيختفوا في الاحتفال والإعادة
	pad.on = on and G.mode == "play" and not fk.on and not G.get("menu", false) and not G.coach
	lab.cbar.visible = on and G.coach and G.mode == "play"
	lab.sty.visible = not G.coach
	if not lab.cbar.visible: lab.ctip.visible = false
	lab.radar.visible = on and G.kind != "train" and not fk.on
	lab.radar.anchor_left = .1 if G.coach else .43
	lab.radar.anchor_right = lab.radar.anchor_left
	lab.corner.visible = on
	lab.sc.get_parent().visible = G.kind != "train" and (on or G.mode == "play")
func replay(dt: float) -> void: # ثلاث زوايا: جانبية، ورا الجون، وبطيئة لازقة في الكورة
	var r = G.rp
	live_hud(false)
	if not r: return
	if not r.has("said") and r.p == 1:
		r.said = true
		if not snd.speaking(): say("replay", null, 1, 0.0)
	var n: int = r.f.size() - 1
	r.t += dt * 30 * [1.0, .55, .38][r.p]
	if n < 3: return end_replay()
	if r.t >= n:
		if r.p == 2: return end_replay()
		r.p += 1
		r.t = maxf(0, n - [0, 72, 46][r.p])
		ce = Vector3.INF
	var i := int(r.t)
	var f := blend(r.f[i], r.f[mini(n, i + 1)], r.t - i)
	var s := signf(r.f[n][0]) if r.f[n][0] else 1.0
	var b := Vector3(f[0], f[1], f[2])
	match r.p:
		0: eye(Vector3(b.x * .8 + s * 6, 5.5, 41), Vector3(b.x + s * 2, 1.2, b.z * .8), .34, dt, 5)
		1: eye(Vector3(s * (Sim.PL + 7.5), 3.4, -b.z * .25 + 2.5), Vector3(b.x, .9 + b.y * .5, b.z), .62, dt, 6)
		2: eye(Vector3(b.x - s * 4.6, 1.5 + b.y * .4, b.z + 3.2), b + Vector3(s * 2.5, .35, 0), .72, dt, 9)
	view.marks_begin()
	view.marks_end()
	lab.name.visible = false
	lab.own.visible = false
	view.excite(.6)
	snd.want = .5
	draw_frame(f, dt * .5)
func end_replay() -> void:
	if not G or not G.rp or G.mode != "replay": return
	G.mode = "wait2"
	show.drop()
	show.wipe(func():
		if not G: return
		G.rp = null
		view.calm()
		G.m.afterGoal()
		G.mode = "play"
		G.cut = true
		G.fb = G.m.frame()
		G.fa = G.fb)
func _input(e: InputEvent) -> void:
	if G and G.scn and G.mode == "play" and e.is_pressed() and not e.is_echo() and (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventJoypadButton or (e is InputEventKey and e.keycode in [KEY_SPACE, KEY_ENTER])): scene_skip()
	if G and G.m.phase == "goal" and G.mode == "play" and e is InputEventScreenTouch:
		if e.pressed: jt[e.index] = e.position
		elif jt.has(e.index):
			var d: Vector2 = e.position - jt[e.index]
			jt.erase(e.index)
			if d.length() > 36: celebrate(Pad.dir4(d))
	if not G or not ((e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed)): return
	if G.mode == "replay": end_replay()
	elif G.mode == "intro" and G.it > .6: end_intro()

# ---------- خلفية القوائم ----------
func hero(dt: float) -> void:
	var sw := sin(t * .25) * .35
	view.rig.fdt = dt
	view.rig.BP = Vector3(.42, .13, .62)
	view.marks_begin()
	view.marks_end()
	view.excite(.25)
	var k := "%d%s%d%s%s%d" % [S.me, S.k1, S.op, S.k2, scr + str(eco.P.v if eco.P else 0) + str(ed) + "_" + str(edp) + str(hash(star.draft) if star.draft else 0), hash(kind)]
	if not has_meta("hk") or get_meta("hk") != k:
		set_meta("hk", k)
		var mk := func(c: int, i: int, kt: String):
			var p = D.CLUBS[c].squad[Store.line(c).xi[i]]
			return view.look(p, Store.kit(c, "g" if p.pos == "GK" else kt), BOOT[(int(p.id) * 7) % 6])
		if scr == "pre":
			var o := foe()
			var ks := Store.kits(S.me, S.k1, o, S.k2 if kind == "quick" else "h")
			set_meta("hl", [mk.call(S.me, 9, ks[0]), mk.call(o, 9, ks[1])])
		elif scr in ["star", "startab"]:
			var sp: Dictionary = S.star.p if S.star else star.draft
			set_meta("hl", [view.look(sp, Store.kit(S.me, "h"), BOOT[3])])
		elif scr == "editp": set_meta("hl", [view.look(D.CLUBS[ed].squad[edp], Store.kit(ed, "g" if D.CLUBS[ed].squad[edp].pos == "GK" else "h"), BOOT[(int(D.CLUBS[ed].squad[edp].id) * 7) % 6])])
		elif scr == "edit": set_meta("hl", [mk.call(ed, 9, "h"), mk.call(ed, 10, "h"), mk.call(ed, 0, "h")])
		else: set_meta("hl", [mk.call(S.me, 9, S.k1), mk.call(S.me, 10, S.k1), mk.call(S.me, 0, "h")])
	var L: Array = get_meta("hl")
	if eco.inn and scr in ECO and not scr in ["home", "power"]: # الشاشات الكاملة: الملعب فاضي وراها
		view.hide_from(0)
		view.set_ball(Vector3(0, .13, 0), .13, false)
		view.look_from(Vector3(sw * 8.0, 5.0, 24.0), Vector3(0, 1.0, -8.0), .7)
		return
	var P := [[0.0, .7, .35 * sin(t * .5)]] if L.size() == 1 else [[-.62, 0.0, .28], [.62, 0.0, -.28]] if L.size() == 2 else [[0.0, .25, 0.0], [-.95, -.35, .22], [.95, -.35, -.22]]
	for i in L.size(): view.draw_man(i, "h%d" % i, false, P[i][0], P[i][1], P[i][2], L[i], 20, 0.0, float(i), 0.0, 0.0, t)
	view.hide_from(L.size())
	view.set_ball(Vector3(.42, .13, .62), .13, L.size() == 3)
	view.look_from(Vector3(sw, 1.25, 4.5), Vector3(0, .98, 0), .62, -.5 if scr in ["home", "power", "pre", "edit", "editp", "star"] else 0.0, 0.0)
