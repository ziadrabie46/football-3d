extends Node
# أصوات متولّدة بالحساب، من غير ملفات
const RATE := 22050
var lib := {}
var pool: Array = []
var crowd := AudioStreamPlayer.new()
var on := true
var want := 0.0
func tone(sec: float, f: Callable) -> AudioStreamWAV:
	var n := int(sec * RATE)
	var b := PackedByteArray()
	b.resize(n * 2)
	for i in n: b.encode_s16(i * 2, int(clampf(f.call(float(i) / RATE, float(i) / n), -1.0, 1.0) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = b
	return w
func _ready() -> void:
	var hit := func(f0: float, f1: float, v: float, nz: float) -> Callable:
		return func(t: float, k: float) -> float: return sin(TAU * (f0 * t + (f1 - f0) * t * k * .5)) * v * pow(1.0 - k, 2.0) + randf_range(-1, 1) * nz * pow(1.0 - k, 4.0)
	lib.tap = tone(.07, hit.call(210.0, 120.0, .12, .05))
	lib.trap = tone(.11, hit.call(170.0, 80.0, .25, .1))
	lib.passing = tone(.14, hit.call(190.0, 70.0, .42, .16))
	lib.shot = tone(.26, hit.call(150.0, 38.0, .9, .4))
	lib.head = tone(.11, hit.call(260.0, 110.0, .35, .08))
	lib.net = tone(.32, func(_t: float, k: float) -> float: return randf_range(-1, 1) * .35 * pow(1.0 - k, 2.0))
	lib.post = tone(.7, func(t: float, k: float) -> float: return (sin(TAU * 420 * t) * .35 + sin(TAU * 1130 * t) * .18 + sin(TAU * 1890 * t) * .1) * pow(1.0 - k, 3.0))
	lib.whistle = tone(.5, func(t: float, k: float) -> float: return signf(sin(TAU * 2750 * t + sin(TAU * 32 * t) * 3.0)) * .07 * minf(1.0, minf(k, 1.0 - k) * 20.0))
	var l := [0.0, 0.0]
	var cw := tone(3.0, func(_t: float, k: float) -> float:
		l[0] = l[0] * .9 + randf_range(-1, 1) * .1
		l[1] = l[1] * .985 + l[0] * .12
		return (l[0] * .6 + l[1]) * minf(1.0, minf(k, 1.0 - k) * 30.0))
	cw.loop_mode = AudioStreamWAV.LOOP_FORWARD
	cw.loop_end = cw.data.size() / 2
	crowd.stream = cw
	crowd.volume_db = -60.0
	add_child(crowd)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
func play(n: String, v := 1.0) -> void:
	if not on or not lib.has(n): return
	for p in pool:
		if not p.playing:
			p.stream = lib[n]
			p.volume_db = linear_to_db(clampf(v, .05, 1.2))
			p.play()
			return
func hit(n: String, v: float) -> void: play("passing" if n == "pass" or n == "clear" else n, clampf(v / 22.0, .45, 1.15))
func whistle(n := 1) -> void:
	for i in n: get_tree().create_timer(i * .45).timeout.connect(play.bind("whistle"))
func _process(dt: float) -> void:
	var v := want if on else 0.0
	if v > .01 and not crowd.playing: crowd.play()
	crowd.volume_db = lerpf(crowd.volume_db, linear_to_db(maxf(.001, v)), 1.0 - exp(-dt * 3.0))
