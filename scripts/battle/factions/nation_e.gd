extends RefCounted
## E 艾森哈特王國（兵種樹提案 V0.1，2026-12-16；國名 2026-12-26 Leo 定案，兵種名暫定）。
## 以金屬、礦產、冶煉、鍛造聞名的小國。步兵、弩兵、騎兵都是 S+（不是 SSS）。兵少但單兵品質極高。
## 評級不變成倍率（Leo 2026-12-13）：優勢全部來自裝備條目（鋼鐵級武器、盾、盔甲、戰馬）＋階級。
## Leo 2026-12-16：盔甲減傷比其他國家多一些，武器跟盾也比較好；第 4 階騎兵跟 A 國第 4 階騎兵差不多。
##
##   步兵   徵召兵 25% → 步兵 48% → 重步兵 60% → 王室衛士 70%（2027-01-02 Leo；同階別國最高：0／42／54／67）
##   弩兵   弩兵 22% → 精銳弩兵 42% → 重裝弩兵 52% → 王室重弩兵 60%：單發重、穿甲；熟練度照階級（2026-12-24 Leo：以前壓在 30，太低）、沒有盾（近戰仍怕步兵）
##   騎兵   五階：輕騎兵 29% → 騎兵 49% → 騎士 59% → 重裝騎士 72%（＝A 第 4 階）→ 艾森哈特禁衛騎士 79%
##          艾森哈特禁衛騎士：超重甲 79%、鋼鐵披甲戰馬（140 血、馬鎧 38%）、頂級鋼鐵重騎槍與長劍、頂級鋼鐵騎兵盾。
##          速度與機動跟 A 國重裝騎士一樣：馬速 1.0（同優質重型戰馬）、騎術、近戰 8、熟練 110（2026-12-24 Leo：最高階騎士不能輸給低一階的騎兵；以前騎術固定 6）
## 招募成本、兵源少、補充慢：目前沒有經濟系統，只寫在說明；測試平台用人數表現

## 步兵（Leo 2027-01-02）：每升一階，頭、身體、手、腳都比前一階好；同階比承胤多 3～6%
const A_INF1 := {"head": "light_helm", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}                       # 25%
const A_INF2 := {"head": "helmet", "body": "light_steel_mail", "hands": "studded_gloves", "legs": "boots"}               # 48%
const A_INF3 := {"head": "great_helm", "body": "half_plate", "hands": "gauntlets", "legs": "studded_greaves"}            # 60%
const A_INF4 := {"head": "steel_great_helm", "body": "royal_guard", "hands": "steel_gauntlets", "legs": "greaves"}       # 70%
## 弩兵（Leo 2027-01-02）：重防禦，近身也不輸別國同階步兵，但低於自家步兵。承胤弩兵輸出較高
const A_XBOW1 := {"head": "thick_hood", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}                      # 22%
const A_XBOW2 := {"head": "helmet", "body": "breast_jack", "hands": "studded_gloves", "legs": "boots"}                   # 42%
const A_XBOW3 := {"head": "great_helm", "body": "xbow_plate", "hands": "gauntlets", "legs": "studded_greaves"}           # 52%
const A_XBOW4 := {"head": "steel_great_helm", "body": "royal_xbow", "hands": "steel_gauntlets", "legs": "greaves"}       # 60%

const FACTION := {
	"id": "e",
	"name": "艾森哈特王國",
	"short": "艾森哈特",
	"desc": "兵少但單兵品質極高的鋼鐵軍團（步兵、弩兵、騎兵都是 S+）：盔甲、盾、武器、戰馬都是最好的。艾森哈特禁衛騎士是五國最強的頂級單兵。",
	"own_tree": true,
	"flag": {"base": Color(0.17, 0.19, 0.23), "ink": Color(0.78, 0.82, 0.88)},      # 旗面底色、家徽顏色（只管畫面）
	# 地形移動倍率（2026-12-18 Leo：國家 × 地形表，依兵種原屬國家；沒寫的地形照地形預設；雪地特殊兵種另算，見兵種的 snow）。
	# 鍵 = 地形（plains、hills、forest、river、snow），值 = 取代地形本身的地面倍率：foot 步兵、弓兵，cav 騎兵。目前只填雪地
	"terrain_speed": {"snow": {"foot": 0.8, "cav": 0.75}},
	"add": [
		# --- 步兵線：鋼鐵軍團 ---
		{"id": "e_levy", "name": "艾森哈特徵召兵", "look": "e_levy", "line": "infantry", "tier": 1, "kit": {"weapon": "sword", "shield": "inf_shield"}, "armor": A_INF1,
			"upgrades": ["e_infantry"]},
		{"id": "e_infantry", "name": "艾森哈特步兵", "look": "e_infantry", "line": "infantry", "tier": 2, "kit": {"weapon": "sword_fine", "shield": "steel_shield"}, "armor": A_INF2,
			"upgrades": ["e_heavy_inf"]},
		{"id": "e_heavy_inf", "name": "艾森哈特重步兵", "look": "e_heavy_inf", "line": "infantry", "tier": 3, "armor": A_INF3,
			"mix": [{"weapon": "steel_sword", "shield": "steel_large", "w": 1}, {"weapon": "steel_axe", "shield": "steel_large", "w": 1}],
			"upgrades": ["e_royal_guard"]},
		# 艾森哈特王室衛士：Leo 2026-12-16「跟 D 精銳重裝持平或略強」。量測（40v40 平原 8 場）：鋼鐵劍＋頂級大盾＋74% 是 8/8 勝、死 3 對 35，
		# 鋼鐵劍的破甲是主因；改成優質單手劍＋鋼鐵大盾＋70%（比 D 的 69% 多一點）後 6/8 勝、死 16 對 25
		{"id": "e_royal_guard", "name": "艾森哈特王室衛士", "look": "e_royal_guard", "line": "infantry", "tier": 4, "kit": {"weapon": "sword_fine", "shield": "steel_large"}, "armor": A_INF4,
			"upgrades": []},
		# --- 弩兵線：弩兵軍團（沒有盾；近身拿劍）---
		{"id": "e_xbow", "name": "艾森哈特弩兵", "look": "e_xbow", "line": "archer", "tier": 1, "kit": {"weapon": "crossbow", "sidearm": "sword"}, "armor": A_XBOW1,
			"tags": ["anti_armor"], "upgrades": ["e_elite_xbow"]},
		{"id": "e_elite_xbow", "name": "艾森哈特精銳弩兵", "look": "e_elite_xbow", "line": "archer", "tier": 2, "kit": {"weapon": "crossbow_fine", "sidearm": "sword_fine"}, "armor": A_XBOW2,
			"tags": ["anti_armor"], "upgrades": ["e_heavy_xbow"]},
		{"id": "e_heavy_xbow", "name": "艾森哈特重裝弩兵", "look": "e_heavy_xbow", "line": "archer", "tier": 3, "kit": {"weapon": "heavy_crossbow", "sidearm": "sword_fine"}, "armor": A_XBOW3,
			"tags": ["anti_armor"], "upgrades": ["e_royal_xbow"]},
		{"id": "e_royal_xbow", "name": "艾森哈特王室重弩兵", "look": "e_royal_xbow", "line": "archer", "tier": 4, "kit": {"weapon": "steel_heavy_crossbow", "sidearm": "steel_sword"}, "armor": A_XBOW4,
			"tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線：黑甲騎士團（五階）---
		{"id": "e_light_cav", "name": "艾森哈特輕騎兵", "look": "e_light_cav", "line": "cavalry", "tier": 1, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_E1,
			"horse": "light_horse_e", "upgrades": ["e_cav"]},
		{"id": "e_cav", "name": "艾森哈特騎兵", "look": "e_cav", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield"}, "armor": TroopTree.A_E2,
			"horse": "warhorse_e", "upgrades": ["e_knight"]},
		# 艾森哈特騎士：Leo 2026-12-23「持平或小贏 A 國騎士」（E 領主少，要常常以少打多）→ 盔甲 59% → 66%。
		# 量測（40v40 平原 20 場）對 A 騎士：59% 贏 5、64% 贏 9、66% 贏 12、69% 贏 16
		{"id": "e_knight", "name": "艾森哈特騎士", "look": "e_knight", "line": "cavalry", "tier": 3, "kit": {"lance": "lance_heavy", "weapon": "cav_sword", "shield": "cav_large"}, "armor": TroopTree.A_E3_KNIGHT,
			"horse": "heavy_horse_e", "tags": ["avoid_spears"], "upgrades": ["e_royal_knight"]},
		# 艾森哈特重裝騎士：Leo 2026-12-16「第 4 階騎兵跟 A 國第 4 階差不多」→ 裝備等於 A 重裝騎士最好的那組（72%、精製騎槍、騎兵劍、精製騎兵盾）。
		# 量測（40v40 平原 8 場）：試過鋼鐵騎兵長劍＋74% 是 8/8 勝、E 死 2.8 對 A 死 22.4，差太多；這組 5/6 勝、死 7.7 對 17.3
		# （E 還是略強：每人都帶騎槍和盾，A 是每人隨機，有雙手劍沒盾的）
		{"id": "e_royal_knight", "name": "艾森哈特重裝騎士", "look": "e_royal_knight", "line": "cavalry", "tier": 4, "kit": {"lance": "lance_fine", "weapon": "cav_sword", "shield": "cav_fine"}, "armor": TroopTree.A_E4_KNIGHT,
			"horse": "royal_horse_e", "tags": ["avoid_spears"], "upgrades": ["e_grand_knight"]},
		{"id": "e_grand_knight", "name": "艾森哈特禁衛騎士", "look": "e_grand_knight", "line": "cavalry", "tier": 5, "kit": {"lance": "steel_lance", "weapon": "cav_steel_master", "shield": "cav_steel"}, "armor": TroopTree.A_E5,
			"horse": "steel_horse", "prof_level": 110, "skills": {"riding": 8, "power": 8}, "tags": ["avoid_spears"], "upgrades": []},
	],
	# 預設混合軍團：騎兵比例高、全軍精銳（兵少要靠選單的人數表現）
	# Leo 2026-12-23：E 領主少，75 人要能打平或小贏別國 100 人 → 艾森哈特步兵 12 → 8、艾森哈特王室衛士 6 → 10。
	# 量測（75 對 100，五種地形換邊 30 場）勝場 改前 → 改後：對 A 10 → 20、對 D 7 → 14
	"army": [
		["e_infantry", 8], ["e_heavy_inf", 10], ["e_royal_guard", 10],
		["e_elite_xbow", 10], ["e_heavy_xbow", 8], ["e_royal_xbow", 4],
		["e_cav", 6], ["e_knight", 8], ["e_royal_knight", 6], ["e_grand_knight", 4],
	],
}
