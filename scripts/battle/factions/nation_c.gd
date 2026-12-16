extends RefCounted
## C 雪國（兵種樹提案 V0.1，2026-12-16；國名與兵種名都是佔位）。
## 北方雪地、森林、山地。步兵 A、遠程 A～S、騎兵 B。核心是「善用雪地」，不是每個兵種都比別國強。
## 評級不變成倍率（Leo 2026-12-13）：只靠裝備＋階級熟練度與技能點數。
##
## 特色：
##   弓兵線     弓的熟練度與弓術點數比同階高（prof、skills 覆寫，像 D 國狂戰士），裝備是優質弓 → 強弓 → 頂級強弓
##   雪地遊俠   民兵弓箭手升一次就到（第 2 階），能力介於二、三階之間；雪地不受減速、移動 +15%、放箭快 25%
##   雪熊戰士   民兵步兵升一次就到（第 2 階），斧與重武器突擊；雪地不受減速、移動 +15%、出手快 15%；體魄照第 2 階（不加血）
##   雪地加成寫在兵種的 snow 欄位（TroopTree 檔頭），只有雪地戰場生效；其他地形保有原本的能力、沒有懲罰
##   全部 C 兵種在雪地都不受雪地減速（SNOW_NATIVE），只有遊俠、雪熊另有移動、出手、放箭加成
##   步兵：防禦與陣型好，但不超過 D 國精銳重裝（69%）；精銳衛士 64%
##   騎兵：B 級，一般馬匹騎兵；騎兵線從貴族開始（Leo 2026-12-16：之後的馴鹿偵查兵從這條線的第 1 階升上來）
## 還沒做（Leo 2026-12-16：先做其他兵種，騎射另外再做）：馴鹿偵查兵、雪鹿游騎兵（需要騎射與鹿的坐騎）

## 第 2 階雪國步兵：長矛或單手劍，每人隨機（同一隊混編）
const INF_T2 := [
	{"weapon": "spear", "shield": "inf_shield", "w": 1},
	{"weapon": "sword", "shield": "inf_shield", "w": 1},
]
## 第 3 階雪國重步兵：單手斧或長矛＋大盾
const INF_T3 := [
	{"weapon": "axe_hl", "shield": "large_shield", "w": 1},
	{"weapon": "spear", "shield": "large_shield", "w": 1},
]
## 雪熊戰士：雙手斧為主，也有雙手錘、單手斧＋小盾
const BEAR := [
	{"weapon": "axe_ts", "w": 3},
	{"weapon": "mace_ts", "w": 1},
	{"weapon": "axe_hl", "shield": "small_shield", "w": 2},
]

## 雪國一般士兵（含騎兵的馬）習慣雪地：只抵消雪地減速，沒有額外加成（特殊兵種另有加成）。
## Leo 2026-12-16 要雪地對 A 小輸或持平，這是量測後選的做法（只加大遊俠、雪熊的加成會讓特殊兵太強）
const SNOW_NATIVE := {"move": 1.0}

const FACTION := {
	"id": "c",
	"name": "C 雪國",
	"desc": "環境適應型軍隊：高水準弓箭手（遠程 A～S）、防禦穩的步兵（步兵 A），騎兵普通（騎兵 B）。雪地遊俠、雪熊戰士在雪地更快、出手更快。",
	"own_tree": true,
	"add": [
		# --- 步兵線（民兵起點）---
		{"id": "c_militia", "name": "民兵步兵", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": TroopTree.A_LIGHT,
			"snow": SNOW_NATIVE, "upgrades": ["c_infantry", "c_bear"]},
		{"id": "c_infantry", "name": "雪國步兵", "line": "infantry", "tier": 2, "mix": INF_T2, "armor": TroopTree.A_MEDIUM,
			"snow": SNOW_NATIVE, "upgrades": ["c_heavy_inf"]},
		{"id": "c_heavy_inf", "name": "雪國重步兵", "line": "infantry", "tier": 3, "mix": INF_T3, "armor": TroopTree.A_HEAVY,
			"snow": SNOW_NATIVE, "upgrades": ["c_elite_guard"]},
		{"id": "c_elite_guard", "name": "雪國精銳衛士", "line": "infantry", "tier": 4, "kit": {"weapon": "sword_fine", "shield": "large_shield"}, "armor": TroopTree.A_C_ELITE,
			"snow": SNOW_NATIVE, "upgrades": []},
		# 特殊：雪熊戰士（一次升級；二、三階之間；雪地約等於三階）
		{"id": "c_bear", "name": "雪熊戰士", "line": "infantry", "tier": 2, "mix": BEAR, "armor": TroopTree.A_MEDIUM,
			"prof_level": 45, "skills": {"power": 3},
			"snow": {"move": 1.15, "atk": 0.85}, "tags": ["aggressive"], "origin": "民兵步兵升一次（特殊兵種，沒有更高階）", "upgrades": []},
		# --- 弓兵線（民兵起點）：近身拿短刀（民兵）／短柄斧 ---
		{"id": "c_militia_archer", "name": "民兵弓箭手", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "sidearm": "dagger"}, "armor": TroopTree.A_LIGHT,
			"snow": SNOW_NATIVE, "upgrades": ["c_archer", "c_ranger"]},
		{"id": "c_archer", "name": "雪國弓箭手", "line": "archer", "tier": 2, "kit": {"weapon": "bow_fine", "sidearm": "axe_hs"}, "armor": TroopTree.A_LIGHT,
			"prof": {"bow": 50}, "skills": {"archery": 3}, "snow": SNOW_NATIVE, "upgrades": ["c_strongbow"]},
		{"id": "c_strongbow", "name": "強弓射手", "line": "archer", "tier": 3, "kit": {"weapon": "bow_strong", "sidearm": "axe_hs"}, "armor": TroopTree.A_LIGHT_MED,
			"prof": {"bow": 80}, "skills": {"archery": 6}, "snow": SNOW_NATIVE, "upgrades": ["c_royal_bow"]},
		{"id": "c_royal_bow", "name": "皇家雪弓手", "line": "archer", "tier": 4, "kit": {"weapon": "bow_strong_fine", "sidearm": "axe_hs"}, "armor": TroopTree.A_ARCHER3,
			"prof": {"bow": 100}, "skills": {"archery": 8}, "snow": SNOW_NATIVE, "upgrades": []},
		# 特殊：雪地遊俠（一次升級；比二階弓強；雪地約等於三階）
		{"id": "c_ranger", "name": "雪地遊俠", "line": "archer", "tier": 2, "kit": {"weapon": "bow_strong", "sidearm": "axe_hs"}, "armor": TroopTree.A_LIGHT,
			"prof": {"bow": 65}, "skills": {"archery": 5, "run": 4},
			"snow": {"move": 1.15, "shot": 0.75}, "origin": "民兵弓箭手升一次（特殊兵種，沒有更高階）", "upgrades": []},
		# --- 騎兵線（貴族起點）：一般馬匹騎兵，B 級 ---
		{"id": "c_light_cav", "name": "輕騎兵", "line": "cavalry", "tier": 1, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_LIGHT,
			"horse": "light_horse", "origin": "貴族", "snow": SNOW_NATIVE, "upgrades": ["c_cav"]},
		{"id": "c_cav", "name": "雪國騎兵", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield"}, "armor": TroopTree.A_MEDIUM,
			"snow": SNOW_NATIVE, "upgrades": ["c_knight"]},
		{"id": "c_knight", "name": "雪國騎士", "line": "cavalry", "tier": 3, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_large"}, "armor": TroopTree.A_HEAVY,
			"horse": "barded_horse", "tags": ["avoid_spears"], "snow": SNOW_NATIVE, "upgrades": ["c_noble_knight"]},
		{"id": "c_noble_knight", "name": "雪國貴族騎士", "line": "cavalry", "tier": 4, "kit": {"lance": "lance_heavy", "weapon": "cav_sword", "shield": "cav_fine"}, "armor": TroopTree.A_C_ELITE,
			"horse": "heavy_horse", "tags": ["avoid_spears"], "snow": SNOW_NATIVE, "upgrades": []},
	],
	# 預設混合軍團：弓兵多、步兵穩、騎兵少（還沒有馴鹿騎射）。
	# Leo 2026-12-16「雪地希望對 A 小輸或持平」：雪地遊俠、雪熊戰士各 10 → 16（雪國特色部隊佔 32%），
	# 一般步兵、弓兵各少一些。100v100 雪地對 A：原本 0/6（C 死 88、A 死 52）→ 加上全軍不受雪地減速後 4/8（C 死 86、A 死 74）
	"army": [
		["c_infantry", 10], ["c_heavy_inf", 8], ["c_elite_guard", 4], ["c_bear", 16],
		["c_archer", 8], ["c_strongbow", 8], ["c_royal_bow", 4], ["c_ranger", 16],
		["c_cav", 8], ["c_knight", 6], ["c_noble_knight", 2],
	],
}
