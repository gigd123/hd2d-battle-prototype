extends RefCounted
## 國家檔範例（示範用，不是正式國家；國家數量與文化背景還沒定）。
##
## 一個國家 = 一個這樣的檔案，加進 TroopTree.FACTION_FILES 就會出現在選單裡。
## 只寫「跟通用樹不一樣的地方」，其他照通用樹（scripts/battle/troop_tree.gd 的 TREE）：
##   tier_rules  改某一階的能力（只蓋寫到的欄位），例如這國的精銳熟練度比較高
##   override    逐兵種改欄位（名字、裝備、盔甲、升級路線、熟練度…），欄位跟 TREE 一樣
##   remove      刪掉兵種；它底下走不到的兵種會自動一起拿掉
##   add         加這國自己的特色兵種（欄位跟 TREE 一樣，記得在上一階的 upgrades 接上它）
const FACTION := {
	"id": "example",
	"name": "範例國",
	# 這國的精銳練得比較久
	"tier_rules": {3: {"prof": 80}},
	"override": {
		# 長槍兵穿比較好的頭盔、長槍兵改接到特色兵
		"inf_spearman": {"name": "鐵盔長槍兵", "armor": {"head": "helmet", "body": "gambeson", "hands": "none", "legs": "none"},
			"upgrades": ["inf_pavise_spear", "ex_halberd_guard"]},
		# 神射手弓術更好
		"arc_marksman": {"prof": {"bow": 100}},
	},
	# 沒有雙手兵這一支（底下的大劍士、雙手斧兵、重錘兵會一起拿掉）
	"remove": ["inf_twohander", "inf_pikeman"],
	"add": [
		{"id": "ex_halberd_guard", "name": "禁衛長戟兵", "line": "infantry", "tier": 3, "loadout": "pike",
			"armor": {"head": "helmet", "body": "plate", "hands": "gauntlets", "legs": "greaves"}, "upgrades": []},
	],
}
