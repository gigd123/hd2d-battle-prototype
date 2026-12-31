extends RefCounted
## C 國城堡大廳：五個模板（BASE），八座城堡各自換名字、領主的擺設與站著的人（CASTLES）。欄位說明在 room_layouts.gd 檔頭。
## 模板：fire 圍火廳（部落）、noble 貴族石廳、lodge 獵廳（原木）、war 邊堡軍議廳、steps 三階高廳。
## CASTLES 一筆 = 據點編號 → {"base", "name", 其他欄位}；on_wall、parts_list、people 是「加上去」，其餘欄位蓋掉模板的；without = 拿掉模板的哪些零件（名稱）。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const DIRT := [L.SOIL, Color(0.24, 0.24, 0.27)]
const SLABS := [L.PLASTER, Color(0.185, 0.205, 0.255)]

const BASE := {
	# 圍火廳：正中一座圓火塘，族人圍成一圈坐，領主的位子只高一階
	"fire": {
		"style": "c_field", "w": 17.0, "d": 18.0, "h": 4.3, "bright": 1.4, "dais": [[-4.4, 4.4, -9.0, -5.6, 0.28, -4.4, 4.4, 0.5]],
		"windows": {"e": [["small", -4.4, 2.6, 1.5], ["small", 6.4, 2.6, 1.5]], "w": [["small", -6.4, 2.6, 1.5], ["small", 4.4, 2.6, 1.5]], "n": [["small", -6.4, 2.6, 1.5], ["small", 6.4, 2.6, 1.5]]},
		"on_wall": [["platform", "w", 1.6, {"w": 5.6, "d": 1.7, "fur": false}], ["platform", "e", 1.6, {"w": 5.6, "d": 1.7, "fur": false}], ["lamp", "s", -1.9, {"y": 2.1}], ["lamp", "s", 1.9, {"y": 2.1}], ["kegs", "s", 6.6, {"n": 2}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 17.0, "d": 18.0}], ["throne", 0, -7.7, 0, {"kind": "log"}], ["totem", -3.6, -7.8, 0, {"h": 3.1}], ["totem", 3.6, -7.8, 0, {"h": 3.1}], ["ringfire", 0, 0.8, 0, {"r": 1.55}],
			["bench", -3.4, 0.8, 90, {"ln": 2.4, "fur": true}], ["bench", 3.4, 0.8, 90, {"ln": 2.4, "fur": true}], ["bench", -2.4, 3.2, 135, {"ln": 2.2, "fur": true}], ["bench", 2.4, 3.2, 45, {"ln": 2.2, "fur": true}], ["bench", -2.4, -1.6, 45, {"ln": 2.0, "fur": true}], ["bench", 2.4, -1.6, 135, {"ln": 2.0, "fur": true}],
			["frame", -5.5, 0.8, 90, {"span": 8.0, "h": 3.7, "lamp": true}], ["frame", 5.5, 0.8, 90, {"span": 8.0, "h": 3.7}], ["furrug", -7.7, 0.4, 90, {"s": 0.75, "fur": "deer", "y": 0.42}], ["furrug", 7.7, 2.4, 90, {"s": 0.75, "fur": "wolf", "y": 0.42}], ["woodpile", -7.6, -7.6, 90]],
		"places": [["領主座位", 0, -4.7, "任務、外交之後開放"], ["火塘", 0, 5.0, ""], ["族人席", 4.6, -2.8, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.6), "steward_at": Vector2(-3.4, -4.6),
		"people": [["guard", [Vector2(-2.0, -4.8)], S], ["guard", [Vector2(2.2, -4.8)], S], ["folk", [Vector2(-2.9, 1.4)], E], ["folk", [Vector2(1.7, 3.0)], Vector2(-0.6, -1)], ["folk", [Vector2(4.3, 6.6), Vector2(4.3, -3.6)]]],
	},
	# 貴族石廳：壁爐在北牆正中，領主與客座分坐兩側；兩排長桌、灰毯、旗幟
	"noble": {
		"style": "c_stone", "w": 15.0, "d": 20.0, "h": 4.7, "bright": 1.4, "dais": [[-7.5, 7.5, -10.0, -6.0, 0.4, -2.2, 2.2, 0.7]],
		"windows": {"e": [["small", -7.7, 2.9, 1.5], ["small", -1.6, 2.9, 1.5], ["small", 6.0, 2.9, 1.5]], "w": [["small", -6.0, 2.9, 1.5], ["small", 1.6, 2.9, 1.5], ["small", 7.7, 2.9, 1.5]]},
		"on_wall": [["fireplace", "n", 0.0, {"w": 2.4, "h": 1.6, "top": 4.6, "over": "crest_c", "over_s": 1.7, "over_c": Color(0.62, 0.61, 0.58)}], ["banner", "n", -4.9, {"y": 4.2, "w": 1.4, "ln": 2.3}], ["banner", "n", 4.9, {"y": 4.2, "w": 1.4, "ln": 2.3}], ["lamp", "s", -1.9, {"y": 2.2}], ["lamp", "s", 1.9, {"y": 2.2, "light": true}], ["lamp", "w", -0.2, {"y": 2.4, "light": true}], ["lamp", "e", 0.2, {"y": 2.4, "light": true}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 15.0, "d": 20.0}], ["rug", 0, 0.6, 0, {"w": 1.9, "d": 11.6, "c": Color(0.06, 0.056, 0.056)}], ["throne", -3.0, -8.3, 25, {"kind": "stone"}], ["chair", 3.0, -8.4, -25, {"back": 1.7, "pad": false}], ["furrug", 0, -7.3, 90, {"s": 1.1, "fur": "bear", "head": true}],
			["table", -3.4, 0.4, 90, {"ln": 6.0, "w": 1.0}], ["table", 3.4, 0.4, 90, {"ln": 6.0, "w": 1.0}], ["candles", -1.6, -5.0, 0], ["candles", 1.6, -5.0, 0], ["chest", 6.9, 8.6, -90], ["woodpile", 2.6, -9.4, 0, {"rows": 3}]],
		"places": [["領主座位", -1.4, -5.6, "任務、外交之後開放"], ["壁爐", 0.6, -6.6, ""], ["軍情桌", 5.4, 5.6, "局勢情報之後開放"]],
		"lord_at": Vector2(-2.3, -7.2), "steward_at": Vector2(3.0, -5.2),
		"people": [["guard", [Vector2(-3.6, -5.2)], S], ["guard", [Vector2(5.0, -5.2)], S], ["guard", [Vector2(-1.8, 8.8)], N], ["folk", [Vector2(-4.9, 1.6)], E], ["folk", [Vector2(4.9, -0.8)], W], ["folk", [Vector2(0, 7.0), Vector2(0, -4.4)]]],
	},
	# 獵廳：石腳原木屋，西牆一座大石爐，牆上掛滿獵獲
	"lodge": {
		"style": "c_log", "w": 20.0, "d": 14.0, "h": 4.4, "bright": 1.45, "dais": [[-3.6, 3.6, -7.0, -4.2, 0.28, -3.6, 3.6, 0.5]],
		"windows": {"e": [["small", 0.0, 2.7, 1.5]], "n": [["small", -7.6, 2.7, 1.5], ["small", 7.6, 2.7, 1.5]]},
		"on_wall": [["ovenfire", "w", 0.4, {"top": 4.3, "s": 1.2, "e": 4.8, "range": 12.0, "shadow": true}], ["trophy", "n", -4.7, {"y": 2.6, "s": 1.0, "z": 0.3}], ["trophy", "n", 4.7, {"y": 2.6, "s": 1.0, "z": 0.3}], ["pelt", "n", -2.4, {"y": 2.6, "s": 0.85, "fur": "fox", "z": 0.3}], ["pelt", "n", 2.4, {"y": 2.6, "s": 0.85, "fur": "deer", "z": 0.3}],
			["pelt", "w", -4.4, {"y": 2.4, "s": 0.9, "fur": "bear", "z": 0.3}], ["trophy", "w", 4.4, {"y": 2.5, "kind": "elk", "s": 1.0, "z": 0.3}], ["gear", "e", 4.6, {"kind": "bows", "y": 2.1, "z": 0.34}], ["gear", "e", -4.6, {"kind": "spears", "y": 1.9, "z": 0.34}], ["lamp", "s", -1.8, {"y": 2.1}], ["lamp", "s", 1.8, {"y": 2.1, "light": true}], ["gear", "s", 6.4, {"kind": "snowshoes", "y": 2.1, "z": 0.34}], ["kegs", "s", -7.4, {"n": 3}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 20.0, "d": 14.0, "cell": 1.05}], ["throne", 0, -5.8, 0, {"kind": "log", "fur": "bear"}], ["furrug", 0, -4.8, 90, {"s": 0.95, "fur": "wolf"}], ["frame", -3.6, 0.6, 90, {"span": 7.0, "h": 3.8, "lamp": true}], ["frame", 4.6, 0.6, 90, {"span": 7.0, "h": 3.8, "lamp": true, "light": true}],
			["bench", -6.6, -1.6, 0, {"ln": 2.2, "fur": true}], ["bench", -6.6, 2.4, 0, {"ln": 2.2, "fur": true}], ["bench", -5.2, 0.4, 90, {"ln": 2.4, "fur": true}], ["furrug", -7.0, 0.4, 90, {"s": 1.0, "fur": "deer"}], ["table", 1.6, 1.2, 90, {"ln": 4.6, "w": 1.0}], ["stretcher", 8.4, -4.6, -40, {"fur": "deer"}], ["stretcher", 6.6, -5.8, -10, {"fur": "fox"}], ["table", 7.6, 2.2, 90, {"ln": 2.6, "w": 0.95, "set": "map", "bench": false}], ["woodpile", -9.3, -3.6, 90], ["furrug", -1.4, 4.2, 40, {"s": 1.05, "fur": "wolf"}]],
		"places": [["領主座位", 0, -3.0, "任務、外交之後開放"], ["石爐", -7.0, 1.4, ""], ["獵圖桌", 6.2, 2.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -4.8), "steward_at": Vector2(-3.0, -3.0),
		"people": [["guard", [Vector2(-1.8, -3.2)], S], ["guard", [Vector2(2.0, -3.2)], S], ["archer", [Vector2(8.4, 1.0)], W], ["folk", [Vector2(-6.1, -2.3)], Vector2(-0.6, 1)], ["folk", [Vector2(2.9, 2.0)], W], ["folk", [Vector2(-0.4, 5.4), Vector2(-0.4, -1.8)]]],
	},
	# 邊堡軍議廳：小而擠，沙盤佔了正中，通鋪和兵器架靠牆
	"war": {
		"style": "c_stone", "w": 15.0, "d": 14.0, "h": 4.1, "bright": 1.5, "dais": [[-3.0, 3.0, -7.0, -4.4, 0.25, -3.0, 3.0, 0.4]],
		"windows": {"e": [["small", -3.6, 2.5, 1.4]], "w": [["small", 5.0, 2.5, 1.4]], "n": [["small", -5.4, 2.5, 1.4], ["small", 5.4, 2.5, 1.4]]},
		"on_wall": [["ovenfire", "e", 0.4, {"top": 4.0, "e": 4.4, "range": 11.0, "shadow": true}], ["bunk", "w", -4.0, {"w": 2.3}], ["bunk", "w", -1.2, {"w": 2.3, "k": 1}], ["bunk", "w", 1.6, {"w": 2.3}], ["gear", "s", 4.4, {"kind": "spears", "y": 1.9}], ["gear", "s", -4.4, {"kind": "axes", "y": 2.1}], ["lamp", "s", 1.8, {"y": 2.1, "light": true}], ["banner", "n", -3.4, {"y": 3.7, "w": 1.1, "ln": 1.8}], ["banner", "n", 3.4, {"y": 3.7, "w": 1.1, "ln": 1.8}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 15.0, "d": 14.0, "cell": 1.05}], ["throne", 0, -5.8, 0, {"kind": "stone"}], ["sandtable", 0, 0.2, 0], ["stump", -2.3, 0.2, 0], ["stump", 2.3, 0.2, 0], ["stump", -1.1, 1.9, 0], ["stump", 1.1, 1.9, 0], ["frame", 0, -2.6, 0, {"span": 7.6, "h": 3.5, "lamp": true, "light": true}], ["frame", 0, 3.6, 0, {"span": 7.6, "h": 3.5, "lamp": true}],
			["rack", 6.3, 4.8, -90, {"w": 2.6}], ["armor", 6.4, -5.6, -40], ["chest", -6.9, 4.0, 90], ["furrug", 0, 4.9, 0, {"s": 1.0, "fur": "wolf"}]],
		"places": [["領主座位", 0, -3.3, "任務、外交之後開放"], ["軍議沙盤", 0, 2.7, "局勢情報之後開放"], ["爐火", 4.4, 0.6, ""]],
		"lord_at": Vector2(0, -4.9), "steward_at": Vector2(-2.4, -3.6),
		"people": [["guard", [Vector2(2.4, -3.7)], S], ["swordsman", [Vector2(-1.4, -1.6)], Vector2(0.4, 1)], ["archer", [Vector2(1.5, -1.6)], Vector2(-0.4, 1)], ["guard", [Vector2(-1.6, 6.0)], N], ["folk", [Vector2(4.9, 5.2), Vector2(4.9, -1.6)]]],
	},
	# 三階高廳：順著山坡一階比一階高，門在最低處，領主在最高處
	"steps": {
		"style": "c_field", "w": 14.0, "d": 25.0, "h": 5.5, "bright": 1.4, "dais": [[-7.0, 7.0, -12.5, 5.0, 0.5, -2.4, 2.4, 0.9], [-7.0, 7.0, -12.5, -1.6, 1.0, -2.4, 2.4, 1.5], [-7.0, 7.0, -12.5, -7.8, 1.5, -2.4, 2.4, 2.2]],
		"windows": {"e": [["small", -10.2, 3.9, 1.5], ["small", 1.9, 3.4, 1.5], ["small", 8.4, 2.9, 1.5]], "w": [["small", -8.4, 2.9, 1.5], ["small", -1.9, 3.4, 1.5], ["small", 10.2, 3.9, 1.5]], "n": [["small", -4.7, 4.0, 1.5], ["small", 4.7, 4.0, 1.5]]},
		"on_wall": [["ovenfire", "w", 1.6, {"top": 4.9, "e": 4.2, "shadow": true}], ["platform", "e", 1.6, {"w": 5.0, "d": 1.7, "fur": false}], ["trophy", "w", -5.4, {"y": 3.5, "s": 1.0}], ["pelt", "e", -5.4, {"y": 3.4, "s": 0.95, "fur": "deer"}], ["gear", "w", 8.6, {"kind": "skis", "y": 1.9}], ["gear", "e", 11.0, {"kind": "snowshoes", "y": 2.1}], ["kegs", "e", 7.6, {"n": 3}], ["lamp", "s", -1.9, {"y": 2.1}], ["lamp", "s", 1.9, {"y": 2.1, "light": true}], ["pelt", "n", -2.2, {"y": 3.9, "s": 0.95, "fur": "bear"}], ["pelt", "n", 2.2, {"y": 3.9, "s": 0.95, "fur": "bear"}]],
		"parts_list": [["flags", 0, 8.75, 0, {"w": 14.0, "d": 7.5}], ["throne", 0, -11.2, 0, {"kind": "log", "fur": "snow"}], ["furrug", 0, -9.6, 0, {"s": 1.05, "fur": "snow", "head": true}], ["brazier", -3.4, -8.6, 0, {"e": 2.0}], ["brazier", 3.4, -8.6, 0, {"e": 2.0}], ["table", -3.9, -4.6, 90, {"ln": 3.8, "w": 1.0}], ["table", 3.9, -4.6, 90, {"ln": 3.8, "w": 1.0}],
			["bench", -2.6, 1.8, 90, {"ln": 2.4, "fur": true}], ["bench", 2.4, 1.8, 90, {"ln": 2.4, "fur": true}], ["furrug", 6.1, 0.6, 90, {"s": 0.75, "fur": "wolf", "y": 0.42}], ["furrug", 6.1, 2.6, 90, {"s": 0.75, "fur": "bear", "y": 0.42}], ["totem", -3.0, 5.7, 0, {"h": 3.4}], ["totem", 3.0, 5.7, 0, {"h": 3.4}], ["woodpile", -6.0, 11.3, 90], ["furrug", 0, 9.4, 90, {"s": 1.0, "fur": "deer"}], ["rack", 5.9, -10.8, -60, {"w": 2.2}]],
		"places": [["領主座位", 0, -8.4, "任務、外交之後開放"], ["爐火", -3.7, 1.8, ""], ["族人席", 3.9, 1.6, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -9.9), "steward_at": Vector2(-3.4, -7.1),
		"people": [["guard", [Vector2(-1.9, -8.3)], S], ["guard", [Vector2(1.9, -8.3)], S], ["guard", [Vector2(-3.0, 7.0)], S], ["folk", [Vector2(-5.2, -5.2)], E], ["folk", [Vector2(5.2, -4.0)], W], ["folk", [Vector2(3.6, 3.6)], W], ["folk", [Vector2(0, 10.6), Vector2(0, -6.4)]]],
	},
}

const CASTLES := {
	# 原版城堡：城主未定，先照外來貴族騎士擺
	"c_castle": {"base": "noble", "name": "伊斯卡爾城堡",
		"on_wall": [["hang", "w", 4.8, {"id": "swords", "y": 2.4, "s": 1.6, "z": 0.3}], ["hang", "e", 2.0, {"id": "portrait3", "y": 2.6, "s": 1.7, "z": 0.3}], ["shelf", "e", 5.9, {"id": "books", "s": 1.4}]],
		"parts_list": [["armor", -6.6, -5.0, 60], ["armor", 6.6, -5.0, -60], ["table", 5.6, 7.4, 0, {"ln": 1.8, "w": 1.0, "set": "map", "bench": false}], ["rack", -6.6, 7.2, 90, {"w": 2.6}]], "people": [["swordsman", [Vector2(5.4, 6.2)], S]]},
	# 霜門堡：部落領袖赫洛德，守隘口的老戰士 → 斧、矛、戰圖
	"c_castle_west": {"base": "fire", "name": "霜門堡",
		"on_wall": [["trophy", "n", 0.0, {"y": 3.3, "kind": "elk", "s": 1.0}], ["pelt", "n", -4.4, {"y": 2.4, "s": 0.85, "fur": "bear"}], ["gear", "w", 1.6, {"kind": "axes", "y": 2.4}], ["gear", "e", 1.6, {"kind": "axes", "y": 2.4}], ["gear", "s", 4.0, {"kind": "spears", "y": 1.9}], ["gear", "s", -4.4, {"kind": "spears", "y": 1.9}], ["pelt", "w", -2.6, {"y": 2.3, "s": 0.85, "fur": "deer"}]],
		"parts_list": [["rack", 7.7, -6.6, -90, {"w": 2.6}], ["table", -5.4, 7.0, 0, {"ln": 2.0, "w": 1.0, "set": "map", "bench": false}], ["armor", 5.2, -7.8, -20], ["furrug", 0, -6.0, 90, {"s": 0.9, "fur": "bear"}]], "people": [["swordsman", [Vector2(-5.4, 5.8)], S], ["swordsman", [Vector2(5.6, -3.4)], Vector2(-1, 0.4)]]},
	# 寒原堡：西格妮，森林裡的部落領主 → 弓、狐皮、木雕柱
	"c_castle_east": {"base": "lodge", "name": "寒原堡",
		"on_wall": [["gear", "s", -4.4, {"kind": "bows", "y": 2.0, "z": 0.34}], ["pelt", "e", -2.4, {"y": 2.4, "s": 0.8, "fur": "snow", "z": 0.3}], ["pelt", "e", 2.4, {"y": 2.4, "s": 0.8, "fur": "fox", "z": 0.3}]],
		"parts_list": [["totem", -3.1, -6.3, 0, {"h": 3.2}], ["totem", 3.1, -6.3, 0, {"h": 3.2}], ["furrug", 5.8, -2.4, 30, {"s": 1.0, "fur": "fox"}]], "people": [["archer", [Vector2(5.8, 4.4)], Vector2(-1, -0.4)], ["archer", [Vector2(-3.0, 3.6)], W]]},
	# 霜島堡：阿達爾貝伯爵 → 祖先肖像、藏書、盔甲
	"c_castle_isle": {"base": "noble", "name": "霜島堡",
		"on_wall": [["hang", "w", -1.9, {"id": "portrait1", "y": 2.7, "s": 1.7, "z": 0.3}], ["hang", "w", 4.7, {"id": "portrait3", "y": 2.7, "s": 1.7, "z": 0.3}], ["hang", "e", 4.4, {"id": "portrait2", "y": 2.7, "s": 1.7, "z": 0.3}], ["shelf", "e", -4.1, {"id": "books", "s": 1.4}], ["trophy", "s", 4.6, {"y": 2.7, "s": 0.9}]],
		"parts_list": [["armor", -6.6, -5.0, 60], ["desk", 5.4, 6.4, 180], ["furrug", -5.4, 7.2, 30, {"s": 1.1, "fur": "snow"}], ["sled", -7.3, 8.6, 90]], "people": [["folk", [Vector2(-5.6, 5.4)], E]]},
	# 寒崖堡：貴族（現在是 Ttt1619 男爵）住進部落式的獵廳 → 石座、灰旗、盔甲掛在獵獲旁邊
	"c_castle_cliff": {"base": "lodge", "name": "寒崖堡", "without": ["throne"],
		"on_wall": [["banner", "s", -4.0, {"y": 3.6, "w": 1.1, "ln": 1.7}], ["banner", "s", 4.0, {"y": 3.6, "w": 1.1, "ln": 1.7}], ["hang", "e", 2.4, {"id": "swords", "y": 2.4, "s": 1.5, "z": 0.36}]],
		"parts_list": [["throne", 0, -5.8, 0, {"kind": "stone"}], ["armor", -3.0, -6.2, 15], ["armor", 3.0, -6.2, -15], ["bear", 8.8, 5.6, -140]], "people": [["swordsman", [Vector2(6.2, 3.6)], E]]},
	# 冰灣堡：奈瑪，守海灣的部落領主 → 漁網、燻魚、冰釣船
	"c_castle_bay": {"base": "fire", "name": "冰灣堡",
		"on_wall": [["net", "n", 0.0, {"y": 3.7, "w": 3.0}], ["net", "w", 1.4, {"y": 3.3, "w": 2.6}], ["pelt", "e", 1.6, {"y": 2.6, "s": 0.85, "fur": "snow"}], ["hang", "s", -4.2, {"id": "fish", "y": 2.3, "s": 1.7, "z": 0.3}], ["hang", "s", 3.8, {"id": "fish", "y": 2.3, "s": 1.7, "z": 0.3}], ["sled", "n", -5.6, {}]],
		"parts_list": [["fishrack", 7.4, -5.6, 90, {"w": 2.8}], ["skiff", -5.0, 7.3, 0, {"ln": 3.6}], ["barrel", 7.8, -7.9, 0], ["furrug", 0, -6.0, 90, {"s": 0.9, "fur": "snow"}]], "people": [["folk", [Vector2(6.2, -5.2)], E], ["archer", [Vector2(-5.2, -4.4)], Vector2(1, 0.4)]]},
	# 雪環寨：尤爾格男爵，雪原上的牧場寨 → 鹿鞍、鹿具
	"c_castle_ring": {"base": "war", "name": "雪環寨",
		"on_wall": [["gear", "e", 4.0, {"kind": "harness", "y": 2.4}], ["trophy", "n", 0.0, {"y": 3.2, "s": 0.8}]],
		"parts_list": [["saddles", -5.6, 5.8, 0, {"n": 2}], ["furrug", 0, -3.4, 90, {"s": 0.8, "fur": "deer"}]]},
	# 雪階堡：城主未定，先照雪熊部落擺 → 兩隻白熊、鹿角
	"c_castle_steps": {"base": "steps", "name": "雪階堡",
		"on_wall": [["trophy", "n", 0.0, {"y": 4.7, "kind": "elk", "s": 1.0}], ["gear", "e", -8.6, {"kind": "axes", "y": 2.0}]],
		"parts_list": [["bear", -5.6, -11.2, 30, {"fur": "snow"}], ["bear", 5.4, 10.8, -140, {"fur": "bear", "s": 0.95}]], "people": [["swordsman", [Vector2(4.4, -8.6)], S]]},
}


static func make(id: String) -> Dictionary:
	var c: Dictionary = CASTLES[id]
	var r: Dictionary = (BASE[c["base"]] as Dictionary).duplicate()
	r.merge({"nation": "c", "kind": "hall", "door_scale": 1.15, "floor": DIRT, "dais_floor": SLABS})
	var out: Array = c.get("without", [])
	r["parts_list"] = (r["parts_list"] as Array).filter(func(e: Array) -> bool: return not e[0] in out)
	for f: String in ["on_wall", "parts_list", "people"]:
		r[f] = (r[f] as Array) + c.get(f, [])
	r["name"] = c["name"] + "・領主大廳"
	return r
