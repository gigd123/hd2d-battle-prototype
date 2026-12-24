class_name SettlementModels
extends RefCounted
## 大地圖據點的入口：依國家風格找造型檔 style_<國家>.gd，檔裡有 city、castle、village 三個函式。
## 新增國家或蠻族文化群只要加一個造型檔（零件見 SettlementKit），這裡不用改。
## 畫面檢查：godot --path . res://scenes/settlement_shot.tscn -- --style=a --out=圖.png

const DIR := "res://scripts/world_map/settlements/style_%s.gd"
const SCALE := {"city": 1.22, "castle": 1.22, "village": 1.0}   # 放上大地圖時放大多少，比軍隊大一截才像城
const RADIUS := {"city": 8.2, "castle": 5.4, "village": 5.2}     # 放大後的占地半徑
const LABEL_Y := {"city": 8.6, "castle": 9.4, "village": 4.6}


## style = 建築風格（蓋的國家），owner = 現在的主人（只決定旗子）
static func make(style: String, kind: String, owner: String) -> Node3D:
	var kit := SettlementKit.new(hash(style + kind))
	load(DIR % style).call(kind, kit)
	var root := kit.build()
	root.scale = Vector3.ONE * float(SCALE[kind])
	SettlementKit.set_owner_flag(root, owner)
	return root
