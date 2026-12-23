class_name HdSprite
extends MeshInstance3D
## 新美術的單張人物圖（玩家、坐騎的一個圖層）。屬性名稱跟 Sprite3D 一樣（frame、flip_h、modulate、billboard），
## 所以 LayeredActorVisual 不用分兩套寫法。

var _mat: ShaderMaterial

var frame := 0:
	set(v):
		if v != frame:
			frame = v
			_mat.set_shader_parameter("frame", float(v))
var flip_h := false:
	set(v):
		if v != flip_h:
			flip_h = v
			_mat.set_shader_parameter("flip", 1.0 if v else 0.0)
var modulate := Color.WHITE:
	set(v):
		if v != modulate:
			modulate = v
			_mat.set_shader_parameter("modulate", v)
var billboard := BaseMaterial3D.BILLBOARD_FIXED_Y:
	set(v):
		if v != billboard:
			billboard = v
			_mat.set_shader_parameter("full_billboard", v == BaseMaterial3D.BILLBOARD_ENABLED)

## 坐騎用：往前走 1 公尺地面升高幾公尺，馬身跟著斜坡傾斜
var ground_slope := 0.0:
	set(v):
		if absf(v - ground_slope) > 0.01:
			ground_slope = v
			_mat.set_shader_parameter("ground_slope", v)


## 騎在馬上的圖層：從節點到馬腳底、從節點到鞍座真正位置的位移（用途見 actor_hd.gdshader）
func set_seat(foot: Vector3, shadow_shift: Vector3) -> void:
	_mat.set_shader_parameter("foot", foot)
	_mat.set_shader_parameter("shadow_shift", shadow_shift)


static func create(atlas: HdAtlas, tint: Color) -> HdSprite:
	var s := HdSprite.new()
	s._mat = atlas.material("res://shaders/actor_hd.gdshader")
	if tint.a > 0.0:
		s._mat.set_shader_parameter("team", tint)
	var q := QuadMesh.new()
	q.material = s._mat
	s.mesh = q
	s.layers = 1 << (LayeredActorVisual.SPRITE_LAYER - 1)
	s.custom_aabb = AABB(Vector3(-3.5, -1, -3.5), Vector3(7, 7, 7))      # 紙片在著色器裡放大、旋轉，引擎算不到真正範圍
	HdAtlas.register_caster(s)
	return s
