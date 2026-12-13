extends RefCounted
## B 東方帝國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名與兵種名都是佔位）。
## 文化參考多種亞洲文明融合的虛構帝國：官僚體系、邊境軍鎮、長城防線。騎兵 B+、步兵 A、遠程 A。
## 成熟均衡的軍事體系：步兵種類完整（長槍、劍盾、重裝、長柄），弓與弩都發達，騎兵負責支援。
## 所有線都從徵召兵（民兵）開始。

const FACTION := {
	"id": "b",
	"name": "B 東方帝國",
	"desc": "均衡的混合軍團：步兵種類完整、弓弩都強（步兵 A、遠程 A），騎兵負責偵察、側翼與支援（騎兵 B+）。",
	"own_tree": true,
	"add": [
		# --- 步兵線：徵召步兵 → 長槍兵／劍盾兵（→ 重裝步兵）／長柄刀兵（→ 長戟兵）---
		{"id": "b_levy", "name": "徵召步兵", "line": "infantry", "tier": 1, "loadout": "spear_small", "armor": TroopTree.A_NONE,
			"upgrades": ["b_spearman", "b_swordsman", "b_glaive"]},
		{"id": "b_spearman", "name": "長槍兵", "line": "infantry", "tier": 2, "loadout": "spear_large", "armor": TroopTree.A_MEDIUM, "upgrades": []},
		{"id": "b_swordsman", "name": "劍盾兵", "line": "infantry", "tier": 2, "loadout": "sword_large", "armor": TroopTree.A_MEDIUM,
			"upgrades": ["b_heavy_inf"]},
		{"id": "b_heavy_inf", "name": "重裝步兵", "line": "infantry", "tier": 3, "loadout": "sword_large", "armor": TroopTree.A_HEAVY, "upgrades": []},
		{"id": "b_glaive", "name": "長柄刀兵", "line": "infantry", "tier": 2, "loadout": "glaive", "armor": TroopTree.A_MEDIUM,
			"upgrades": ["b_halberd"]},
		{"id": "b_halberd", "name": "長戟兵", "line": "infantry", "tier": 3, "loadout": "halberd", "armor": TroopTree.A_MED_HEAVY, "upgrades": []},
		# --- 遠程線：徵召弓手 → 強弓手／弩兵（→ 重弩兵）---
		{"id": "b_levy_archer", "name": "徵召弓手", "line": "archer", "tier": 1, "loadout": "bow", "armor": TroopTree.A_NONE,
			"upgrades": ["b_strongbow", "b_crossbow"]},
		{"id": "b_strongbow", "name": "強弓手", "line": "archer", "tier": 2, "loadout": "bow_strong", "armor": TroopTree.A_LIGHT, "upgrades": []},
		{"id": "b_crossbow", "name": "弩兵", "line": "archer", "tier": 2, "loadout": "crossbow", "armor": TroopTree.A_LIGHT_MED,
			"tags": ["anti_armor"], "upgrades": ["b_heavy_xbow"]},
		{"id": "b_heavy_xbow", "name": "重弩兵", "line": "archer", "tier": 3, "loadout": "heavy_crossbow", "armor": TroopTree.A_MEDIUM,
			"tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線：徵召騎手 → 輕裝騎兵／裝甲騎兵 ---
		{"id": "b_levy_rider", "name": "徵召騎手", "line": "cavalry", "tier": 1, "loadout": "cav_sword_small", "armor": TroopTree.A_NONE,
			"horse": "light_horse", "upgrades": ["b_light_cav", "b_armored_cav"]},
		{"id": "b_light_cav", "name": "輕裝騎兵", "line": "cavalry", "tier": 2, "loadout": "cav_sword_small", "armor": TroopTree.A_LIGHT,
			"horse": "light_horse", "tags": ["skirmish"], "upgrades": []},
		{"id": "b_armored_cav", "name": "裝甲騎兵", "line": "cavalry", "tier": 2, "loadout": "lance", "armor": TroopTree.A_HEAVY,
			"tags": ["avoid_spears"], "upgrades": []},
	],
	"army": [
		["b_spearman", 16], ["b_swordsman", 12], ["b_heavy_inf", 6], ["b_glaive", 8], ["b_halberd", 6],
		["b_strongbow", 14], ["b_crossbow", 10], ["b_heavy_xbow", 8],
		["b_light_cav", 8], ["b_armored_cav", 12],
	],
}
