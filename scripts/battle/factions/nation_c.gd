extends RefCounted
## C 伊斯卡爾王國（兵種樹提案 V0.1，2026-12-16；國名 2026-12-26 Leo 定案，兵種名暫定）。
## 北方雪地、森林、山地。步兵 A、遠程 A～S、騎兵 B。核心是「善用雪地」，不是每個兵種都比別國強。
## 評級不變成倍率（Leo 2026-12-13）：只靠裝備＋階級熟練度與技能點數。
##
## 特色：
##   弓兵線     弓的熟練度與弓術點數比同階高（prof、skills 覆寫，像 D 國狂戰士），裝備是優質弓 → 強弓 → 頂級強弓
##   雪境射手   民兵弓箭手升一次就到（第 2 階），能力介於二、三階之間；雪地不受減速、移動 +22%、射速 +45%（放箭間隔 ×0.69，2026-12-18 Leo）
##   雪熊戰士   民兵步兵升一次就到（第 2 階），斧與重武器突擊；雪地不受減速、移動 +22%、出手快 30%（出手間隔 ×0.77，2026-12-18 Leo）；體魄照第 2 階（不加血）
##   雪地加成寫在兵種的 snow 欄位（TroopTree 檔頭），只有雪地戰場生效；其他地形保有原本的能力、沒有懲罰
##   Leo 2026-12-16：雪地加成只給雪地特殊兵種（雪境射手、雪熊，之後的馴鹿偵查兵、雪鹿游騎兵）；一般兵種照常受雪地減速
##   步兵：防禦與陣型好，但不超過 D 國精銳重裝（69%）；精銳衛士 64%
##   騎兵：B 級，一般馬匹騎兵；騎兵線從貴族開始（Leo 2026-12-16：之後的馴鹿偵查兵從這條線的第 1 階升上來）
##   馴鹿偵查兵、雪鹿游騎兵（2026-12-17）：騎鹿的騎射手，從騎兵線第 1 階（貴族）升上來的雪地特殊兵種（享雪地加成，同雪境射手、雪熊）。
##     騎射先做簡化版（Leo）：射程內停下放箭、敵人靠近就騎開（BattleManager 的 HA_*）；箭用完拔騎兵劍當一般騎兵；鹿死了拿劍步戰。
##     坐騎見 TroopDefs.HORSES 的 reindeer／snow_deer（雪鹿比馴鹿和一般馬大一點、血多一點、比馴鹿快但比馬慢）。畫面用鹿自己的預渲染圖（art/baked/reindeer、snow_deer，2026-12-19）

## 第 2 階伊斯卡爾步兵：長矛或單手劍，每人隨機（同一隊混編）
## 步兵（Leo 2027-01-02）：每升一階，頭、身體、手、腳都比前一階好
const A_INF2 := {"head": "light_helm", "body": "mail", "hands": "gloves", "legs": "boots"}                    # 42%
const A_INF3 := {"head": "helmet", "body": "fur_scale", "hands": "studded_gloves", "legs": "studded_greaves"} # 53%
## 弓兵（Leo 2027-01-02）：同樣每階四個部位都變好；比承胤弩兵輕，靠射速與機動
const A_T1 := {"head": "leather_cap", "body": "gambeson", "hands": "none", "legs": "fur_boots"}              # 16%（民兵步兵、輕騎兵）
const A_BOW1 := {"head": "leather_cap", "body": "sheepskin", "hands": "none", "legs": "fur_boots"}            # 13%
const A_BOW2 := {"head": "thick_hood", "body": "quilted_coat", "hands": "gloves", "legs": "leg_wraps"}        # 21%
## 騎兵（Leo 2027-01-02）：每升一階，四個部位都變好；第 4 階在 TroopTree.A_C_NOBLE（67%），騎鹿的在 A_SNOW_*
const A_CAV2 := {"head": "light_helm", "body": "rider_mail", "hands": "gloves", "legs": "boots"}             # 47%
const A_CAV3 := {"head": "helmet", "body": "rider_scale", "hands": "studded_gloves", "legs": "studded_greaves"} # 57%
const A_RANGER := {"head": "thick_hood", "body": "ranger", "hands": "gloves", "legs": "leg_wraps"}           # 21%（雪境射手）
const A_BOW3 := {"head": "light_helm", "body": "hide_chest", "hands": "studded_gloves", "legs": "boots"}      # 30%
const A_BOW4 := {"head": "helmet", "body": "royal_archer", "hands": "gauntlets", "legs": "studded_greaves"}     # 39%
const INF_T2 := [
	{"weapon": "spear", "shield": "inf_shield", "w": 1},
	{"weapon": "sword", "shield": "inf_shield", "w": 1},
]
## 第 3 階伊斯卡爾重步兵：單手斧或長矛＋大盾
const INF_T3 := [
	{"weapon": "axe_hl", "shield": "large_shield", "w": 1},
	{"weapon": "spear", "shield": "large_shield", "w": 1},
]
## 雪熊戰士：雙手斧為主，也有雙手錘、單手斧＋小盾
## 2026-12-27 Leo 加強：持盾 2→3、近戰 4→5、單雙手熟練度 45→70、減傷 44%→50%（他給 50～55%；55% 時平原上會贏多數 3 階步兵，所以取 50%。外觀照原本的中甲）
const BEAR := [
	{"weapon": "axe_ts", "over": {"armor_reduce": 0.50}, "w": 3},
	{"weapon": "mace_ts", "over": {"armor_reduce": 0.50}, "w": 1},
	{"weapon": "axe_hl", "shield": "small_shield", "over": {"armor_reduce": 0.50}, "w": 2},
]

const FACTION := {
	"id": "c",
	"name": "伊斯卡爾王國",
	"short": "伊斯卡爾",
	"desc": "環境適應型軍隊：高水準弓箭手（遠程 A～S）、防禦穩的步兵（步兵 A），騎兵普通（騎兵 B）。雪境射手、雪熊戰士在雪地更快、出手更快。",
	"own_tree": true,
	"flag": {"base": Color(0.62, 0.80, 0.90), "ink": Color(0.10, 0.20, 0.34)},      # 旗面底色、家徽顏色（只管畫面）
	# 地形移動倍率（2026-12-18 Leo：國家 × 地形表，依兵種原屬國家；沒寫的地形照地形預設；雪地特殊兵種另算，見兵種的 snow）。
	# 鍵 = 地形（plains、hills、forest、river、snow），值 = 取代地形本身的地面倍率：foot 步兵、弓兵，cav 騎兵。目前只填雪地
	"terrain_speed": {"snow": {"foot": 0.95, "cav": 0.9}},
	"add": [
		# --- 步兵線（民兵起點）---
		{"id": "c_militia", "name": "伊斯卡爾民兵步兵", "look": "c_militia", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": A_T1,
			"upgrades": ["c_infantry", "c_bear"]},
		{"id": "c_infantry", "name": "伊斯卡爾步兵", "look": "c_infantry", "line": "infantry", "tier": 2, "mix": INF_T2, "armor": A_INF2,
			"upgrades": ["c_heavy_inf"]},
		{"id": "c_heavy_inf", "name": "伊斯卡爾重步兵", "look": "c_heavy_inf", "line": "infantry", "tier": 3, "mix": INF_T3, "armor": A_INF3,
			"upgrades": ["c_elite_guard"]},
		{"id": "c_elite_guard", "name": "伊斯卡爾精銳衛士", "look": "c_elite_guard", "line": "infantry", "tier": 4, "kit": {"weapon": "sword_fine", "shield": "large_shield"}, "armor": TroopTree.A_C_ELITE,
			"upgrades": []},
		# 特殊：雪熊戰士（一次升級；二、三階之間；雪地約等於三階）
		{"id": "c_bear", "name": "雪熊戰士", "look": "c_bear", "line": "infantry", "tier": 2, "mix": BEAR, "armor": TroopTree.A_BEAR,
			"prof_level": 70, "skills": {"power": 5, "run": 4, "shield": 3},
			"snow": {"move": 1.22, "atk": 0.77}, "tags": ["assault"], "origin": "民兵步兵升一次（特殊兵種，沒有更高階）", "upgrades": []},
		# --- 弓兵線（民兵起點）：近身拿短刀（民兵）／短柄斧 ---
		{"id": "c_militia_archer", "name": "伊斯卡爾民兵弓箭手", "look": "c_militia_archer", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "sidearm": "dagger"}, "armor": A_BOW1,
			"upgrades": ["c_archer", "c_ranger"]},
		{"id": "c_archer", "name": "伊斯卡爾弓箭手", "look": "c_archer", "line": "archer", "tier": 2, "kit": {"weapon": "bow_fine", "sidearm": "axe_hs"}, "armor": A_BOW2,
			"prof": {"bow": 50}, "skills": {"archery": 3}, "upgrades": ["c_strongbow"]},
		{"id": "c_strongbow", "name": "伊斯卡爾強弓射手", "look": "c_strongbow", "line": "archer", "tier": 3, "kit": {"weapon": "bow_strong", "sidearm": "axe_hs"}, "armor": A_BOW3,
			"prof": {"bow": 80}, "skills": {"archery": 6}, "upgrades": ["c_royal_bow"]},
		{"id": "c_royal_bow", "name": "伊斯卡爾王室弓手", "look": "c_royal_bow", "line": "archer", "tier": 4, "kit": {"weapon": "bow_strong_fine", "sidearm": "axe_hs"}, "armor": A_BOW4,
			"prof": {"bow": 100}, "skills": {"archery": 8}, "upgrades": []},
		# 特殊：雪境射手（一次升級；比二階弓強；雪地約等於三階）
		{"id": "c_ranger", "name": "雪境射手", "look": "c_ranger", "line": "archer", "tier": 2, "kit": {"weapon": "bow_strong", "sidearm": "axe_hs"}, "armor": A_RANGER,
			"prof": {"bow": 75}, "skills": {"archery": 6, "run": 4},
			"snow": {"move": 1.22, "shot": 0.69}, "origin": "民兵弓箭手升一次（特殊兵種，沒有更高階）", "upgrades": []},
		# --- 騎兵線（貴族起點）：一般馬匹騎兵，B 級 ---
		{"id": "c_light_cav", "name": "伊斯卡爾輕騎兵", "look": "c_light_cav", "line": "cavalry", "tier": 1, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_small"}, "armor": A_T1,
			"horse": "light_horse_c", "origin": "貴族", "upgrades": ["c_cav", "c_reindeer_scout"]},
		{"id": "c_cav", "name": "伊斯卡爾騎兵", "look": "c_cav", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield"}, "armor": A_CAV2, "horse": "warhorse_c",
			"upgrades": ["c_knight"]},
		{"id": "c_knight", "name": "伊斯卡爾騎士", "look": "c_knight", "line": "cavalry", "tier": 3, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_large"}, "armor": A_CAV3,
			"horse": "barded_horse_c", "tags": ["avoid_spears"], "upgrades": ["c_noble_knight"]},
		# 盔甲減傷 64% → 67%（2026-12-28，直接寫在 over、外觀不變）：Leo 要它可以輸給瓦爾德馬克重裝騎士，但換掉的人要在 2 換 1 到 3 換 1
		{"id": "c_noble_knight", "name": "伊斯卡爾貴族騎士", "look": "c_noble_knight", "line": "cavalry", "tier": 4, "kit": {"lance": "lance_heavy", "weapon": "cav_sword", "shield": "cav_fine", "over": {"armor_reduce": 0.67}}, "armor": TroopTree.A_C_NOBLE,
			"horse": "heavy_horse_c", "tags": ["avoid_spears"], "upgrades": []},
		# 盔甲減傷 偵查兵 30%、雪鹿 39%（Leo 2027-01-02；以前 20、30%），熟練度、技能照 Leo 給的
		# 特殊：馴鹿偵查兵（輕騎兵升一次；騎射、輕甲、馴鹿）→ 雪鹿游騎兵（第 3 階；優質騎弓、兩袋箭、雪鹿）
		# 雪地加成：射速 +45%（放箭間隔 ×0.69）；移動加成在坐騎上（TroopDefs.HORSES 的 snow_move：雪地不減速、+30%，誰騎都一樣；落馬後照 C 國步兵）（2026-12-18 Leo）。skirmish：電腦指揮時避開重騎兵、先打弓兵
		{"id": "c_reindeer_scout", "name": "馴鹿偵查兵", "look": "c_reindeer_scout", "line": "cavalry", "tier": 2, "kit": {"weapon": "horse_bow", "sidearm": "cav_sword", "bags_add": 1},
			"armor": TroopTree.A_SNOW_SCOUT, "horse": "reindeer", "prof": {"bow": 80, "one_hand": 50}, "skills": {"riding": 2, "archery": 5, "horse_archery": 5, "power": 3},
			"snow": {"shot": 0.69}, "tags": ["skirmish"], "origin": "輕騎兵升一次（雪地特殊兵種）", "upgrades": ["c_snow_deer"]},
		{"id": "c_snow_deer", "name": "雪鹿游騎兵", "look": "c_snow_deer", "line": "cavalry", "tier": 3, "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_sword", "bags_add": 1},
			"armor": TroopTree.A_SNOW_RIDER, "horse": "snow_deer", "prof": {"bow": 100, "one_hand": 80}, "skills": {"riding": 4, "archery": 8, "horse_archery": 8, "power": 5},
			"snow": {"shot": 0.69}, "tags": ["skirmish"], "origin": "馴鹿偵查兵升級（雪地特殊兵種）", "upgrades": []},
	],
	# 預設混合軍團：弓兵多、步兵穩、騎兵少。2026-12-17 Leo：騎射兵放進預設軍團（馴鹿偵查兵 5、雪鹿游騎兵 3，
	# 從伊斯卡爾步兵、伊斯卡爾弓箭手各拿 4；一般騎兵維持 16。試過拿掉一般騎兵換騎射：對 A/B/D 全面變弱太多）。
	# Leo 2026-12-16「雪地希望對 A 小輸或持平」：雪境射手、雪熊戰士各 10 → 16（伊斯卡爾王國特色部隊佔 32%），
	# 一般步兵、弓兵各少一些。100v100 雪地對 A：原本 0/6（C 死 88、A 死 52）→ 2/8（C 死 85、A 死 63）
	"army": [
		["c_infantry", 6], ["c_heavy_inf", 8], ["c_elite_guard", 4], ["c_bear", 16],
		["c_archer", 4], ["c_strongbow", 8], ["c_royal_bow", 4], ["c_ranger", 16],
		["c_cav", 8], ["c_knight", 6], ["c_noble_knight", 2], ["c_reindeer_scout", 5], ["c_snow_deer", 3],
	],
	# 領主自己的編成（代號 "c:ttt1619"）
	"lord_armies": [
		# 泰特（Leo 2026-12-31）：步兵 45%、弓兵 35%、騎兵 20%。細部是我們先訂的：跟部落交好，所以有雪熊、雪境射手與少數騎鹿的
		{"id": "ttt1619", "name": "泰特的軍團", "army": [
			["c_infantry", 9], ["c_heavy_inf", 16], ["c_elite_guard", 8], ["c_bear", 12],
			["c_archer", 7], ["c_strongbow", 12], ["c_royal_bow", 5], ["c_ranger", 11],
			["c_cav", 6], ["c_knight", 6], ["c_noble_knight", 4], ["c_reindeer_scout", 2], ["c_snow_deer", 2]]},
	],
}
