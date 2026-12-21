extends Control
# الضربات الحرة والبلنتيات: ارسم مسار الكورة بصباعك لحد الجون
const Sim = preload("res://scripts/sim.gd")
const YEL := Color("#ff7a26")
var M
var on := false
var skip := false
var pts := PackedVector2Array()
var tms: Array = []
var ghost := PackedVector2Array()
var gt := 0.0
var id := -1
var cur := Vector2(2.4, 1.5) # مؤشر الدراع
var curl := 0.0
var chg := -1.0
func dist() -> float:
	var m = M.G.m
	return Vector2(m.T[0].dir * Sim.PL - m.b.x, m.b.z).length()
func ready_() -> bool:
	if not M.G or M.G.mode != "play": return false
	var m = M.G.m
	return m.phase == "restart" and m.rs.team == 0 and (m.lock == null or m.rs.tk == m.lock) and m.rs.type in ["free", "pen", "shoot"] and not m.rs.tk.w and (dist() < 34.0)
func tick(dt: float) -> void:
	gt -= dt
	var r := ready_()
	if not r: skip = false
	var was := on
	on = r and not skip
	if was and not on:
		pts.clear()
		id = -1
		chg = -1.0
	visible = on or gt > 0
	if visible: queue_redraw()
func skip_box() -> Rect2: return Rect2(size.x * .5 - 130, size.y - 78, 260, 60)
func _input(e: InputEvent) -> void:
	if not on: return
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position - global_position
		if e.pressed and id < 0:
			if M.G.m.rs.type == "free" and skip_box().has_point(p):
				skip = true
				M.tip("وجّه ومرّر", 2)
				return
			id = e.index
			pts = PackedVector2Array([p])
			tms = [Time.get_ticks_msec()]
		elif not e.pressed and e.index == id:
			id = -1
			shoot()
	elif e is InputEventScreenDrag and e.index == id:
		var p: Vector2 = e.position - global_position
		if p.distance_to(pts[-1]) > 5:
			pts.append(p)
			tms.append(Time.get_ticks_msec())
func to_goal(p: Vector2) -> Vector2: # نقطة الشاشة على مستوى الجون: (z, y)
	var c: Camera3D = M.view.cam
	var q: Vector2 = p + M.hud.position
	var o := c.project_ray_origin(q)
	var n := c.project_ray_normal(q)
	var X: float = M.G.m.T[0].dir * Sim.PL
	if absf(n.x) < .001 or (X - o.x) / n.x < 0: return Vector2(0, 1.2)
	var h := o + n * ((X - o.x) / n.x)
	return Vector2(clampf(h.z, -8, 8), clampf(h.y, .15, 4.2))
func shoot() -> void:
	if pts.size() < 3 or pts[0].distance_to(pts[-1]) < size.y * .1:
		pts.clear()
		return
	var a := pts[0]
	var b := pts[-1]
	var ch := b - a
	var side := Vector2(-ch.y, ch.x).normalized() # يمين اتجاه الرسمة
	var dev := 0.0
	var ln := 0.0
	for i in pts.size():
		var d := (pts[i] - a).dot(side)
		if absf(d) > absf(dev): dev = d
		if i: ln += pts[i].distance_to(pts[i - 1])
	var sec := maxf(.05, (tms[-1] - tms[0]) / 1000.0)
	var pw := clampf((ln / size.y / sec - .5) / 2.4, 0.0, 1.0)
	ghost = pts.duplicate()
	gt = .9
	var t := to_goal(b)
	if side.x < 0: dev = -dev # نخليها يمين الشاشة
	go(t, dev / ch.length() * dist() * .8, pw)
	pts.clear()
func go(t: Vector2, sag: float, pw: float) -> void:
	var m = M.G.m
	if m.fkick(t.x, t.y, sag * m.T[0].dir, pw):
		if m.rs.type == "free": M.G.fkt = M.t
		Input.vibrate_handheld(20)
func joy(dt: float, l: Vector2, r: Vector2, held: bool) -> void: # الدراع: العصاية تنشّن، واليمين يلف، والتسديد قوة
	if not on: return
	cur.x = clampf(cur.x + l.x * dt * 5.0, -4.2, 4.2)
	cur.y = clampf(cur.y - l.y * dt * 3.0, .2, 3.2)
	curl = lerpf(curl, r.x * 3.0, minf(1.0, dt * 6.0))
	if held: chg = minf(1.0, maxf(0.0, chg) + dt / 1.1)
	elif chg >= 0:
		go(Vector2(cur.x * M.G.m.T[0].dir, cur.y), curl, chg)
		chg = -1.0
func line(a: PackedVector2Array, c: Color) -> void:
	if a.size() < 2: return
	draw_polyline(a, Color(0, 0, 0, c.a * .5), 13.0, true)
	draw_polyline(a, c, 7.0, true)
func _draw() -> void:
	if gt > 0: line(ghost, Color(YEL, gt))
	if not on: return
	line(pts, YEL)
	if pts.size(): draw_circle(pts[-1], 13, Color.WHITE)
	var f: Font = M.bold
	var s := "ارسم مسار الكورة لحد الجون"
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
	if pts.is_empty():
		draw_rect(Rect2(size.x * .5 - w * .5 - 20, 80, w + 40, 50), Color(.96, .97, .93, .95))
		draw_string(f, Vector2(size.x * .5 - w * .5, 115), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#0d1518"))
		if M.G.m.rs.type == "free":
			var r := skip_box()
			draw_rect(r, Color(0, .06, .03, .6))
			draw_string(f, Vector2(r.position.x, r.position.y + 40), "مرّر بدل التسديد", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 24, Color.WHITE)
	if M.gp.live():
		var c: Camera3D = M.view.cam
		var q: Vector2 = c.unproject_position(Vector3(M.G.m.T[0].dir * Sim.PL, cur.y, cur.x * M.G.m.T[0].dir)) - M.hud.position
		draw_arc(q, 18, 0, TAU, 30, YEL, 4.0, true)
		draw_line(q, q + Vector2(curl * 14.0, 0), YEL, 4.0)
		if chg >= 0: draw_rect(Rect2(size.x * .4, size.y - 40, size.x * .2 * chg, 12), YEL)
