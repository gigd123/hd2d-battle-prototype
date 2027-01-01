class_name HdRigs
extends RefCounted
## 新美術（細像素、吃光）烘焙用的模型：骨架、動作、武器沿用 ProceduralRigs，外觀沿用美術樣張的 SampleRigs。
##
## soldier()：同一副骨架上同時掛四種穿著，用名稱前綴分成四個圖層（見 configs/hd_knight.json）：
##   Knight__ 全罩盔騎士（玩家與騎兵）、Foot__ 寬沿鐵帽（步兵）、Spear__ 圓盔護鼻（長槍兵）、Archer__ 兜帽皮甲（弓弩投矛）
## 盾是尖底盾（Shield__），方盾沿用 ProceduralRigs 的 Pavise*。

const LOOKS := {"Knight": "knight", "Foot": "sword", "Spear": "spear", "Archer": "archer"}
const WEAPONS := ["Sword", "Spear", "GSword", "Axe", "Mace", "Bow", "Xbow", "Jav", "Glaive", "Modao", "Pavise"]


static func build(rig_name: String) -> Node3D:
	match rig_name:
		"soldier":
			return soldier()
		"horse", "reindeer", "snow_deer":
			return MountRigs.build(rig_name)
	if rig_name == "elephant_o" or MountRigs.KINDS.has(rig_name) or TribeTacks.has(rig_name) or LordTacks.has(rig_name):       # 各國專屬的馬具
		return MountRigs.build(rig_name)
	if rig_name == WearRigs.LOOK:             # 可以換裝的人
		return WearRigs.build_baking()
	if NationRigs.has_look(rig_name):
		return NationRigs.build(rig_name)
	return ProceduralRigs.build(rig_name)


static func _is_weapon(n: String) -> bool:
	for w in WEAPONS:
		if n.begins_with(w):
			return true
	return false


static func soldier() -> Node3D:
	var root := ProceduralRigs.build_knight()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if not _is_weapon(m.name):
			m.get_parent().remove_child(m)
			m.free()
	for prefix in LOOKS:
		var src := SampleRigs.soldier(LOOKS[prefix])
		_move(src, src, root, prefix)
		src.free()
	NationRigs.b_weapons(root.find_child("WeaponMount", true, false) as Node3D)
	(root.find_child("Head", true, false) as Node3D).scale = Vector3.ONE * 1.18
	return root


## 把 src 裡的外觀零件搬到 root 同名的關節底下，並加上前綴；src 多出來的關節（箭袋、披風）整個搬過去
static func _move(n: Node, src: Node3D, root: Node3D, prefix: String) -> void:
	var to := root if n == src else root.find_child(n.name, true, false)
	for c in n.get_children():
		var nm := String(c.name)
		if c is MeshInstance3D:
			# 騎槍護手盤、槍旗會跟著武器層走，不屬於身體
			if n.name == "WeaponMount" or n.name == "BowMount" or _is_weapon(nm):
				continue
			n.remove_child(c)
			c.name = prefix + "__" + nm
			to.add_child(c)
		elif nm == "ShieldFront":
			if prefix != "Foot":
				continue
			n.remove_child(c)
			_rename(c, "Shield")
			to.add_child(c)
		elif c is Node3D and root.find_child(nm, true, false) == null:
			n.remove_child(c)
			_rename(c, prefix)
			c.name = prefix + "J_" + nm
			to.add_child(c)
		elif c is Node3D:
			_move(c, src, root, prefix)


static func _rename(n: Node, prefix: String) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.name = prefix + "__" + String(m.name)
