extends Node
# لاعبين آليين بيلعبوا ماتش أونلاين كامل على السيرفر المنشور (بيشتغل من GitHub بس)
var M; var me := ""; var T0 := 0
func w(s: float): await get_tree().create_timer(s).timeout
func note(s: String): print("[%s %.0f] %s" % [me, (Time.get_ticks_msec() - T0) / 1000.0, s])
func _ready() -> void:
	T0 = Time.get_ticks_msec()
	me = OS.get_environment("WHO")
	M = load("res://main.tscn").instantiate()
	add_child(M)
	await w(.5)
	var e = M.eco
	M.S.set.tut = 1; M.S.set.snd = 0
	e.form = {"u": "bot" + str(randi() % 99999999), "p": "chkchk11", "p2": "chkchk11", "new": true}
	e.sign_(true)
	for i in 40: if M.scr != "newc": await w(.5)
	note("%s %s" % [M.scr, e.msg])
	e.new_club(0 if me == "A" else 4)
	M.go("home")
	await w(2)
	e.rank_q()
	var t := Time.get_ticks_msec()
	while not M.G and Time.get_ticks_msec() - t < 90000: await w(.1)
	if not M.G: note("XX no match: " + M.net.info)
	else:
		note("start after %.1fs guest=%s" % [(Time.get_ticks_msec() - t) / 1000.0, M.net.guest])
		await w(1); M.end_intro()
		var k := 0; var held := 0.0; var gap := 0.0; var lq := 0; var last := Time.get_ticks_msec(); var renew := 0; var pws = M.net.ws
		while M.G and not M.G.done and Time.get_ticks_msec() - t < 520000:
			await get_tree().process_frame
			k += 1
			var m = M.G.m
			var nw := Time.get_ticks_msec()
			if M.net.hold or not M.net.ws: held += (nw - lq) / 1000.0 if lq else 0.0
			lq = nw
			if M.net.ws != pws: renew += 1; pws = M.net.ws; note("new connection at minute %d, net held %.1fs" % [m.clock, held])
			if M.net.q.size() > 1 or not M.net.guest: last = nw
			else: gap = maxf(gap, (nw - last) / 1000.0)
			if M.G.mode != "play" or k % 25: continue
			var s: String = m.sit()
			if m.phase == "restart" and s == "ball":
				if m.rs.type in ["pen", "shoot", "free"] and M.fk.ready_(): M.fk.go(Vector2(2, 1), 0, .6)
				else: m.press("pass", .3)
			elif s == "ball" and m.owner: m.press("shoot" if m.ctrl.x > 28 else "pass", .4)
			elif s == "opp": m.tackle()
		await w(6)
		note("%s final %d-%d  %s | held %.1fs, worst stall %.2fs, reconnects %d" % ["ok" if M.G and M.G.done else "XX", M.G.m.T[0].score, M.G.m.T[1].score, e.lres.text.replace("\n", " | ") if is_instance_valid(e.lres) else "-", held, gap, renew])
	var fin := [false]
	e.api({"a": "del", "tk": e.S.acc.tk, "p": "chkchk11"}, func(r): note("cleanup %s" % str(r)); fin[0] = true)
	for i in 30: if not fin[0]: await w(.5)
	get_tree().quit()
