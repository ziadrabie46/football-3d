extends RefCounted
# شرح أول مرة: كل خطوة بتتقفل لما تعملها بإيدك
const STEPS := [
	["حرّك لاعبك بالعصاية اللي على الشمال", "move", "free"],
	["دوس على «جري» وإنت بتتحرك، وفضل ماسكه", "run", "free"],
	["وإنت ماسك «جري» اسحب فوق أو شمال: دي المهارة", "skill", "free"],
	["وجّه ناحية زميلك، ودوس «تمرير»", "pass", "free"],
	["«بينية» بترمي الكورة قدام زميلك. جرّبها", "through", "free"],
	["هات جول: وجّه ناحية الزاوية، وطوّل على «تسديد»", "shoot", "att"],
	["دلوقتي الخصم معاه الكورة. امسك «ضغط» وقرّب منه", "press", "def"]]
var M
var i := 0
var t := 0.0
var ok := -1.0
func begin() -> void:
	i = 0
	ok = -1.0
	t = 0.0
	M.G.m.train("free")
	M.G.m.ev.clear()
	M.G.cut = true
func did(k: String) -> void:
	if ok < 0 and i < STEPS.size() and STEPS[i][1] == k: good()
func good() -> void:
	ok = 1.1
	M.tip("تمام!", 3.0)
	M.snd.react("clap", .7, 0.0)
func tick(dt: float) -> void:
	var m = M.G.m
	if ok >= 0:
		ok -= dt
		if ok < 0:
			var was: String = STEPS[i][2]
			i += 1
			t = 0.0
			if i >= STEPS.size(): return M.tut_end(true)
			if STEPS[i][2] != was or not m.owner or m.owner.t != 0:
				m.train(STEPS[i][2])
				m.ev.clear()
				M.G.cut = true
		return
	M.tip("%d من %d   %s" % [i + 1, STEPS.size(), STEPS[i][0]], 2.0)
	var c = m.ctrl
	if not c: return
	var on := false
	match STEPS[i][1]:
		"move": on = Vector2(m.inp.x, m.inp.z).length() > .3 and c.sp > 2.0
		"run": on = m.inp.run and c.sp > 5.4
		"press": on = m.inp.run and m.sit() == "opp"
	if on:
		t += dt
		if t > 1.0: good()
