extends "res://scripts/sim.gd"
# ماتش أونلاين عند الضيف: الحساب كله عند صاحب الأوضة، وهنا بنبعت الأوامر ونعرض اللي بييجي
var net
var grp: Array = [0.0, 0.0]
func grips(_t: int) -> Array: return grp
func step(_dt): pass
func press(kind, pow = 0.3, type = "", _side = 0): net.cmd("press", [kind, pow, type])
func skill(kind = null, _who = null):
	net.cmd("skill", [kind])
	return null
func flick(btn, dir, w):
	net.cmd("flick", [btn, dir, -w.x, -w.z])
	return null
func tackle():
	net.cmd("tackle", [])
	return true
func slideT():
	net.cmd("slideT", [])
	return true
func swap(dir = null):
	net.cmd("swap", [-dir.x, -dir.z] if dir else [])
	return null
func joy(k: int) -> void: net.cmd("joy", [k])
func fkick(tz: float, ty: float, sag: float, pow_: float):
	net.cmd("fkick", [-tz, ty, -sag, pow_])
	return true
func sub(_i, _j, _tm = -1): return false
