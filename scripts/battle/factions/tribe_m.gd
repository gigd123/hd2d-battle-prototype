extends RefCounted
## 裂海山嶺（蠻族文化群，兵種線草案 V0.3，2026-12-23）。2026-12-24 做過平衡量測，野戰偏弱、守城強是刻意的。
## 遠程 A、步兵 B+、騎兵 D。輕弩裝填快；輕步兵跑得快。蛇影刺客不繞後、不潛行，靠暗殺短刃的穿隙爆擊打重甲步兵。

const FACTION := {
	"id": "m",
	"name": "裂海山嶺",
	"desc": "山海之間的輕裝部落：輕弩連射，敏捷的步兵守隘口、突擊側翼；騎兵很弱。",
	"own_tree": true,
	"flag": {"base": Color(0.20, 0.27, 0.29), "ink": Color(0.84, 0.86, 0.80), "shape": "long", "crests": [6, 16]},
	"add": [
		# --- 步兵線 ---
		{"id": "m_militia", "name": "山民", "look": "m_militia", "line": "infantry", "tier": 1, "kit": {"weapon": "sword", "shield": "small_shield"}, "armor": {"head": "knit_cap", "body": "hill_tunic", "hands": "none", "legs": "leather_shoes"},
			"upgrades": ["m_light_inf", "m_spearman"]},
		{"id": "m_light_inf", "name": "山地輕步兵", "look": "m_light_inf", "line": "infantry", "tier": 2, "kit": {"weapon": "axe_hs", "shield": "small_shield"}, "armor": TroopTree.A_LIGHT_MED,
			"skills": {"run": 5}, "upgrades": ["m_assault"]},
		{"id": "m_assault", "name": "山嶺突擊兵", "look": "m_assault", "line": "infantry", "tier": 3, "kit": {"weapon": "sword", "shield": "small_shield", "throw": "javelin_fine"}, "armor": TroopTree.A_LIGHT_MED,
			"skills": {"run": 7}, "upgrades": ["m_serpent"]},
		{"id": "m_spearman", "name": "山地槍兵", "look": "m_spearman", "line": "infantry", "tier": 2, "kit": {"weapon": "spear", "shield": "inf_shield"}, "armor": TroopTree.A_LIGHT_MED,
			"upgrades": ["m_pass_guard"]},
		{"id": "m_pass_guard", "name": "隘口守衛", "look": "m_pass_guard", "line": "infantry", "tier": 3, "kit": {"weapon": "spear", "shield": "large_shield"}, "armor": TroopTree.A_MEDIUM,
			"upgrades": []},
		{"id": "m_serpent", "name": "蛇影刺客", "look": "m_serpent", "line": "infantry", "tier": 4, "kit": {"weapon": "piercing_blade"}, "armor": TroopTree.A_ARCHER3,
			"prof_level": 150, "skills": {"run": 10}, "origin": "山嶺突擊兵升級（特色兵）", "upgrades": []},
		# --- 弩兵線 ---
		{"id": "m_xbow", "name": "山地弩手", "look": "m_xbow", "line": "archer", "tier": 1, "kit": {"weapon": "crossbow", "sidearm": "dagger"}, "armor": {"head": "flap_cap", "body": "hill_hunter", "hands": "none", "legs": "leather_shoes"},
			"upgrades": ["m_light_xbow"]},
		{"id": "m_light_xbow", "name": "山嶺弩兵", "look": "m_light_xbow", "line": "archer", "tier": 2, "kit": {"weapon": "light_crossbow", "shield": "small_shield", "sidearm": "short_sword"}, "armor": TroopTree.A_LIGHT,
			"upgrades": ["m_patrol_xbow"]},
		{"id": "m_patrol_xbow", "name": "巡山弩手", "look": "m_patrol_xbow", "line": "archer", "tier": 3, "kit": {"weapon": "light_crossbow", "shield": "small_shield", "sidearm": "short_sword"}, "armor": TroopTree.A_LIGHT_MED,
			"upgrades": ["m_falcon"]},
		{"id": "m_falcon", "name": "灰隼弩手", "look": "m_falcon", "line": "archer", "tier": 5, "kit": {"weapon": "light_crossbow_fine", "shield": "small_shield", "sidearm": "short_sword"}, "armor": TroopTree.A_ARCHER3,
			"special": true, "origin": "巡山弩手升級（特色兵）", "upgrades": []},
		# --- 騎兵線 ---
		{"id": "m_scout", "name": "山地斥候", "look": "m_scout", "line": "cavalry", "tier": 1, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": {"head": "felt_hat", "body": "hill_scout", "hands": "none", "legs": "leather_shoes"},
			"horse": "light_horse_m_scout", "upgrades": ["m_trade_cav"]},
		{"id": "m_trade_cav", "name": "商路騎兵", "look": "m_trade_cav", "line": "cavalry", "tier": 2, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_LIGHT_MED,
			"horse": "light_horse_m", "tags": ["skirmish"], "upgrades": []},
	],
	# 2026-12-24 Leo：往弩手與刺客加強，整體可以偏弱
	"army": [
		["m_light_inf", 12], ["m_assault", 12], ["m_spearman", 12], ["m_pass_guard", 12], ["m_light_xbow", 18],
		["m_patrol_xbow", 16], ["m_trade_cav", 4], ["m_serpent", 10], ["m_falcon", 4],
	],
}
