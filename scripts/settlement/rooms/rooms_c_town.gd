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
	# 鹿原鎮：又寬又矮的牧人大廳。火塘圍成一圈坐，東邊一角用矮石牆隔出鹿欄，城主的雪鹿就養在廳裡
	"c_hall_herd": {
		"name": "鹿原鎮・領主大廳", "nation": "c", "kind": "hall", "style": "c_field", "w": 25.0, "d": 16.0, "h": 4.2, "door_scale": 1.15, "bright": 1.4,
		"floor": DIRT, "dais_floor": SLABS, "dais": [[-6.4, 2.4, -8.0, -4.9, 0.3, -4.2, 0.2, 0.5]],
		"windows": {"e": [["small", 3.2, 2.4, 1.5]], "w": [["small", -3.4, 2.5, 1.5], ["small", 3.4, 2.5, 1.5]], "n": [["small", -8.8, 2.5, 1.5], ["small", 4.2, 2.5, 1.5]]},
		"on_wall": [["pelt", "n", -4.4, {"y": 2.4, "s": 0.9, "fur": "deer"}], ["pelt", "n", 0.4, {"y": 2.4, "s": 0.9, "fur": "snow"}], ["gear", "n", 7.6, {"kind": "harness", "y": 2.3}], ["gear", "n", 10.4, {"kind": "harness", "y": 2.3}],
			["platform", "w", 0.0, {"w": 8.4, "d": 1.9, "fur": false}], ["trophy", "w", 0.0, {"y": 2.5, "kind": "elk", "s": 1.1}], ["pelt", "w", -5.9, {"y": 2.2, "s": 0.85, "fur": "fox"}], ["gear", "w", 6.0, {"kind": "bows", "y": 2.1}],
			["gear", "e", 0.4, {"kind": "snowshoes", "y": 2.1}], ["kegs", "s", 9.6, {"n": 3}], ["sled", "s", 6.2, {}], ["sled", "s", 5.0, {}], ["pelt", "s", -4.0, {"y": 2.3, "s": 0.85, "fur": "deer"}], ["gear", "s", -7.6, {"kind": "skis", "y": 1.9}], ["lamp", "s", 1.9, {"y": 2.0, "light": true}], ["sacks", "s", -10.6, {"n": 5}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 25.0, "d": 16.0, "cell": 1.1}], ["throne", -2.0, -6.9, 0, {"kind": "log", "fur": "snow"}], ["furrug", -2.0, -5.7, 90, {"s": 0.95, "fur": "snow"}], ["stump", -4.4, -6.4, 0, {"r": 0.34}], ["stump", 0.4, -6.4, 0, {"r": 0.34}], ["totem", -7.2, -6.4, 0, {"h": 3.1}],
			["ringfire", -2.0, 0.6, 0, {"r": 1.6, "e": 5.4, "range": 14.0}], ["bench", -5.5, 0.6, 90, {"ln": 2.6, "fur": true}], ["bench", -4.5, 3.1, 135, {"ln": 2.4, "fur": true}], ["bench", 0.5, 3.1, 45, {"ln": 2.4, "fur": true}], ["bench", 1.5, 0.6, 90, {"ln": 2.6, "fur": true}], ["bench", -4.6, -2.0, 45, {"ln": 2.0, "fur": true}], ["bench", 0.6, -2.0, 135, {"ln": 2.0, "fur": true}],
			["frame", 4.4, 0.0, 90, {"span": 9.0, "h": 3.6, "lamp": true}], ["frame", -8.6, 0.0, 90, {"span": 9.0, "h": 3.6}],
			["lowwall", 5.9, -5.4, 90, {"ln": 5.0}], ["lowwall", 9.2, -1.4, 0, {"ln": 6.0}], ["bales", 11.3, -6.9, 90], ["bales", 11.3, -4.2, 90], ["trough", 8.8, -7.3, 0, {"w": 2.6}], ["saddles", 9.4, 0.9, 0, {"n": 4}], ["table", 9.0, 4.0, 0, {"ln": 3.0, "w": 0.95}],
			["furrug", -9.0, 5.4, 30, {"s": 1.1, "fur": "wolf"}], ["furrug", -11.5, 1.6, 90, {"s": 0.8, "fur": "bear", "y": 0.42}], ["furrug", -11.5, -1.6, 90, {"s": 0.8, "fur": "deer", "y": 0.42}], ["woodpile", -11.6, -6.4, 90], ["stretcher", 4.2, -6.6, -20, {"fur": "deer"}], ["furrug", -2.0, 5.6, 0, {"s": 1.0, "fur": "bear"}]],
		"horses": [[7.9, -4.3, 200, "snow_deer"], [10.0, -3.6, 170, "reindeer"]],
		"places": [["領主座位", -2.0, -4.0, "任務、外交之後開放"], ["火塘", -2.0, 3.6, ""], ["鹿欄", 5.0, -3.6, "坐騎買賣之後開放"], ["獵獲牆", -8.4, 3.0, "局勢情報之後開放"]],
		"lord_at": Vector2(-2.0, -5.9), "steward_at": Vector2(-5.4, -4.1),
		"people": [["guard", [Vector2(-6.2, -3.9)], S], ["guard", [Vector2(2.2, -3.9)], S], ["archer", [Vector2(4.9, -1.6)], Vector2(-1, 0.6)], ["folk", [Vector2(6.8, -0.4)], Vector2(1, 0.3)], ["folk", [Vector2(-4.9, 1.2)], E], ["folk", [Vector2(-0.4, 3.0)], Vector2(-0.4, -1)], ["folk", [Vector2(8.6, 5.3)], N], ["archer", [Vector2(-9.4, 3.8)], E], ["folk", [Vector2(2.8, 6.2), Vector2(2.8, -2.8)]]],
	},
	# 霜湖鎮：沿湖的長條石廳。北端三扇高窗對著冰湖，兩側掛漁網、燻魚，翻過來的冰釣船當桌子；裝潢偏貴族騎士派
	"c_hall_lake": {
		"name": "霜湖鎮・領主大廳", "nation": "c", "kind": "hall", "style": "c_stone", "w": 14.0, "d": 27.0, "h": 4.6, "door_scale": 1.15, "bright": 1.4,
		"floor": DIRT, "dais_floor": SLABS, "dais": [[-7.0, 7.0, -13.5, -8.8, 0.4, -2.0, 2.0, 0.8]],
		"windows": {"n": [["tall_window", -3.6, 2.5, 1.7], ["tall_window", 0.0, 2.7, 1.9], ["tall_window", 3.6, 2.5, 1.7]], "e": [["small", -6.7, 2.8, 1.5], ["small", 7.1, 2.8, 1.5]], "w": [["small", -7.1, 2.8, 1.5], ["small", 6.9, 2.8, 1.5]]},
		"on_wall": [["ovenfire", "w", -2.4, {"top": 4.5, "s": 1.05, "shadow": true, "e": 4.6}], ["net", "w", 2.4, {"y": 3.6, "w": 2.8}], ["banner", "w", -11.1, {"y": 4.0, "w": 1.2, "ln": 2.0}], ["gear", "w", 9.6, {"kind": "skis", "y": 2.0}],
			["net", "e", -2.3, {"y": 3.6, "w": 2.8}], ["banner", "e", -11.1, {"y": 4.0, "w": 1.2, "ln": 2.0}], ["gear", "e", 2.4, {"kind": "spears", "y": 1.9}], ["platform", "e", 7.0, {"w": 4.2, "d": 1.5}], ["kegs", "w", 6.8, {"n": 3}],
			["hang", "s", 3.4, {"id": "fish", "y": 2.4, "s": 1.7, "z": 0.3}], ["hang", "s", -3.4, {"id": "fish", "y": 2.4, "s": 1.7, "z": 0.3}], ["lamp", "s", 1.8, {"y": 2.1, "light": true}], ["sled", "s", 5.6, {}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 14.0, "d": 27.0}], ["rug", 0, -4.6, 0, {"w": 2.0, "d": 6.6, "c": Color(0.06, 0.056, 0.056)}], ["throne", 0, -12.0, 0, {"kind": "stone"}], ["furrug", 0, -10.6, 0, {"s": 1.1, "fur": "snow"}], ["armor", -4.8, -12.2, 20], ["armor", 4.8, -12.2, -20], ["brazier", -2.8, -9.5, 0, {"e": 1.8}], ["brazier", 2.8, -9.5, 0, {"e": 1.8}],
			["frame", 0, -6.8, 0, {"span": 9.4, "h": 4.0, "out": 1.6, "lamp": true}], ["frame", 0, 0.2, 0, {"span": 9.4, "h": 4.0, "out": 1.6}], ["frame", 0, 7.2, 0, {"span": 9.4, "h": 4.0, "out": 1.6, "lamp": true, "light": true}],
			["skiff", -2.6, 3.8, 90, {"ln": 4.6}], ["bench", -3.8, 3.8, 90, {"ln": 3.4, "fur": true}], ["bench", -1.4, 3.8, 90, {"ln": 3.4}], ["table", 2.9, -2.9, 90, {"ln": 4.4, "w": 1.0}], ["table", 2.9, 3.8, 90, {"ln": 4.4, "w": 1.0}],
			["fishrack", -5.4, 10.8, 90, {"w": 2.8}], ["fishrack", 5.4, 10.9, 90, {"w": 2.6}], ["barrel", 6.2, -4.6, 0], ["barrel", 6.2, -5.6, 0], ["chest", -6.2, -9.6, 90], ["woodpile", -5.9, -5.2, 90], ["furrug", 0, 8.4, 0, {"s": 1.1, "fur": "wolf"}]],
		"places": [["領主座位", 0, -7.7, "任務、外交之後開放"], ["爐火", -3.9, -1.2, ""], ["漁獲帳桌", 0.6, 3.8, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -10.7), "steward_at": Vector2(-3.2, -7.9),
		"people": [["guard", [Vector2(-2.0, -8.0)], S], ["guard", [Vector2(2.0, -8.0)], S], ["guard", [Vector2(-1.7, 12.2)], N], ["swordsman", [Vector2(4.4, -5.4)], W], ["folk", [Vector2(-3.8, 5.8)], N], ["folk", [Vector2(1.7, -4.2)], E], ["folk", [Vector2(-4.0, 10.2)], W], ["folk", [Vector2(4.0, 11.6)], E], ["folk", [Vector2(0.3, 10.6), Vector2(0.3, -5.6)]]],
	},
	# 暖泉鎮：方形石屋，正中不是火塘，是冒著熱氣的溫泉池；大家圍著池子議事
	"c_hall_spring": {
		"name": "暖泉鎮・領主大廳", "nation": "c", "kind": "hall", "style": "c_field", "w": 19.0, "d": 19.0, "h": 4.4, "door_scale": 1.15, "bright": 1.45,
		"floor": DIRT, "dais_floor": SLABS, "dais": [[-9.5, 9.5, -9.5, -5.6, 0.35, -2.4, 2.4, 0.7]],
		"windows": {"e": [["small", -7.0, 2.7, 1.5], ["small", 6.8, 2.7, 1.5]], "w": [["small", -7.0, 2.7, 1.5], ["small", 6.8, 2.7, 1.5]], "n": [["small", -6.9, 2.8, 1.5], ["small", 6.9, 2.8, 1.5]]},
		"on_wall": [["pelt", "n", -2.6, {"y": 2.7, "s": 0.95, "fur": "deer"}], ["pelt", "n", 2.6, {"y": 2.7, "s": 0.95, "fur": "deer"}], ["ovenfire", "w", 0.0, {"top": 4.3, "e": 3.8, "shadow": true}], ["platform", "e", 0.4, {"w": 7.4, "d": 1.8, "fur": false}], ["trophy", "e", 0.0, {"y": 2.5, "s": 1.0}], ["pelt", "e", 3.0, {"y": 2.6, "s": 0.8, "fur": "fox"}],
			["gear", "w", 4.4, {"kind": "snowshoes", "y": 2.1}], ["gear", "w", -4.6, {"kind": "bows", "y": 2.2}], ["shelf", "s", 6.6, {"id": "jars", "s": 1.4}], ["kegs", "s", -6.6, {"n": 3}], ["lamp", "s", -1.9, {"y": 2.1}], ["lamp", "s", 1.9, {"y": 2.1}], ["pelt", "s", 3.8, {"y": 2.3, "s": 0.85, "fur": "bear"}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 19.0, "d": 19.0, "cell": 1.05}], ["throne", 0, -8.2, 0, {"kind": "log", "fur": "deer"}], ["furrug", 0, -6.9, 90, {"s": 1.0, "fur": "bear"}], ["stump", -2.6, -7.8, 0, {"r": 0.34}], ["stump", 2.6, -7.8, 0, {"r": 0.34}], ["bear", 7.4, -7.9, -30], ["totem", -7.4, -7.9, 0, {"h": 3.2}],
			["pool", 0, 1.2, 0, {"rx": 3.6, "rz": 2.7}], ["frame", 0, -3.4, 0, {"span": 11.0, "h": 3.9, "lamp": true, "light": true, "out": 1.6}], ["frame", 0, 5.6, 0, {"span": 11.0, "h": 3.9, "lamp": true, "light": true, "out": 1.6}],
			["bench", -5.1, 1.2, 90, {"ln": 2.8, "fur": true}], ["bench", 5.1, 1.2, 90, {"ln": 2.8, "fur": true}], ["stump", -3.9, 4.6, 0], ["stump", 3.9, 4.6, 0], ["stump", -4.2, -2.0, 0], ["stump", 4.2, -2.0, 0],
			["table", -6.6, 7.0, 0, {"ln": 2.4, "w": 0.9, "set": "mugs"}], ["furrug", 0, 6.9, 0, {"s": 1.15, "fur": "wolf"}], ["furrug", 8.6, -0.8, 90, {"s": 0.8, "fur": "snow", "y": 0.42}], ["furrug", 8.6, 1.8, 90, {"s": 0.8, "fur": "wolf", "y": 0.42}], ["brazier", -4.8, -6.2, 0, {"e": 1.6}], ["brazier", 4.8, -6.2, 0, {"e": 1.6}], ["woodpile", -8.6, -3.0, 90], ["barrel", 8.6, 7.2, 0]],
		"places": [["領主座位", 0, -4.6, "任務、外交之後開放"], ["溫泉池", 0, 5.0, ""], ["議事席", 6.4, 2.6, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -7.0), "steward_at": Vector2(-3.4, -4.7),
		"people": [["guard", [Vector2(-3.0, -5.0)], S], ["guard", [Vector2(3.2, -4.8)], S], ["archer", [Vector2(6.4, -3.4)], Vector2(-1, 0.5)], ["folk", [Vector2(-5.6, 0.4)], E], ["folk", [Vector2(5.6, 1.6)], W], ["folk", [Vector2(-1.4, 4.9)], Vector2(0.4, -1)], ["folk", [Vector2(-6.4, 8.0)], N], ["folk", [Vector2(6.7, 6.0), Vector2(6.7, 3.9), Vector2(3.0, 6.7)]]],
	},
}
