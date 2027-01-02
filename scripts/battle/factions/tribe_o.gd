extends RefCounted
## 赤日綠洲（蠻族文化群，兵種線草案 V0.3，2026-12-23）。數值是草案起始值，還沒做平衡量測。
## 步兵 B+、遠程 A、騎兵 A。用五國沒有的方盾與長柄刀區隔；戰象（第 5 階）的玩法在 battle_elephants.gd，不進預設軍團。

const FACTION := {
	"id": "o",
	"name": "赤日綠洲",
	"desc": "綠洲城邦的混合軍團：方盾陣掩護弓弩，鱗甲騎兵從側翼突擊。",
	"own_tree": true,
	"flag": {"base": Color(0.50, 0.17, 0.09), "ink": Color(0.94, 0.78, 0.42), "shape": "triangle", "crests": [3, 4]},
	"add": [
		# --- 步兵線 ---
		{"id": "o_militia", "name": "綠洲民兵", "look": "o_militia", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": {"head": "turban", "body": "sand_robe", "hands": "none", "legs": "leather_shoes"},
			"upgrades": ["o_spearman", "o_scimitar"]},
		{"id": "o_spearman", "name": "盾矛兵", "look": "o_spearman", "line": "infantry", "tier": 2, "kit": {"weapon": "spear", "shield": "large_shield"}, "armor": TroopTree.A_LIGHT_MED,
			"upgrades": ["o_pavise"]},
		{"id": "o_pavise", "name": "方盾矛兵", "look": "o_pavise", "line": "infantry", "tier": 3, "kit": {"weapon": "spear", "shield": "pavise"}, "armor": TroopTree.A_MEDIUM,
			"upgrades": []},
		{"id": "o_scimitar", "name": "彎刀兵", "look": "o_scimitar", "line": "infantry", "tier": 2, "kit": {"weapon": "dao", "shield": "inf_shield"}, "armor": TroopTree.A_LIGHT_MED,
			"upgrades": ["o_glaive"]},
		{"id": "o_glaive", "name": "綠洲長刀衛", "look": "o_glaive", "line": "infantry", "tier": 3, "kit": {"weapon": "glaive"}, "armor": TroopTree.A_MEDIUM,
			"upgrades": []},
		# --- 遠程線 ---
		{"id": "o_archer", "name": "綠洲弓手", "look": "o_archer", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "sidearm": "dagger"}, "armor": {"head": "sand_cloth", "body": "sand_tunic", "hands": "none", "legs": "leather_shoes"},
			"upgrades": ["o_dune_archer", "o_xbow"]},
		{"id": "o_dune_archer", "name": "沙丘弓手", "look": "o_dune_archer", "line": "archer", "tier": 2, "kit": {"weapon": "bow_strong", "sidearm": "sword"}, "armor": TroopTree.A_LIGHT,
			"upgrades": []},
		{"id": "o_xbow", "name": "綠洲弩兵", "look": "o_xbow", "line": "archer", "tier": 2, "kit": {"weapon": "crossbow", "shield": "small_shield", "sidearm": "sword"}, "armor": TroopTree.A_LIGHT_MED,
			"tags": ["anti_armor"], "upgrades": ["o_pavise_xbow"]},
		{"id": "o_pavise_xbow", "name": "方盾弩兵", "look": "o_pavise_xbow", "line": "archer", "tier": 3, "kit": {"weapon": "crossbow", "shield": "pavise", "sidearm": "sword"}, "armor": TroopTree.A_MEDIUM,
			"tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線 ---
		{"id": "o_rider", "name": "綠洲騎手", "look": "o_rider", "line": "cavalry", "tier": 1, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": {"head": "sand_cloth", "body": "sand_rider", "hands": "none", "legs": "leather_shoes"},
			"horse": "light_horse_o_rider", "upgrades": ["o_scimitar_cav"]},
		{"id": "o_scimitar_cav", "name": "彎刀騎兵", "look": "o_scimitar_cav", "line": "cavalry", "tier": 2, "kit": {"weapon": "cav_sword", "shield": "cav_shield"}, "armor": TroopTree.A_LIGHT_MED,
			"horse": "light_horse_o", "upgrades": ["o_scale_cav"]},
		{"id": "o_scale_cav", "name": "鱗甲騎兵", "look": "o_scale_cav", "line": "cavalry", "tier": 3, "kit": {"lance": "lance", "weapon": "cav_mace", "shield": "cav_shield"}, "armor": TroopTree.A_MED_HEAVY,
			"horse": "barded_horse_o", "tags": ["avoid_spears"], "upgrades": ["o_iron_cav"]},
		{"id": "o_iron_cav", "name": "新月鐵騎", "look": "o_iron_cav", "line": "cavalry", "tier": 4, "kit": {"lance": "lance_heavy", "weapon": "cav_mace", "shield": "cav_fine"}, "armor": TroopTree.A_C_ELITE,
			"horse": "royal_horse_o", "tags": ["avoid_spears"], "origin": "鱗甲騎兵升級（特色兵）", "upgrades": []},
		# 戰象：銅日部才有，不能升級取得。盔甲是象背弓手的，象的血量與減傷在 TroopDefs.HORSES
		{"id": "o_elephant", "name": "戰象", "look": "o_elephant", "line": "cavalry", "tier": 5, "kit": {"weapon": "horse_bow", "sidearm": "cav_sword", "bags_add": 1}, "armor": TroopTree.A_MEDIUM,
			"horse": "war_elephant", "tags": ["avoid_spears"], "rare": true, "origin": "銅日部的戰象（不能升級取得）", "upgrades": []},
	],
	"army": [
		["o_spearman", 14], ["o_pavise", 10], ["o_scimitar", 12], ["o_glaive", 8], ["o_dune_archer", 14],
		["o_xbow", 10], ["o_pavise_xbow", 8], ["o_scimitar_cav", 12], ["o_scale_cav", 8], ["o_iron_cav", 4],
	],
}
