class_name TownStyle
extends RefCounted
## 五國模組用的外觀表：同一個模組（TownModules）在不同國家用哪個零件、哪些尺寸。只有資料，沒有程式。
## 零件本身在 town_parts_〔a～e〕.gd；要替某國換房子、換塔，改這裡就好。
##   wall_h 城牆走道高、t 牆厚、wall 每段牆共用的選項、gate／tower 城門與角塔（城鎮、城堡各一種）
##   gate_half 城門連塔的半寬（兩邊的牆從這裡接）；street 主街鋪面；fence 圍籬種類；retain 高台邊緣用的零件
##   houses 民房、shops 店面、farms 農舍：[零件, 選項]，選項裡一定要有 w、d（檢查重疊與攻城障礙都用它）

const SHOP_NAMES := {"sword": "武器店", "shield": "防具店", "mug": "旅店", "horseshoe": "馬商", "wheat": "糧商"}

const S := {
	"a": {
		"name": "瓦爾德馬克", "wall_h": {"城鎮": 6.0, "城堡": 7.0}, "t": 2.4, "wall": {}, "street": "pave", "fence": "rail", "retain": "terrace",
		"gate": {"城鎮": {"gap": 8.2, "r": 3.1, "h": 11.5, "top": "hip"}, "城堡": {"gap": 8.0, "r": 3.8, "h": 12.0}}, "gate_half": {"城鎮": 10.0, "城堡": 11.2},
		"tower": {"城鎮": {"shape": "round", "r": 3.0, "h": 9.5}, "城堡": {"shape": "round", "r": 3.8, "h": 12.0, "roof_h": 8.5}},
		"tower2": {"shape": "square", "r": 3.4, "h": 11.0},
		"hall": ["hall", {"w": 24.0, "d": 12.0, "h": 8.5, "grand": true}, 4.0], "keep": ["keep", {"w": 20.0, "d": 13.0, "h": 14.0}, 6.0],
		"barracks": ["house", {"w": 18.0, "d": 7.6, "floors": 2, "ridge": "x", "dormer": 3, "chimney": 0.7, "door": 2.0, "awning": [-5.0, 5.0, "shake"]}],
		"stable": {"d": 5.0, "roof": "slate"}, "barn": ["barn", {"w": 13.0, "d": 8.5}],
		"houses": [
			["house", {"w": 10.0, "d": 8.0, "floors": 2, "ridge": "x", "dormer": 1, "chimney": 0.7, "door": 1.8}],
			["house", {"w": 8.0, "d": 8.5, "floors": 2, "ridge": "z", "chimney": -0.6, "door": 0.0}],
			["house", {"w": 9.0, "d": 7.5, "floors": 3, "ridge": "z", "chimney": 0.6, "door": 0.0, "jetty": 0.3}],
			["house", {"w": 8.4, "d": 7.0, "floors": 2, "ridge": "x", "wall": "stone", "dormer": 1, "chimney": 0.7, "door": -1.2}],
			["house", {"w": 7.5, "d": 7.5, "floors": 1, "ridge": "z", "wall": "wood", "roof": "shake", "door": 0.0}]],
		"shops": ["house", {"w": 11.5, "d": 9.0, "floors": 2, "ridge": "x", "dormer": 2, "chimney": 0.8, "door": -1.0, "awning": [3.4, 4.2, "shake"]}],
		"farms": [
			["house", {"w": 10.0, "d": 7.0, "floors": 1, "ridge": "x", "wall": "timber", "roof": "thatch", "chimney": 0.6, "door": 0.0}],
			["house", {"w": 8.0, "d": 8.5, "floors": 1, "ridge": "z", "wall": "wood", "roof": "thatch", "chimney": 0.4, "door": 0.0}],
			["house", {"w": 11.0, "d": 7.0, "floors": 2, "ridge": "x", "roof": "thatch", "chimney": -0.6, "door": 1.6}]],
	},
	"b": {
		"name": "承胤帝國", "wall_h": {"城鎮": 7.0, "城堡": 7.5}, "t": 2.8, "wall": {"skin": "grey"}, "wall_town": {"skin": "red"}, "street": "pave", "fence": "yard", "retain": "terrace",
		"gate": {"城鎮": {"w": 17.0, "h": 8.4, "gap": 5.0, "r": 6.0}, "城堡": {"skin": "grey", "w": 13.0, "h": 8.8, "gap": 5.0, "r": 4.0}}, "gate_half": {"城鎮": 9.6, "城堡": 7.8},
		"tower": {"城鎮": {"r": 3.4, "h": 9.0}, "城堡": {"skin": "grey", "r": 3.4, "h": 9.6}},
		"tower2": {"城鎮": {"top": "flat", "h": 9.2, "r": 2.9}, "城堡": {"skin": "grey", "top": "flat", "h": 9.6, "r": 2.9}},
		"hall": ["hall", {"w": 18.0, "d": 9.0, "base": 1.5, "h": 5.0}, 7.5], "keep": ["hall", {"w": 19.0, "d": 10.0, "base": 1.8, "h": 5.6}, 7.8],
		"barracks": ["court", {"kind": "barracks", "w": 20.0, "d": 14.0}],
		"stable": {"d": 4.6, "roof": "shake"}, "barn": ["farm", {"w": 13.0, "d": 6.0, "roof": "shake", "shed": "shake"}],
		"houses": [
			["court", {"w": 14.0, "d": 12.6}], ["house", {"w": 9.0, "d": 5.0}], ["court", {"w": 17.5, "d": 13.0}], ["house", {"w": 8.0, "d": 4.8, "style": "wood"}]],
		"shops": ["shop", {"w": 9.0, "d": 7.0, "awning": [-2.6, 3.4, 0]}],
		"farms": [
			["farm", {"w": 12.0, "d": 6.0}], ["farm", {"w": 9.0, "d": 5.4, "upper": "mud", "roof": "shake"}], ["farm", {"w": 11.0, "d": 5.8, "upper": "mud", "shed": "thatch"}]],
	},
	"c": {
		"name": "伊斯卡爾", "snow": true, "wall_h": {"城鎮": 6.4, "城堡": 7.0}, "t": 2.8, "wall": {}, "street": "dirt", "fence": "rail", "retain": "terrace",
		"gate": {"城鎮": {"gap": 7.0, "r": 3.0, "h": 9.2}, "城堡": {"gap": 7.0, "r": 3.0, "shape": "square", "h": 8.8}}, "gate_half": {"城鎮": 9.0, "城堡": 9.0},
		"tower": {"城鎮": {"r": 3.6, "h": 8.8}, "城堡": {"r": 4.4, "h": 9.6}},
		"tower2": {"shape": "square", "r": 3.0, "h": 8.8},
		"hall": ["hall", {"w": 22.0, "d": 10.0, "h": 6.0}, 5.0], "keep": ["keep", {"w": 17.0, "d": 13.0, "h": 13.0}, 6.0],
		"barracks": ["house", {"w": 15.0, "d": 6.8, "floors": 1, "wall": "wood", "ridge": "x", "door": 0.0, "chimney": 0.7}],
		"stable": {"d": 5.0, "roof": "shake"}, "barn": ["barn", {"w": 10.0, "d": 7.5, "roof": "shake"}],
		"houses": [
			["house", {"w": 9.0, "d": 7.5, "chimney": 0.6, "dormer": 1, "door": 0.0}], ["house", {"w": 7.5, "d": 7.5, "ridge": "z", "chimney": 0.4, "door": 0.0}],
			["house", {"w": 8.5, "d": 6.5, "floors": 1, "wall": "wood", "ridge": "x", "chimney": 0.7, "door": 0.0}], ["house", {"w": 8.0, "d": 6.8, "chimney": -0.6, "door": 1.0}]],
		"shops": ["house", {"w": 10.0, "d": 7.8, "chimney": -0.7, "dormer": 1, "door": 0.0, "awning": [3.0, 3.4, "shake"]}],
		"farms": [
			["house", {"w": 9.5, "d": 7.0, "floors": 1, "wall": "wood", "chimney": 0.7, "door": 0.0}], ["house", {"w": 8.0, "d": 9.5, "floors": 1, "wall": "wood", "ridge": "z", "chimney": 0.4, "door": 0.0}]],
	},
	"d": {
		"name": "斯卡德海姆", "wall_h": {"城鎮": 5.2, "城堡": 5.6}, "t": 2.7, "wall": {}, "street": "dirt", "fence": "wattle", "retain": "cliff",
		"gate": {"城鎮": {"gap": 5.6, "r": 2.3, "h": 5.4}, "城堡": {"gap": 5.6, "r": 2.3, "h": 5.8}}, "gate_half": {"城鎮": 7.4, "城堡": 7.4},
		"tower": {"城鎮": {"r": 2.1, "h": 7.4, "roof": "thatch"}, "城堡": {"r": 2.3, "h": 8.0}},
		"tower2": {"r": 2.0, "h": 7.4, "top": "open"},
		"hall": ["hall", {"w": 16.0, "d": 8.8, "upper": true}, 4.0], "keep": ["hall", {"w": 17.0, "d": 9.4, "upper": true, "h": 3.8}, 4.0],
		"barracks": ["house", {"w": 13.0, "d": 6.2, "wall": "daub", "smoke": true}],
		"stable": {"d": 4.6, "roof": "thatch"}, "barn": ["granary", {"w": 4.0, "d": 3.6}],
		"houses": [
			["house", {"w": 10.0, "d": 6.0, "smoke": true}], ["house", {"w": 9.5, "d": 5.6, "shed": 1.0}], ["house", {"w": 10.5, "d": 6.0, "wall": "daub"}], ["house", {"w": 9.5, "d": 5.8, "wall": "plank", "smoke": true}]],
		"shops": ["house", {"w": 11.0, "d": 6.2, "sign_x": -3.4, "awning": 3.0, "smoke": true}],
		"farms": [
			["house", {"w": 9.5, "d": 5.8, "wall": "plank", "shed": 1.0, "smoke": true}], ["house", {"w": 10.0, "d": 6.0, "wall": "daub"}], ["house", {"w": 9.5, "d": 5.8, "smoke": true}]],
	},
	"e": {
		# 城牆約是其他四國平均的 1.2 倍（城鎮 6.1、城堡 7.1），比每一國都高（Leo 2026-12-25）
		"name": "艾森哈特", "wall_h": {"城鎮": 7.4, "城堡": 8.5}, "t": 3.2, "wall": {}, "street": "pave", "fence": "pale", "retain": "terrace",
		"dirt_tint": Color(0.52, 0.50, 0.50), "grass_tint": Color(0.86, 0.90, 0.80),
		"gate_hp": 6400.0,          # 攻城時城門的耐久，其他國家 3200（Leo 2026-12-25 選 2 倍）
		"gate": {"城鎮": {"gap": 6.0, "r": 2.4, "h": 10.0}, "城堡": {"gap": 6.0, "r": 2.8, "h": 11.1}}, "gate_half": {"城鎮": 7.4, "城堡": 8.2},
		"bastion": {"城鎮": 4.2, "城堡": 5.2}, "tower": {"城鎮": {"r": 2.6, "h": 9.8}, "城堡": {"r": 2.8, "h": 11.1}},
		"tower2": {"r": 2.6, "h": 10.6},
		"hall": ["hall", {"w": 18.0, "d": 11.5, "h": 6.4}, 4.0], "keep": ["keep", {"w": 18.0, "d": 15.0, "h": 13.0}, 5.0],
		"barracks": ["house", {"w": 16.0, "d": 6.5, "wing": -1, "door": 2.2, "chimney": 0.7, "brick": false}],
		"stable": {"d": 4.6, "roof": "shake"}, "barn": ["house", {"w": 11.0, "d": 6.5, "wood": true, "door": 0.0}],
		"houses": [
			["house", {"w": 10.0, "d": 6.0, "chimney": 0.5}], ["house", {"w": 9.6, "d": 6.0, "wood": true, "chimney": -0.6, "brick": false}],
			["house", {"w": 9.5, "d": 6.0, "wing": -1, "door": 1.6, "chimney": -0.6}], ["house", {"w": 8.5, "d": 5.8, "chimney": 0.6, "brick": false}]],
		"shops": ["house", {"w": 11.0, "d": 6.4, "wood": true, "floors": 2, "h0": 3.0, "sign_x": -4.2, "awning": [1.6, 4.4, "shake"], "chimney": 0.6}],
		"farms": [
			["house", {"w": 9.6, "d": 6.0, "chimney": 0.6, "brick": false}], ["house", {"w": 9.0, "d": 5.6, "wood": true, "chimney": 0.5}], ["house", {"w": 11.0, "d": 6.0, "wing": 1, "door": -2.0, "chimney": 0.6}]],
	},
}


## 某國的欄位；城鎮、城堡不同的欄位依 kind 取（村莊借用城鎮的）
static func of(nation: String, key: String, kind := "") -> Variant:
	var v: Variant = S[nation].get(key)
	if v is Dictionary and (v as Dictionary).has("城鎮"):
		return v[kind if (v as Dictionary).has(kind) else "城鎮"]
	return v
