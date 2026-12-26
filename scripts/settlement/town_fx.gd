class_name TownFx
extends RefCounted
## 據點裡的煙與火（粒子）：煙囪的炊煙、營火、小火籃。只有畫面。

static var _puff: Texture2D = null


## 一團像素圓點（16×16，邊緣打散）
static func _texture() -> Texture2D:
	if _puff == null:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for y in 16:
			for x in 16:
				var d := Vector2(x - 7.5, y - 7.5).length() + rng.randf_range(-1.2, 1.2)
				img.set_pixel(x, y, Color(1, 1, 1, 0.0 if d > 7.0 else (0.5 if d > 5.0 else 1.0)))
		_puff = ImageTexture.create_from_image(img)
	return _puff


static func _emitter(n: int, life: float, size: float, ramp: Array, scales: Vector2, up: Vector2, glow: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	p.preprocess = life
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 12, 8))
	p.visibility_range_end = 90.0
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0.25, 1, 0.08)
	m.spread = 9.0
	m.initial_velocity_min = up.x
	m.initial_velocity_max = up.y
	m.gravity = Vector3(0.16, 0.05, 0.04)
	m.scale_min = 0.8
	m.scale_max = 1.2
	var c := Curve.new()
	c.max_value = 4.0
	c.add_point(Vector2(0, scales.x))
	c.add_point(Vector2(1, scales.y))
	var ct := CurveTexture.new()
	ct.curve = c
	m.scale_curve = ct
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.6, 1.0])
	g.colors = PackedColorArray(ramp)
	var gt := GradientTexture1D.new()
	gt.gradient = g
	m.color_ramp = gt
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _texture()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if glow else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	q.material = mat
	p.draw_pass_1 = q
	return p


static func smoke(size := 0.55, c := Color(0.62, 0.63, 0.67)) -> GPUParticles3D:
	return _emitter(14, 5.0, size, [Color(c, 0.0), Color(c, 0.42 * c.a), Color(c, 0.22 * c.a), Color(c, 0.0)], Vector2(0.7, 3.2), Vector2(0.8, 1.2), false)


## 火：s = 大小（1 = 營火）；light = 加一盞照亮附近的燈
static func fire(s: float, light: bool) -> Node3D:
	var root := Node3D.new()
	var f := _emitter(26 if s > 0.6 else 10, 0.9, 0.62 * s, [Color(1.0, 0.86, 0.42, 0.9), Color(1.0, 0.62, 0.18, 1.0), Color(0.92, 0.28, 0.06, 0.8), Color(0.3, 0.08, 0.04, 0.0)],
		Vector2(1.2, 0.25), Vector2(1.0 * s, 1.9 * s), true)
	var m := f.process_material as ParticleProcessMaterial
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.42 * s
	m.gravity = Vector3(0.1, 0.6, 0)
	root.add_child(f)
	if light:
		var sm := smoke(0.6)
		sm.position.y = 1.4
		root.add_child(sm)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.28)
		l.light_energy = 2.2
		l.omni_range = 9.0
		l.position.y = 1.2
		root.add_child(l)
	return root
