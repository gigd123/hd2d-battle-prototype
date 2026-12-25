class_name RoomsE
extends RefCounted
## E 鋼鐵王國：同一個家族、深色石材、鐵件、少量木雕：室內格局。欄位說明在 room_layouts.gd 檔頭。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 e_hall、e_inn。城堡只寫大廳
const USE := {}

const ROOMS := {
	"e_hall": {
		"name": "鋼鐵王國・領主大廳", "nation": "e", "kind": "hall", "style": "iron", "w": 18.0, "d": 25.0, "h": 7.2, "bright": 1.35,
		"floor": [L.SLAB, Color(1.05, 1.05, 1.10)], "dais_floor": [L.ASHLAR, Color(0.52, 0.53, 0.57)], "dais": [[-9.0, 9.0, -12.5, -7.8, 0.6, -2.8, 2.8, 1.2]],
		"col_x": 5.2, "col_z": [-5.0, 0.6, 6.2],
		"windows": {"e": [["tall_window", -7.5, 4.6, 1.75], ["tall_window", 7.5, 4.6, 1.75], ["tall_window", 2.5, 4.6, 1.75]], "w": [["tall_window", -7.5, 4.6, 1.75], ["tall_window", -2.5, 4.6, 1.75], ["tall_window", 2.5, 4.6, 1.75], ["tall_window", 7.5, 4.6, 1.75]], "n": [["tall_window", -6.8, 4.4, 1.75], ["tall_window", 6.8, 4.4, 1.75]]},
		"on_wall": [["banner", "n", -3.0, {"y": 6.4, "w": 1.5, "ln": 3.6}], ["banner", "n", 3.0, {"y": 6.4, "w": 1.5, "ln": 3.6}], ["fireplace", "e", 0.0, {"w": 2.8, "h": 1.8, "top": 7.2, "over": "crest_e", "over_s": 1.6, "over_c": Color(0.75, 0.78, 0.84), "e": 6.4, "range": 13.0}],
			["hang", "w", -1.4, {"id": "portrait1", "y": 2.4, "s": 1.9, "z": 0.12}], ["hang", "w", 0.0, {"id": "portrait3", "y": 2.5, "s": 2.2, "z": 0.12}], ["hang", "w", 1.4, {"id": "portrait2", "y": 2.4, "s": 1.9, "z": 0.12}], ["shelf", "w", 9.9, {"id": "books", "s": 1.6}], ["hang", "w", -5.0, {"id": "swords", "y": 2.6, "s": 1.5, "z": 0.45}], ["hang", "e", 5.0, {"id": "axes", "y": 2.6, "s": 1.5, "z": 0.45}],
			["banner", "s", -4.6, {"y": 5.8, "w": 1.3, "ln": 2.8}], ["banner", "s", 4.6, {"y": 5.8, "w": 1.3, "ln": 2.8}]],
		"parts_list": [["statue", 0, -11.3, 0], ["throne", 0, -9.7, 0], ["throne", -2.4, -9.7, 0, {"big": false}], ["throne", 2.4, -9.7, 0, {"big": false}], ["candles", -4.4, -10.0, 0, {"light": true}], ["candles", 4.4, -10.0, 0, {"light": true}], ["anvil", -6.6, -9.4, 20], ["armor", 6.8, -9.6, 0],
			["column", -5.2, -5.0, 0, {"style": "iron", "h": 7.0}], ["column", 5.2, -5.0, 0, {"style": "iron", "h": 7.0}], ["column", -5.2, 0.6, 0, {"style": "iron", "h": 7.0}], ["column", 5.2, 0.6, 0, {"style": "iron", "h": 7.0}], ["column", -5.2, 6.2, 0, {"style": "iron", "h": 7.0}], ["column", 5.2, 6.2, 0, {"style": "iron", "h": 7.0}],
			["rug", 0, 1.0, 0, {"w": 5.0, "d": 9.6}], ["rug", 0, 8.8, 0, {"w": 2.2, "d": 5.6}], ["table", 0, 0.8, 90, {"ln": 6.4, "w": 1.3, "bench": false, "set": "feast"}], ["throne", 0, -3.2, 0, {"big": false}],
			["chair", -1.2, -1.4, 90], ["chair", -1.2, 0.1, 90], ["chair", -1.2, 1.6, 90], ["chair", -1.2, 3.1, 90], ["chair", 1.2, -1.4, -90], ["chair", 1.2, 0.1, -90], ["chair", 1.2, 1.6, -90], ["chair", 1.2, 3.1, -90],
			["rug", -7.2, 6.4, 0, {"w": 2.8, "d": 3.2}], ["rtable", -7.2, 6.4, 0, {"n": 0, "r": 0.5}], ["chair", -7.2, 5.1, 0], ["chair", -7.2, 7.7, 180], ["armor", 7.6, -4.4, -90], ["armor", 7.6, 4.6, -90], ["rack", 7.4, 8.4, -90, {"w": 2.6}],
			["chandelier", 0, -1.6, 0, {"y": 4.8, "kind": "iron", "r": 1.2, "top": 7.0, "e": 3.0}], ["chandelier", 0, 6.2, 0, {"y": 4.8, "kind": "iron", "r": 1.2, "top": 7.0, "e": 3.0}], ["chandelier", -7.2, 3.4, 0, {"y": 4.2, "kind": "iron", "r": 0.7, "n": 6, "top": 7.0, "e": 1.8}], ["chest", -8.0, -4.9, 90]],
		"places": [["領主座位", 0, -5.6, "任務、外交之後開放"], ["家族議事桌", 2.6, 0.8, "局勢情報之後開放"], ["會客區", -5.6, 6.6, ""], ["先祖肖像", -7.4, 0.2, ""]],
		"lord_at": Vector2(0, -8.5), "steward_at": Vector2(-3.4, -6.6),
		"people": [["guard", [Vector2(-3.6, -7.0)], S], ["guard", [Vector2(3.6, -7.0)], S], ["guard", [Vector2(-1.9, 11.4)], N], ["guard", [Vector2(1.9, 11.4)], N], ["swordsman", [Vector2(2.6, -2.6)], Vector2(-1, 0.6)], ["folk", [Vector2(-6.2, 5.0)], Vector2(-1, 0.3)], ["folk", [Vector2(-7.0, -3.4), Vector2(-7.0, 3.0), Vector2(-3.4, 4.8)]], ["folk", [Vector2(6.8, 1.9)], Vector2(0.4, -1)]],
	},
	"e_inn": {
		"name": "鋼鐵王國・旅店", "nation": "e", "kind": "inn", "style": "brick", "w": 17.0, "d": 13.0, "h": 4.8, "door": "door", "door_scale": 1.1, "bright": 1.4,
		"floor": [L.PLANK, Color(0.70, 0.60, 0.54)],
		"windows": {"w": [["stone_window", -3.9, 2.9, 1.5], ["stone_window", 0.7, 2.9, 1.5], ["stone_window", 4.6, 2.9, 1.5]], "e": [["stone_window", -4.4, 2.9, 1.5]], "n": [["stone_window", -4.6, 2.9, 1.5]]},
		"on_wall": [["kegs", "n", -0.9, {"n": 2, "rows": 1}], ["shelf", "n", 1.4, {"id": "cups", "s": 1.4, "y": 1.3}], ["shelf", "n", 3.3, {"id": "jars", "s": 1.0}], ["hang", "n", -2.6, {"id": "crest_e", "y": 3.1, "s": 2.2, "c": Color(0.70, 0.73, 0.78)}], ["hang", "n", 5.2, {"id": "tools", "y": 2.7, "s": 1.8}],
			["stove", "e", 0.6, {"top": 4.8, "e": 4.6}], ["hang", "e", -2.6, {"id": "tools", "y": 2.8, "s": 1.8}], ["hang", "e", 5.0, {"id": "notices", "y": 1.9, "s": 1.8}], ["shelf", "w", -5.2, {"id": "books", "s": 1.3}]],
		"parts_list": [["counter", 1.4, -3.7, 0, {"ln": 5.0}], ["partition", -7.1, -2.3, 0, {"ln": 2.6}], ["partition", -7.1, 1.0, 0, {"ln": 2.6}], ["partition", -7.1, 4.3, 0, {"ln": 2.6}],
			["table", -7.3, -0.65, 0, {"ln": 1.5, "w": 0.8, "set": "books"}], ["table", -7.3, 2.65, 0, {"ln": 1.5, "w": 0.8, "set": "mugs"}], ["desk", -5.2, -4.4, 0, {"ln": 1.7}],
			["table", 3.6, 2.9, 0, {"ln": 4.6}], ["rtable", -2.3, 0.4, 0, {"n": 4}], ["rtable", -2.5, 4.2, 0, {"n": 3, "set": "feast"}], ["rtable", 3.0, -0.6, 0, {"n": 3}],
			["minecart", 7.2, -5.2, 15], ["crate", 5.8, -5.7, 0], ["sacks", 7.2, 5.2, -90, {"n": 4}], ["barrel", -7.8, 5.6, 0], ["barrel", -7.0, 5.8, 0, {"s": 0.9}],
			["chandelier", -2.4, 1.8, 0, {"y": 3.4, "kind": "iron", "top": 4.8}], ["chandelier", 3.6, 1.6, 0, {"y": 3.4, "kind": "iron", "top": 4.8}], ["lantern", -7.2, -0.6, 0, {"y": 2.7, "top": 4.6, "r": 0.16, "c": Color(1.0, 0.76, 0.40, 0.0), "light": true, "range": 5.0, "e": 1.4}], ["lantern", -7.2, 2.7, 0, {"y": 2.7, "top": 4.6, "r": 0.16, "c": Color(1.0, 0.76, 0.40, 0.0)}]],
		"places": [["櫃檯", 1.4, -2.6, "住宿之後開放"], ["傭兵桌", 1.2, 1.8, "傭兵招募之後開放"], ["布告", 6.8, 4.4, "情報之後開放"], ["包廂", -5.3, 1.0, ""], ["帳桌", -5.2, -3.3, ""]],
		"npcs": [["folk", "旅店老闆", 1.4, -4.6, S, "礦上剛下工，位子不多，自己找地方坐。"], ["swordsman", "傭兵隊長", 1.0, 3.6, Vector2(1, -0.4), "按月算，不賒帳。等我把人湊齊再說。"], ["folk", "老鐵匠", 5.4, -0.2, Vector2(1, 0.4), "好鋼要慢慢打，急不得。"]],
		"people": [["folk", [Vector2(-1.2, 1.3)], Vector2(-1, -1)], ["folk", [Vector2(-1.4, 5.2)], Vector2(-1, -1)], ["folk", [Vector2(2.6, 4.4)], Vector2(0.6, -1)], ["folk", [Vector2(-4.3, 5.2), Vector2(-4.4, 0.6), Vector2(-3.8, -2.2)]], ["folk", [Vector2(-4.4, -5.3)], S], ["archer", [Vector2(5.4, 4.3)], Vector2(-0.4, -1)]],
	},
}
