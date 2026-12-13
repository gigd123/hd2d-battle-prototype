extends RefCounted
## D 重步兵王國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名與兵種名都是佔位）。
## 文化參考日耳曼、凱爾特等北方戰士文化：重裝步兵、雙手斧與雙手劍、狂戰士、盾牆。騎兵 C、步兵 S、遠程 B+。
## 所有線都從部族戰士（民兵）開始。重裝步兵一路到第 4 階；不設重騎兵。
## 狂戰士第一版（Leo 2026-12-13）：只做雙手武器、輕甲、積極的 AI（aggressive），狂暴狀態之後再做。

const FACTION := {
	"id": "d",
	"name": "D 重步兵王國",
	"desc": "強大的重裝步兵是核心（步兵 S），雙手武器與狂戰士負責突破，遠程有一定水準（B+），騎兵弱（C）、機動差，怕被遠程消耗。",
	"own_tree": true,
	"add": [
		# --- 步兵線：部族戰士 → 劍盾戰士 → 重裝劍盾兵 → 精銳重裝步兵 ---
		{"id": "d_tribal", "name": "部族戰士", "line": "infantry", "tier": 1, "loadout": "sword_small", "armor": TroopTree.A_NONE,
			"upgrades": ["d_sword_warrior", "d_axeman", "d_greatsword", "d_berserker"]},
		{"id": "d_sword_warrior", "name": "劍盾戰士", "line": "infantry", "tier": 2, "loadout": "sword_shield", "armor": TroopTree.A_MEDIUM,
			"upgrades": ["d_heavy_sword"]},
		{"id": "d_heavy_sword", "name": "重裝劍盾兵", "line": "infantry", "tier": 3, "loadout": "axe1h_large", "armor": TroopTree.A_HEAVY,
			"upgrades": ["d_elite_heavy"]},
		{"id": "d_elite_heavy", "name": "精銳重裝步兵", "line": "infantry", "tier": 4, "loadout": "axe1h_large", "armor": TroopTree.A_PLATE, "upgrades": []},
		# --- 雙手武器（由部族戰士分支）---
		{"id": "d_axeman", "name": "雙手斧兵", "line": "infantry", "tier": 2, "loadout": "axe_2h", "armor": TroopTree.A_MEDIUM, "upgrades": []},
		{"id": "d_greatsword", "name": "雙手劍兵", "line": "infantry", "tier": 2, "loadout": "greatsword", "armor": TroopTree.A_MEDIUM, "upgrades": []},
		# --- 狂戰士（由部族戰士分支）---
		{"id": "d_berserker", "name": "狂戰士", "line": "infantry", "tier": 2, "loadout": "axe_2h", "armor": TroopTree.A_LIGHT,
			"tags": ["aggressive"], "upgrades": ["d_elite_berserker"]},
		{"id": "d_elite_berserker", "name": "精銳狂戰士", "line": "infantry", "tier": 3, "loadout": "axe_2h_fine", "armor": TroopTree.A_LIGHT_MED,
			"tags": ["aggressive"], "upgrades": []},
		# --- 遠程線：部族投射兵 → 投矛兵／弓箭手（→ 精銳弓箭手）---
		{"id": "d_skirmisher", "name": "部族投射兵", "line": "archer", "tier": 1, "loadout": "javelin", "armor": TroopTree.A_NONE,
			"upgrades": ["d_javelin", "d_archer"]},
		{"id": "d_javelin", "name": "投矛兵", "line": "archer", "tier": 2, "loadout": "javelin", "armor": TroopTree.A_LIGHT, "upgrades": []},
		{"id": "d_archer", "name": "弓箭手", "line": "archer", "tier": 2, "loadout": "bow", "armor": TroopTree.A_LIGHT, "upgrades": ["d_elite_archer"]},
		{"id": "d_elite_archer", "name": "精銳弓箭手", "line": "archer", "tier": 3, "loadout": "bow_strong", "armor": TroopTree.A_LIGHT_MED, "upgrades": []},
		# --- 騎兵線：部族騎手 → 部族輕騎兵（不設重騎兵）---
		{"id": "d_tribal_rider", "name": "部族騎手", "line": "cavalry", "tier": 1, "loadout": "cav_sword_small", "armor": TroopTree.A_NONE,
			"horse": "light_horse", "upgrades": ["d_light_cav"]},
		{"id": "d_light_cav", "name": "部族輕騎兵", "line": "cavalry", "tier": 2, "loadout": "cav_sword_small", "armor": TroopTree.A_LIGHT,
			"horse": "light_horse", "tags": ["skirmish"], "upgrades": []},
	],
	"army": [
		["d_sword_warrior", 12], ["d_heavy_sword", 16], ["d_elite_heavy", 6], ["d_axeman", 10], ["d_greatsword", 6],
		["d_berserker", 10], ["d_elite_berserker", 4],
		["d_javelin", 10], ["d_archer", 10], ["d_elite_archer", 4],
		["d_light_cav", 8],
	],
}
