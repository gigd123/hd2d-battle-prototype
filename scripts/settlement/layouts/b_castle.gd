extends RefCounted
## B 國城堡：前低後高兩層平台的山城，中間大石階。Leo 的平面圖是斜看的，所以這裡直接用公尺：x 東、y 南，原點在兩層之間偏北。
## 下層：兩座兵營、馬廄、訓練場、水井；上層（高 5 公尺）：主殿與兩側偏殿。南牆西段有樓梯上城牆。

const LAYOUT := {
	"id": "b_castle", "name": "東方王朝城堡", "kind": "城堡", "nation": "b", "parts": "b",
	"scale": 1.0, "center": Vector2(0, 0), "map": 260, "sun": -40.0,
	"spawn": Vector2(0, 53), "face": Vector2(0, -1), "horse": Vector2(4, 55),
	"wall_h": 7.0, "mound": 7.0, "wall_opt": {"skin": "grey"},
	"terraces": [[[Vector2(-24.1, -5.9), Vector2(24.1, -5.9), Vector2(24.1, -36.1), Vector2(-24.1, -36.1)], 5.0]],
	"paint": [
		["dirt", "poly", [Vector2(-50, 6), Vector2(-42, 28), Vector2(-24, 42), Vector2(24, 42), Vector2(42, 28), Vector2(50, 6), Vector2(40, -18), Vector2(23, -36), Vector2(-23, -36), Vector2(-40, -18)], 0.74],
		["grass", "poly", [Vector2(-47, 6), Vector2(-39, -16), Vector2(-27, -28), Vector2(-27, -4), Vector2(-40, 0)]], ["grass", "poly", [Vector2(47, 6), Vector2(39, -16), Vector2(27, -28), Vector2(27, -4), Vector2(40, 0)]],
		["pave", "poly", [Vector2(-25, -6), Vector2(25, -6), Vector2(25, -36), Vector2(-25, -36)]],
		["dirt", "line", 9.0, [Vector2(0, 40), Vector2(0, 62), Vector2(-10, 90), Vector2(-20, 130)]],
		["pave", "line", 8.0, [Vector2(0, 50), Vector2(0, 6)]],
		["pave", "line", 3.0, [Vector2(-30, 21), Vector2(30, 21)]],
		["straw", "poly", [Vector2(10, 25), Vector2(33, 25), Vector2(33, 29), Vector2(24, 37), Vector2(10, 37)]],
		["straw", "poly", [Vector2(-33, 27), Vector2(-17, 27), Vector2(-17, 33), Vector2(-28, 33)]],
	],
	"walls": [
		[Vector2(-23, -38), Vector2(23, -38), {"h": 10.5, "y": 0.0}], [Vector2(23, -38), Vector2(41, -18), {"h": 10.5, "y": 0.0}], [Vector2(41, -18), Vector2(51, 6)], [Vector2(51, 6), Vector2(43, 28)],
		[Vector2(43, 28), Vector2(24, 42)], [Vector2(24, 42), Vector2(8, 42)], [Vector2(-8, 42), Vector2(-24, 42), {"rail": true, "inner": 0.0, "rail_gap": Vector2(1.6, 5.4)}],
		[Vector2(-24, 42), Vector2(-43, 28)], [Vector2(-43, 28), Vector2(-51, 6)], [Vector2(-51, 6), Vector2(-41, -18)], [Vector2(-41, -18), Vector2(-23, -38), {"h": 10.5, "y": 0.0}],
	],
	"parts_list": [
		["gate", 0, 42, 180, {"skin": "grey", "w": 13.0, "h": 8.4}],
		["tower", -24, 42, 0, {"skin": "grey", "top": "flat", "h": 9.5, "r": 2.9}], ["tower", 24, 42, 0, {"skin": "grey", "top": "flat", "h": 9.5, "r": 2.9}],
		["tower", -43, 28, 30, {"skin": "grey", "h": 9.0}], ["tower", 43, 28, -30, {"skin": "grey", "h": 9.0}],
		["tower", -51, 6, 0, {"skin": "grey", "top": "flat", "h": 9.5}], ["tower", 51, 6, 0, {"skin": "grey", "top": "flat", "h": 9.5}],
		["tower", -41, -18, 20, {"skin": "grey", "h": 12.5, "y": 0.0}], ["tower", 41, -18, -20, {"skin": "grey", "h": 12.5, "y": 0.0}],
		["tower", -23, -38, 0, {"skin": "grey", "h": 13.5, "y": 0.0}], ["tower", 23, -38, 0, {"skin": "grey", "h": 13.5, "y": 0.0}],
		["wall_stairs", -14.6, 39.65, 180, {"ln": 8.6, "w": 1.9}],
		# 上層平台
		["terrace", -15.2, -5, 0, {"ln": 20.4, "h": 5.0, "y": 0.0}], ["terrace", 15.2, -5, 0, {"ln": 20.4, "h": 5.0, "y": 0.0}],
		["terrace", -25, -20.5, -90, {"ln": 31.0, "h": 5.0, "y": 0.0}], ["terrace", 25, -20.5, 90, {"ln": 31.0, "h": 5.0, "y": 0.0}],
		["stairs", 0, -5, 0, {"w": 9.2, "h": 5.0, "run": 13.5, "y": 0.0}],
		["hall", 0, -23.5, 0, {"w": 18.0, "d": 9.0, "base": 1.5, "h": 5.0, "y": 5.0}],
		["house", -20, -18, 90, {"w": 11.0, "d": 4.8, "style": "white", "hip": true}], ["house", 20, -18, -90, {"w": 11.0, "d": 4.8, "style": "white", "hip": true}],
		["banner", -6, -9, 0, {"h": 6.5}], ["banner", 6, -9, 0, {"h": 6.5}],
		# 下層
		["court", -28, 11, 0, {"kind": "barracks", "w": 20.0, "d": 14.0}], ["court", 28, 11, 0, {"kind": "barracks", "w": 20.0, "d": 14.0}],
		["stable", -25, 29.5, 180, {"w": 13.0, "d": 4.6, "stalls": 4, "roof": "slate"}],
		["well", -9, 26, 0, {}], ["trough", -12, 30, 30, {}], ["cart", -8, 33, 60, {"load": "crate"}], ["clutter", -11, 17, 0, {"n": 5}], ["clutter", 10, 12, 40, {"n": 6}], ["clutter", 36, 24, 0, {"n": 4}],
		["dummy", 16, 30, 0, {}], ["dummy", 19, 32.5, 0, {}], ["dummy", 22, 29.5, 0, {}], ["dummy", 13.5, 33.5, 0, {}],
		["target", 31, 27, -90, {}], ["target", 30, 29.5, -90, {}], ["target", 28.5, 32, -90, {}], ["rack", 13, 26.5, 0, {"w": 2.6}], ["rack", 18, 26.5, 0, {"w": 2.6}],
		["bales", -16, 33, 20, {}], ["haystack", -34, 24.5, 0, {"s": 0.8}], ["banner", -6.5, 36, 0, {}], ["banner", 5.5, 36, 0, {}], ["cart", 4, 60, 20, {}], ["woodpile", -38, 4, 90, {}],
	],
	"fences": [["rail", [Vector2(9.5, 25), Vector2(9.5, 28)]], ["rail", [Vector2(9.5, 33), Vector2(9.5, 37.5), Vector2(20, 37.5)]], ["rail", [Vector2(23, 25), Vector2(33, 25)]]],
	"trees": [[-33, -12, 1.0], [-31, -20, 0.8], [33, -12, 1.0], [31, -20, 0.8], [-42, 12, 0.7], [43, 14, 0.7], [-14, -31, 0.7], [14, -31, 0.7]],
	"forest": {"count": 220, "keep_out": 16.0},
	"places": [
		["南城門", 0, 50, "出口：之後接大地圖"], ["主殿", 0, -11, "", "keep"], ["兵營", -28, 19.5, "室內之後再做"], ["東兵營", 28, 19.5, "室內之後再做"], ["馬廄", -25, 25, ""],
		["訓練場", 15, 31, ""], ["水井", -9, 23, ""], ["城牆走道", -16, 42, ""],
	],
	"wall_walk": [Vector2(-9.6, 36.5), Vector2(-9.4, 39.65), Vector2(-19.0, 39.65), Vector2(-19.0, 41.8), Vector2(-12, 41.8)],
	"people": [
		["guard", [Vector2(-4.2, 49.5)], Vector2(0, 1)], ["guard", [Vector2(4.2, 49.5)], Vector2(0, 1)], ["guard", [Vector2(-3.8, -10)], Vector2(0, 1)], ["guard", [Vector2(3.8, -10)], Vector2(0, 1)],
		["swordsman", [Vector2(16, 31.5)], Vector2(0, -1)], ["swordsman", [Vector2(22, 31)], Vector2(0, -1)], ["archer", [Vector2(24, 27.5)], Vector2(1, 0)], ["archer", [Vector2(23, 33.5)], Vector2(1, -0.3)],
		["folk", [Vector2(-23, 23), Vector2(-3, 22), Vector2(20, 22)]], ["folk", [Vector2(-8, 23.5)], Vector2(0, 1)], ["guard", [Vector2(2.5, 38), Vector2(2.5, 12)]], ["guard", [Vector2(-28, 14)], Vector2(0, 1)], ["folk", [Vector2(-20, 24.6)], Vector2(0, 1)],
	],
	"horses": [[-29.8, 29.4, 180], [-23.4, 29.4, 180], [-20, 29.4, 180]],
}
