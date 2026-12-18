extends Node3D
# رسم المباراة: ملعب ومدرجات ولاعيبة على هيكل من 16 عضمة
const Sim = preload("res://scripts/sim.gd")
const Rig = preload("res://scripts/rig.gd")
const Sh = preload("res://scripts/shaders.gd")
const D = preload("res://scripts/data.gd")
const HAIR := ["", "short", "afro", "moh", "tail", "bun", "fade"]
const TIMES := [
	{"sun": Vector3(.45, .78, .42), "sc": Vector3(1.75, 1.6, 1.35), "sky": Vector3(.5, .6, .78), "gnd": Vector3(.2, .25, .15), "z": Vector3(.10, .30, .66), "hz": Vector3(.62, .78, .9), "fog": Vector3(.6, .72, .82), "fd": .0016, "n": 0.0, "sh": Vector3(.45, .78, .42), "sa": .5},
	{"sun": Vector3(-.75, .42, .4), "sc": Vector3(1.95, 1.42, 1.0), "sky": Vector3(.5, .46, .62), "gnd": Vector3(.22, .2, .16), "z": Vector3(.16, .17, .42), "hz": Vector3(.98, .52, .26), "fog": Vector3(.72, .5, .42), "fd": .0017, "n": 0.0, "sh": Vector3(-.75, .42, .4), "sa": .48},
	{"sun": Vector3(.3, .85, .42), "sc": Vector3(1.85, 1.9, 1.95), "sky": Vector3(.46, .52, .66), "gnd": Vector3(.2, .27, .18), "z": Vector3(.005, .009, .025), "hz": Vector3(.03, .045, .08), "fog": Vector3(.05, .075, .12), "fd": .0024, "n": 1.0, "sh": Vector3(.5, .85, .45), "sa": .34}]
var head := {}
var blob: PackedByteArray
var base := 0
var rig: RefCounted
var skin := Skin.new()
var meshes := {}
var mats := {}
var men: Array = []
var recs := {}
var cam := Camera3D.new()
var ball := MeshInstance3D.new()
var ball_sh := MeshInstance3D.new()
var marks: Array = []
var mk_used := 0
var sky := MeshInstance3D.new()
var hit := Vector4.ZERO
var last_ball := Vector3.ZERO
var low := false
var cup := MeshInstance3D.new()
var flags := MultiMeshInstance3D.new()
var glows: Array = []
var conf := CPUParticles3D.new()
var smoke: Array = []
var shake := 0.0
var rain := CPUParticles3D.new()
var wet := false
var town := MultiMeshInstance3D.new()
var flag2: Array = [] # رايات المساعدين
var card := MeshInstance3D.new()
var tier := 1.0
var q := 1 # 0 خفيفة، 1 وسط، 2 عالية، 3 خارقة
var beams: Array = []
var grass := MultiMeshInstance3D.new()
var gat := Vector3.INF
var night := false
var post := CanvasLayer.new()
const FACE := [[0.0, 0.0, 0.0, 0.0], [1.0, .4, .3, .5], [-.9, .7, -.5, .6], [.5, -.7, 1.0, -.4], [-.6, -.5, .4, 1.0], [1.2, .9, -.3, -.2], [-.2, 1.0, .9, .3], [.7, .1, -.8, 1.1]] # فك، خدود، مناخير، دقن
const BALLS := [["#f7f7f2", "#15171a"], ["#ffd21f", "#1a2a6c"], ["#ff5a1f", "#ffffff"], ["#57e0c0", "#5a1fa0"], ["#e8b02c", "#3a2400"]]

static func lin(h: String) -> Vector3:
	var c := Color(h)
	return Vector3(pow(c.r, 2.2), pow(c.g, 2.2), pow(c.b, 2.2))
static func lum(h: String) -> float:
	var c := lin(h)
	return c.x * .21 + c.y * .72 + c.z * .07

func bytes(n: String) -> PackedByteArray:
	var f = head.files[n]
	return blob.slice(base + int(f[0]), base + int(f[0]) + int(f[1]))
func texture(n: String, mip := false) -> ImageTexture:
	var im := Image.new()
	im.load_png_from_buffer(bytes(n))
	if mip: im.generate_mipmaps()
	return ImageTexture.create_from_image(im)
func font(n: String) -> FontFile:
	var f := FontFile.new()
	f.data = bytes(n)
	return f

func open_data() -> bool:
	blob = FileAccess.get_file_as_bytes("res://assets/game.bin")
	if blob.is_empty(): return false
	var n := blob.decode_u32(0)
	head = JSON.parse_string(blob.slice(4, 4 + n).get_string_from_utf8())
	base = 4 + n
	return true

func mat(code: String) -> ShaderMaterial:
	var s := Shader.new()
	s.code = code
	var m := ShaderMaterial.new()
	m.shader = s
	return m

func build() -> void:
	rig = Rig.new(head.rig)
	for i in 16:
		var m = head.rig.ib[i]
		skin.add_bind(i, Transform3D(Vector3(m[0], m[4], m[8]), Vector3(m[1], m[5], m[9]), Vector3(m[2], m[6], m[10]), Vector3(m[3], m[7], m[11])))
	var codes := {"MAN": Sh.MAN, "SHADOW": Sh.SHADOW, "FIELD": Sh.FIELD, "WORLD": Sh.WORLD, "NET": Sh.NET, "SKY": Sh.SKY, "FLAG": Sh.FLAG, "GLOW": Sh.GLOW, "BLOCK": Sh.BLOCK, "BEAM": Sh.BEAM, "GRASS": Sh.GRASS}
	for i in 2: codes["SHADE%d" % i] = Sh.SHADOW.replace("compare_not_equal, 1;", "compare_not_equal, %d;" % (i + 2))
	for k in codes: mats[k] = mat(codes[k])
	mats.MAN.set_shader_parameter("uNum", texture("num.png", true))
	mats.MAN.set_shader_parameter("uFace", texture("face.png"))
	mats.WORLD.set_shader_parameter("uAds", texture("ads.png", true))
	for k in head.files:
		if k.begins_with("m:"): meshes[k.substr(2)] = man_mesh(k.substr(2))
	add_child(cam)
	cam.near = .12
	cam.far = 400.0
	cam.current = true
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	cam.environment = env
	# الملعب
	var pm := PlaneMesh.new()
	pm.size = Vector2(152, 112)
	put(pm, mats.FIELD)
	put(flat_mesh("world"), mats.WORLD)
	var nt := put(flat_mesh("net"), mats.NET)
	nt.sorting_offset = 5.0
	for s in [-1, 1]:
		var g := put(obj_mesh("goal"), obj_mat(Vector3(.85, .85, .85)))
		g.transform = Transform3D(Basis(Vector3.UP, 0.0 if s > 0 else PI), Vector3(s * Sim.PL, 0, 0))
		for k in [-1, 1]:
			var f := put(obj_mesh("flag"), obj_mat(Vector3(.85, .25, .04)))
			f.transform = Transform3D(Basis(Vector3.UP, PI if s > 0 else 0.0), Vector3(s * Sim.PL, 0, k * Sim.PW))
	var sm := SphereMesh.new()
	sm.radius = 280.0
	sm.height = 560.0
	sky.mesh = sm
	sky.material_override = mats.SKY
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky)
	ball.mesh = obj_mesh("ball")
	var bm := obj_mat(lin("#f7f7f2"), 5)
	bm.set_shader_parameter("uB", lin("#15171a"))
	ball.material_override = bm
	add_child(ball)
	ball_sh.mesh = ball.mesh
	ball_sh.material_override = mats.SHADOW
	ball_sh.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18))
	add_child(ball_sh)
	cup.mesh = obj_mesh("cup")
	cup.material_override = obj_mat(lin("#e8b02c"), 11)
	cup.visible = false
	add_child(cup)
	for i in 25: men.append(make_man())
	build_life()
	build_extra()

# أعلام في المدرج، ووهج الكشافات، وقصاصات ودخان الأهداف
func build_extra() -> void:
	# المطر: خطوط حوالين الكاميرا
	var q := QuadMesh.new()
	q.size = Vector2(.018, .62)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(.82, .9, 1.0, .34)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	rain.mesh = q
	rain.amount = 420
	rain.lifetime = .75
	rain.preprocess = .7
	rain.local_coords = false
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(15, 1.0, 13)
	rain.direction = Vector3(.06, -1, 0)
	rain.spread = 1.0
	rain.initial_velocity_min = 19.0
	rain.initial_velocity_max = 23.0
	rain.gravity = Vector3.ZERO
	rain.emitting = false
	rain.visible = false
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	# عماير حوالين ملعب الحي
	var bx := BoxMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = bx
	mm.instance_count = 46
	var R := RandomNumberGenerator.new()
	R.seed = 11
	for i in 46:
		var a := TAU * i / 46.0
		var w := R.randf_range(13, 20)
		var h := R.randf_range(13, 34)
		var p := Vector3(cos(a) * R.randf_range(104, 122), h * .5 - .5, sin(a) * R.randf_range(80, 96))
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a + R.randf_range(-.2, .2)).scaled(Vector3(w, h, R.randf_range(11, 16))), p))
		mm.set_instance_color(i, [Color("#c9a27c"), Color("#b98b6a"), Color("#d8c3a0"), Color("#9c8c82"), Color("#c77f5a")][i % 5])
	town.multimesh = mm
	town.material_override = mats.BLOCK
	town.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	town.visible = false
	add_child(town)
	# الجودة الخارقة: أشعة الكشافات ونجيلة مجسمة حوالين الكاميرا القريبة
	var cy := CylinderMesh.new()
	cy.top_radius = 1.6
	cy.bottom_radius = 15.0
	cy.height = 62.0
	cy.radial_segments = 20
	cy.rings = 6
	cy.cap_top = false
	cy.cap_bottom = false
	for g in glows:
		var n := MeshInstance3D.new()
		n.mesh = cy
		n.material_override = mats.BEAM
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var p: Vector3 = g.position
		var to := Vector3(p.x * .22, 0, p.z * .12)
		var up := (p - to).normalized()
		var sx := up.cross(Vector3.FORWARD).normalized()
		n.transform = Transform3D(Basis(sx, up, sx.cross(up)), p - up * 31.0)
		n.visible = false
		n.sorting_offset = 8.0
		add_child(n)
		beams.append(n)
	var am := ArrayMesh.new()
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	var gv := PackedVector3Array()
	var gu := PackedVector2Array()
	for i in 5: # خصلة من 5 ورقات
		var an := i * 2.4
		var of := Vector3(sin(an), 0, cos(an)) * .022
		var sd := Vector3(cos(an * 1.7), 0, sin(an * 1.7)) * .0055
		var tp := of * 1.9 + Vector3(0, .036 + .006 * (i % 3), 0)
		for x in [[of - sd, 0.0], [of + sd, 0.0], [tp, 1.0]]:
			gv.append(x[0])
			gu.append(Vector2(0, x[1]))
	ar[Mesh.ARRAY_VERTEX] = gv
	ar[Mesh.ARRAY_TEX_UV] = gu
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var gm := MultiMesh.new()
	gm.transform_format = MultiMesh.TRANSFORM_3D
	gm.mesh = am
	gm.instance_count = 9000
	for i in 9000:
		var rr := sqrt(R.randf()) * 6.5
		var an := R.randf() * TAU
		gm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3.ONE * R.randf_range(.75, 1.2)), Vector3(cos(an) * rr, 0, sin(an) * rr)))
	grass.multimesh = gm
	grass.material_override = mats.GRASS
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grass.visible = false
	add_child(grass)
	var pr := ColorRect.new()
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ps := Shader.new()
	ps.code = Sh.POST
	var pm2 := ShaderMaterial.new()
	pm2.shader = ps
	pr.material = pm2
	post.layer = -1
	post.visible = false
	post.add_child(pr)
	add_child(post)
	for k in 2:
		var fl := Node3D.new()
		var st := CylinderMesh.new()
		st.top_radius = .012
		st.bottom_radius = .012
		st.height = .62
		var a := MeshInstance3D.new()
		a.mesh = st
		a.position.y = -.22
		a.material_override = obj_mat(Vector3(.02, .02, .02))
		var c := MeshInstance3D.new()
		var cl := BoxMesh.new()
		cl.size = Vector3(.012, .26, .34)
		c.mesh = cl
		c.position = Vector3(0, -.4, .17)
		c.material_override = obj_mat(Vector3(.95, .32, .02) if k else Vector3(.95, .75, .02))
		for x in [a, c]:
			x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fl.add_child(x)
		fl.visible = false
		add_child(fl)
		flag2.append(fl)
	var cb := BoxMesh.new()
	cb.size = Vector3(.1, .15, .006)
	card.mesh = cb
	card.material_override = obj_mat(Vector3(.95, .75, .02), 1)
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.visible = false
	add_child(card)
func set_place(st: int, wet_: bool) -> void: # 0 كبير، 1 وسط، 2 ملعب الحي
	wet = wet_
	tier = [1.0, 1.0, .3][st]
	mats.WORLD.set_shader_parameter("uTop", [99.0, 13.6, 5.4][st])
	mats.FIELD.set_shader_parameter("uPat", [0.0, 1.0, 2.0][st])
	mats.FIELD.set_shader_parameter("uWet", 1.0 if wet else 0.0)
	town.visible = st > 0
	rain.visible = wet
	rain.emitting = wet
func set_quality(x: int) -> void:
	q = x
	low = x == 0
	for k in mats: mats[k].set_shader_parameter("uQ", float(x))
	mats.WORLD.set_shader_parameter("uLow", 1.0 if low else 0.0)
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][x]
	post.visible = x > 1
	for b in beams: b.visible = night and x > 2
	if x < 3: grass.visible = false
func set_ball_style(i: int) -> void:
	ball.material_override.set_shader_parameter("uA", lin(BALLS[i][0]))
	ball.material_override.set_shader_parameter("uB", lin(BALLS[i][1]))
func props(ref_st: int, red: bool) -> void: # الكارت في إيد الحكم
	card.visible = ref_st == 23 and men[22].s.visible
	if card.visible:
		card.material_override.set_shader_parameter("uA", Vector3(.85, .02, .02) if red else Vector3(.95, .72, .02))

static func seat(side: int, along: float, up: float) -> Vector3: # نقطة على المدرج السفلي. side: 0 قدام، 1 ورا، 2 شمال، 3 يمين
	var y := 1.3 + up * 10.8
	if side < 2: return Vector3(along, y, (41.5 + up * 12.6) * (-1 if side == 0 else 1))
	return Vector3((60.0 + up * 12.6) * (-1 if side == 2 else 1), y, along)
func build_life() -> void:
	var q := PlaneMesh.new()
	q.size = Vector2(2.6, 1.7)
	q.subdivide_width = 9
	q.orientation = PlaneMesh.FACE_Z
	q.center_offset = Vector3(1.3, 0, 0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 74
	flags.multimesh = mm
	flags.material_override = mats.FLAG
	flags.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flags.custom_aabb = AABB(Vector3(-90, 0, -70), Vector3(180, 30, 140))
	add_child(flags)
	var qd := QuadMesh.new()
	qd.size = Vector2(2, 2)
	for x in [-71.0, -51.6, 51.6, 71.0]:
		for z in [-1, 1]:
			var g := MeshInstance3D.new()
			g.mesh = qd
			g.material_override = mats.GLOW
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
			g.transform = Transform3D(Basis.from_scale(Vector3.ONE * 17.0), Vector3(x, 31.4, z * (33.2 if absf(x) > 60 else 52.8)))
			add_child(g)
			glows.append(g)
	var part := func(n: CPUParticles3D, mesh: Mesh, amount: int, life: float):
		n.mesh = mesh
		n.amount = amount
		n.lifetime = life
		n.one_shot = true
		n.emitting = false
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	var bit := QuadMesh.new()
	bit.size = Vector2(.13, .2)
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bm.vertex_color_use_as_albedo = true
	bit.material = bm
	part.call(conf, bit, 260, 6.5)
	conf.explosiveness = .75
	conf.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	conf.emission_box_extents = Vector3(13, 2.5, 12)
	conf.direction = Vector3(0, 1, 0)
	conf.spread = 60.0
	conf.initial_velocity_min = 1.0
	conf.initial_velocity_max = 5.0
	conf.gravity = Vector3(.3, -1.5, 0)
	conf.damping_min = .5
	conf.damping_max = 1.2
	conf.angular_velocity_min = -320.0
	conf.angular_velocity_max = 320.0
	conf.angle_max = 360.0
	conf.particle_flag_rotate_y = true
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, .12, .6, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, .8), Color(1, 1, 1, .4), Color(1, 1, 1, 0)])
	var grow := Curve.new()
	grow.add_point(Vector2(0, .25))
	grow.add_point(Vector2(1, 1))
	for i in 4:
		var pm := QuadMesh.new()
		pm.size = Vector2(9, 9)
		var sm := mat(Sh.PUFF)
		pm.material = sm
		var n := CPUParticles3D.new()
		part.call(n, pm, 16, 5.0)
		n.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		n.emission_sphere_radius = 1.2
		n.direction = Vector3(.2, 1, 0)
		n.spread = 18.0
		n.initial_velocity_min = 1.2
		n.initial_velocity_max = 3.2
		n.gravity = Vector3(.5, .2, 0)
		n.color_ramp = fade
		n.scale_amount_curve = grow
		smoke.append(n)
func paint_flags(a: String, b: String, c: String, d: String) -> void: # أغلبهم لصاحب الأرض
	var mm: MultiMesh = flags.multimesh
	var R := RandomNumberGenerator.new()
	R.seed = 5
	for i in mm.instance_count:
		var away := i % 5 == 4
		var side: int = [0, 0, 2, 3, 0, 1][i % 6]
		var al := R.randf_range(-42, 42) if side < 2 else R.randf_range(-26, 26)
		if away:
			side = 0 if i % 2 else 3
			al = R.randf_range(27, 44) if side == 0 else R.randf_range(-26, -8)
		var p := seat(side, al, R.randf_range(.1, .8) * tier) + Vector3(0, 2.3, 0)
		var yaw: float = [0.0, PI, PI * .5, -PI * .5][side] + R.randf_range(-.5, .5)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * R.randf_range(.6, 1.15)), p))
		var x := lin(c if away else a)
		var y := lin(d if away else b)
		mm.set_instance_color(i, Color(x.x, x.y, x.z, R.randf()))
		mm.set_instance_custom_data(i, Color(y.x, y.y, y.z, float(R.randi() % 4) / 8.0))
func cheer(side: float, a: String, b: String) -> void: # احتفال الهدف: قصاصات من فوق ودخان بألوان الفريق ورا الجون
	conf.position = Vector3(side * 43.0, 10.0, 0)
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array([0.0, .4, .75])
	g.colors = PackedColorArray([Color(a), Color(b), Color("#ffd21f")])
	conf.color_initial_ramp = g
	conf.amount = 110 if low else 260
	conf.visible = true
	conf.restart()
	conf.emitting = true
	var col := Color(a) if Color(a).get_luminance() < .8 else Color(b)
	for i in smoke.size():
		smoke[i].position = seat(3 if side > 0 else 2, -21.0 + i * 14.0, .12) + Vector3(0, .5, 0)
		(smoke[i].mesh.material as ShaderMaterial).set_shader_parameter("uC", lin(col.lightened(.2).to_html(false)))
		smoke[i].visible = not low
		smoke[i].restart()
		smoke[i].emitting = not low
func calm() -> void:
	conf.restart()
	conf.emitting = false
	conf.visible = false
	for n in smoke:
		n.restart()
		n.emitting = false
		n.visible = false

func put(m: Mesh, mt: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mt
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(i)
	return i
func obj_mat(c: Vector3, k := 0) -> ShaderMaterial:
	if not mats.has("OBJ"): mats.OBJ = mat(Sh.OBJ)
	var m: ShaderMaterial = mats.OBJ.duplicate()
	m.set_shader_parameter("uA", c)
	m.set_shader_parameter("uK", k)
	mats["obj%d" % mats.size()] = m
	return m

func indices(n: String) -> PackedInt32Array:
	var b := bytes(n)
	var o := PackedInt32Array()
	o.resize(b.size() / 2)
	for i in o.size(): o[i] = b.decode_u16(i * 2)
	return o
func obj_mesh(n: String) -> ArrayMesh:
	var f := bytes("f:" + n).to_float32_array()
	var c := f.size() / 7
	var v := PackedVector3Array(); var nn := PackedVector3Array()
	v.resize(c); nn.resize(c)
	for i in c:
		v[i] = Vector3(f[i * 7], f[i * 7 + 1], f[i * 7 + 2])
		nn[i] = Vector3(f[i * 7 + 3], f[i * 7 + 4], f[i * 7 + 5])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_INDEX] = indices("j:" + n)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
func flat_mesh(n: String) -> ArrayMesh: # مدرجات وشبكة: مكان، إحداثي، اتجاه
	var f := bytes(n).to_float32_array()
	var c := f.size() / 9
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var u := PackedFloat32Array()
	v.resize(c); nn.resize(c); u.resize(c * 4)
	for i in c:
		v[i] = Vector3(f[i * 9], f[i * 9 + 1], f[i * 9 + 2])
		nn[i] = Vector3(f[i * 9 + 6], f[i * 9 + 7], f[i * 9 + 8])
		for k in 3: u[i * 4 + k] = f[i * 9 + 3 + k]
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_CUSTOM0] = u
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m
func man_mesh(n: String) -> ArrayMesh:
	var b := bytes("m:" + n)
	var c := b.size() / 48
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var uv := PackedVector2Array(); var bo := PackedInt32Array(); var w := PackedFloat32Array(); var c0 := PackedFloat32Array(); var c1 := PackedFloat32Array()
	v.resize(c); nn.resize(c); uv.resize(c); bo.resize(c * 4); w.resize(c * 4); c0.resize(c * 4); c1.resize(c * 4)
	for i in c:
		var o := i * 48
		v[i] = Vector3(b.decode_float(o), b.decode_float(o + 4), b.decode_float(o + 8))
		nn[i] = Vector3(b.decode_s8(o + 12), b.decode_s8(o + 13), b.decode_s8(o + 14)).normalized()
		for k in 4:
			bo[i * 4 + k] = b[o + 16 + k]
			w[i * 4 + k] = b[o + 20 + k] / 255.0
		uv[i] = Vector2(b.decode_float(o + 28), b.decode_float(o + 32))
		for k in 3: c0[i * 4 + k] = b.decode_float(o + 36 + k * 4)
		c0[i * 4 + 3] = b[o + 24] + b[o + 25] / 260.0
		c1[i * 4] = nn[i].y; c1[i * 4 + 1] = v[i].y; c1[i * 4 + 2] = nn[i].z; c1[i * 4 + 3] = nn[i].x
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_BONES] = bo; a[Mesh.ARRAY_WEIGHTS] = w; a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_CUSTOM1] = c1; a[Mesh.ARRAY_INDEX] = indices("i:" + n)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	m.custom_aabb = AABB(Vector3(-80, -3, -60), Vector3(160, 12, 120))
	return m

func make_man() -> Dictionary:
	var s := Skeleton3D.new()
	add_child(s)
	for i in 16: s.add_bone("b%d" % i)
	var o := {"s": s, "far": null, "lk": null, "on": true}
	# خامة لكل لاعب: جسم، وراس وشعر. من غير مخزن مشترك
	o.mb = mats.MAN.duplicate()
	o.mh = mats.MAN.duplicate()
	mats["man%d" % mats.size()] = o.mb
	mats["man%d" % mats.size()] = o.mh
	for k in ["body", "head", "hair", "sb", "sh", "s0", "s1"]:
		var m := MeshInstance3D.new()
		s.add_child(m)
		m.skin = skin
		m.skeleton = NodePath("..")
		m.material_override = mats["SHADE" + k[1]] if k in ["s0", "s1"] else mats.SHADOW if k[0] == "s" else (o.mb if k == "body" else o.mh)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o[k] = m
	o.sb.mesh = meshes.body_lo
	o.sh.mesh = meshes.head_lo
	o.s0.mesh = meshes.body_lo
	o.s1.mesh = meshes.body_lo
	return o

# شكل اللاعب: ألوان الطقم والبشرة والشعر
func look(p: Dictionary, kit: Dictionary, boots := ["#17181a", "#f2f2f2"], gloves := "#e9e9e9") -> Dictionary:
	var l = p.look
	var gk: bool = p.pos == "GK"
	var nc := "#14161a" if lum(kit.c1) > .32 else "#ffffff"
	var v := func(h: String, w: float) -> Vector4:
		var c := lin(h)
		return Vector4(c.x, c.y, c.z, w)
	var pid := int(p.get("id", 0))
	var f3 := 0 if l.sk < 2 else (2 if l.sk < 4 else 4)
	var fs: Array = FACE[int(l.get("fc", (pid * 5 + int(l.sk) * 3 + int(p.get("num", 0))) % FACE.size())) % FACE.size()]
	var bl: int = int(l.get("bl", [1, 0, 1, 2, 1][(pid * 3 + int(p.get("num", 0))) % 5]))
	var tt: int = int(l.get("tt", [0, 1, 0, 0, 2, 0, 0][(pid + int(l.sk)) % 7]))
	return {"h": float(l.h), "bw": 1.0 + (l.h - 1.0) * .4 + [-.015, 0.0, .022][bl], "gk": gk, "face": f3 + pid % 2, "hs": int(l.hs),
		"par": {"p_c1": v.call(kit.c1, kit.pat), "p_c2": v.call(kit.c2, p.get("num", 0)), "p_sh": v.call(kit.c3, 1.0 if gk else 0.0), "p_so": v.call(kit.so, l.bd), "p_sk": v.call(D.SKINS[l.sk], l.hs), "p_hc": v.call(D.HAIRC[l.hc], fmod(pid * .618, 1.0)), "p_gd": v.call(kit.c2, 0), "p_bt": v.call(boots[0], 0), "p_b2": v.call(boots[1], 0), "p_nc": v.call(nc, 0), "p_gl": v.call(gloves, 0), "p_fc": Vector4(fs[0], fs[1], fs[2], fs[3]), "p_ex": Vector4(float(l.get("ls", 1 if (pid * 7) % 5 == 0 else 0)), [0.0, 1.0, -1.0][tt], [-1.0, 0.0, 1.15][bl], 1.0 if p.get("cap", false) else 0.0)}}

func draw_man(i: int, key, live: bool, x: float, z: float, a: float, lk: Dictionary, st: int, T: float, ph: float, sp: float, ex: float, t: float, y0 := 0.0) -> void:
	var m: Dictionary = men[i]
	if not recs.has(key): recs[key] = Rig.rec(x, z, a)
	var r: Dictionary = recs[key]
	if not r.has("y"): r.y = null
	if live: # اللي برّه الكادر ما يتحسبش
		var away := not seen(Vector3(x, 1.0, z))
		if away:
			m.s.visible = false
			if i > 22: flag2[i - 23].visible = false
			r.wait = r.get("wait", 0.0) + rig.fdt
			return
	var keep: float = rig.fdt
	rig.fdt = minf(.1, keep + r.get("wait", 0.0))
	r.wait = 0.0
	rig.player(r, live, x, z, a, lk, st, T, ph, sp, ex, t, y0)
	rig.fdt = keep
	var s: Skeleton3D = m.s
	s.visible = true
	for b in 16: s.set_bone_pose(b, rig.B[b])
	if i >= 22:
		var hand: Transform3D = rig.B[9] * Transform3D(Basis.IDENTITY, Vector3(0, -.07, 0))
		if i == 22: card.transform = hand * Transform3D(Basis.IDENTITY, Vector3(0, -.08, .02))
		else:
			flag2[i - 23].visible = true
			flag2[i - 23].transform = hand
	var far: bool = cam.position.distance_to(Vector3(x, 1, z)) * tan(deg_to_rad(cam.fov) * .5) * 2.0 > [4.0, 7.5, 13.0, 24.0][q]
	if m.lk != lk or m.far != far:
		m.far = far
		var lo := "_lo" if far else ""
		m.body.mesh = meshes["body" + lo]
		m.head.mesh = meshes.head_lo if far else meshes["head%d" % lk.face]
		m.hair.visible = lk.hs > 0
		if lk.hs > 0: m.hair.mesh = meshes["hair_" + HAIR[lk.hs] + lo]
		if m.lk != lk:
			m.lk = lk
			for n in [m.mb, m.mh]:
				for k in lk.par: n.set_shader_parameter(k, lk.par[k])
	m.mb.set_shader_parameter("p_v", Vector4(clampf(r.vx, -9, 9), 0, clampf(r.vz, -9, 9), i) if live else Vector4(0, 0, 0, i))
	m.sb.visible = not low
	m.sh.visible = not low
	var two: bool = q > 2 and night and not far
	m.s0.visible = two
	m.s1.visible = two
func seen(p: Vector3) -> bool:
	var q := cam.global_transform.affine_inverse() * p
	if q.z > 1.0: return false
	var vp := get_viewport().get_visible_rect().size
	var h := tan(deg_to_rad(cam.fov) * .5) * -q.z
	return absf(q.y) < h + 2.5 and absf(q.x) < h * vp.x / maxf(1.0, vp.y) + 3.0
func hide_from(i: int) -> void:
	for k in range(i, men.size()): men[k].s.visible = false
	for f in flag2: f.visible = false
	card.visible = false

func set_ball(p: Vector3, r := 0.13, show := true) -> void:
	ball.visible = show
	ball_sh.visible = show
	var d := p - last_ball
	d.y = 0
	var q := ball.transform.basis.orthonormalized()
	if d.length() > .0005 and d.length() < 2.0: q = Basis(Vector3(d.z, 0, -d.x).normalized(), d.length() / r) * q
	last_ball = p
	ball.transform = Transform3D(q.scaled(Vector3(r, r, r)), p)
	ball_sh.transform = ball.transform

func set_time(i: int) -> void:
	var e: Dictionary = TIMES[i].duplicate()
	if wet:
		e.fd = .0046
		e.sc = e.sc * (.8 if i == 2 else .62)
		if i < 2:
			e.fog = Vector3(.42, .47, .52)
			e.hz = Vector3(.5, .55, .6)
			e.z = Vector3(.28, .33, .4)
			e.sa = .22
	night = i == 2
	for b in beams: b.visible = night and q > 2
	mats.SHADE0.set_shader_parameter("uSh", Vector3(-.62, .85, -.5)); mats.SHADE1.set_shader_parameter("uSh", Vector3(.66, .85, -.48))
	mats.SHADE0.set_shader_parameter("uA", .17); mats.SHADE1.set_shader_parameter("uA", .15)
	for k in mats:
		var m: ShaderMaterial = mats[k]
		m.set_shader_parameter("uSun", e.sun.normalized()); m.set_shader_parameter("uSunC", e.sc); m.set_shader_parameter("uSky", e.sky); m.set_shader_parameter("uGnd", e.gnd)
		m.set_shader_parameter("uFogC", e.fog); m.set_shader_parameter("uFog", e.fd); m.set_shader_parameter("uNight", e.n)
	mats.SHADOW.set_shader_parameter("uSh", e.sh); mats.SHADOW.set_shader_parameter("uA", e.sa)
	for g in glows: g.visible = i > 0
	mats.GLOW.set_shader_parameter("uPow", 1.15 if i == 2 else .4)
	mats.SKY.set_shader_parameter("uZ", e.z); mats.SKY.set_shader_parameter("uHz", e.hz)
func set_crowd(a: String, b: String, c: String, d := "#ffffff") -> void:
	paint_flags(a, b, c, d)
	mats.WORLD.set_shader_parameter("uC1", lin(a)); mats.WORLD.set_shader_parameter("uC2", lin(b)); mats.WORLD.set_shader_parameter("uC3", lin(c))
func excite(v: float) -> void:
	mats.WORLD.set_shader_parameter("uExc", v)
	mats.FLAG.set_shader_parameter("uExc", v)

# حلقات وعلامات على الأرض
func mark(kind: String, p: Vector3, s: float, c: Color) -> void:
	if mk_used >= marks.size():
		var n := MeshInstance3D.new()
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		n.material_override = mt
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		marks.append(n)
	var m: MeshInstance3D = marks[mk_used]
	mk_used += 1
	if not meshes.has("ring"):
		var t := TorusMesh.new()
		t.inner_radius = .37; t.outer_radius = .47; t.rings = 28; t.ring_segments = 3
		meshes.ring = t
		var y := CylinderMesh.new()
		y.top_radius = .13; y.bottom_radius = 0.0; y.height = .2; y.radial_segments = 10; y.rings = 1
		meshes.tri = y
	m.mesh = meshes[kind]
	m.transform = Transform3D(Basis.from_scale(Vector3(s, s * (.12 if kind == "ring" else 1.0), s)), p)
	m.material_override.albedo_color = c
	m.visible = true
func marks_begin() -> void: mk_used = 0
func marks_end() -> void:
	for i in range(mk_used, marks.size()): marks[i].visible = false

func look_from(e: Vector3, t: Vector3, f: float, ox := 0.0, oy := 0.0) -> void:
	cam.look_at_from_position(e, t)
	cam.fov = rad_to_deg(f)
	if ox != 0.0 or oy != 0.0:
		var vp := get_viewport().get_visible_rect().size
		var h := tan(f * .5)
		cam.position += cam.basis * Vector3(-ox * h * vp.x / maxf(1.0, vp.y), -oy * h, 0) * e.distance_to(t)
	if shake > .002:
		var k := Time.get_ticks_msec() * .001
		cam.position += (cam.basis.x * sin(k * 47.0) + cam.basis.y * sin(k * 61.0 + 1.0)) * shake * .1
	sky.position = cam.position
	if q > 2: # النجيلة المجسمة بتبان في اللقطات القريبة بس
		var show_ := e.y < 4.2 and e.distance_to(t) < 12.0
		grass.visible = show_
		if show_:
			var c := t.lerp(e, .25)
			grass.position = Vector3(snappedf(c.x, .5), .0, snappedf(c.z, .5))
	if wet: rain.position = cam.position - cam.basis.z * 11.0 + Vector3(0, 8.0, 0)

func _process(dt: float) -> void:
	shake *= pow(.02, dt)
	if hit.w > .001:
		hit.w *= pow(.12, dt)
		mats.NET.set_shader_parameter("uHit", hit)

# ---------- صور الوشوش: لاعب واقف بعيد عن الملعب وكاميرا صغيرة قدامه
var pv: SubViewport
var pm = null
func face_cam() -> void:
	pv = SubViewport.new()
	pv.size = Vector2i(176, 176)
	pv.transparent_bg = true
	pv.msaa_3d = Viewport.MSAA_4X
	pv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(pv)
	var c := Camera3D.new()
	c.far = 4.0
	c.near = .1
	c.fov = 30
	pv.add_child(c)
	c.look_at_from_position(Vector3(500.12, 1.72, 1.12), Vector3(500, 1.66, 0))
	c.current = true
	pm = make_man()
	for k in ["sb", "sh", "s0", "s1"]: pm[k].visible = false
	for k in ["body", "head", "hair"]: pm[k].custom_aabb = AABB(Vector3(490, -3, -10), Vector3(20, 10, 20))
	for k in [pm.mb, pm.mh]: k.set_shader_parameter("uQ", 2.0)
func pose_face(lk: Dictionary) -> void:
	if not pv: face_cam()
	var r: Dictionary = Rig.rec(500.0, 0.0, 0.0)
	r.y = null
	var kd: float = rig.fdt
	var kb = rig.BP
	rig.fdt = .05
	rig.BP = Vector3(500.1, 1.5, 6)
	rig.player(r, false, 500.0, 0.0, 0.0, lk, 20, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0)
	rig.fdt = kd
	rig.BP = kb
	for b in 16: pm.s.set_bone_pose(b, rig.B[b])
	pm.body.mesh = meshes.body
	pm.head.mesh = meshes["head%d" % lk.face]
	pm.hair.visible = lk.hs > 0
	if lk.hs > 0: pm.hair.mesh = meshes["hair_" + HAIR[lk.hs]]
	for n in [pm.mb, pm.mh]: for k in lk.par: n.set_shader_parameter(k, lk.par[k])
	pm.mb.set_shader_parameter("p_v", Vector4(0, 0, 0, 1))
	pm.s.visible = true
	pv.render_target_update_mode = SubViewport.UPDATE_ONCE
