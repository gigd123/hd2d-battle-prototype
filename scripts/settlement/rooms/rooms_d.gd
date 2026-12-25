class_name RoomsD
extends RefCounted
## D 部落王國：高屋頂長屋、盾牌戰斧、船飾：室內格局。欄位說明在 room_layouts.gd 檔頭。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 d_hall、d_inn。城堡只寫大廳
const USE := {}

const ROOMS := {
	"d_hall": {
		"name": "部落王國・領主長屋", "nation": "d", "kind": "hall", "style": "stave", "w": 16.0, "d": 31.0, "h": 4.4, "rise": 6.6, "door_scale": 1.2, "bright": 1.2,
		"floor": [L.PLANK, Color(0.88, 0.70, 0.52)], "dais": [[-8.0, 8.0, -15.5, -10.8, 0.5, -3.0, 3.0, 0.9]],
		"col_x": 4.7, "col_z": [-10.4, -5.4, -0.4, 4.6, 9.6],
		"windows": {"n": [["small", -1.4, 8.6, 1.4], ["small", 1.4, 8.6, 1.4]], "s": [["small", -1.4, 8.6, 1.4], ["small", 1.4, 8.6, 1.4]], "e": [["small", -12.6, 2.8, 1.2], ["small", 12.6, 2.8, 1.2]], "w": [["small", -12.6, 2.8, 1.2], ["small", 12.6, 2.8, 1.2]]},
		"on_wall": [["platform", "w", 1.2, {"w": 19.0, "d": 1.7}], ["platform", "e", 1.2, {"w": 19.0, "d": 1.7}],
			["shieldrow", "w", -2.9, {"n": 4, "y": 2.7}], ["shieldrow", "w", 7.1, {"n": 4, "y": 2.7, "k": 1}], ["shieldrow", "e", -2.9, {"n": 4, "y": 2.7, "k": 2}], ["shieldrow", "e", 7.1, {"n": 4, "y": 2.7}], ["hang", "w", 2.1, {"id": "axes", "y": 2.7, "s": 2.0, "z": 0.2}], ["hang", "e", 2.1, {"id": "axes", "y": 2.7, "s": 2.0, "z": 0.2}],
			["oars", "n", -4.8, {"y": 3.0}], ["oars", "n", 4.8, {"y": 3.0}], ["banner", "n", -3.6, {"y": 7.0, "w": 1.3, "ln": 2.0}], ["banner", "n", 3.6, {"y": 7.0, "w": 1.3, "ln": 2.0}], ["shieldrow", "s", -4.6, {"n": 3, "y": 2.8}], ["shieldrow", "s", 4.6, {"n": 3, "y": 2.8, "k": 1}]],
		"parts_list": [["prow", 0, -13.8, 0, {"h": 4.9}], ["throne", 0, -12.4, 0], ["furrug", 0, -11.4, 0, {"s": 2.0}], ["chair", -2.7, -12.4, 0, {"back": 1.5}], ["chair", 2.7, -12.4, 0, {"back": 1.5}], ["brazier", -5.4, -11.6, 0], ["brazier", 5.4, -11.6, 0],
			["hearth", 0, 1.0, 90, {"ln": 10.0, "w": 1.5, "e": 6.4, "range": 14.0}], ["table", -2.7, 1.0, 90, {"ln": 9.4, "w": 0.95}], ["table", 2.7, 1.0, 90, {"ln": 9.4, "w": 0.95}],
			["column", -4.7, -10.4, 0, {"style": "stave", "h": 7.0}], ["column", 4.7, -10.4, 0, {"style": "stave", "h": 7.0}], ["column", -4.7, -5.4, 0, {"style": "stave", "h": 7.0}], ["column", 4.7, -5.4, 0, {"style": "stave", "h": 7.0}], ["column", -4.7, -0.4, 0, {"style": "stave", "h": 7.0}], ["column", 4.7, -0.4, 0, {"style": "stave", "h": 7.0}], ["column", -4.7, 4.6, 0, {"style": "stave", "h": 7.0}], ["column", 4.7, 4.6, 0, {"style": "stave", "h": 7.0}], ["column", -4.7, 9.6, 0, {"style": "stave", "h": 7.0}], ["column", 4.7, 9.6, 0, {"style": "stave", "h": 7.0}],
			["banner", -4.7, -2.9, 90, {"free": true, "y": 6.4, "w": 1.5, "ln": 1.7}], ["banner", 4.7, -2.9, 90, {"free": true, "y": 6.4, "w": 1.5, "ln": 1.7}], ["banner", -4.7, 7.1, 90, {"free": true, "y": 6.4, "w": 1.5, "ln": 1.7}], ["banner", 4.7, 7.1, 90, {"free": true, "y": 6.4, "w": 1.5, "ln": 1.7}],
			["chandelier", 0, -7.6, 0, {"y": 4.6, "r": 1.1, "top": 9.0, "e": 3.0}], ["chandelier", 0, 9.6, 0, {"y": 4.6, "r": 1.1, "top": 9.0, "e": 3.0}], ["furrug", 0, -7.6, 90, {"s": 2.6}], ["rack", -6.4, -9.0, 60, {"w": 2.2}], ["kegs", 6.6, 14.3, 180, {"n": 3}], ["barrel", -6.8, 13.8, 0], ["barrel", -5.9, 14.4, 0], ["armor", 6.6, -9.0, -60]],
		"places": [["王座", 0, -9.4, "任務、外交之後開放"], ["長火塘", 0, 7.4, ""], ["戰利品牆", 5.6, -7.4, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -11.3), "steward_at": Vector2(-2.6, -9.4),
		"people": [["guard", [Vector2(-3.7, -11.4)], S], ["guard", [Vector2(3.7, -11.4)], S], ["guard", [Vector2(-2.0, 13.6)], N], ["guard", [Vector2(2.0, 13.6)], N], ["swordsman", [Vector2(3.9, 7.4)], Vector2(-1, -1)], ["archer", [Vector2(-3.9, 8.0)], Vector2(1, -0.6)], ["folk", [Vector2(1.2, -5.4)], Vector2(-0.4, 1)], ["folk", [Vector2(0.4, 11.0), Vector2(0.2, 7.6), Vector2(3.0, 7.0)]]],
	},
	"d_inn": {
		"name": "部落王國・旅店", "nation": "d", "kind": "inn", "style": "stave", "w": 13.0, "d": 20.0, "h": 3.7, "rise": 5.2, "door": "door", "door_scale": 1.1, "bright": 1.3,
		"floor": [L.PLANK, Color(0.80, 0.64, 0.48)],
		"col_x": 4.0, "col_z": [-5.0, 0.0, 5.0],
		"windows": {"n": [["small", 0.0, 6.8, 1.4]], "s": [["small", 0.0, 6.8, 1.4]], "e": [["small", -8.6, 2.4, 1.2], ["small", 8.6, 2.4, 1.2]], "w": [["small", -8.6, 2.4, 1.2], ["small", 8.6, 2.4, 1.2]]},
		"on_wall": [["kegs", "n", -3.6, {"n": 3, "rows": 2}], ["kegs", "n", 3.6, {"n": 3, "rows": 2}], ["shelf", "n", 0.0, {"id": "cups", "s": 1.6, "y": 1.2}], ["hang", "n", 0.0, {"id": "axes", "y": 4.4, "s": 1.9, "z": 0.2}],
			["platform", "w", 2.0, {"w": 9.0, "d": 1.3}], ["platform", "e", 2.0, {"w": 9.0, "d": 1.3}], ["net", "w", -5.0, {"y": 3.0, "w": 3.0}], ["oars", "e", -4.8, {"y": 2.2}], ["shieldrow", "w", 2.4, {"n": 5, "y": 2.4}], ["shieldrow", "e", 2.4, {"n": 5, "y": 2.4, "k": 1}], ["hang", "s", 4.0, {"id": "fish", "y": 2.2, "s": 1.6, "z": 0.2}], ["hang", "s", -3.2, {"id": "notices", "y": 1.8, "s": 1.7, "z": 0.2}]],
		"parts_list": [["hull", 0, -5.9, 0, {"ln": 5.8}], ["hearth", 0, 2.0, 90, {"ln": 5.4, "w": 1.4, "e": 5.0, "range": 12.0}], ["table", -2.45, 2.0, 90, {"ln": 5.4, "w": 0.85, "set": "mugs"}], ["table", 2.45, 2.0, 90, {"ln": 5.4, "w": 0.85}],
			["column", -4.0, -5.0, 0, {"style": "stave", "h": 5.6}], ["column", 4.0, -5.0, 0, {"style": "stave", "h": 5.6}], ["column", -4.0, 0.0, 0, {"style": "stave", "h": 5.6}], ["column", 4.0, 0.0, 0, {"style": "stave", "h": 5.6}], ["column", -4.0, 5.0, 0, {"style": "stave", "h": 5.6}], ["column", 4.0, 5.0, 0, {"style": "stave", "h": 5.6}],
			["chandelier", 0, -3.4, 0, {"y": 3.9, "r": 0.9, "top": 7.6}], ["chandelier", 0, 6.8, 0, {"y": 3.9, "r": 0.9, "top": 7.6}], ["rtable", 3.6, 7.6, 0, {"n": 3, "r": 0.7}], ["barrel", -5.6, 8.8, 0], ["barrel", -5.6, 7.9, 0, {"s": 0.9}], ["crate", -4.7, 8.9, 12], ["rtable", -4.6, -2.8, 0, {"n": 2, "r": 0.5}], ["furrug", 0, 7.4, 0, {"s": 2.2}]],
		"places": [["船形吧台", 0, -4.7, "住宿之後開放"], ["傭兵桌", 2.6, 6.9, "傭兵招募之後開放"], ["布告", -3.2, 8.6, "情報之後開放"], ["長火塘", 0, 6.0, ""]],
		"npcs": [["folk", "旅店老闆", 0, -7.0, S, "坐！今晚的麥酒管夠。"], ["swordsman", "遠征傭兵", 4.7, 6.6, Vector2(-1, 1), "等船修好，咱們再談出海的價碼。"], ["archer", "老船長", 2.4, -3.6, Vector2(-0.4, -1), "峽灣外頭的風向，問我就對了。"]],
		"people": [["folk", [Vector2(-1.8, -4.0)], N], ["folk", [Vector2(-3.4, 5.6)], Vector2(1, -1)], ["folk", [Vector2(-0.6, -1.9)], S], ["folk", [Vector2(-1.0, 8.2), Vector2(-1.0, 5.6), Vector2(-3.6, 6.0)]], ["guard", [Vector2(-3.8, -1.9)], Vector2(-1, -1)], ["folk", [Vector2(2.9, 8.8)], Vector2(0.6, -1)]],
	},
}
