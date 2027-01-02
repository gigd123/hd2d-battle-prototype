extends RefCounted
## 黑林鐵騎（蠻族文化群，兵種線草案 V0.3，2026-12-23）。數值是草案起始值，還沒做平衡量測。
## 步兵 A、騎兵 A+、遠程 C+。用五國沒有的雙手長槍與步兵單手錘區隔。

const FACTION := {
	"id": "f",
	"name": "黑林鐵騎",
	"desc": "森林裡的重甲部落：雙手長槍與錘盾頂住正面，重騎兵決勝；弓兵很少。",
	"own_tree": true,
	"flag": {"base": Color(0.17, 0.20, 0.15), "ink": Color(0.78, 0.74, 0.62), "shape": "banner", "crests": [14, 15]},
	"add": [
		# --- 步兵線 ---
		{"id": "f_militia", "name": "林地民兵", "look": "f_militia", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": {"head": "forest_hood", "body": "forest_coat", "hands": "none", "legs": "fur_boots"},
			"upgrades": ["f_spearman", "f_mace"]},
		{"id": "f_spearman", "name": "黑林長槍兵", "look": "f_spearman", "line": "infantry", "tier": 2, "kit": {"weapon": "spear", "shield": "large_shield"}, "armor": TroopTree.A_MEDIUM,
			"upgrades": ["f_pikeman"]},
		{"id": "f_pikeman", "name": "黑林長槍重步兵", "look": "f_pikeman", "line": "infantry", "tier": 3, "kit": {"weapon": "pike"}, "armor": TroopTree.A_MED_HEAVY,
			"upgrades": ["f_frost_guard"]},
		{"id": "f_mace", "name": "錘盾兵", "look": "f_mace", "line": "infantry", "tier": 2, "kit": {"weapon": "mace_hl", "shield": "large_shield"}, "armor": TroopTree.A_MEDIUM,
			"upgrades": ["f_heavy_mace"]},
		{"id": "f_heavy_mace", "name": "重裝錘盾兵", "look": "f_heavy_mace", "line": "infantry", "tier": 3, "kit": {"weapon": "mace_hl", "shield": "large_shield"}, "armor": TroopTree.A_HEAVY,
			"upgrades": []},
		{"id": "f_frost_guard", "name": "霜刃槍衛", "look": "f_frost_guard", "line": "infantry", "tier": 4, "kit": {"weapon": "pike"}, "armor": TroopTree.A_C_ELITE,
			"origin": "黑林長槍重步兵升級（特色兵）", "upgrades": []},
		# --- 弓兵線 ---
		{"id": "f_hunter", "name": "獵弓手", "look": "f_hunter", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "sidearm": "dagger"}, "armor": {"head": "hide_cap", "body": "hunter_vest", "hands": "none", "legs": "fur_boots"},
			"upgrades": ["f_archer"]},
		{"id": "f_archer", "name": "林地弓手", "look": "f_archer", "line": "archer", "tier": 2, "kit": {"weapon": "bow", "sidearm": "axe_hs"}, "armor": TroopTree.A_LIGHT,
			"upgrades": []},
		# --- 騎兵線 ---
		{"id": "f_rider", "name": "林地騎手", "look": "f_rider", "line": "cavalry", "tier": 1, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": {"head": "hide_cap", "body": "forest_rider", "hands": "none", "legs": "fur_boots"},
			"horse": "light_horse_f", "upgrades": ["f_armored_cav"]},
		{"id": "f_armored_cav", "name": "披甲騎兵", "look": "f_armored_cav", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_axe", "shield": "cav_shield"}, "armor": TroopTree.A_MEDIUM,
			"horse": "warhorse_f", "tags": ["avoid_spears"], "upgrades": ["f_heavy_cav"]},
		{"id": "f_heavy_cav", "name": "黑林甲騎", "look": "f_heavy_cav", "line": "cavalry", "tier": 3, "kit": {"lance": "lance_heavy", "weapon": "cav_axe", "shield": "cav_large"}, "armor": TroopTree.A_HEAVY,
			"horse": "heavy_horse_f", "tags": ["avoid_spears"], "upgrades": ["f_iron_horn"]},
		{"id": "f_iron_horn", "name": "鐵角重騎", "look": "f_iron_horn", "line": "cavalry", "tier": 5, "kit": {"lance": "lance_fine", "weapon": "cav_mace", "shield": "cav_fine"}, "armor": TroopTree.A_C_ELITE,
			"horse": "royal_horse_f", "tags": ["avoid_spears"], "special": true, "origin": "黑林甲騎升級（特色兵）", "upgrades": []},
	],
	"army": [
		["f_spearman", 16], ["f_pikeman", 10], ["f_mace", 14], ["f_heavy_mace", 10], ["f_archer", 10],
		["f_armored_cav", 20], ["f_heavy_cav", 14], ["f_frost_guard", 4], ["f_iron_horn", 2],
	],
}
