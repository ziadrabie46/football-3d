extends Control
# ألبوم الأهداف: كل هدف متسجّل حركة، فبتلف حواليه بالكاميرا زي ما تحب
const D = preload("res://scripts/data.gd")
const Store = preload("res://scripts/store.gd")
const IDX := "user://goals.json"
const CAMS := [["جانبية", .0, .16, 26.0], ["ورا الجون", 1.57, .22, 15.0], ["من فوق", .5, 1.1, 30.0], ["جنب الكورة", .9, .12, 7.0]]
var M
var A = null # الهدف الشغال
var fin := {}
var pin := 0.0
static func list() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string(IDX)) if FileAccess.file_exists(IDX) else []
	return Store.whole(d) if d is Array else []
static func store(l: Array) -> void:
	var f := FileAccess.open(IDX, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(l))
static func pack(fr: Array) -> PackedByteArray: # كل رقم بقى 16 بت، وبعدها ضغط
	var n: int = fr[0].size()
	var b := PackedByteArray()
	b.resize(fr.size() * n * 2)
	for i in fr.size():
		var f: PackedFloat32Array = fr[i]
		for j in n: b.encode_half((i * n + j) * 2, f[j])
	return b.compress(FileAccess.COMPRESSION_DEFLATE)
static func unpack(b: PackedByteArray, n: int, w: int) -> Array:
	var r := b.decompress(n * w * 2, FileAccess.COMPRESSION_DEFLATE)
	var o := []
	for i in n:
		var f := PackedFloat32Array()
		f.resize(w)
		for j in w: f[j] = r.decode_half((i * w + j) * 2)
		o.append(f)
	return o
func keep(clip: Array, g: Dictionary) -> bool: # بعد الماتش
	if clip.size() < 4: return false
	var G: Dictionary = M.G
	var id := int(Time.get_unix_time_from_system() * 10)
	var fl := "user://goal_%d.bin" % id
	var f := FileAccess.open(fl, FileAccess.WRITE)
	if not f: return false
	f.store_buffer(pack(clip))
	f.close()
	var l := list()
	l.push_front({"f": fl, "k": clip.size(), "w": clip[0].size(), "n": g.n, "m": g.m, "a": G.u, "b": G.o, "sc": g.sc, "K": G.K, "d": Time.get_date_string_from_system(), "pl": G.m.P.map(func(p): return {"look": p.p.look, "num": p.p.num, "pos": p.role, "id": p.p.id}), "time": M.S.set.time, "wet": G.m.wet, "place": M.S.set.place})
	while l.size() > 24:
		var o: Dictionary = l.pop_back()
		DirAccess.remove_absolute(o.f)
	store(l)
	return true
func scr_alb() -> void:
	close()
	var v: VBoxContainer = M.panel(.7, "ألبوم أهدافك")
	var l := list()
	if l.is_empty(): v.add_child(M.para("لسه مفيش أهداف. بعد أي ماتش تسجّل فيه، دوس «احفظ» جنب الهدف.", 24))
	for q in l:
		var c: String = "%s ضد %s" % [D.CLUBS[int(q.a) % D.CLUBS.size()].n, D.CLUBS[int(q.b) % D.CLUBS.size()].n]
		v.add_child(M.row([M.btn("%s  %d'   %s\n%s   %s" % [q.n, int(q.m), q.sc, c, q.d], play.bind(q), false, 21), M.btn("امسح", func():
			var x := list().filter(func(y): return y.f != q.f)
			DirAccess.remove_absolute(q.f)
			store(x)
			M.go("alb"), false, 20)]))
		v.get_child(-1).get_child(1).size_flags_horizontal = Control.SIZE_SHRINK_END
		v.get_child(-1).get_child(1).custom_minimum_size.x = 130
	v.add_child(M.btn("رجوع", M.go.bind("home"), true))
func play(q: Dictionary) -> void:
	var raw := FileAccess.get_file_as_bytes(q.f)
	if raw.is_empty(): return
	var L := []
	for i in q.pl.size():
		var p: Dictionary = q.pl[i]
		var tm := 0 if i < 11 else 1
		L.append(M.view.look(p, q.K[(2 if p.pos == "GK" else 0) + tm], M.BOOT[(int(p.id) * 7) % 6], M.GLOVE[int(p.id) % 4]))
	for i in 3: L.append(M.ref_look(q.K, i))
	A = {"q": q, "f": unpack(raw, int(q.k), int(q.w)), "L": L, "t": 0.0, "v": 1.0, "run": true, "yaw": CAMS[0][1], "pit": CAMS[0][2], "r": CAMS[0][3], "at": Vector3.INF}
	M.view.set_place(int(q.place), q.wet)
	M.view.set_time(int(q.time))
	M.view.set_crowd(q.K[0].c1, q.K[0].c2, q.K[1].c1, q.K[1].c2)
	M.clear()
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 10)
	M.root.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	h.offset_top = -86
	h.offset_bottom = -18
	h.offset_left = 20
	h.offset_right = -20
	var pb: Button = M.btn("وقّف", func(): pass, true, 24)
	pb.pressed.connect(func():
		A.run = not A.run
		pb.text = "وقّف" if A.run else "شغّل")
	h.add_child(pb)
	var sb: Button = M.btn("بطيء", func(): pass, false, 24)
	sb.pressed.connect(func():
		A.v = .35 if A.v > .9 else 1.0
		sb.text = "بطيء" if A.v > .9 else "عادي")
	h.add_child(sb)
	for c in CAMS: h.add_child(M.btn(c[0], func():
		A.yaw = c[1]
		A.pit = c[2]
		A.r = c[3], false, 22))
	h.add_child(M.btn("رجوع", M.go.bind("alb"), false, 24))
	var t: Label = M.text("اسحب علشان تلف بالكاميرا، وقرّب بصباعين", 22)
	M.root.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	t.offset_top = 16
func close() -> void:
	A = null
	fin.clear()
func _input(e: InputEvent) -> void:
	if A == null: return
	if e is InputEventScreenTouch:
		if e.pressed: fin[e.index] = e.position
		else: fin.erase(e.index)
		pin = 0.0
	elif e is InputEventScreenDrag and fin.has(e.index):
		if fin.size() == 1 and e.position.y < M.root.size.y - 90:
			A.yaw -= e.relative.x * .006
			A.pit = clampf(A.pit + e.relative.y * .005, .04, 1.45)
		fin[e.index] = e.position
		if fin.size() == 2:
			var d: float = fin.values()[0].distance_to(fin.values()[1])
			if pin > 0: A.r = clampf(A.r * pin / maxf(d, 1.0), 3.5, 55.0)
			pin = d
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: A.r = clampf(A.r * (.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), 3.5, 55.0)
func frame(dt: float) -> void:
	var n: int = A.f.size() - 1
	if A.run: A.t += dt * 30 * A.v
	if A.t >= n + 20: A.t = 0.0
	var i := mini(int(A.t), n)
	var f: PackedFloat32Array = M.blend(A.f[i], A.f[mini(n, i + 1)], clampf(A.t - i, 0, 1))
	var b := Vector3(f[0], maxf(.6, f[1]), f[2])
	A.at = b if A.at == Vector3.INF or A.t < 1 else A.at.lerp(b, 1.0 - exp(-dt * 6.0))
	var s := signf(A.f[n][0]) if A.f[n][0] else 1.0
	var o: Vector3 = Vector3(sin(A.yaw) * cos(A.pit) * s, sin(A.pit), cos(A.yaw) * cos(A.pit)) * A.r
	M.view.marks_begin()
	M.view.marks_end()
	M.view.excite(.5)
	M.view.look_from(A.at + o, A.at, .6)
	M.draw_frame(f, dt * A.v if A.run else .001, true, A.L)
