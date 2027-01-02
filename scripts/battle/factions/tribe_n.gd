extends RefCounted
## 蒼原遊牧（蠻族文化群，兵種線草案 V0.3，2026-12-23）。2026-12-24 做過平衡量測。
## 純騎兵部落：只有騎射與槍騎，沒有步兵、弓兵。防具簡單，靠馬快與弓。
## 騎射線的技能與熟練度不照階級預設，是 Leo 2026-12-24 定的（skills、prof_level；沒寫的項目照階級）。
## 攻城時全員下馬，拿近戰武器推攻城槌、爬梯（BattleManager._spawn_siege_armies；攻方沒有步兵就這樣做）。

const FACTION := {
	"id": "n",
	"name": "蒼原遊牧",
	"desc": "純騎兵的草原部落：騎射手繞圈放箭、槍騎兵趁亂衝鋒。防具比五國輕，沒有步兵與弓兵。",
	"own_tree": true,
	"flag": {"base": Color(0.42, 0.34, 0.20), "ink": Color(0.90, 0.84, 0.66), "shape": "swallow", "crests": [12, 13]},
	"lines": ["cavalry"],      # 只有騎兵線
	"add": [
		# --- 騎射線 ---
		{"id": "n_herder", "name": "牧民騎手", "look": "n_herder", "line": "cavalry", "tier": 1, "kit": {"weapon": "horse_bow", "sidearm": "cav_sword"}, "armor": {"head": "felt_cap", "body": "felt_robe", "hands": "none", "legs": "fur_boots"},
			"prof_level": 20, "skills": {"riding": 4, "archery": 2, "horse_archery": 2},
			"horse": "light_horse_n_herder", "tags": ["skirmish"], "upgrades": ["n_horse_archer", "n_lancer"]},
		{"id": "n_horse_archer", "name": "草原騎射手", "look": "n_horse_archer", "line": "cavalry", "tier": 2, "kit": {"weapon": "horse_bow", "sidearm": "cav_sword"}, "armor": TroopTree.A_LIGHT,
			"prof_level": 60, "skills": {"riding": 4, "archery": 4, "horse_archery": 4},
			"horse": "light_horse_n", "tags": ["skirmish"], "upgrades": ["n_swift", "n_heavy_archer"]},
		{"id": "n_swift", "name": "疾風騎射手", "look": "n_swift", "line": "cavalry", "tier": 3, "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_sword", "bags_add": 1}, "armor": TroopTree.A_LIGHT_MED,
			"prof_level": 75, "skills": {"riding": 5, "archery": 5, "horse_archery": 5},
			"horse": "light_horse_n_swift", "tags": ["skirmish"], "upgrades": ["n_hawkeye"]},
		{"id": "n_heavy_archer", "name": "重裝騎射手", "look": "n_heavy_archer", "line": "cavalry", "tier": 3, "kit": {"weapon": "horse_bow", "sidearm": "cav_mace", "bags_add": 1}, "armor": TroopTree.A_MEDIUM,
			"prof_level": 75, "skills": {"riding": 5, "archery": 5, "horse_archery": 5},
			"horse": "barded_horse_n", "upgrades": ["n_darkmane"]},
		# 特色兵
		{"id": "n_darkmane", "name": "玄鬃甲射", "look": "n_darkmane", "line": "cavalry", "tier": 4, "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_mace", "bags_add": 1}, "armor": TroopTree.A_MED_HEAVY,
			"prof_level": 100, "skills": {"riding": 7, "power": 7},
			"horse": "barded_horse_n_dark", "origin": "重裝騎射手升級（特色兵）", "upgrades": []},
		{"id": "n_hawkeye", "name": "鷹眼騎射", "look": "n_hawkeye", "line": "cavalry", "tier": 5, "kit": {"weapon": "horse_bow_long", "sidearm": "cav_sword", "bags_add": 1}, "armor": TroopTree.A_ARCHER3,
			"prof_level": 120, "skills": {"riding": 7, "power": 5, "archery": 9, "horse_archery": 9},
			"horse": "light_horse_n_hawk", "tags": ["skirmish"], "special": true, "origin": "疾風騎射手升級（特色兵）", "upgrades": []},
		# --- 槍騎線（從牧民騎手分出）---
		{"id": "n_lancer", "name": "草原槍騎兵", "look": "n_lancer", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_LIGHT_MED,
			"horse": "light_horse_n_lancer", "upgrades": ["n_heavy_lancer"]},
		{"id": "n_heavy_lancer", "name": "草原重槍騎兵", "look": "n_heavy_lancer", "line": "cavalry", "tier": 3, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield"}, "armor": TroopTree.A_MEDIUM,
			"horse": "barded_horse_n_lance", "tags": ["avoid_spears"], "upgrades": []},
	],
	"army": [
		["n_herder", 12], ["n_horse_archer", 30], ["n_swift", 18], ["n_heavy_archer", 8],
		["n_lancer", 16], ["n_heavy_lancer", 10], ["n_darkmane", 4], ["n_hawkeye", 2],
	],
}
