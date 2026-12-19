extends Node
# أصوات الماتش: همهمة وأغاني المدرج وردود فعل الجمهور والمعلق
const RATE := 22050
var lib := {}
var pool: Array = []
var lay := {} # طبقات الجمهور الشغالة على طول
var on := true
var talk := true
var want := 0.0 # همهمة
var sing := 0.0 # غنا
var song := "chant1"
var duck := 0.0
var wetp := AudioStreamPlayer.new()
var rain := false
var mic := AudioStreamPlayer.new()
var vo := {} # فهرس كليبات المعلق
var vb: PackedByteArray
var voff := 0
var vc := {}
var line_: Array = []
var said := 0
var left := 0.0 # باقي من الكليب الشغال
var said_p := 0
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
func setup(view) -> void:
	for k in view.head.files:
		if not k.begins_with("snd:"): continue
		var s := AudioStreamWAV.new()
		s.format = AudioStreamWAV.FORMAT_16_BITS
		s.mix_rate = 24000
		s.data = view.bytes(k)
		lib[k.substr(4)] = s
	for k in ["crowd", "chant1", "chant2"]:
		if not lib.has(k): continue
		lib[k].loop_mode = AudioStreamWAV.LOOP_FORWARD
		lib[k].loop_end = lib[k].data.size() / 2
		var p := AudioStreamPlayer.new()
		p.stream = lib[k]
		p.volume_db = -60.0
		add_child(p)
		lay[k] = p
func _ready() -> void:
	var hit := func(f0: float, f1: float, v: float, nz: float) -> Callable:
		return func(t: float, k: float) -> float: return sin(TAU * (f0 * t + (f1 - f0) * t * k * .5)) * v * pow(1.0 - k, 2.0) + randf_range(-1, 1) * nz * pow(1.0 - k, 4.0)
	lib.tap = tone(.07, hit.call(210.0, 120.0, .12, .05))
	lib.trap = tone(.11, hit.call(170.0, 80.0, .25, .1))
	lib.head = tone(.11, hit.call(260.0, 110.0, .35, .08))
	lib.post = tone(.7, func(t: float, k: float) -> float: return (sin(TAU * 420 * t) * .35 + sin(TAU * 1130 * t) * .18 + sin(TAU * 1890 * t) * .1) * pow(1.0 - k, 3.0))
	lib.whistle = tone(.5, func(t: float, k: float) -> float: return signf(sin(TAU * 2750 * t + sin(TAU * 32 * t) * 3.0)) * .07 * minf(1.0, minf(k, 1.0 - k) * 20.0))
	var lp := [0.0, 0.0]
	lib.rain = tone(2.0, func(_t: float, _k: float) -> float:
		lp[0] += (randf_range(-1, 1) - lp[0]) * .38
		lp[1] += (lp[0] - lp[1]) * .05
		return (lp[0] - lp[1]) * .5)
	lib.rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	lib.rain.loop_end = lib.rain.data.size() / 2
	wetp.stream = lib.rain
	wetp.volume_db = -13.0
	add_child(wetp)
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	add_child(mic)
	vb = FileAccess.get_file_as_bytes("res://assets/voice.bin")
	if vb.size() > 8:
		var n := vb.decode_u32(0)
		var d = JSON.parse_string(vb.slice(4, 4 + n).get_string_from_utf8())
		if d is Dictionary: vo = d
		voff = 4 + n
func play(n: String, v := 1.0) -> void:
	if not on or not lib.has(n): return
	for p in pool:
		if not p.playing:
			p.stream = lib[n]
			p.volume_db = linear_to_db(clampf(v, .05, 1.2))
			p.pitch_scale = randf_range(.95, 1.05) if n in ["tap", "passing", "shot", "trap"] else 1.0
			p.play()
			return
func hit(n: String, v: float) -> void: play("passing" if n == "pass" or n == "clear" else n, clampf(v / 22.0, .4, 1.15))
func whistle(n := 1) -> void:
	for i in n: get_tree().create_timer(i * .45).timeout.connect(play.bind("whistle"))
func react(n: String, v := .9, quiet := .5) -> void: # رد فعل الجمهور فوق الهمهمة
	play(n, v)
	duck = maxf(duck, quiet)
func has(id: String) -> bool: return vo.has(id)
func say(ids: Array, p := 1) -> void: # المعلق: كليبات مسجّلة بتتسمع ورا بعض
	if not on or not talk or vo.is_empty(): return
	var q := ids.filter(func(i): return vo.has(i))
	if q.is_empty(): return
	var now := Time.get_ticks_msec()
	if speaking():
		if p <= said_p: return
		if p < 3: # يكمّل الكلمة اللي في بقه الأول
			said_p = p
			line_ = q
			return
	elif p < 1 and now - said < 2600: return
	elif p == 1 and now - said < 900: return
	said_p = p
	line_ = q
	next_clip()
func speaking() -> bool: return left > 0 or line_.size() > 0
func next_clip() -> void:
	if line_.is_empty(): return
	var id: String = line_.pop_front()
	var h = vo[id]
	if not vc.has(id):
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_QOA
		w.mix_rate = int(h[2])
		w.data = vb.slice(voff + int(h[0]), voff + int(h[0]) + int(h[1]))
		vc[id] = w
	mic.stream = vc[id]
	mic.volume_db = 3.0
	mic.play()
	left = vc[id].get_length() + .02
	said = Time.get_ticks_msec()
func hush() -> void:
	line_.clear()
	left = 0.0
	mic.stop()
func _process(dt: float) -> void:
	if (rain and on) != wetp.playing:
		if rain and on: wetp.play()
		else: wetp.stop()
	if left > 0: # بالوقت مش بإشارة الانتهاء، علشان المتصفح
		left -= dt
		if left <= 0: next_clip()
	duck = move_toward(duck, 0.0, dt * .22)
	var low := .5 if speaking() else 1.0 # الجمهور يوطّي لما المعلق يتكلم
	for k in lay:
		var v := (want if k == "crowd" else (sing if k == song else 0.0)) * (1.0 - duck) * low if on else 0.0
		var p: AudioStreamPlayer = lay[k]
		if v > .01 and not p.playing: p.play()
		p.volume_db = lerpf(p.volume_db, linear_to_db(maxf(.001, v)), 1.0 - exp(-dt * (3.0 if k == "crowd" else 1.1)))
		if v <= .01 and p.playing and p.volume_db < -55.0: p.stop()
