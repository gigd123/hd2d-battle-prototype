class_name RoomsB
extends RefCounted
## B 東方王朝：室內格局。欄位說明在 room_layouts.gd 檔頭。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 b_hall、b_inn。城堡只寫大廳
const USE := {}

const ROOMS := {
	"b_hall": {
		"name": "東方王朝・領主大廳", "nation": "b", "kind": "hall", "style": "palace", "w": 22.0, "d": 23.0, "h": 7.6, "door": "red_door", "door_scale": 1.35, "bright": 1.1,
		"floor": [L.ASHLAR, Color(0.60, 0.57, 0.54)], "dais_floor": [L.ASHLAR, Color(0.82, 0.78, 0.72)], "dais": [[-6.4, 6.4, -11.5, -5.8, 1.2, -2.6, 2.6, 2.2]],
		"col_x": 4.8, "col_z": [-6.6, -1.8, 3.0, 7.8], "col_xs": [-4.8, 4.8],
		"windows": {"e": [["lattice", -8.8, 3.0, 2.0], ["lattice", -4.4, 3.0, 2.0], ["lattice", 0.0, 3.0, 2.0], ["lattice", 4.4, 3.0, 2.0]], "w": [["lattice", 8.8, 3.0, 2.0], ["lattice", 4.4, 3.0, 2.0], ["lattice", 0.0, 3.0, 2.0], ["lattice", -4.4, 3.0, 2.0]], "n": [["lattice", -8.8, 3.0, 2.0], ["lattice", 8.8, 3.0, 2.0]]},
		"on_wall": [["plaque", "n", 0.0, {"y": 5.7}], ["banner", "n", -4.4, {"y": 5.9, "w": 1.5, "ln": 3.0}], ["banner", "n", 4.4, {"y": 5.9, "w": 1.5, "ln": 3.0}],
			["shelf", "w", 8.6, {"id": "books", "s": 1.7}], ["shelf", "e", 8.6, {"id": "books", "s": 1.7}], ["banner", "s", -5.5, {"y": 5.8, "w": 1.3, "ln": 3.0}], ["banner", "s", 5.5, {"y": 5.8, "w": 1.3, "ln": 3.0}]],
		"parts_list": [["folding", 0, -10.6, 0, {"s": 1.7}], ["throne", 0, -9.4, 0], ["table", 0, -7.7, 0, {"ln": 1.9, "w": 0.6, "h": 0.55, "bench": false, "set": "books"}],
			["pine", -5.5, -10.4, 0], ["pine", 5.5, -10.4, 0], ["candles", -3.4, -9.6, 0, {"light": true}], ["candles", 3.4, -9.6, 0, {"light": true}], ["brazier", -5.4, -6.7, 0], ["brazier", 5.4, -6.7, 0],
			["column", -4.8, -1.8, 0, {"style": "palace", "h": 6.9}], ["column", 4.8, -1.8, 0, {"style": "palace", "h": 6.9}], ["column", -4.8, 3.0, 0, {"style": "palace", "h": 6.9}], ["column", 4.8, 3.0, 0, {"style": "palace", "h": 6.9}], ["column", -4.8, 7.8, 0, {"style": "palace", "h": 6.9}], ["column", 4.8, 7.8, 0, {"style": "palace", "h": 6.9}],
			["rug", 0, 4.0, 0, {"w": 2.4, "d": 14.6}], ["rug", 0, -8.4, 0, {"w": 5.4, "d": 4.6}], ["censer", 0, 1.0, 0],
			["table", -7.6, -2.6, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "books"}], ["chair", -8.6, -2.6, 90, {"back": 1.1}], ["table", -7.6, 0.6, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "tea"}], ["chair", -8.6, 0.6, 90, {"back": 1.1}], ["table", -7.6, 3.8, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "books"}], ["chair", -8.6, 3.8, 90, {"back": 1.1}],
			["table", 7.6, -2.6, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "books"}], ["chair", 8.6, -2.6, -90, {"back": 1.1}], ["table", 7.6, 0.6, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "tea"}], ["chair", 8.6, 0.6, -90, {"back": 1.1}], ["table", 7.6, 3.8, 90, {"ln": 1.7, "w": 0.7, "h": 0.6, "bench": false, "set": "books"}], ["chair", 8.6, 3.8, -90, {"back": 1.1}],
			["lantern", -2.6, -1.8, 0, {"y": 5.3, "r": 0.42, "top": 6.9, "light": true, "range": 10.0, "e": 2.6}], ["lantern", 2.6, -1.8, 0, {"y": 5.3, "r": 0.42, "top": 6.9}], ["lantern", -2.6, 3.0, 0, {"y": 5.3, "r": 0.42, "top": 6.9}], ["lantern", 2.6, 3.0, 0, {"y": 5.3, "r": 0.42, "top": 6.9, "light": true, "range": 10.0, "e": 2.6}], ["lantern", -2.6, 7.8, 0, {"y": 5.3, "r": 0.42, "top": 6.9}], ["lantern", 2.6, 7.8, 0, {"y": 5.3, "r": 0.42, "top": 6.9}], ["lantern", -7.8, 0.6, 0, {"y": 5.0, "r": 0.34, "top": 7.0, "light": true}], ["lantern", 7.8, 0.6, 0, {"y": 5.0, "r": 0.34, "top": 7.0, "light": true}],
			["armor", -9.8, -8.6, 45], ["armor", 9.8, -8.6, -45], ["pine", -9.9, 10.4, 0], ["pine", 9.9, 10.4, 0]],
		"places": [["領主座位", 0, -4.0, "任務、外交之後開放"], ["香爐", 0, 2.2, ""], ["文官席", -6.2, 0.6, "局勢情報之後開放"], ["武官席", 6.2, 0.6, ""]],
		"lord_at": Vector2(0, -8.5), "steward_at": Vector2(-2.2, -6.5),
		"people": [["guard", [Vector2(-3.6, -4.8)], S], ["guard", [Vector2(3.6, -4.8)], S], ["guard", [Vector2(-2.6, 10.2)], N], ["guard", [Vector2(2.6, 10.2)], N], ["swordsman", [Vector2(9.4, -1.0)], W], ["swordsman", [Vector2(9.4, 2.2)], W], ["folk", [Vector2(-9.4, -1.0)], E], ["folk", [Vector2(-9.4, 2.2)], E], ["folk", [Vector2(-9.2, 7.0), Vector2(-6.2, 6.0), Vector2(-6.4, -4.4)]]],
	},
	"b_inn": {
		"name": "東方王朝・旅店", "nation": "b", "kind": "inn", "style": "wine", "w": 17.0, "d": 14.0, "h": 6.6, "door": "red_door", "door_scale": 1.05, "bright": 1.15,
		"floor": [L.PLANK, Color(0.80, 0.60, 0.48)],
		"windows": {"w": [["lattice", -3.6, 2.0, 1.4], ["lattice", 0.0, 2.0, 1.4], ["lattice", -3.6, 4.9, 1.4], ["lattice", 0.0, 4.9, 1.4], ["lattice", 3.6, 4.9, 1.4]], "e": [["lattice", 3.6, 2.0, 1.4], ["lattice", 0.0, 2.0, 1.4], ["lattice", 3.6, 4.9, 1.4], ["lattice", 0.0, 4.9, 1.4], ["lattice", -3.6, 4.9, 1.4]], "n": [["lattice", -5.6, 4.9, 1.4], ["lattice", 0.0, 4.9, 1.4], ["lattice", 5.6, 4.9, 1.4]]},
		"on_wall": [["gallery", "n", 0.0, {"w": 17.0, "d": 2.5, "y": 3.2}], ["gallery", "w", 1.25, {"w": 11.4, "d": 2.2, "y": 3.2}], ["gallery", "e", 1.25, {"w": 11.4, "d": 2.2, "y": 3.2}],
			["shelf", "n", -5.4, {"id": "jars", "s": 1.35}], ["shelf", "n", -3.3, {"id": "jars", "s": 1.35}], ["hang", "n", -0.9, {"id": "scroll1", "y": 1.8, "s": 1.4}], ["hang", "n", 0.2, {"id": "scroll2", "y": 1.8, "s": 1.4}], ["jars", "n", 7.1, {"n": 8}],
			["hang", "w", 4.4, {"id": "scroll3", "y": 1.9, "s": 1.3}], ["hang", "e", 4.2, {"id": "notices", "y": 1.7, "s": 1.7}], ["hang", "n", -2.8, {"id": "scroll2", "y": 4.9, "s": 1.3}], ["hang", "n", 2.8, {"id": "scroll1", "y": 4.9, "s": 1.3}]],
		"parts_list": [["counter", -4.3, -3.6, 0, {"ln": 4.2}], ["stair", 2.1, -4.45, 0, {"h": 3.2, "run": 4.2, "w": 1.2}],
			["rtable", -2.7, 0.9, 0, {"square": true, "n": 4, "set": "tea"}], ["rtable", 2.5, 0.6, 0, {"square": true, "n": 4, "set": "mugs"}], ["rtable", -2.7, 4.5, 0, {"square": true, "n": 4, "set": "feast"}], ["rtable", 2.7, 4.3, 0, {"square": true, "n": 4, "set": "tea"}],
			["rtable", -7.0, 0.6, 0, {"square": true, "n": 2, "r": 0.55, "set": "tea"}], ["rtable", -7.0, 4.6, 0, {"square": true, "n": 2, "r": 0.55, "set": "books"}], ["folding", -7.1, 2.6, 0, {"s": 0.95}], ["rtable", 7.0, 3.0, 0, {"square": true, "n": 2, "r": 0.6, "set": "mugs"}],
			["lantern", -4.6, -2.2, 0, {"y": 2.65, "top": 3.2, "r": 0.24}], ["lantern", -1.6, -4.2, 0, {"y": 2.65, "top": 3.2, "r": 0.24}], ["lantern", 1.2, -4.2, 0, {"y": 2.65, "top": 3.2, "r": 0.24}], ["lantern", -6.1, 2.6, 0, {"y": 2.6, "top": 3.2, "r": 0.24, "light": true, "range": 6.0}], ["lantern", 6.1, 1.2, 0, {"y": 2.6, "top": 3.2, "r": 0.24, "light": true, "range": 6.0}], ["lantern", -6.1, 6.2, 0, {"y": 2.6, "top": 3.2, "r": 0.24}], ["lantern", 6.1, 6.2, 0, {"y": 2.6, "top": 3.2, "r": 0.24}],
			["lantern", 0, 2.4, 0, {"y": 4.6, "top": 6.4, "r": 0.5, "light": true, "range": 11.0, "e": 3.4}], ["lantern", -4.4, -1.6, 0, {"y": 4.9, "top": 6.4, "r": 0.34, "light": true, "range": 8.0}], ["pine", -1.6, 6.3, 0], ["pine", 1.6, 6.3, 0], ["barrel", 0.9, -6.2, 0], ["crate", 1.8, -6.2, 8], ["sacks", 4.3, -6.8, 0, {"n": 4}]],
		"places": [["櫃檯", -4.3, -2.5, "住宿之後開放"], ["傭兵桌", 5.6, 3.2, "傭兵招募之後開放"], ["布告", 6.9, 5.4, "情報之後開放"], ["樓梯", 1.3, -3.3, "樓上雅座之後開放"], ["屏風雅座", -5.4, 4.4, ""]],
		"npcs": [["folk", "旅店掌櫃", -4.3, -4.5, S, "客官裡面請，熱茶馬上來。"], ["swordsman", "退伍軍官", 7.0, 4.3, Vector2(-0.4, -1), "軍中兄弟都散了，要找人得過些日子。"], ["folk", "趕路的文士", -5.9, 5.4, Vector2(-1, -0.6), "北邊的消息？等我把這封信寫完再說。"]],
		"people": [["folk", [Vector2(-1.6, 1.9)], Vector2(-1, -1)], ["folk", [Vector2(1.4, 1.6)], Vector2(1, -1)], ["folk", [Vector2(-3.8, 5.6)], Vector2(1, -1)], ["folk", [Vector2(-0.2, -2.2), Vector2(0.0, 2.6), Vector2(0.0, 5.2)]], ["archer", [Vector2(3.9, 5.4)], Vector2(-1, -1)], ["folk", [Vector2(3.6, -0.6)], Vector2(-1, 1)]],
	},
}
