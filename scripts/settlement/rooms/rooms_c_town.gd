extends RefCounted
## C 國四座城鎮的領主大廳，每座格局都不同。欄位說明在 room_layouts.gd 檔頭，零件在 room_parts_c.gd。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const DIRT := [L.SOIL, Color(0.24, 0.24, 0.27)]          # 石板縫裡的泥；石板用 flags 鋪
const SLABS := [L.PLASTER, Color(0.185, 0.205, 0.255)]          # 高台的石面

const ROOMS := {
	# 首都王廳：全國最大。中央長火塘、兩排石墩柱；西側是外來貴族騎士的旗幟盔甲，東側是雪境部落的獸皮木雕，國王坐在兩派中間
	"c_hall": {
		"name": "北方雪國・領主大廳", "nation": "c", "kind": "hall", "style": "c_field", "w": 24.0, "d": 30.0, "h": 4.7, "door_scale": 1.25, "bright": 1.35,
		"floor": DIRT, "dais_floor": SLABS, "dais": [[-8.0, 8.0, -15.0, -9.2, 0.45, -3.0, 3.0, 0.9], [-3.2, 3.2, -15.0, -11.4, 0.85, -2.0, 2.0, 0.6]],
		"windows": {"e": [["small", -7.5, 2.9, 1.6], ["small", 1.1, 2.9, 1.6], ["small", 9.6, 2.9, 1.6]], "w": [["small", -9.6, 2.9, 1.6], ["small", -1.1, 2.9, 1.6], ["small", 7.5, 2.9, 1.6]], "n": [["small", -9.8, 2.9, 1.6], ["small", 9.8, 2.9, 1.6]]},
		"on_wall": [["pelt", "n", -3.0, {"y": 2.6, "s": 1.05, "fur": "deer"}], ["pelt", "n", 3.0, {"y": 2.6, "s": 1.05, "fur": "deer"}], ["banner", "n", -5.8, {"y": 4.1, "w": 1.5, "ln": 2.3}], ["trophy", "n", 5.8, {"y": 2.6, "kind": "elk", "s": 1.3}],
			["banner", "w", -8.6, {"y": 4.1, "w": 1.3, "ln": 2.2}], ["ovenfire", "w", -2.1, {"top": 4.6, "s": 1.15, "e": 3.2}], ["banner", "w", 4.4, {"y": 4.1, "w": 1.3, "ln": 2.2}], ["hang", "w", 10.6, {"id": "map", "y": 2.0, "s": 1.7, "z": 0.3}],
			["gear", "w", 8.2, {"kind": "spears", "y": 1.9}],
			["platform", "e", 2.1, {"w": 7.6, "d": 1.9, "fur": false}], ["trophy", "e", 4.4, {"y": 2.7, "s": 0.9}], ["pelt", "e", 0.0, {"y": 2.7, "s": 0.8, "fur": "fox"}], ["pelt", "e", -4.4, {"y": 2.2, "s": 0.95, "fur": "deer"}], ["gear", "e", -8.4, {"kind": "bows", "y": 2.2}], ["trophy", "e", 8.2, {"y": 2.5, "s": 0.9}], ["gear", "e", 11.4, {"kind": "snowshoes", "y": 2.1}],
			["pelt", "s", -4.4, {"y": 2.5, "s": 0.9, "fur": "bear"}], ["pelt", "s", 4.4, {"y": 2.5, "s": 0.9, "fur": "bear"}], ["kegs", "s", 9.2, {"n": 3}], ["lamp", "s", -2.4, {"y": 2.2}], ["lamp", "s", 2.4, {"y": 2.2, "light": true}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 24.0, "d": 30.0}],
			["throne", 0, -13.6, 0, {"kind": "king"}], ["furrug", 0, -11.0, 0, {"s": 1.25, "fur": "snow", "head": true}], ["chair", -4.8, -12.6, 0, {"back": 1.5, "pad": false}], ["chair", -6.4, -12.6, 0, {"back": 1.5, "pad": false}], ["stump", 4.7, -12.4, 0, {"r": 0.36}], ["stump", 6.2, -12.4, 0, {"r": 0.36}],
			["bear", 9.6, -12.8, -25, {"s": 1.15}], ["armor", -9.4, -12.8, 25], ["armor", -10.8, -10.6, 60], ["totem", 8.6, -8.8, 0, {"h": 3.4}], ["brazier", -7.2, -9.9, 0, {"e": 1.8}], ["brazier", 7.2, -9.9, 0, {"e": 1.8}],
			["hearth", 0, 0.6, 90, {"ln": 7.4, "w": 1.7, "e": 5.4, "range": 14.0}], ["table", -3.3, 0.6, 90, {"ln": 7.0, "w": 1.0}], ["table", 3.3, 0.6, 90, {"ln": 7.0, "w": 1.0}],
			["pier", -7.0, -5.4, 0, {"h": 4.5, "band": "noble"}], ["pier", -7.0, 1.6, 0, {"h": 4.5, "band": "noble"}], ["pier", -7.0, 8.6, 0, {"h": 4.5, "band": "noble"}], ["pier", 7.0, -5.4, 0, {"h": 4.5, "band": "wolf"}], ["pier", 7.0, 1.6, 0, {"h": 4.5, "band": "bear"}], ["pier", 7.0, 8.6, 0, {"h": 4.5, "band": "wolf"}],
			["furrug", 0, -5.4, 0, {"s": 1.5, "fur": "bear", "head": true}], ["furrug", -1.8, 7.6, 70, {"s": 1.2, "fur": "wolf"}], ["furrug", 2.2, 8.6, -30, {"s": 1.15, "fur": "deer"}], ["furrug", 10.4, 2.0, 90, {"s": 0.8, "fur": "wolf", "y": 0.42}], ["furrug", 10.4, 4.8, 80, {"s": 0.8, "fur": "snow", "y": 0.42}], ["furrug", 10.4, -0.6, 100, {"s": 0.75, "fur": "bear", "y": 0.42}],
			["table", -9.4, 5.2, 90, {"ln": 2.6, "w": 1.2, "set": "map", "bench": false}], ["armor", -10.9, 1.8, 90], ["chest", -10.9, 13.2, 90], ["woodpile", 10.8, 13.2, 90], ["woodpile", -10.9, -6.2, 90], ["stretcher", 9.6, 10.4, -70]],
		"places": [["國王座位", 0, -8.0, "任務、外交之後開放"], ["火塘", 0, 5.4, ""], ["貴族騎士席", -8.6, -1.2, "局勢情報之後開放"], ["雪境部落席", 8.8, -2.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -12.2), "steward_at": Vector2(-3.4, -8.0),
		"people": [["guard", [Vector2(-4.6, -8.3)], S], ["guard", [Vector2(4.6, -8.3)], S], ["guard", [Vector2(-1.9, 13.4)], N], ["guard", [Vector2(1.9, 13.4)], N], ["swordsman", [Vector2(-8.8, -3.6)], Vector2(1, 1)], ["swordsman", [Vector2(-8.2, 5.0)], W], ["archer", [Vector2(8.9, -5.2)], Vector2(-1, 1)], ["archer", [Vector2(9.0, 7.0)], Vector2(-1, -1)],
			["folk", [Vector2(-1.6, -3.9)], Vector2(1, 0.4)], ["folk", [Vector2(1.4, -4.1)], Vector2(-1, 0.4)], ["folk", [Vector2(5.2, 11.4), Vector2(5.2, -6.8), Vector2(8.9, -7.2)]], ["folk", [Vector2(-5.2, -6.6), Vector2(-5.2, 11.0)]], ["folk", [Vector2(8.6, 4.4)], E], ["folk", [Vector2(-9.2, 11.6)], Vector2(-1, 0.2)]],
	},
}
