class_name SiegeStone
extends Node3D
## 攻城戰砸下來的一顆石頭：石頭、落點影子、碎石揚塵（投石機、城門上方的落石共用）。只管畫面，傷害由呼叫的人算。

var _stone: MeshInstance3D
var _shadow: MeshInstance3D
var _dust: Array[CPUParticles3D] = []


func setup(radius: float, hit_r: float, stone_mat: Material) -> void:
	_stone = rock(stone_mat, radius, Vector3.ZERO)
	_stone.top_level = true
	_stone.visible = false
	add_child(_stone)
	_shadow = MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = hit_r + 0.2
	disc.bottom_radius = hit_r + 0.2
	disc.height = 0.01
	disc.radial_segments = 20
	_shadow.mesh = disc
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(0.05, 0.04, 0.06, 0.4)
	disc.material = sm
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow.top_level = true
	_shadow.visible = false
	add_child(_shadow)
	# 碎石與揚塵
	var bit := BoxMesh.new()
	bit.size = Vector3.ONE * 0.2
	bit.material = stone_mat
	var puff := QuadMesh.new()
	puff.size = Vector2(0.9, 0.9)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.vertex_color_use_as_albedo = true
	pm.albedo_texture = SkillFX.soft_dot_tex()
	puff.material = pm
	var fade := Gradient.new()
	fade.set_color(0, Color(0.78, 0.72, 0.62, 0.85))
	fade.set_color(1, Color(0.62, 0.57, 0.50, 0.0))
	_dust.append(_burst(bit, 26, 6.0, -11.0))
	_dust.append(_burst(puff, 20, 2.6, 0.4))
	_dust[1].color_ramp = fade


## 飛行中：at 石頭位置、k 飛了幾成（影子越來越大、越黑）、to 落點
func fly(at: Vector3, k: float, to: Vector3, with_shadow: bool, delta: float) -> void:
	_stone.global_position = at
	_stone.rotation += Vector3(3.1, 0.7, 5.0) * delta
	var s := lerpf(0.5, 1.0, k)
	_shadow.scale = Vector3(s, 1, s)
	(_shadow.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color.a = lerpf(0.35, 0.85, k)
	_shadow.global_position = to + Vector3(0, 0.06, 0)
	_stone.visible = true
	_shadow.visible = with_shadow


func rest() -> void:
	_stone.visible = false
	_shadow.visible = false


func burst(at: Vector3) -> void:
	for p in _dust:
		p.global_position = at + Vector3(0, 0.3, 0)
		p.restart()
		p.emitting = true


func _burst(mesh: Mesh, n: int, speed: float, gravity: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.top_level = true
	p.emitting = false
	p.one_shot = true
	p.amount = n
	p.lifetime = 1.1
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.7
	p.direction = Vector3.UP
	p.spread = 65.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, gravity, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.7
	p.mesh = mesh
	add_child(p)
	return p


static func rock(mat: Material, r: float, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 1.8
	m.radial_segments = 7
	m.rings = 4
	mi.mesh = m
	mi.material_override = mat
	mi.position = at
	return mi
