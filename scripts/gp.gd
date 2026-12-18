extends Node
# دراع التحكم: اللعب والقوايم
const Pad = preload("res://scripts/pad.gd")
const MAP := {JOY_BUTTON_A: "pass", JOY_BUTTON_B: "shoot", JOY_BUTTON_Y: "through", JOY_BUTTON_X: "skill"}
var M
var was := {}
var fs := {}
var rs0 := false
var foc: Button
var rep := 0.0
var last := -99999
func live() -> bool: return Input.get_connected_joypads().size() > 0 and Time.get_ticks_msec() - last < 20000
func dev() -> int: return Input.get_connected_joypads()[0]
static func dead(v: Vector2) -> Vector2: return Vector2.ZERO if v.length() < .18 else v.limit_length(1.0)
func left() -> Vector2: return Vector2.ZERO if not p1_pad() else dead(Vector2(Input.get_joy_axis(dev(), JOY_AXIS_LEFT_X), Input.get_joy_axis(dev(), JOY_AXIS_LEFT_Y))) if Input.get_connected_joypads().size() else Vector2.ZERO
func right() -> Vector2: return dead(Vector2(Input.get_joy_axis(dev(), JOY_AXIS_RIGHT_X), Input.get_joy_axis(dev(), JOY_AXIS_RIGHT_Y))) if Input.get_connected_joypads().size() else Vector2.ZERO
func run() -> bool: return p1_pad() and Input.get_connected_joypads().size() > 0 and (Input.is_joy_button_pressed(dev(), JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(dev(), JOY_AXIS_TRIGGER_RIGHT) > .4)
func jock() -> bool: return p1_pad() and Input.get_connected_joypads().size() > 0 and (Input.is_joy_button_pressed(dev(), JOY_BUTTON_LEFT_SHOULDER) or Input.get_joy_axis(dev(), JOY_AXIS_TRIGGER_LEFT) > .4)
func edge(b: int) -> int: # 1 اتضغط، -1 اتساب
	var n := Input.is_joy_button_pressed(dev(), b)
	var o: bool = was.get(b, false)
	was[b] = n
	if n and not o: last = Time.get_ticks_msec()
	return int(n) - int(o)
# ---------- اللاعب التاني
var w2 := {}
var f2 := {}
var c2 = null
var r2 := false
func dev2() -> int: # الدراع التاني، أو الأول لو صاحب الجهاز بيلعب باللمس. -1 كيبورد
	var l := Input.get_connected_joypads()
	return l[1] if l.size() > 1 else (l[0] if l.size() == 1 else -1)
func p1_pad() -> bool: return not (M.G and M.G.kind == "duo") or Input.get_connected_joypads().size() > 1
const K2 := {"pass": KEY_J, "through": KEY_K, "shoot": KEY_L, "skill": KEY_SPACE}
func b2(k: String) -> bool:
	var d := dev2()
	if d < 0: return Input.is_physical_key_pressed(K2[k])
	for b in MAP: if MAP[b] == k: return Input.is_joy_button_pressed(d, b)
	return false
func duo(dt: float) -> void:
	var m = M.G.m
	var d := dev2()
	var l: Vector2 = M.key_vec() if d < 0 else dead(Vector2(Input.get_joy_axis(d, JOY_AXIS_LEFT_X), Input.get_joy_axis(d, JOY_AXIS_LEFT_Y)))
	var r := Vector2.ZERO if d < 0 else dead(Vector2(Input.get_joy_axis(d, JOY_AXIS_RIGHT_X), Input.get_joy_axis(d, JOY_AXIS_RIGHT_Y)))
	m.cx(1)
	var w: Vector2 = M.world(l)
	m.inp.x = w.x
	m.inp.z = w.y
	m.inp.run = Input.is_key_pressed(KEY_SHIFT) if d < 0 else (Input.is_joy_button_pressed(d, JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(d, JOY_AXIS_TRIGGER_RIGHT) > .4)
	m.inp.jock = m.sit() != "ball" and (b2("through") if d < 0 else (Input.is_joy_button_pressed(d, JOY_BUTTON_LEFT_SHOULDER) or Input.get_joy_axis(d, JOY_AXIS_TRIGGER_LEFT) > .4))
	for k in K2:
		var n := b2(k)
		var o: bool = w2.get(k, false)
		w2[k] = n
		if n and not o: f2[k] = {"t": 0.0, "sit": m.sit()}
		elif n and f2.has(k): f2[k].t += dt
		elif o and f2.has(k):
			var f: Dictionary = f2[k]
			f2.erase(k)
			var ball: bool = m.sit() == "ball"
			if k == "skill":
				if ball: m.skill("" if r.length() < .5 else M.SKD[Pad.dir4(r)])
			elif f.sit == "ball":
				if ball:
					var ty: String = M.TYPE[k][Pad.dir4(r)] if r.length() > .5 else ""
					var pw := clampf(f.t / .95, .35 if ty != "" and k == "shoot" else .08, 1.0)
					m.press(k, maxf(pw, .6) if ty == "power" else pw, ty)
			elif not ball:
				if k == "pass": m.swap()
				elif k == "shoot":
					if f.t > .25: m.slideT()
					else: m.tackle()
	var hot := r.length() > .7
	if hot and not r2 and f2.is_empty() and m.phase == "play":
		if m.sit() == "ball": m.skill(M.SKD[Pad.dir4(r)])
		else: m.swap(M.xz(M.world(r)))
	elif hot and not r2 and m.phase == "goal" and m.gBy and m.gBy.t == 1: m.joy(M.JOYS[Pad.dir4(r)])
	r2 = hot
	m.cx(0)
func tick(dt: float) -> void:
	if M.G and M.G.kind == "duo" and M.G.mode == "play" and Input.get_connected_joypads().size() == 1:
		if edge(JOY_BUTTON_START) > 0: M.pause()
		return
	if Input.get_connected_joypads().is_empty(): return
	if left().length() > .3: last = Time.get_ticks_msec()
	if edge(JOY_BUTTON_START) > 0:
		if M.G and M.G.mode == "play": return M.pause()
		elif M.G and M.G.mode == "pause": return M.resume()
	if M.G and M.G.mode == "play":
		if M.fk.on:
			M.fk.joy(dt, left(), right(), Input.is_joy_button_pressed(dev(), JOY_BUTTON_B))
			for b in MAP: edge(b)
			return
		if edge(JOY_BUTTON_DPAD_UP) > 0: M.style(1)
		if edge(JOY_BUTTON_DPAD_DOWN) > 0: M.style(-1)
		var r := right()
		for b in MAP:
			var k: String = MAP[b]
			var e := edge(b)
			if e > 0:
				fs[k] = {"k": k, "sit": M.G.m.sit(), "dir": "", "t": Time.get_ticks_msec()}
				M.on_down(k, fs[k])
			elif e < 0 and fs.has(k):
				var f: Dictionary = fs[k]
				fs.erase(k)
				if f.sit == "ball" and r.length() > .5: f.dir = Pad.dir4(r)
				M.on_up(k, f, (Time.get_ticks_msec() - f.t) / 1000.0)
		var hot := r.length() > .7
		if hot and not rs0 and fs.is_empty():
			if M.G.m.phase == "goal": M.celebrate(Pad.dir4(r))
			else: M.on_swipe("skill" if M.G.m.sit() == "ball" else "pass", Pad.dir4(r), r.normalized(), {"sit": M.G.m.sit()})
		rs0 = hot
		return
	if M.G and M.G.mode in ["intro", "replay"]:
		if edge(JOY_BUTTON_A) > 0: M.skip_scene()
		return
	menu(dt)
func buttons() -> Array:
	var o := []
	for b in M.root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled: o.append(b)
	return o
func menu(dt: float) -> void:
	rep -= dt
	var l := buttons()
	if l.is_empty(): return
	if not is_instance_valid(foc) or not l.has(foc): foc = l[0]
	var v := left()
	if Input.is_joy_button_pressed(dev(), JOY_BUTTON_DPAD_UP): v = Vector2.UP
	elif Input.is_joy_button_pressed(dev(), JOY_BUTTON_DPAD_DOWN): v = Vector2.DOWN
	elif Input.is_joy_button_pressed(dev(), JOY_BUTTON_DPAD_LEFT): v = Vector2.LEFT
	elif Input.is_joy_button_pressed(dev(), JOY_BUTTON_DPAD_RIGHT): v = Vector2.RIGHT
	if v.length() < .5: rep = 0.0
	elif rep <= 0:
		rep = .22
		last = Time.get_ticks_msec()
		v = Pad.V4[Pad.dir4(v)]
		var c: Vector2 = foc.get_global_rect().get_center()
		var best = null
		var bd := 1e9
		for b in l:
			var d: Vector2 = b.get_global_rect().get_center() - c
			var f := d.dot(v)
			if b == foc or f < 8: continue
			var s := f + absf(d.dot(Vector2(-v.y, v.x))) * 2.2
			if s < bd:
				bd = s
				best = b
		if best:
			foc = best
			var p := foc.get_parent()
			while p and not p is ScrollContainer: p = p.get_parent()
			if p: p.ensure_control_visible(foc)
	if live(): M.show_focus(foc)
	if edge(JOY_BUTTON_A) > 0 and live():
		if foc.toggle_mode: foc.button_pressed = true
		foc.pressed.emit()
	elif edge(JOY_BUTTON_B) > 0:
		for b in l:
			if b.text in ["رجوع", "تمام", "كمّل اللعب"]: return b.pressed.emit()
