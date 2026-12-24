extends RefCounted
## 谷口鎮（山谷世襲城）：三面環山的肥沃山谷。城小，但市集、大廳、兵營、鍛造場、糧倉樣樣齊；城外沿小溪是田、果園和農家。
## 依據：Leo 2026-12-25 的據點文案（E 國城鎮 2）；E 國方向還沒定案，沿用已選的深灰石外觀，城名、格局暫定。

const RECIPE := {
	"id": "e_town_valley", "name": "谷口鎮", "kind": "城鎮", "nation": "e", "note": "群山環抱的小城，溪邊是田與果園",
	"map": 280, "sun": -38.0, "ground": 0.62, "yard": 32.0, "no_flank": [-1.0],
	"ring": [Vector2(-34, 42), Vector2(-42, 8), Vector2(-32, -34), Vector2(6, -46), Vector2(38, -32), Vector2(44, 8), Vector2(36, 42)], "gate": 2.0,
	"towers": {2: null, 4: null}, "stairs": [1, 0.4], "ladders": 3, "side_gates": [[1, 0.8, true, "溪邊門"]],
	"slopes": [{"dir": Vector2(-1, 0), "from": 92.0, "to": 142.0, "h": 46.0, "fade": Vector2(64, 100)}, {"dir": Vector2(1, 0), "from": 38.0, "to": 104.0, "h": 52.0, "fade": Vector2(48, 86)}, {"dir": Vector2(0, -1), "from": 48.0, "to": 118.0, "h": 50.0}],
	"stream": {"w": 7.0, "depth": 1.1, "pts": [Vector2(-40, -142), Vector2(-54, -84), Vector2(-60, -30), Vector2(-56, 20), Vector2(-66, 70), Vector2(-62, 142)]},
	"streets": [["main", 7.0, [Vector2(2, 42), Vector2(2, 8), Vector2(0, -8)]], ["main", 4.4, [Vector2(-34, 4), Vector2(36, 4)]], ["dirt", 4.4, [Vector2(-20.5, 32), Vector2(-20.5, 4), Vector2(-24, -26)]],
		["dirt", 4.6, [Vector2(-34, -25), Vector2(-52, -26), Vector2(-76, -24), Vector2(-80, 30)]]],
	"mods": [
		["market", 2, 24, 0, {"w": 22.0, "d": 16.0, "stalls": 4}],
		["row", -12, 25, 90, {"ln": 25.0, "shops": ["sword", "wheat"]}], ["row", 16, 25, -90, {"ln": 25.0, "shops": ["shield", "mug"]}],
		["row", -25, 21, 90, {"ln": 22.0}], ["barracks", 29, 21, -90], ["lord", 0, -11, 0], ["stable", -26, 0, 90, {"stalls": 3}], ["smithy", 26, -4, 0], ["barn", 23, -20, 0], ["row", 1, -31, 0, {"ln": 24.0}], ["training", -20, -20, 0, {"w": 9.0, "d": 9.0}],
		["bridge", -60, -25.6, 0, {"ln": 12.0, "w": 5.0, "arch": true, "name": "石橋"}],
		["farmstead", -84, -40, 0, {"v": 0}], ["farmstead", -86, 4, 90, {"v": 1}], ["farmstead", -84, 34, 180, {"v": 0}], ["field", -74, -58, 0, {"w": 20.0, "d": 18.0, "crop": 1}], ["field", -73, 0, 0, {"w": 10.0, "d": 26.0, "crop": 0}], ["orchard", -76, 52, 0, {"w": 12.0, "d": 18.0}],
	],
	"forest": {"count": 260, "keep_out": 9.0},
}
