extends RefCounted
## C 國四座城鎮的旅店（名稱都叫旅店）。共同點：石砌方灶吊著大鐵鍋、原木門架、毛皮長凳；各鎮換格局與客人。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const DIRT := [L.SOIL, Color(0.24, 0.24, 0.27)]

const ROOMS := {
	# 首都旅店：櫃檯在西北，大灶在正中，獵人、嚮導、過路騎士都有
	"c_inn": {
		"name": "北方雪國・旅店", "nation": "c", "kind": "inn", "style": "c_field", "w": 17.0, "d": 14.0, "h": 4.0, "door": "door", "door_scale": 1.15, "bright": 1.4,
		"floor": DIRT,
		"windows": {"e": [["small", -3.4, 2.2, 1.5], ["small", 3.4, 2.2, 1.5]], "w": [["small", 1.4, 2.2, 1.5], ["small", -4.2, 2.2, 1.5]], "n": [["small", 1.2, 2.3, 1.5]]},
		"on_wall": [["kegs", "n", -6.9, {"n": 3, "rows": 2}], ["shelf", "n", -3.8, {"id": "cups", "s": 1.4, "y": 1.3}], ["trophy", "n", 3.2, {"y": 2.4, "kind": "elk", "s": 1.0}], ["pelt", "n", 5.2, {"y": 2.2, "s": 0.85, "fur": "deer"}], ["gear", "n", 7.4, {"kind": "bows", "y": 2.1}],
			["bunk", "e", 0.2, {"w": 2.3}], ["pelt", "e", -5.3, {"y": 2.2, "s": 0.8, "fur": "snow"}], ["gear", "e", 5.8, {"kind": "skis", "y": 1.9}],
			["hang", "w", 1.4, {"id": "notices", "y": 1.9, "s": 1.9, "z": 0.3}], ["gear", "w", -5.9, {"kind": "snowshoes", "y": 2.1}], ["pelt", "w", 5.8, {"y": 2.2, "s": 0.8, "fur": "fox"}],
			["sacks", "s", 6.6, {"n": 5}], ["lamp", "s", -1.7, {"y": 2.0, "light": true}], ["gear", "s", 4.4, {"kind": "axes", "y": 2.0}], ["gear", "s", -4.6, {"kind": "spears", "y": 1.9}]],
		"parts_list": [["flags", 0, 0, 0, {"w": 17.0, "d": 14.0, "cell": 1.0}], ["counter", -5.0, -3.6, 0, {"ln": 4.6}], ["kettle", 0.6, 0.6, 0, {"top": 3.5}],
			["frame", 0.6, 0.6, 90, {"span": 6.6, "h": 3.4, "lamp": true, "light": false}], ["frame", -3.6, 0.6, 90, {"span": 6.6, "h": 3.4, "out": 0.4}], ["frame", 4.8, 0.6, 90, {"span": 6.6, "h": 3.4, "out": 0.4, "lamp": true}],
			["bench", 0.6, -1.7, 0, {"ln": 2.4, "fur": true}], ["bench", 0.6, 2.9, 0, {"ln": 2.4, "fur": true}], ["bench", 2.8, 0.6, 90, {"ln": 2.2, "fur": true}], ["bench", -1.6, 0.6, 90, {"ln": 2.2, "fur": true}],
			["table", 6.1, -4.4, 0, {"ln": 2.6, "w": 0.9}], ["table", -6.1, 1.6, 90, {"ln": 2.6, "w": 0.9}], ["table", -5.4, 5.0, 0, {"ln": 2.6, "w": 0.9, "set": "mugs"}], ["table", 5.6, 4.6, 0, {"ln": 2.8, "w": 0.9}],
			["furrug", 1.2, -4.4, 20, {"s": 1.05, "fur": "wolf"}], ["furrug", -1.4, 4.3, -60, {"s": 1.0, "fur": "deer"}], ["furrug", 6.1, -4.2, 90, {"s": 1.2, "fur": "bear"}], ["furrug", 5.6, 4.8, 100, {"s": 1.25, "fur": "wolf"}],
			["stump", -3.4, -2.6, 0], ["stump", -5.2, -2.6, 0], ["stump", -6.7, -2.6, 0], ["woodpile", 7.6, 2.6, 90, {"rows": 3}], ["barrel", 3.3, -6.3, 0]],
		"places": [["櫃檯", -5.0, -2.5, "住宿之後開放"], ["傭兵桌", 3.6, 3.6, "傭兵招募之後開放"], ["布告", -4.6, 2.4, "情報之後開放"], ["大灶", 0.6, 3.6, ""]],
		"npcs": [["folk", "旅店老闆", -5.0, -4.6, S, "雪大，把靴子放火邊烤一烤。"], ["swordsman", "部族勇士", 7.4, 5.2, W, "雪地裡打仗，靠的是腳力。改天再談。"], ["archer", "老獵人", 4.1, -5.2, Vector2(-0.3, 1), "山口往哪走，我閉著眼都知道。"]],
		"people": [["folk", [Vector2(-0.4, -1.4)], Vector2(0.4, 1)], ["folk", [Vector2(1.5, -1.4)], Vector2(-0.3, 1)], ["folk", [Vector2(2.5, 1.3)], Vector2(-1, -0.4)], ["folk", [Vector2(-7.4, 1.8)], E], ["folk", [Vector2(-5.9, 5.9)], N], ["folk", [Vector2(-2.6, -2.7), Vector2(3.4, -2.9), Vector2(3.4, -4.6)]], ["folk", [Vector2(6.6, -5.4)], S], ["guard", [Vector2(5.2, 5.7)], Vector2(0.4, -1)]],
	},
}
