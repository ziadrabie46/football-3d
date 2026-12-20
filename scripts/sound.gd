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
	load_voice()
var vt := 0.0
var ck := 1.0
var lq := 0 # امتى اتطلبت الجملة
var fade := 0.0
func load_voice() -> void: # على الموقع الصوت بيوصل بعد ما اللعبة تفتح
	if not FileAccess.file_exists("res://assets/voice.bin"): return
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
const WH := {"one": [["whistle", 0.0]], "foul": [["whistle_s", 0.0]], "hard": [["whistle", 0.0]], "half": [["whistle_s", 0.0], ["whistle_l", .42]], "full": [["whistle_s", 0.0], ["whistle_s", .42], ["whistle_l", .84]]}
func whistle(k := "one") -> void: # صفارة حكم متسجّلة (SpliceSound، CC0)
	for q in WH[k]:
		if q[1] <= 0.0: play(q[0], .5)
		else: get_tree().create_timer(q[1]).timeout.connect(play.bind(q[0], .5))
func react(n: String, v := .9, quiet := .5) -> void: # رد فعل الجمهور فوق الهمهمة
	play(n, v)
	duck = maxf(duck, quiet)
func has(id: String) -> bool: return vo.has(id)
func say(ids: Array, p := 1) -> void: # المعلق: كليبات مسجّلة بتتسمع ورا بعض
	if not on or not talk or vo.is_empty(): return
	var q := ids.filter(func(i): return vo.has(i))
	if q.is_empty(): return
	var now := int(ck * 1000)
	if speaking():
		if p <= said_p: return
		if p < 3 and not (p == 2 and said_p == 0): # يكمّل الكلمة اللي في بقه الأول
			said_p = p
			line_ = q
			lq = now
			return
	elif p < 1 and now - said < 1200: return
	elif p == 1 and now - said < 500: return
	said_p = p
	line_ = q
	lq = 0
	next_clip()
func speaking() -> bool: return left > 0 or line_.size() > 0
func next_clip() -> void:
	if lq and int(ck * 1000) - lq > 1500 and said_p < 3: line_.clear() # فات أوانها
	lq = 0
	if line_.is_empty(): return
	var id: String = line_.pop_front()
	var h = vo[id]
	if not vc.has(id):
		var w = ClassDB.instantiate("AudioStreamMP3")
		if not w: return line_.clear()
		w.data = vb.slice(voff + int(h[0]), voff + int(h[0]) + int(h[1]))
		if vc.size() > 90: vc.erase(vc.keys()[0])
		vc[id] = w
	mic.stream = vc[id]
	mic.volume_db = 3.0
	mic.play()
	left = float(h[2]) + (.05 if line_.is_empty() else .0)
	said = int(ck * 1000)
func hush() -> void:
	line_.clear()
	left = 0.0
	mic.stop()
func queue(ids: Array) -> void: # تكملة ورا اللي بيتقال
	if not on or not talk or not speaking(): return
	line_ += ids.filter(func(i): return vo.has(i))
func _process(dt: float) -> void:
	ck += dt
	if vo.is_empty():
		vt += dt
		if vt > 1.0:
			vt = 0.0
			load_voice()
	if (rain and on) != wetp.playing:
		if rain and on: wetp.play()
		else: wetp.stop()
	if left > 0: # بالوقت مش بإشارة الانتهاء، علشان المتصفح
		left -= dt
		if left <= 0: next_clip()
	duck = move_toward(duck, 0.0, dt * .22)
	var low := .4 if speaking() else 1.0 # الجمهور يوطّي لما المعلق يتكلم
	for k in lay:
		var v := (want if k == "crowd" else (sing if k == song else 0.0)) * (1.0 - duck) * low if on else 0.0
		var p: AudioStreamPlayer = lay[k]
		if v > .01 and not p.playing: p.play()
		p.volume_db = lerpf(p.volume_db, linear_to_db(maxf(.001, v)), 1.0 - exp(-dt * (3.0 if k == "crowd" else 1.1)))
		if v <= .01 and p.playing and p.volume_db < -55.0: p.stop()
