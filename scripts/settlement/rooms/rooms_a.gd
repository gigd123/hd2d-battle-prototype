class_name RoomsA
extends RefCounted
## A 騎士王國：室內格局。欄位說明在 room_layouts.gd 檔頭。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 a_hall、a_inn。城堡只寫大廳
const USE := {}

const ROOMS := {
	"a_hall": {
		"name": "騎士王國・領主大廳", "nation": "a", "kind": "hall", "style": "ashlar", "w": 18.0, "d": 28.0, "h": 8.6,
		"floor": [L.PAVE, Color(0.72, 0.70, 0.66)], "dais_floor": [L.ASHLAR, Color(0.80, 0.77, 0.72)], "dais": [[-9.0, 9.0, -14.0, -9.5, 0.6, -3.0, 3.0, 1.2]],
		"col_x": 5.0, "col_z": [-6.5, -1.5, 3.5, 8.5],
		"windows": {"e": [["gothic", -7.0, 5.7, 1.6], ["gothic", -2.33, 5.7, 1.6], ["gothic", 2.33, 5.7, 1.6], ["gothic", 7.0, 5.7, 1.6], ["gothic", 11.6, 5.7, 1.6]],
			"w": [["gothic", -7.0, 5.7, 1.6], ["gothic", 2.33, 5.7, 1.6], ["gothic", 7.0, 5.7, 1.6], ["gothic", 11.6, 5.7, 1.6]], "n": [["gothic", -6.9, 5.4, 1.5], ["gothic", 6.9, 5.4, 1.5]]},
		"on_wall": [["banner", "n", 0.0, {"y": 7.4, "w": 2.2, "ln": 3.2}], ["hang", "n", -3.3, {"id": "tapestry", "y": 4.2, "s": 2.0}], ["hang", "n", 3.3, {"id": "tapestry", "y": 4.2, "s": 2.0}],
			["fireplace", "w", 2.33, {"w": 3.0, "h": 1.9, "top": 7.6, "over": "swords", "over_s": 1.7, "e": 6.0, "range": 13.0}],
			["hang", "w", -2.4, {"id": "shield", "y": 2.7, "s": 1.6}], ["hang", "w", 7.0, {"id": "swords", "y": 2.5, "s": 1.8}], ["shelf", "w", 10.9, {"id": "books", "s": 1.6}],
			["hang", "e", 2.33, {"id": "swords", "y": 2.9, "s": 1.8}], ["hang", "e", -2.4, {"id": "shield", "y": 2.7, "s": 1.6}], ["hang", "e", 7.0, {"id": "map", "y": 2.3, "s": 2.2}],
			["banner", "s", -4.8, {"y": 6.6, "w": 1.4, "ln": 3.0}], ["banner", "s", 4.8, {"y": 6.6, "w": 1.4, "ln": 3.0}]],
		"parts_list": [["throne", 0, -12.7, 0], ["throne", -2.7, -12.6, 0, {"big": false}], ["throne", 2.7, -12.6, 0, {"big": false}], ["candles", -4.7, -12.8, 0, {"light": true}], ["candles", 4.7, -12.8, 0, {"light": true}],
			["column", -5, -6.5, 0, {"style": "ashlar", "h": 6.0}], ["column", 5, -6.5, 0, {"style": "ashlar", "h": 6.0}], ["column", -5, -1.5, 0, {"style": "ashlar", "h": 6.0}], ["column", 5, -1.5, 0, {"style": "ashlar", "h": 6.0}],
			["column", -5, 3.5, 0, {"style": "ashlar", "h": 6.0}], ["column", 5, 3.5, 0, {"style": "ashlar", "h": 6.0}], ["column", -5, 8.5, 0, {"style": "ashlar", "h": 6.0}], ["column", 5, 8.5, 0, {"style": "ashlar", "h": 6.0}],
			["rug", 0, 2.6, 0, {"w": 2.2, "d": 21.6}], ["rug", 0, -11.4, 0, {"w": 3.0, "d": 3.6}],
			["table", -2.85, 1.6, 90, {"ln": 7.4, "w": 0.95}], ["table", 2.85, 1.6, 90, {"ln": 7.4, "w": 0.95}],
			["armor", -7.9, -7.6, 45], ["armor", 7.9, -7.6, -45], ["armor", 7.9, 4.7, -90], ["armor", 7.9, 0.0, -90], ["rack", 7.7, -4.6, -90, {"w": 2.6}], ["sandtable", 7.0, 9.2, 90],
			["chandelier", 0, -4.0, 0, {"y": 5.6, "r": 1.15, "top": 9.6}], ["chandelier", 0, 6.0, 0, {"y": 5.6, "r": 1.15, "top": 9.6}], ["brazier", -3.8, -7.9, 0, {"light": false}], ["brazier", 3.8, -7.9, 0, {"light": false}],
			["bench", -7.0, 7.0, 0, {"ln": 2.2}], ["chest", -8.2, -4.7, 90]],
		"places": [["領主座位", 0, -8.0, "任務、外交之後開放"], ["軍議沙盤", 5.2, 10.6, "局勢情報之後開放"], ["壁爐", -6.2, 2.3, ""], ["長桌", 0, 2.0, ""]],
		"lord_at": Vector2(0, -11.2), "steward_at": Vector2(-3.2, -8.6),
		"people": [["guard", [Vector2(-3.7, -10.4)], S], ["guard", [Vector2(3.7, -10.4)], S], ["guard", [Vector2(-1.9, 12.6)], N], ["guard", [Vector2(1.9, 12.6)], N], ["swordsman", [Vector2(5.4, 7.0)], Vector2(1, 1)],
			["folk", [Vector2(-6.4, -8.0), Vector2(-6.6, -1.0), Vector2(-6.4, 0.2)]], ["folk", [Vector2(-0.6, 7.5)], Vector2(1, 0.4)]],
	},
	"a_inn": {
		"name": "騎士王國・旅店", "nation": "a", "kind": "inn", "style": "tavern", "w": 16.0, "d": 13.0, "h": 5.4, "door": "door", "door_scale": 1.1, "bright": 1.15,
		"floor": [L.PLANK, Color(0.92, 0.76, 0.60)],
		"windows": {"w": [["shutters", -2.2, 2.6, 1.3], ["shutters", 4.4, 2.6, 1.3]], "e": [["shutters", 4.6, 2.6, 1.2]], "n": [["window", 5.0, 4.3, 1.1]]},
		"on_wall": [["kegs", "n", -5.9, {"n": 3, "rows": 2}], ["shelf", "n", -3.2, {"id": "cups", "s": 1.4, "y": 1.3}], ["shelf", "n", -3.2, {"id": "jars", "s": 0.9}],
			["gallery", "n", 4.7, {"w": 6.6, "d": 2.3, "y": 2.9}], ["fireplace", "e", -0.6, {"w": 2.3, "h": 1.5, "top": 5.4, "over": "swords", "over_s": 1.2, "e": 5.0}],
			["hang", "w", 1.1, {"id": "notices", "y": 1.8, "s": 1.9}], ["hang", "w", -3.4, {"id": "shield", "y": 2.6, "s": 1.3}], ["hang", "w", -5.0, {"id": "swords", "y": 2.6, "s": 1.4}], ["hang", "e", 2.7, {"id": "antlers", "y": 3.2, "s": 1.5}],
			["hang", "n", -5.0, {"id": "antlers", "y": 4.2, "s": 1.6}], ["sacks", "s", 5.6, {}]],
		"parts_list": [["counter", -4.4, -3.7, 0, {"ln": 4.4}], ["stair", -2.0, -6.45, 0, {"h": 2.9, "run": 3.5, "w": 1.15}],
			["rtable", -4.6, 0.6, 0, {"n": 4}], ["rtable", -5.4, 4.2, 0, {"n": 3}], ["rtable", -1.9, 3.6, 0, {"n": 4, "set": "feast"}], ["rtable", 3.3, -1.4, 0, {"n": 4, "r": 0.75}], ["table", 3.6, 3.3, 0, {"ln": 4.4}],
			["rtable", 5.6, -5.0, 0, {"n": 2, "r": 0.5}], ["barrel", 7.3, -4.6, 0], ["barrel", 7.3, -5.6, 0, {"s": 1.1}], ["armor", 7.1, 5.6, -135], ["chandelier", -2.4, 1.0, 0, {"y": 3.7, "top": 5.4}], ["chandelier", 3.4, 2.4, 0, {"y": 3.7, "top": 5.4, "r": 0.8}],
			["crate", -7.2, -2.9, 10], ["furrug", 5.2, -0.6, 90, {"s": 1.6}]],
		"places": [["櫃檯", -4.4, -2.6, "住宿之後開放"], ["傭兵桌", 3.3, -0.2, "傭兵招募之後開放"], ["布告欄", -6.6, 1.6, "情報之後開放"], ["樓梯", -2.6, -5.2, "樓上客房之後開放"]],
		"npcs": [["folk", "旅店老闆", -4.4, -4.6, S, "歡迎，外頭冷，先坐下喝一杯吧。"], ["swordsman", "傭兵隊長", 4.4, -2.4, Vector2(-1, 0.6), "要人手的話，過陣子再來找我談價錢。"], ["guard", "退役騎士", 5.9, 1.4, Vector2(0.4, -1), "這把老骨頭當年也衝過敵陣呢。"]],
		"people": [["folk", [Vector2(-3.6, 1.6)], Vector2(-1, -1)], ["folk", [Vector2(-1.0, 2.7)], Vector2(-1, 1)], ["folk", [Vector2(1.6, 4.9)], Vector2(1, -0.6)], ["folk", [Vector2(-0.4, -2.4), Vector2(0.6, 1.2), Vector2(0.4, 5.0)]], ["folk", [Vector2(-6.4, 3.2)], Vector2(1, 1)], ["archer", [Vector2(2.2, -2.6)], Vector2(1, 1)]],
	},
}
