extends RefCounted
## 圍火村（D 國村莊模板，暫定）：長屋圍成一圈面向中央大火堆，村後一圈祭祀立石。

const RECIPE := {
	"id": "d_village_fire", "name": "圍火村", "kind": "村莊", "nation": "d", "note": "長屋圍著大火堆，村後有祭祀立石",
	"map": 240, "sun": -36.0, "bumps": 0.5, "spawn": Vector2(0, 62), "forest": {"count": 180, "keep_out": 14.0},
	"streets": [["dirt", 17.0, [Vector2(-4, 1), Vector2(4, 1)]], ["dirt", 4.8, [Vector2(-4, 122), Vector2(0, 62), Vector2(0, 10)]], ["dirt", 4.8, [Vector2(-122, -4), Vector2(-60, 2), Vector2(-10, 0)]], ["dirt", 3.0, [Vector2(-9, -14), Vector2(-16, -34), Vector2(-30, -46)]]],
	"mods": [
		["lord", 2, -18, 0, {"name": "頭目長屋", "opt": {"w": 14.0, "d": 7.6}}], ["part", 0, 0, 0, {"id": "bonfire"}], ["part", 4.4, 3.0, -130, {"id": "bench"}], ["part", -4.4, 3.4, 130, {"id": "bench"}], ["part", 4.4, -3.4, -40, {"id": "bench"}],
		["house", -19, -15, 50, {"v": 0}], ["house", -19, 16, 130, {"v": 2}], ["house", 20, -14, -55, {"v": 1}], ["house", 24, 5, -90, {"v": 2}], ["house", 16, 21, -145, {"v": 0}],
		["farmstead", -46, -7, 0, {"garden": -1.0, "v": 1}], ["house", -44, 12, 180, {"v": 0}], ["barn", 44, -8, -90], ["part", -36, -56, 0, {"id": "menhirs", "opt": {"r": 6.5, "n": 10}}], ["pen", 44, 26, -90, {"w": 14.0, "d": 11.0, "kinds": ["goat", "goat", "pig", "sheep"]}],
		["field", -40, 36, 0, {"w": 26.0, "d": 16.0, "crop": 1}], ["field", 40, 48, 0, {"w": 22.0, "d": 14.0, "crop": 0}], ["part", 9, 11, 0, {"id": "well"}], ["part", -30, -30, 60, {"id": "logs"}], ["part", 36, -26, 20, {"id": "hides"}],
	],
	"places": [["村口", 0, 56, "出口：之後接大地圖"], ["大火堆", 0, 5, ""], ["祭祀立石", -34, -47, ""], ["水井", 9, 14, ""]],
	"people": [["folk", [Vector2(0, 50), Vector2(0, 9), Vector2(-9, 0), Vector2(-50, 2)]], ["folk", [Vector2(5, 5)], Vector2(-1, -1)], ["folk", [Vector2(-6, 5)], Vector2(1, -1)]],
	"raid": {
		"clear": Rect2(-120, -46, 56, 92),
		"lanes": [{"from": Vector2(-94, -1), "to": [Vector2(-60, 2), Vector2(-36, 1), Vector2(-16, 0), Vector2(-7, 1), Vector2(8, 6)]}, {"from": Vector2(-88, 40), "to": [Vector2(-60, 48), Vector2(-30, 50), Vector2(0, 48), Vector2(0, 26), Vector2(-2, 10)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, -32), "to": [Vector2(-70, -30), Vector2(-48, -32), Vector2(-30, -24), Vector2(-10, -16), Vector2(-7, -6)]},
		"foot": [[Vector2(-13, -2), Vector2(-40, 1)], [Vector2(-13, 3), Vector2(-40, 1)], [Vector2(-7, 0), Vector2(-40, 1)], [Vector2(0, 16), Vector2(0, 48)], [Vector2(-5, -9), Vector2(-30, -24)], [Vector2(8, -3), Vector2(-20, 0)], [Vector2(8, 5), Vector2(-20, 0)]],
		"arc": [[Vector2(-1, -5.5), Vector2(-40, 1)], [Vector2(-1, 7), Vector2(-40, 1)], [Vector2(11, 1), Vector2(-20, 0)]], "cav": [[Vector2(22, -34), Vector2(-30, -30)], [Vector2(30, -36), Vector2(-30, -30)]], "sortie": [Vector2(-8, -38), Vector2(-46, -34)], "player": [Vector2(-104, -1), Vector2(12, 2)],
	},
}
