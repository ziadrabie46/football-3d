extends RefCounted
# حركة اللاعب: 16 عضمة، القدم ثابتة على الأرض والركبة محسوبة
const Sim = preload("res://scripts/sim.gd")
const LU := 0.44
const LL := 0.445
const PH := 0.952
const HIP := 0.1
const FG := 0.056
const ROLL := -0.25
const JK := ["low", "hop", "px", "roll", "tw", "hd", "aL", "aR", "eL", "eR", "oL", "oR", "hL", "hR", "kL", "kR", "zL", "zR", "fpL", "fpR"]
var J := {"fo": [[0.0, 0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0, 0.0]], "ik": 0.0, "yaw": 0.0, "roll": 0.0, "hop": 0.0, "low": 0.0, "wid": 0.0, "look": 0.0, "yf0": 0.0, "yf1": 0.0, "ball": 0.0, "px": 0.0, "tw": 0.0, "hd": 0.0, "aL": 0.0, "aR": 0.0, "eL": 0.0, "eR": 0.0, "oL": 0.0, "oR": 0.0, "plant": 0.0, "bw": 0.0, "hR": 0.0, "kR": 0.0, "zR": 0.0, "hL": 0.0, "kL": 0.0, "zL": 0.0, "fpR": 0.0, "fpL": 0.0}
var info := {}
var fdt := 0.016
var BP := Vector3.ZERO
var B: Array[Transform3D] = []

func _init(r: Dictionary) -> void:
	info = r
	B.resize(16)

static func ss(a, b, x) -> float:
	var t := clampf((x - a) / float(b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
static func trs(x, y, z, rx = 0.0, ry = 0.0, rz = 0.0, s = 1.0) -> Transform3D:
	var b := Basis.from_euler(Vector3(rx, ry, rz))
	return Transform3D(b if s == 1.0 else b * Basis.from_scale(Vector3(s, s, s)), Vector3(x, y, z))
static func rec(x: float, z: float, a: float) -> Dictionary:
	var ft := []
	for s in [1, -1]:
		ft.append({"x": x + cos(a) * s * .11, "z": z - sin(a) * s * .11, "y": 0.0, "p": 0.0, "sw": 0, "t": 1.0, "x0": 0.0, "z0": 0.0, "y0": 0.0})
	return {"x": x, "z": z, "vx": 0.0, "vz": 0.0, "ax": 0.0, "az": 0.0, "st": 0, "sT": 0.0, "off": {}, "ot": 1.0, "out": {}, "ly": 0.0, "lp": 0.0, "y": null, "ft": ft, "pw": [0.0, 0.0], "bl": .18}

# بيرجّع B: مكان كل عضمة في الملعب. m سجل اللاعب، lk شكله
func player(m: Dictionary, live: bool, x: float, z: float, a: float, lk: Dictionary, st: int, T: float, ph: float, sp: float, ex: float, t: float, y0 := 0.0) -> void:
	var h: float = lk.h
	var dt := fdt
	if Vector2(m.x - x, m.z - z).length() > 1.6:
		var n := rec(x, z, a)
		for k in n: m[k] = n[k]
	var kk := 1.0 - exp(-dt * 16.0)
	var k2 := 1.0 - exp(-dt * 8.0)
	var ox: float = m.vx
	var oz: float = m.vz
	m.vx += ((x - m.x) / dt - m.vx) * kk
	m.vz += ((z - m.z) / dt - m.vz) * kk
	m.ax += ((m.vx - ox) / dt - m.ax) * k2
	m.az += ((m.vz - oz) / dt - m.az) * k2
	m.x = x
	m.z = z
	var fx := sin(a)
	var fz := cos(a)
	var bd := Vector2(BP.x - x, BP.z - z).length()
	pose(st, T, ph, sp, ex, t, 1.0 - ss(9, 20, bd) if live else 0.0)
	if st >= 21 or (st == 5 and ex >= 3) or (st == 0 and ex != 0.0): extra(st, T, ex, t)
	feet(m, x, z, a, ph, sp, dt)
	if J.ik > .01 and st != 4:
		var af: float = m.ax * fx + m.az * fz
		var as_: float = m.ax * fz - m.az * fx
		J.px += clampf(af * .02, -.2, .22)
		J.roll += -clampf(as_ * .026, -.3, .3)
	var A: float = a + J.yaw
	var sA := sin(A)
	var cA := cos(A)
	var T0 := []
	for i in 2:
		var F = m.ft[i]
		var o = J.fo[i]
		var w: float = o[0]
		var X: float = x + (sA * o[1] + cA * o[2]) * h
		var Z: float = z + (cA * o[1] - sA * o[2]) * h
		T0.append([lerpf(F.x, X, w), lerpf((FG + F.y) * h, o[3] * h, w), lerpf(F.z, Z, w), lerpf(F.p, o[4], w), (F.sw != 0 and w < .5) or (w > .5 and o[3] > .12)])
	if st == 14:
		if m.st != 14:
			var V := maxf(.001, Vector2(m.vx, m.vz).length())
			m.pw = [x + m.vx / V * .52, z + m.vz / V * .52]
		var F = T0[0 if ex < 0 else 1]
		var k: float = J.plant
		F[0] = lerpf(F[0], m.pw[0], k); F[1] = lerpf(F[1], FG * h, k); F[2] = lerpf(F[2], m.pw[1], k); F[3] = lerpf(F[3], -.12, k); F[4] = false
		if k > .3: T0[1 if ex < 0 else 0][4] = true
	if J.ball >= 0 and bd < 1.2:
		var F = T0[int(J.ball)]
		var k: float = J.bw
		var q := minf(1.0, .62 / maxf(bd, .001))
		F[0] = lerpf(F[0], x + (BP.x - x) * q, k); F[1] = lerpf(F[1], maxf(.08, minf(.5, BP.y)), k); F[2] = lerpf(F[2], z + (BP.z - z) * q, k); F[3] = lerpf(F[3], -.1, k); F[4] = true
	var Y: float = (PH - J.low) * h
	if J.ik > .01:
		var r := clampf((sp - .6) / 6.4, 0.0, 1.0)
		var g = Sim.gait(sp)
		var u := ph / TAU
		Y -= (.028 * r + .012 * minf(1.0, sp)) * h * (1.0 + cos(12.566 * (u - g.d / 2.0))) * .5
		for i in 2:
			var F = T0[i]
			if F[4]: continue
			var s := 1.0 if i == 0 else -1.0
			var d := Vector2(F[0] - (x + cA * s * HIP * h), F[2] - (z - sA * s * HIP * h)).length()
			Y = minf(Y, F[1] + sqrt(maxf(.05, pow(.878 * h, 2.0) - d * d)) + .03 * h)
		if m.y == null: m.y = Y
		m.y += (Y - m.y) * (1.0 - exp(-dt * 30.0))
		Y = lerpf((PH - J.low) * h, m.y, J.ik)
	else: m.y = Y
	var root0 := trs(x, y0 + Y + J.hop * h, z, 0.0, A, 0.0, h)
	if J.ik > .01:
		var sv = [J.hL, J.kL, J.zL, J.fpL, J.hR, J.kR, J.zR, J.fpR] if J.ik < 1 else null
		var lw0 := root0 * trs(0, 0, 0, 0, 0, J.roll) * trs(0, 0, 0, J.px * .4, -J.tw * .5, 0)
		var q := 1.0 / (h * h)
		for i in 2:
			var F = T0[i]
			var s := 1.0 if i == 0 else -1.0
			var D := Vector3(F[0], F[1] + y0 + J.hop * h, F[2]) - lw0 * Vector3(s * HIP, -.03, 0.0)
			var v := lw0.basis.transposed() * D * q
			limb(i == 0, v.x, v.y, v.z)
			if i: J.fpR = F[3]
			else: J.fpL = F[3]
		if sv:
			var nm := ["hL", "kL", "zL", "fpL", "hR", "kR", "zR", "fpR"]
			for i in 8: J[nm[i]] = lerpf(sv[i], J[nm[i]], J.ik)
	if st != m.st or T < m.sT - .05:
		for n in JK: m.off[n] = m.out.get(n, J[n]) - J[n]
		m.ot = 0.0
		m.bl = .085 if st in [1, 15, 14] else .18
	m.st = st
	m.sT = T
	m.ot += dt
	var bq: float = 1.0 - ss(0, m.bl, m.ot) if m.ot < m.bl else 0.0
	for n in JK:
		if bq > 0.0: J[n] += m.off.get(n, 0.0) * bq
		m.out[n] = J[n]
	var base := root0 * trs(0, 0, 0, 0, 0, J.roll)
	var up := base * trs(0, 0, 0, J.px, J.tw, 0)
	var lw := base * trs(0, 0, 0, J.px * .4, -J.tw * .5, 0)
	var X1 := BP.x - x
	var Z1 := BP.z - z
	var ya: float = Sim.wrapa(atan2(X1, Z1) - a)
	var on := 1.0 if live and J.look and bd > .25 else 0.0
	m.ly += (on * clampf(ya, -1.15, 1.15) * (.3 if absf(ya) > 2.4 else 1.0) - m.ly) * k2
	m.lp += (on * clampf(atan2(1.6 - BP.y, maxf(.6, bd)) * .75, -.3, .62) - m.lp) * k2
	B[0] = lw
	B[1] = up
	for i in 2:
		var L := i == 0
		var s := 1.0 if L else -1.0
		var kb: float = J.kL if L else J.kR
		var hb: float = J.hL if L else J.hR
		var zz: float = J.zL if L else (J.zR if J.ik > .5 else -J.zR)
		var hp := lw * trs(s * HIP, -.03, 0, hb, 0, zz)
		var kn := hp * trs(0, -LU, 0, kb, 0, 0)
		B[10 + i] = hp
		B[12 + i] = kn
		B[14 + i] = kn * trs(0, -LL, 0, clampf((J.fpL if L else J.fpR) - (hb + kb + J.px * .4), -.75, 1.1), J.yf0 if L else J.yf1, 0)
		var sh := up * trs(s * info.shx * lk.bw, info.shy, info.shz, J.aL if L else J.aR, 0, s * (J.oL if L else J.oR)) * trs(0, 0, 0, 0, s * ROLL, 0)
		var el := sh * trs(0, -info.UA, 0, (J.eL if L else J.eR) - .12, 0, 0)
		B[4 + i] = sh
		B[6 + i] = el
		B[8 + i] = el * trs(0, -info.FA, 0, 0, 0, s * .06, 1.16 if lk.gk else 1.0)
	var hx: float = J.hd + m.lp - J.px * .75
	B[2] = up * trs(info.neck[0], info.neck[1], info.neck[2], hx * .35, m.ly * .35 - J.tw * .3, 0)
	B[3] = B[2] * trs(info.head[0], info.head[1], info.head[2], hx * .65, m.ly * .6 - J.tw * .5, 0, 1.05)

# ---- أوضاع الجسم ----
func kf(T, K):
	var i = 0
	while (i < (K.size() - 2)) and (T > (K[(i + 1)])[0]):
		i += 1
	var a = K[i]
	var b = K[(i + 1)]
	var t = ss(a[0], b[0], T)
	return Sim.amap(a, func(v, j): return (v + ((b[j] - v) * t)), 2)

func foot(i, w, f, l, y, p = 0):
	var o = J.fo[i]
	o[0] = w
	o[1] = f
	o[2] = l
	o[3] = y
	o[4] = p

func pose(st, T, ph, sp, ex, t, near):
	var r = clampf(((sp - 0.6) / 6.4), 0, 1)
	var w = minf(1, (sp / 1.1))
	var u = ph / 6.283185
	var c = cos(ph)
	var s = sin(ph)
	var br = sin(((t * 1.7) + (u * 9)))
	J.fo[1][0] = 0
	J.fo[0][0] = J.fo[1][0]
	J.ik = 1
	J.yaw = 0
	J.roll = 0
	J.hop = 0
	J.low = 0
	J.wid = 0.105 - (0.045 * w)
	J.look = 1
	J.yf1 = 0
	J.yf0 = J.yf1
	J.ball = -1
	var am = (0.3 * w) + (0.62 * r)
	J.px = (0.04 * w) + (0.2 * r)
	J.tw = c * ((0.07 * w) + (0.13 * r))
	J.hd = 0
	J.aL = (c * am) - (0.12 * r)
	J.aR = (-c * am) - (0.12 * r)
	J.eL = lerpf(-0.28, -1.55, minf(1, (r * 1.5))) - ((maxf(0, -c) * 0.35) * r)
	J.eR = lerpf(-0.28, -1.55, minf(1, (r * 1.5))) - ((maxf(0, c) * 0.35) * r)
	J.oL = 0.13 + (0.1 * r)
	J.oR = 0.13 + (0.1 * r)
	if (sp < 0.9) and ((st == 0) or (st == 20)):
		var k = 1 - w
		var q = 0 if st else near
		J.px += (0.02 + (0.2 * q)) * k
		J.low = (0.085 * q) * k
		J.wid = lerpf(J.wid, (0.11 + (0.07 * q)), k)
		J.aL += ((-0.08 - (0.22 * q)) + (br * 0.012)) * k
		J.aR += ((-0.08 - (0.22 * q)) + (br * 0.012)) * k
		J.eL += (-0.2 - (0.6 * q)) * k
		J.eR += (-0.2 - (0.6 * q)) * k
		J.oL += (0.05 + (0.12 * q)) * k
		J.oR += (0.05 + (0.12 * q)) * k
		J.roll = (sin(((t * 0.55) + (u * 5))) * 0.02) * k
	if st == 1:
		var lf = ex < 0
		var i = 0 if lf else 1
		var sg = 1 if lf else -1
		var V = absf(ex)
		var kd = minf(2, floori(V))
		var pw = V - kd
		var ps = kd == 0
		var k_1 = ss((-0.12 if ps else -0.19), (-0.07 if ps else -0.12), T) * (1 - ss((0.16 if ps else 0.26), (0.34 if ps else 0.46), T))
		var F = kf(T, ([[-0.14, -0.06, 0.12], [-0.055, -0.24, 0.2], [0, 0.42, 0.1], [0.1, 0.6, 0.2], [0.2, 0.44, 0.16], [0.34, 0.12, 0.08]] if ps else [[-0.2, -0.12, 0.18], [-0.085, -0.56, 0.46], [0, 0.43, (0.085 if (kd == 2) else 0.115)], [0.12, (0.7 + (0.14 * pw)), (0.46 + (0.3 * pw))], [0.26, 0.52, 0.36], [0.46, 0.12, 0.1]]))
		foot(i, k_1, F[1], (sg * lerpf((0.12 if ps else 0.1), (0.02 if ps else -0.08), ss(0, 0.14, T))), F[2], (0.05 if ps else (1 if (T < 0) else 0.75)))
		var yv = ((sg * 1.15) * k_1) if ps else 0
		if i:
			J.yf1 = yv
		else:
			J.yf0 = yv
		foot((1 - i), (ss(-0.17, -0.09, T) * (1 - ss(0.16, 0.3, T))), lerpf(0.36, -0.12, ss(-0.12, 0.22, T)), (-sg * 0.13), 0.046, (ss(0.1, 0.3, T) * 0.5))
		var B = kf(T, ([[-0.14, 0.1, 0, 0], [-0.05, 0.12, -0.14, 0.2], [0, 0.16, 0.04, 0.05], [0.12, 0.1, 0.14, -0.25], [0.34, 0.06, 0, 0]] if ps else [[-0.2, 0.1, 0, 0], [-0.08, (-0.12 if (kd == 2) else 0.02), -0.46, 0.6], [0, (-0.1 if (kd == 2) else 0.14), 0.12, 0.2], [0.14, (-0.26 if (kd == 2) else (-0.06 - (0.1 * pw))), 0.46, -0.8], [0.46, 0.05, 0, 0]]))
		J.px = lerpf(J.px, B[1], k_1)
		J.tw = lerpf(J.tw, (B[2] * sg), k_1)
		J.roll = (sg * (0.05 if ps else 0.15)) * k_1
		J.low = (0.07 if ps else 0.06) * k_1
		var op = B[3] * 1.5
		if lf:
			J.aR = lerpf(J.aR, (op - 0.2), k_1)
			J.oR = lerpf(J.oR, 0.95, k_1)
			J.aL = lerpf(J.aL, ((-op * 0.7) + 0.1), k_1)
			J.oL = lerpf(J.oL, 0.5, k_1)
		else:
			J.aL = lerpf(J.aL, (op - 0.2), k_1)
			J.oL = lerpf(J.oL, 0.95, k_1)
			J.aR = lerpf(J.aR, ((-op * 0.7) + 0.1), k_1)
			J.oR = lerpf(J.oR, 0.5, k_1)
		J.eL = lerpf(J.eL, -0.5, k_1)
		J.eR = lerpf(J.eR, -0.5, k_1)
	else:
		if st == 10:
			var k_2 = ss(0, 0.1, T) * (1 - ss(0.22, 0.44, T))
			foot(1, k_2, 0.78, -0.04, 0.09, -0.35)
			J.low = 0.16 * k_2
			J.px = lerpf(J.px, -0.05, k_2)
			J.tw = lerpf(J.tw, 0.25, k_2)
			J.aL = lerpf(J.aL, -0.7, k_2)
			J.aR = lerpf(J.aR, 0.5, k_2)
			J.oR = lerpf(J.oL, 0.85, k_2)
			J.oL = J.oR
			J.eR = lerpf(J.eL, -0.6, k_2)
			J.eL = J.eR
		else:
			if st == 11:
				var e = absf(ex)
				var sg_3 = signf(ex) if signf(ex) else 1
				var k_4 = sin((clampf((T / 0.42), 0, 1) * PI))
				var i_5 = 0 if (sg_3 > 0) else 1
				J.low = 0.09 * k_4
				J.oR = lerpf(J.oL, 0.65, k_4)
				J.oL = J.oR
				J.eR = lerpf(J.eL, -0.7, k_4)
				J.eL = J.eR
				if not ex:
					foot(1, k_4, 0.34, -0.06, 0.25, 0.25)
					J.px = lerpf(J.px, -0.1, k_4)
				else:
					if e == 3:
						J.yaw = ss(0, 0.42, T) * 6.283
						foot(1, k_4, 0.3, -0.06, 0.25, 0.2)
					else:
						if e == 6:
							foot(1, k_4, -0.28, -0.05, 0.55, 1.2)
							J.px = lerpf(J.px, 0.25, k_4)
						else:
							if e == 2:
								var q_6 = (T / 0.42) * 6.283
								foot(i_5, k_4, (0.34 + (0.16 * sin(q_6))), (sg_3 * (0.12 - (0.24 * cos(q_6)))), 0.2, 0.1)
								J.roll = (-sg_3 * 0.12) * k_4
								J.tw += (sg_3 * 0.2) * k_4
							else:
								if e == 4:
									var q_7 = 1 if (T < 0.15) else -1
									foot(i_5, k_4, 0.42, (sg_3 * (0.1 + (q_7 * 0.16))), 0.07, 0)
									J.roll = ((sg_3 * q_7) * 0.22) * k_4
									J.tw += ((-sg_3 * q_7) * 0.3) * k_4
								else:
									J.roll = (-sg_3 * 0.26) * k_4
									J.tw += (sg_3 * 0.4) * k_4
									foot(i_5, k_4, 0.12, (sg_3 * 0.42), 0.046, 0)
			else:
				if st == 12:
					J.px = 0.34
					J.low = 0.17
					J.wid = 0.2
					J.aR = -0.15
					J.aL = J.aR
					J.oR = 0.62
					J.oL = J.oR
					J.eR = -0.85
					J.eL = J.eR
					J.tw = 0
				else:
					if st == 13:
						var k_8 = ss(0, 0.1, T) * (1 - ss(0.35, 0.6, T))
						J.px = lerpf(J.px, 0.55, k_8)
						J.low = 0.1 * k_8
						J.roll = ((ex if ex else 1) * 0.22) * k_8
						J.aL = lerpf(J.aL, (-0.9 + (0.5 * sin((T * 22)))), k_8)
						J.aR = lerpf(J.aR, (-0.9 - (0.5 * sin((T * 22)))), k_8)
						J.oR = lerpf(J.oL, 0.9, k_8)
						J.oL = J.oR
						J.eR = lerpf(J.eL, -0.4, k_8)
						J.eL = J.eR
					else:
						if st == 14:
							var k_9 = ss(0, 0.07, T) * (1 - ss(0.24, 0.36, T))
							J.low = 0.15 * k_9
							J.wid = lerpf(J.wid, 0.2, k_9)
							J.px = lerpf(J.px, 0.12, k_9)
							J.plant = k_9
							J.aL = lerpf(J.aL, -0.35, k_9)
							J.aR = lerpf(J.aR, -0.35, k_9)
							J.oL = lerpf(J.oL, 1.05, k_9)
							J.oR = lerpf(J.oR, 1.05, k_9)
							J.eR = lerpf(J.eL, -0.6, k_9)
							J.eL = J.eR
							J.tw = lerpf(J.tw, ((ex if ex else 1) * 0.35), k_9)
						else:
							if st == 15:
								var k_10 = 1 - ss(0.14, 0.3, T)
								var i_11 = 0 if (ex < 0) else 1
								J.ball = i_11
								J.bw = k_10
								J.low = 0.075 * k_10
								J.px = lerpf(J.px, 0.16, k_10)
								var yv_12 = ((-1 if i_11 else 1) * 0.8) * k_10
								if i_11:
									J.yf1 = yv_12
								else:
									J.yf0 = yv_12
								J.aL = lerpf(J.aL, -0.3, k_10)
								J.aR = lerpf(J.aR, -0.3, k_10)
								J.oR = lerpf(J.oL, 0.62, k_10)
								J.oL = J.oR
								J.eR = lerpf(J.eL, -0.7, k_10)
								J.eL = J.eR
							else:
								if st == 16:
									J.px = 0.26
									J.low = 0.13
									J.wid = 0.19
									J.aR = 0.25
									J.aL = J.aR
									J.oR = 0.85
									J.oL = J.oR
									J.eR = -0.95
									J.eL = J.eR
									J.tw = sin((t * 2.2)) * 0.12
									J.roll = sin((t * 2.2)) * 0.05
									foot(1, (0.5 + (0.5 * sin((t * 5)))), 0.4, -0.08, 0.16, 0.1)
								else:
									if st == 7:
										J.aR = -0.85
										J.aL = J.aR
										J.eR = -1.2
										J.eL = J.eR
										J.oR = -0.14
										J.oL = J.oR
										J.px = 0.1 + (r * 0.12)
										J.tw = 0
									else:
										if st == 8:
											var k_13 = ss(0, 0.5, T)
											J.aR = lerpf(J.aL, 0.1, k_13)
											J.aL = J.aR
											J.oR = lerpf(0.15, 0.66, k_13)
											J.oL = J.oR
											J.eR = lerpf(-0.3, -1.85, k_13)
											J.eL = J.eR
											J.px = 0.14 * k_13
											J.hd = 0.4 * k_13
											J.look = 0
										else:
											if st == 9:
												var q_14 = ss(0, 0.14, T) if ex else 0
												J.aR = lerpf(-3.25, -1.5, q_14)
												J.aL = J.aR
												J.oR = 0.06
												J.oL = J.oR
												J.eR = lerpf(-1.25, -0.1, q_14)
												J.eL = J.eR
												J.px = lerpf(-0.22, 0.24, q_14)
												J.tw = 0
												foot(0, 1, 0.16, 0.1, 0.046, 0)
												foot(1, 1, -0.24, -0.1, 0.1, 0.6)
											else:
												if st == 5:
													var b = absf(sin((T * 5.6)))
													var k_15 = ss(0, 0.25, T)
													J.look = 0
													if ex == 0:
														J.oR = lerpf(0.2, 1.5, k_15)
														J.oL = J.oR
														J.aR = 0
														J.aL = J.aR
														J.eR = -0.05
														J.eL = J.eR
														J.roll = (sin((T * 2.6)) * 0.16) * minf(1, sp)
														J.hd = -0.15
													else:
														if ex == 1:
															J.aR = lerpf(-0.5, -2.85, k_15)
															J.aL = J.aR
															J.oR = 0.34
															J.oL = J.oR
															J.eR = -0.25 - (0.2 * b)
															J.eL = J.eR
															if sp < 2:
																J.hop = b * 0.26
																J.low = (1 - b) * 0.07
															J.hd = -0.2
														else:
															J.aR = lerpf(-0.4, (-2.6 - (0.25 * b)), k_15)
															J.eR = -0.6 - (b * 0.6)
															J.oR = 0.2
															J.aL = -0.25
															J.eL = -1.5
															if sp < 2:
																J.hop = b * 0.14
																J.low = (1 - b) * 0.05
												else:
													if st == 2:
														var k_16 = ss(0, 0.2, T) * (1 - ss(0.78, 1.05, T))
														J.ik = 1 - k_16
														J.low = 0.66 * k_16
														J.px = lerpf(J.px, -0.78, k_16)
														J.roll = 0.3 * k_16
														J.hR = lerpf(0, -1.02, k_16)
														J.kR = lerpf(0.2, 0.12, k_16)
														J.zR = 0.06
														J.hL = lerpf(0, 0.22, k_16)
														J.kL = lerpf(0.2, 1.95, k_16)
														J.zL = 1.2 * k_16
														J.fpR = -0.2
														J.fpL = 0.6
														J.aL = lerpf(J.aL, 0.75, k_16)
														J.oL = lerpf(J.oL, 0.75, k_16)
														J.eL = -0.25
														J.aR = lerpf(J.aR, -1.1, k_16)
														J.oR = lerpf(J.oR, 0.7, k_16)
														J.eR = -0.4
														J.hd = 0.45 * k_16
													else:
														if st == 3:
															var k_17 = ss(0, 0.3, T) * (1 - ss(1, 1.5, T))
															var up = ss(0.9, 1.25, T)
															J.ik = 1 - k_17
															J.low = lerpf(0.79, 0.43, up) * k_17
															J.px = lerpf(J.px, lerpf(1.42, 0.7, up), k_17)
															J.roll = 0.25 * k_17
															J.hL = lerpf(0.98, -1.25, up) * k_17
															J.kL = lerpf(0.12, 1.5, up) * k_17
															J.hR = lerpf(0.9, -0.22, up) * k_17
															J.kR = lerpf(0.45, 1.5, up) * k_17
															J.zR = 0.12
															J.zL = J.zR
															J.fpR = 0.8
															J.fpL = J.fpR
															J.aR = lerpf(J.aL, lerpf(-2.1, -1.1, up), k_17)
															J.aL = J.aR
															J.oR = lerpf(J.oL, 0.45, k_17)
															J.oL = J.oR
															J.eR = -0.7
															J.eL = J.eR
															J.hd = -0.5 * k_17
															J.look = 0
														else:
															if st == 4:
																var sg_18 = signf(ex) if signf(ex) else 1
																var hy = clampf(((absf(ex) - 1) * 2.6), 0.15, 2.5)
																var push = ss(0, 0.13, T)
																var k_19 = ss(0.05, 0.27, T) * (1 - ss(0.95, 1.25, T))
																var tg = clampf((hy - 0.2), 0.3, 1.75)
																var fl = ss(0.38, 0.72, T)
																var y = lerpf(lerpf(0.82, tg, ss(0.04, 0.3, T)), 0.2, fl)
																J.ik = 1 - k_19
																J.low = (0.16 * push) * (1 - k_19)
																J.hop = (y - PH) * k_19
																var ti = lerpf(clampf((1.5 - ((hy - 0.8) * 0.42)), 0.75, 1.55), 1.5, fl)
																J.roll = -sg_18 * ((ti * k_19) + ((0.25 * push) * (1 - k_19)))
																J.px = 0.08
																J.aR = lerpf(-0.5, -2.95, (ss(0, 0.2, T) * (1 - ss(0.95, 1.25, T))))
																J.aL = J.aR
																J.oR = lerpf(0.5, 0.1, k_19)
																J.oL = J.oR
																J.eR = lerpf(-0.8, -0.08, k_19)
																J.eL = J.eR
																var a = sg_18 > 0
																J.hL = (-0.65 * k_19) if a else (0.18 * k_19)
																J.kL = (1.2 * k_19) if a else (0.25 * k_19)
																J.hR = (0.18 * k_19) if a else (-0.65 * k_19)
																J.kR = (0.25 * k_19) if a else (1.2 * k_19)
																J.zR = 0.08
																J.zL = J.zR
																J.fpR = 0.7
																J.fpL = J.fpR
															else:
																if st == 17:
																	var hy_20 = ex * 2.6
																	var k_21 = ss(0, 0.12, T) * (1 - ss(0.36, 0.5, T))
																	var up_22 = clampf(((hy_20 - 1.15) / 0.9), -1, 1)
																	J.aR = lerpf(J.aL, (-1.35 - (up_22 * 1.35)), k_21)
																	J.aL = J.aR
																	J.oR = lerpf(J.oL, 0.04, k_21)
																	J.oL = J.oR
																	J.eR = lerpf(J.eL, (-0.45 + (absf(up_22) * 0.25)), k_21)
																	J.eL = J.eR
																	J.px = lerpf(J.px, ((0.25 - (up_22 * 0.7)) if (up_22 < 0) else 0.05), k_21)
																	J.low = ((-up_22 * 0.34) if (up_22 < 0) else 0.04) * k_21
																	J.hop = (maxf(0, (hy_20 - 2)) * 0.7) * k_21
																	J.wid = lerpf(J.wid, 0.17, k_21)
																	J.tw = 0
																else:
																	if st == 6:
																		var k_23 = sin((clampf((T / 0.55), 0, 1) * PI))
																		var n = ss(0.08, 0.22, T)
																		J.ik = 1 - minf(1, (k_23 * 1.6))
																		J.hop = k_23 * (0.42 + 0.38 * clampf(ex, 0.0, 1.0)) # ملك الهوا بينط أعلى
																		J.px = lerpf(-0.3, 0.4, n) * minf(1, (k_23 * 2))
																		J.hL = 0.3 * k_23
																		J.hR = -0.1
																		J.kL = 1.15 * k_23
																		J.kR = 0.85 * k_23
																		J.zR = 0.06
																		J.zL = J.zR
																		J.fpR = 0.7
																		J.fpL = J.fpR
																		J.aR = lerpf(0.3, -0.5, n)
																		J.aL = J.aR
																		J.oR = (0.85 * k_23) + 0.15
																		J.oL = J.oR
																		J.eR = -1.1
																		J.eL = J.eR
																		J.hd = lerpf(-0.2, 0.3, n)

func extra(st: int, T: float, ex: float, t: float) -> void: # إشارات الحكم والاحتفالات الزيادة
	var k := ss(0.0, .22, T)
	if st == 5 and ex >= 3:
		J.look = 0
		J.hd = 0.0
		if ex == 3: # زحلقة على الركب
			k = ss(0.0, .28, T) * (1.0 - ss(2.3, 2.7, T))
			J.ik = 1.0 - k
			J.low = .47 * k
			J.hop = 0.0
			J.px = lerpf(J.px, -.28, k)
			J.hL = -.1 * k; J.hR = -.1 * k
			J.kL = 1.62 * k; J.kR = 1.62 * k
			J.zL = .12; J.zR = .12
			J.fpL = 1.5; J.fpR = 1.5
			J.aL = lerpf(J.aL, -.5, k); J.aR = lerpf(J.aR, -.5, k)
			J.oL = lerpf(.2, 1.35, k); J.oR = lerpf(.2, 1.35, k)
			J.eL = -.1; J.eR = -.1
			J.hd = -.3 * k
		elif ex == 4: # رقصة
			var b := sin(T * 7.5)
			J.tw = b * .42 * k
			J.roll = b * .13 * k
			J.low = (.07 + .05 * absf(cos(T * 7.5))) * k
			J.wid = .17
			J.aL = lerpf(J.aL, -1.5 + b * .75, k); J.aR = lerpf(J.aR, -1.5 - b * .75, k)
			J.oL = .35; J.oR = .35
			J.eL = -1.55; J.eR = -1.55
			foot(0 if b > 0 else 1, absf(b) * k, .04, (.17 if b > 0 else -.17), .13, .15)
		else: # انحناءة للجمهور
			var b := sin(clampf((T - .25) / 1.5, 0.0, 1.0) * PI)
			J.px = .95 * b
			J.hd = .15 * b
			J.low = .03 * b
			J.wid = .07
			J.aR = lerpf(J.aR, -.75, k); J.oR = -.25; J.eR = -1.75
			J.aL = lerpf(J.aL, .25, k); J.oL = lerpf(.2, .95, k); J.eL = -.15
	elif st == 21: # اتجاه الضربة
		J.aR = lerpf(J.aR, -1.57, k); J.oR = .05; J.eR = lerpf(J.eR, -.03, k)
	elif st == 22: # العب
		J.aL = lerpf(J.aL, -1.25 - .25 * sin(T * 5.0), k); J.aR = lerpf(J.aR, -1.25 - .25 * sin(T * 5.0), k)
		J.oL = .22; J.oR = .22
		J.eL = -.12; J.eR = -.12
	elif st == 23: # الكارت
		k = ss(.25, .6, T)
		J.aR = lerpf(J.aR, -2.95, k); J.oR = .08; J.eR = lerpf(J.eR, -.06, k)
	elif st == 24: # الصفارة
		J.aR = lerpf(J.aR, -1.0, k); J.oR = -.12; J.eR = lerpf(J.eR, -2.15, k)
	elif st == 25: # نقطة الجزاء
		J.aR = lerpf(J.aR, -.95, k); J.oR = .05; J.eR = lerpf(J.eR, -.03, k)
		J.px = lerpf(J.px, .12, k)
	elif st == 0: # كتف في كتف
		var q := absf(ex)
		var sd := signf(ex)
		J.roll += .24 * ex
		J.px += .16 * q
		J.low = maxf(J.low, .07 * q)
		J.tw += .22 * ex
		if sd > 0:
			J.oL = lerpf(J.oL, 1.0, q); J.eL = lerpf(J.eL, -1.0, q); J.aL = lerpf(J.aL, -.35, q * .7)
		else:
			J.oR = lerpf(J.oR, 1.0, q); J.eR = lerpf(J.eR, -1.0, q); J.aR = lerpf(J.aR, -.35, q * .7)
	elif st == 26: # «أنا عملت إيه؟» فاتح إيديه
		var b := sin(T * 5.2)
		J.aL = lerpf(J.aL, -.62 - .16 * b, k); J.aR = lerpf(J.aR, -.62 - .16 * b, k)
		J.oL = lerpf(J.oL, .78, k); J.oR = lerpf(J.oR, .78, k)
		J.eL = lerpf(J.eL, -.95 + .2 * b, k); J.eR = lerpf(J.eR, -.95 + .2 * b, k)
		J.px = lerpf(J.px, .1 + .05 * b, k)
		J.hd = -.12 * k
	elif st == 27: # بيجادل ويشاور بإيده
		var b := sin(T * 9.0) * (.6 + .4 * sin(T * 1.7))
		J.aR = lerpf(J.aR, -1.15 - .34 * b, k); J.oR = .16; J.eR = lerpf(J.eR, -.75 + .5 * b, k)
		J.aL = lerpf(J.aL, -.2, k); J.oL = lerpf(J.oL, .7, k); J.eL = lerpf(J.eL, -.8, k)
		J.px = lerpf(J.px, .2, k)
		J.tw = .16 * b * k
		J.hd = (.06 + .08 * b) * k
	elif st == 28: # بيطلب الكارت من الحكم
		var b := sin(T * 10.0)
		J.aR = lerpf(J.aR, -2.2, k); J.oR = .12; J.eR = lerpf(J.eR, -.55 + .4 * b, k)
		J.aL = lerpf(J.aL, -.3, k); J.eL = lerpf(J.eL, -.5, k)
		J.px = lerpf(J.px, .08, k)
	elif st == 29: # إيديه على راسه
		J.aL = lerpf(J.aL, -2.45, k); J.aR = lerpf(J.aR, -2.45, k)
		J.oL = lerpf(J.oL, .62, k); J.oR = lerpf(J.oR, .62, k)
		J.eL = lerpf(J.eL, -2.15, k); J.eR = lerpf(J.eR, -2.15, k)
		J.px = lerpf(J.px, -.06, k)
		J.hd = (-.2 + .08 * sin(T * 2.2)) * k
	elif st == 32: # «خلاص، ارجع»
		var b := sin(T * 7.0)
		J.aR = lerpf(J.aR, -1.25, k); J.oR = .2 + .3 * b * k; J.eR = lerpf(J.eR, -.5, k)
		J.aL = lerpf(J.aL, -1.1, k); J.oL = .2 + .3 * b * k; J.eL = lerpf(J.eL, -.55, k)
	elif st == 33: # بيطلّع الكارت من جيبه
		J.aR = lerpf(J.aR, -.35, k); J.oR = .1; J.eR = lerpf(J.eR, -2.0, k)
		J.hd = .3 * k
	elif st == 31: # راية التسلل
		J.aR = lerpf(J.aR, -3.05, k); J.oR = .05; J.eR = lerpf(J.eR, -.03, k)

func feet(m, x, z, a, ph, sp, dt):
	var g = Sim.gait(sp)
	var fx = sin(a)
	var fz = cos(a)
	var V = Vector2(m.vx, m.vz).length()
	var dx = (m.vx / float(V)) if (V > 0.4) else fx
	var dz = (m.vz / float(V)) if (V > 0.4) else fz
	var r = clampf(((sp - 0.6) / 6.4), 0, 1)
	var _l1 = m.ft
	for i in _l1.size():
		var F = _l1[i]
		var s = -1 if i else 1
		var lx = (fz * s) * J.wid
		var lz = (-fx * s) * J.wid
		if sp > 0.3:
			var u = (ph / 6.283185) + (0.5 if i else 0)
			u -= floori(u)
			F.t = 1
			if u < g.d:
				F.sw = 0
				var q = u / float(g.d)
				F.p = (ss(0.45, 1, q) * (0.45 + (0.4 * r))) if (q > 0.45) else ((-0.28 * (1 - ss(0, 0.3, q))) * (1 - (r * 0.5)))
				F.y = maxf(0, sin(F.p)) * 0.15
			else:
				if not F.sw:
					F.sw = 1
					F.x0 = F.x - x
					F.z0 = F.z - z
					F.y0 = F.y
				var q_1 = (u - g.d) / float((1 - g.d))
				var b0 = (F.x0 * dx) + (F.z0 * dz)
				var s0 = (F.x0 * dz) - (F.z0 * dx)
				var s1 = (lx * dz) - (lz * dx)
				var end = g.S * 0.42
				var rch = (end + 0.1) + (0.12 * r)
				var f = (b0 - ((0.16 * r) * ss(0, 0.18, q_1))) if (q_1 < 0.18) else (lerpf((b0 - (0.16 * r)), rch, ss(0.18, 0.8, q_1)) if (q_1 < 0.8) else lerpf(rch, end, ss(0.8, 1, q_1)))
				var sd = lerpf(s0, s1, ss(0, 0.8, q_1))
				var H = 0.05 + (0.066 * sp)
				F.x = (x + (dx * f)) + (dz * sd)
				F.z = (z + (dz * f)) - (dx * sd)
				F.y = lerpf(F.y0, 0, ss(0, 0.4, q_1)) + (H * (ss(0, 0.34, q_1) if (q_1 < 0.34) else (1 - (ss(0.34, 1, q_1) * (1 + (0 * q_1))))))
				F.p = lerpf((0.5 + (0.75 * r)), -0.22, ss(0.3, 0.85, q_1))
		else:
			var hx = (x + lx) + (fx * 0.03)
			var hz = (z + lz) + (fz * 0.03)
			var O = m.ft[(1 - i)]
			if F.t < 1:
				F.t = minf(1, (F.t + (dt / float((0.1 if (Vector2((F.x0 - hx), (F.z0 - hz)).length() > 0.32) else 0.22)))))
				var e = ss(0, 1, F.t)
				F.x = lerpf(F.x0, hx, e)
				F.z = lerpf(F.z0, hz, e)
				F.y = lerpf(F.y0, 0, e) + (0.08 * sin((PI * F.t)))
				F.p = 0.3 * sin((PI * F.t))
				F.sw = 0
			else:
				F.p *= 0.8
				if ((F.y > 0.01) or F.sw) or ((O.t >= 1) and (Vector2((F.x - hx), (F.z - hz)).length() > 0.075)):
					F.t = 0
					F.x0 = F.x
					F.z0 = F.z
					F.y0 = F.y
					F.sw = 0

func limb(L, dx, dy, dz):
	var d = Vector3(dx, dy, dz).length()
	var M = (LU + LL) - 0.004
	if d > M:
		var q = M / float(d)
		dx *= q
		dy *= q
		dz *= q
		d = M
	if d < 0.2:
		dy = -0.2
		d = Vector3(dx, dy, dz).length()
	var k = acos(clampf(((((d * d) - (LU * LU)) - (LL * LL)) / float(((2 * LU) * LL))), -1, 1))
	var A = LU + (LL * cos(k))
	var zr = asin(clampf((dx / float(A)), -0.95, 0.95))
	var y1 = -A * cos(zr)
	var z1 = -LL * sin(k)
	var h = atan2(dz, dy) - atan2(z1, y1)
	h = Sim.wrapa(h)
	if L:
		J.hL = h
		J.kL = k
		J.zL = zr
	else:
		J.hR = h
		J.kR = k
		J.zR = zr

