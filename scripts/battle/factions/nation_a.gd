extends RefCounted
## A 騎士王國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名與兵種名都是佔位）。
## 文化參考標準中世紀法蘭西：封建、貴族騎士。騎兵 S、步兵 B、遠程 B。
## 評級不變成倍率（Leo 2026-12-13）：只靠裝備（盔甲、盾、馬、武器品質）＋階級熟練度體現。
## 樹的形狀：步兵、弓兵、騎兵三條線都從民兵開始；騎士線另外從「貴族侍從」開始（Leo 2026-12-13），一路到第 4 階皇家騎士。

const FACTION := {
	"id": "a",
	"name": "A 騎士王國",
	"desc": "重裝騎士是核心（騎兵 S）。步兵維持戰線、保護弓弩，弓弩一般水準（步兵 B、遠程 B）。平原很強，怕密集長槍、盾陣與地形。",
	"own_tree": true,
	"add": [
		# --- 步兵線（民兵起點）---
		{"id": "a_militia", "name": "民兵步兵", "line": "infantry", "tier": 1, "loadout": "spear_small", "armor": TroopTree.A_NONE,
			"upgrades": ["a_spearman", "a_swordsman"]},
		{"id": "a_spearman", "name": "長槍兵", "line": "infantry", "tier": 2, "loadout": "spear_small", "armor": TroopTree.A_LIGHT_MED, "upgrades": []},
		{"id": "a_swordsman", "name": "劍盾兵", "line": "infantry", "tier": 2, "loadout": "sword_large", "armor": TroopTree.A_MEDIUM,
			"upgrades": ["a_heavy_inf"]},
		{"id": "a_heavy_inf", "name": "重裝步兵", "line": "infantry", "tier": 3, "loadout": "sword_large", "armor": TroopTree.A_HEAVY, "upgrades": []},
		# --- 遠程線（民兵起點）---
		{"id": "a_militia_archer", "name": "民兵弓箭手", "line": "archer", "tier": 1, "loadout": "bow", "armor": TroopTree.A_NONE,
			"upgrades": ["a_archer", "a_crossbow"]},
		{"id": "a_archer", "name": "弓箭手", "line": "archer", "tier": 2, "loadout": "bow", "armor": TroopTree.A_LIGHT, "upgrades": []},
		{"id": "a_crossbow", "name": "弩兵", "line": "archer", "tier": 2, "loadout": "crossbow", "armor": TroopTree.A_LIGHT_MED,
			"tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線（民兵起點）：民兵騎手 → 輕騎兵 ---
		{"id": "a_militia_rider", "name": "民兵騎手", "line": "cavalry", "tier": 1, "loadout": "cav_sword_small", "armor": TroopTree.A_NONE,
			"horse": "light_horse", "upgrades": ["a_light_cav"]},
		{"id": "a_light_cav", "name": "輕騎兵", "line": "cavalry", "tier": 2, "loadout": "cav_sword_small", "armor": TroopTree.A_LIGHT,
			"horse": "light_horse", "tags": ["skirmish"], "upgrades": []},
		# --- 騎士線（貴族起點）：貴族侍從 → 騎士 → 重裝騎士 → 皇家騎士 ---
		{"id": "a_squire", "name": "貴族侍從", "line": "cavalry", "tier": 1, "loadout": "lance", "armor": TroopTree.A_LIGHT_MED,
			"origin": "貴族（騎士線不從民兵開始）", "upgrades": ["a_knight"]},
		{"id": "a_knight", "name": "騎士", "line": "cavalry", "tier": 2, "loadout": "lance_large", "armor": TroopTree.A_HEAVY,
			"tags": ["avoid_spears"], "upgrades": ["a_heavy_knight"]},
		{"id": "a_heavy_knight", "name": "重裝騎士", "line": "cavalry", "tier": 3, "loadout": "lance_heavy", "armor": TroopTree.A_PLATE,
			"horse": "heavy_horse", "tags": ["avoid_spears"], "upgrades": ["a_royal_knight"]},
		{"id": "a_royal_knight", "name": "皇家騎士", "line": "cavalry", "tier": 4, "loadout": "lance_fine", "armor": TroopTree.A_ROYAL,
			"horse": "royal_horse", "tags": ["avoid_spears"], "upgrades": []},
	],
	# 預設混合軍團（測試選單「套用」時依比例分人數；玩家之後可以自己改各列人數）
	"army": [
		["a_spearman", 16], ["a_swordsman", 14], ["a_heavy_inf", 8],
		["a_archer", 12], ["a_crossbow", 10],
		["a_light_cav", 6], ["a_knight", 16], ["a_heavy_knight", 12], ["a_royal_knight", 6],
	],
}
