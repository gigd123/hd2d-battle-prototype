class_name RoomsC
extends RefCounted
## C 北方雪國：灰岩厚牆、低矮、獸皮鹿角：室內格局。欄位說明在 room_layouts.gd 檔頭。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 c_hall、c_inn。城堡只寫大廳
const USE := {}

const ROOMS := {
	"c_hall": {
		"name": "北方雪國・領主大廳", "nation": "c", "kind": "hall", "style": "rough", "w": 18.0, "d": 21.0, "h": 4.9, "door_scale": 1.15, "bright": 1.35,
		"floor": [L.SLAB, Color(0.92, 0.90, 0.90)], "dais_floor": [L.PLANK, Color(0.80, 0.70, 0.62)], "dais": [[-5.2, 5.2, -10.5, -6.9, 0.4, -2.2, 2.2, 0.7]],
		"col_z": [-4.4, 1.6, 7.4],
		"windows": {"e": [["small", -7.9, 2.7, 1.5], ["small", -2.6, 2.7, 1.5], ["small", 7.9, 2.7, 1.5]], "w": [["small", -7.9, 2.7, 1.5], ["small", 2.6, 2.7, 1.5], ["small", 7.9, 2.7, 1.5]], "n": [["small", -6.8, 2.6, 1.5], ["small", 6.8, 2.6, 1.5]]},
		"on_wall": [["hang", "n", -2.4, {"id": "hide", "y": 2.5, "s": 2.4, "z": 0.45}], ["hang", "n", 2.4, {"id": "hide", "y": 2.5, "s": 2.4, "z": 0.45}], ["hang", "n", 0.0, {"id": "antlers", "y": 3.5, "s": 2.4, "z": 0.4}],
			["platform", "w", -0.8, {"w": 7.0, "d": 1.9}], ["platform", "e", 3.0, {"w": 7.0, "d": 1.9}], ["hang", "w", 0.0, {"id": "antlers", "y": 2.9, "s": 1.6, "z": 0.4}], ["hang", "w", -5.3, {"id": "axes", "y": 2.4, "s": 1.6, "z": 0.45}], ["hang", "e", -5.3, {"id": "axes", "y": 2.4, "s": 1.6, "z": 0.45}], ["hang", "e", 2.6, {"id": "hide", "y": 2.6, "s": 1.8, "z": 0.45}],
			["sled", "e", -7.9, {}], ["kegs", "w", 6.6, {"n": 3}], ["banner", "s", -4.4, {"y": 4.0, "w": 1.2, "ln": 1.9}], ["banner", "s", 4.4, {"y": 4.0, "w": 1.2, "ln": 1.9}]],
		"parts_list": [["throne", 0, -9.0, 0], ["furrug", 0, -7.8, 0, {"s": 2.4}], ["chair", -2.6, -8.9, 0, {"back": 1.5}], ["chair", 2.6, -8.9, 0, {"back": 1.5}], ["brazier", -4.4, -7.7, 0], ["brazier", 4.4, -7.7, 0],
			["hearth", 0, 1.6, 90, {"ln": 5.4, "w": 1.6, "e": 5.0, "range": 13.0}], ["table", -2.75, 1.6, 90, {"ln": 5.6, "w": 0.95}], ["table", 2.75, 1.6, 90, {"ln": 5.6, "w": 0.95}],
			["column", -4.9, -4.4, 0, {"style": "rough", "h": 4.8}], ["column", 4.9, -4.4, 0, {"style": "rough", "h": 4.8}], ["column", -4.9, 1.6, 0, {"style": "rough", "h": 4.8}], ["column", 4.9, 1.6, 0, {"style": "rough", "h": 4.8}], ["column", -4.9, 7.4, 0, {"style": "rough", "h": 4.8}], ["column", 4.9, 7.4, 0, {"style": "rough", "h": 4.8}],
			["furrug", 0, -3.6, 90, {"s": 2.6}], ["furrug", 0, 7.0, 0, {"id": "blanket", "s": 1.7}], ["chandelier", 0, -4.4, 0, {"y": 3.3, "kind": "antler", "n": 7, "top": 4.8}], ["chandelier", 0, 7.4, 0, {"y": 3.3, "kind": "antler", "n": 7, "top": 4.8}],
			["woodpile", 7.2, 8.6, 90], ["woodpile", 7.2, -2.6, 90], ["rack", -7.2, -7.8, 70, {"w": 2.2}], ["armor", 7.3, -5.6, -60], ["chest", -6.9, 9.4, 180]],
		"places": [["領主座位", 0, -5.4, "任務、外交之後開放"], ["火塘", 0, 5.4, ""], ["獵獲牆", -6.2, -4.6, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -7.6), "steward_at": Vector2(-2.6, -5.6),
		"people": [["guard", [Vector2(-3.3, -6.2)], S], ["guard", [Vector2(3.3, -6.2)], S], ["guard", [Vector2(-1.8, 9.4)], N], ["guard", [Vector2(1.8, 9.4)], N], ["archer", [Vector2(6.2, -3.9)], Vector2(-1, 1)], ["folk", [Vector2(0.4, -2.2)], S], ["folk", [Vector2(-6.4, 4.2), Vector2(-6.2, -3.4), Vector2(-6.4, -5.4)]], ["folk", [Vector2(5.9, 8.8)], Vector2(-1, -1)]],
	},
	"c_inn": {
		"name": "北方雪國・旅店", "nation": "c", "kind": "inn", "style": "rough", "w": 15.0, "d": 13.0, "h": 4.1, "door": "door", "door_scale": 1.1, "bright": 1.4,
		"floor": [L.PLANK, Color(0.74, 0.64, 0.56)],
		"windows": {"e": [["small", -2.2, 2.4, 1.4], ["small", 4.2, 2.4, 1.4]], "w": [["small", 2.2, 2.4, 1.4], ["small", -4.3, 2.4, 1.4]]},
		"on_wall": [["kegs", "n", -6.0, {"n": 2, "rows": 2}], ["shelf", "n", -3.9, {"id": "cups", "s": 1.3, "y": 1.2}], ["hang", "n", -1.7, {"id": "fish", "y": 2.2, "s": 1.6, "z": 0.45}], ["hang", "n", 1.7, {"id": "antlers", "y": 2.9, "s": 2.0, "z": 0.4}], ["hang", "n", 4.6, {"id": "hide", "y": 2.2, "s": 1.9, "z": 0.45}],
			["sled", "n", 6.4, {}], ["platform", "e", 0.2, {"w": 4.4, "d": 1.6}], ["hang", "e", 0.0, {"id": "blanket", "y": 2.4, "s": 1.2, "z": 0.45}], ["hang", "w", 1.2, {"id": "notices", "y": 1.9, "s": 1.7, "z": 0.45}], ["hang", "w", -1.0, {"id": "hide", "y": 2.3, "s": 1.7, "z": 0.45}], ["sacks", "w", -5.4, {"n": 5}], ["sacks", "s", -5.0, {"n": 4}]],
		"parts_list": [["counter", -4.4, -3.6, 0, {"ln": 3.8}], ["hearth", 0, 0.8, 0, {"ln": 2.4, "w": 2.0, "e": 5.4, "range": 12.0}],
			["bench", 0, -1.0, 0, {"ln": 2.6, "fur": true}], ["bench", 0, 2.7, 0, {"ln": 2.6, "fur": true}], ["bench", 2.1, 0.8, 90, {"ln": 2.0, "fur": true}], ["bench", -2.1, 0.8, 90, {"ln": 2.0, "fur": true}],
			["furrug", 0, 4.6, 0, {"id": "blanket", "s": 1.5}], ["rtable", -4.8, 0.4, 0, {"n": 3}], ["rtable", -4.6, 4.2, 0, {"n": 3, "set": "feast"}], ["rtable", 4.4, 4.4, 0, {"n": 4, "r": 0.7}], ["rtable", 3.8, -3.4, 0, {"n": 3}],
			["column", -3.3, -1.7, 0, {"style": "post", "h": 4.0}], ["column", 3.3, -1.7, 0, {"style": "post", "h": 4.0}], ["column", -3.0, 5.0, 0, {"style": "post", "h": 4.0}], ["column", 2.7, 5.4, 0, {"style": "post", "h": 4.0}],
			["woodpile", 6.2, 5.0, 90], ["chandelier", -4.4, 1.6, 0, {"y": 3.0, "kind": "antler", "n": 6, "r": 0.7, "top": 4.0, "e": 1.6}], ["chandelier", 4.2, 1.6, 0, {"y": 3.0, "kind": "antler", "n": 6, "r": 0.7, "top": 4.0, "e": 1.6}], ["furrug", 3.6, -3.4, 40, {"s": 1.9}], ["barrel", 6.2, -3.6, 0]],
		"places": [["櫃檯", -4.4, -2.5, "住宿之後開放"], ["傭兵桌", 3.8, 3.4, "傭兵招募之後開放"], ["布告", -5.6, 1.6, "情報之後開放"], ["火塘", 0, 3.4, ""]],
		"npcs": [["folk", "旅店老闆", -4.4, -4.5, S, "雪大，把靴子放火邊烤一烤。"], ["swordsman", "部族勇士", 5.4, 3.3, Vector2(-1, 1), "雪地裡打仗，靠的是腳力。改天再談。"], ["archer", "老獵人", 2.6, -2.8, Vector2(1, -0.4), "山口往哪走，我閉著眼都知道。"]],
		"people": [["folk", [Vector2(-1.4, -1.9)], Vector2(0.6, 1)], ["folk", [Vector2(1.3, 3.5)], Vector2(-0.5, -1)], ["folk", [Vector2(-5.6, 3.2)], Vector2(1, 1)], ["folk", [Vector2(-1.4, -3.4), Vector2(1.2, -2.8), Vector2(1.6, -5.0)]], ["folk", [Vector2(4.9, -4.6)], Vector2(-1, 1)]],
	},
}
