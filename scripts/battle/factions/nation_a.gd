extends RefCounted
## A 瓦爾德馬克王國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名 2026-12-26 Leo 定案，兵種名暫定）。
## 文化參考標準中世紀法蘭西：封建、貴族騎士。騎兵 S、步兵 B、遠程 B。
## 評級不變成倍率（Leo 2026-12-13）：只靠裝備（盔甲、盾、馬、武器品質）＋階級熟練度與技能點數體現。
## 樹的形狀：步兵、弓兵、騎兵三條線都從民兵開始；騎士線另外從「貴族侍從」開始（Leo 2026-12-13）。
## 第二輪（Leo 2026-12-13）：騎士線 貴族侍從 → 貴族騎兵 → 騎士 → 重裝騎士。武器每人隨機，以單手劍、雙手劍、騎槍為主，
## 錘、斧少見；長桿武器只用騎槍，帶騎槍的一定另外帶單手或雙手武器（衝鋒用騎槍，撞上後換武器砍），也可以不帶騎槍。
## 遠程兵近身一律用單手劍（Leo 2026-12-16，原本民兵短刀、其他短劍）。

## 騎士線的隨機武器組（每一階換成那一階的騎兵盾與騎槍）。比重：帶騎槍的 7、只拿近戰的 5（重裝騎士 13 比 7）；錘、斧各 1
## 步兵（Leo 2027-01-02）：每升一階，頭、身體、手、腳都比前一階好；同階的總減傷略低於承胤（42%、52～54%）
const A_RIDER1 := {"head": "thin_cap", "body": "cloth", "hands": "wool_gloves", "legs": "leather_shoes"}           # 7%（民兵騎手）
## 騎士線（Leo 2027-01-03）：侍從 → 貴族騎兵 → 騎士 → 重裝騎士，四個部位每階都變好，同階是五國騎兵裡最硬的一線
const A_SQUIRE := {"head": "thick_hood", "body": "squire_coat", "hands": "wool_gloves", "legs": "leg_wraps"}       # 25%
const A_NOBLE2 := {"head": "light_helm", "body": "breast_mail", "hands": "gloves", "legs": "boots"}                # 51%
const A_KNIGHT3 := {"head": "helmet", "body": "plate", "hands": "studded_gloves", "legs": "studded_greaves"}       # 66%
const A_SPEAR2 := {"head": "light_helm", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}               # 25%
const A_SWORD2 := {"head": "light_helm", "body": "light_mail", "hands": "gloves", "legs": "boots"}                 # 40%
const A_HEAVY3 := {"head": "helmet", "body": "plate_tabard", "hands": "studded_gloves", "legs": "studded_greaves"} # 51%

const MIX_T1 := [
	{"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield", "w": 4},
	{"lance": "lance", "weapon": "cav_greatsword", "w": 2},
	{"weapon": "cav_sword", "shield": "cav_shield", "w": 2},
	{"weapon": "cav_greatsword", "w": 2},
	{"lance": "lance", "weapon": "cav_mace", "shield": "cav_shield", "w": 1},
	{"weapon": "cav_axe", "shield": "cav_shield", "w": 1},
]
const MIX_T2 := [
	{"lance": "lance", "weapon": "cav_sword", "shield": "cav_large", "w": 4},
	{"lance": "lance", "weapon": "cav_greatsword", "w": 2},
	{"weapon": "cav_sword", "shield": "cav_large", "w": 2},
	{"weapon": "cav_greatsword", "w": 2},
	{"lance": "lance", "weapon": "cav_mace", "shield": "cav_large", "w": 1},
	{"weapon": "cav_axe", "shield": "cav_large", "w": 1},
]
const MIX_T3 := [
	{"lance": "lance_heavy", "weapon": "cav_sword", "shield": "cav_large", "w": 4},
	{"lance": "lance_heavy", "weapon": "cav_greatsword", "w": 2},
	{"weapon": "cav_sword", "shield": "cav_large", "w": 2},
	{"weapon": "cav_greatsword", "w": 2},
	{"lance": "lance_heavy", "weapon": "cav_mace", "shield": "cav_large", "w": 1},
	{"weapon": "cav_axe", "shield": "cav_large", "w": 1},
]
# 重裝騎士多數帶騎槍（Leo 2026-12-28）：20 人一輪，騎槍 13（65%，原 58%）、雙手劍 6（30%，原 33%）。前三階照舊
const MIX_T4 := [
	{"lance": "lance_fine", "weapon": "cav_sword", "shield": "cav_fine", "w": 8},
	{"lance": "lance_fine", "weapon": "cav_greatsword", "w": 4},
	{"weapon": "cav_sword", "shield": "cav_fine", "w": 4},
	{"weapon": "cav_greatsword", "w": 2},
	{"lance": "lance_fine", "weapon": "cav_mace", "shield": "cav_fine", "w": 1},
	{"weapon": "cav_axe", "shield": "cav_fine", "w": 1},
]

# 疾風騎士（Leo 2026-12-27）：騎槍、盾、單手劍，約三成的人改配雙手劍；武器就是第 4 階騎士那幾把
const MIX_GALE := [
	{"lance": "lance_fine", "weapon": "cav_sword", "shield": "cav_fine", "over": {"armor_reduce": 0.65}, "w": 7},
	{"lance": "lance_fine", "weapon": "cav_greatsword", "over": {"armor_reduce": 0.65}, "w": 3},
]

const FACTION := {
	"id": "a",
	"name": "瓦爾德馬克王國",
	"short": "瓦爾德馬克",
	"desc": "重裝騎士是核心（騎兵 S）。步兵維持戰線、保護弓弩，弓弩一般水準（步兵 B、遠程 B）。平原很強，怕密集長槍、盾陣與地形。",
	"own_tree": true,
	"flag": {"base": Color(0.13, 0.24, 0.60), "ink": Color(0.92, 0.80, 0.45)},      # 旗面底色、家徽顏色（只管畫面）
	# 地形移動倍率（2026-12-18 Leo：國家 × 地形表，依兵種原屬國家；沒寫的地形照地形預設；雪地特殊兵種另算，見兵種的 snow）。
	# 鍵 = 地形（plains、hills、forest、river、snow），值 = 取代地形本身的地面倍率：foot 步兵、弓兵，cav 騎兵。目前只填雪地
	"terrain_speed": {"snow": {"foot": 0.85, "cav": 0.78}},
	"add": [
		# --- 步兵線（民兵起點）---
		{"id": "a_militia", "name": "瓦爾德馬克民兵步兵", "look": "a_militia", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": TroopTree.A_SHOES,
			"upgrades": ["a_spearman", "a_swordsman"]},
		{"id": "a_spearman", "name": "瓦爾德馬克長槍兵", "look": "a_spearman", "line": "infantry", "tier": 2, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": A_SPEAR2, "upgrades": []},
		{"id": "a_swordsman", "name": "瓦爾德馬克劍盾兵", "look": "a_swordsman", "line": "infantry", "tier": 2, "kit": {"weapon": "sword", "shield": "large_shield"}, "armor": A_SWORD2,
			"upgrades": ["a_heavy_inf"]},
		{"id": "a_heavy_inf", "name": "瓦爾德馬克重裝步兵", "look": "a_heavy_inf", "line": "infantry", "tier": 3, "kit": {"weapon": "sword", "shield": "large_shield"}, "armor": A_HEAVY3, "upgrades": []},
		# --- 遠程線（民兵起點）：近身一律拿單手劍（Leo 2026-12-16）---
		{"id": "a_militia_archer", "name": "瓦爾德馬克民兵弓箭手", "look": "a_militia_archer", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "sidearm": "sword"}, "armor": TroopTree.A_SHOES,
			"upgrades": ["a_archer", "a_crossbow"]},
		{"id": "a_archer", "name": "瓦爾德馬克弓箭手", "look": "a_archer", "line": "archer", "tier": 2, "kit": {"weapon": "bow", "sidearm": "sword"}, "armor": TroopTree.A_LIGHT, "upgrades": []},
		{"id": "a_crossbow", "name": "瓦爾德馬克弩兵", "look": "a_crossbow", "line": "archer", "tier": 2, "kit": {"weapon": "crossbow", "sidearm": "sword"}, "armor": TroopTree.A_LIGHT_MED,
			"tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線（民兵起點）：民兵騎手 → 輕騎兵 ---
		{"id": "a_militia_rider", "name": "瓦爾德馬克民兵騎手", "look": "a_militia_rider", "line": "cavalry", "tier": 1, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": A_RIDER1,
			"horse": "light_horse_a_militia", "upgrades": ["a_light_cav"]},
		{"id": "a_light_cav", "name": "瓦爾德馬克輕騎兵", "look": "a_light_cav", "line": "cavalry", "tier": 2, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_LIGHT,
			"horse": "light_horse_a", "tags": ["skirmish"], "upgrades": []},
		# --- 騎士線（貴族起點）：貴族侍從 → 貴族騎兵 → 騎士 → 重裝騎士（武器每人隨機）---
		{"id": "a_squire", "name": "瓦爾德馬克貴族侍從", "look": "a_squire", "line": "cavalry", "tier": 1, "mix": MIX_T1, "armor": A_SQUIRE,
			"horse": "warhorse_a_squire", "origin": "貴族（騎士線不從民兵開始）", "upgrades": ["a_noble_cav"]},
		{"id": "a_noble_cav", "name": "瓦爾德馬克貴族騎兵", "look": "a_noble_cav", "line": "cavalry", "tier": 2, "mix": MIX_T2, "armor": A_NOBLE2,
			"horse": "warhorse_a_noble", "tags": ["avoid_spears"], "upgrades": ["a_knight"]},
		{"id": "a_knight", "name": "瓦爾德馬克騎士", "look": "a_knight", "line": "cavalry", "tier": 3, "mix": MIX_T3, "armor": A_KNIGHT3,
			"horse": "heavy_horse_a", "tags": ["avoid_spears"], "upgrades": ["a_heavy_knight"]},
		{"id": "a_heavy_knight", "name": "瓦爾德馬克重裝騎士", "look": "a_heavy_knight", "line": "cavalry", "tier": 4, "mix": MIX_T4, "armor": TroopTree.A_ROYAL,
			"horse": "royal_horse_a", "tags": ["avoid_spears"], "upgrades": []},
		# --- 兩支領主私兵（Leo 2026-12-27）：獨立兵種線、直接就是第 4 階，不進國家預設軍團。減傷是 Leo 給的數字，直接寫在 over ---
		# 疾風騎士：跑得快的重裝騎士，盔甲比重裝騎士（75%）薄一點
		{"id": "a_gale", "name": "疾風騎士", "look": "k_a_gale", "line": "cavalry", "tier": 4, "start": true, "lord_only": "愛德華與葛蘭特",
			"mix": MIX_GALE, "armor": TroopTree.A_GALE, "horse": "gale_horse", "tags": ["avoid_spears"], "origin": "領主的私兵（不從民兵開始，沒有更高階）", "upgrades": []},
		# 鐵岩騎士：慢而硬，沒有騎槍。馬上先射兩支弩再衝，下馬步戰時也先射弩再近戰；鐵岩錘專打重甲
		{"id": "a_ironrock", "name": "鐵岩騎士", "look": "k_a_ironrock", "line": "cavalry", "tier": 4, "start": true, "lord_only": "克里斯、葛爾文與謝弗",
			"kit": {"weapon": "ironrock_mace", "shield": "cav_fine", "ranged": "cav_xbow", "volley": 2, "foot_ranged": "cav_xbow", "over": {"armor_reduce": 0.77}},
			"armor": TroopTree.A_IRONROCK, "horse": "ironrock_horse", "tags": ["avoid_spears"], "origin": "領主的私兵（不從民兵開始，沒有更高階）", "upgrades": []},
	],
	# 預設混合軍團（測試選單「套用」時依比例分人數；玩家之後可以自己改各列人數）
	"army": [
		["a_spearman", 16], ["a_swordsman", 14], ["a_heavy_inf", 8],
		["a_archer", 12], ["a_crossbow", 10],
		["a_light_cav", 6], ["a_noble_cav", 16], ["a_knight", 12], ["a_heavy_knight", 6],
	],
	# 領主自己的編成（代號 "a:edward"）
	# 兵階比例由 Leo 指定（2026-12-27，二階／三階／四階）：克里斯 25／45／30、愛德華 35／35／30、葛爾文 45／35／20、葛蘭特 50／28／22；
	# 二階裡有 10 個百分點會自動換成一階（TroopTree.LORD_RECRUITS）
	"lord_armies": [
		# 愛德華（Leo 2026-12-25）：騎兵 50%，擅長快速行軍與進攻，步兵、弓弩都少。2026-12-27 起其中 20% 是疾風騎士
		{"id": "edward", "name": "愛德華的軍團", "army": [
			["a_spearman", 9], ["a_swordsman", 8], ["a_heavy_inf", 18], ["a_archer", 8], ["a_crossbow", 7],
			["a_gale", 20], ["a_light_cav", 3], ["a_knight", 17], ["a_heavy_knight", 10]]},
		# 克里斯（Leo 2026-12-27）：混合型，鐵岩騎士 20%，步兵與弩兵都紮實
		{"id": "chris", "name": "克里斯的軍團", "army": [
			["a_ironrock", 20], ["a_knight", 8], ["a_heavy_knight", 10],
			["a_spearman", 3], ["a_swordsman", 3], ["a_heavy_inf", 37], ["a_archer", 6], ["a_crossbow", 13]]},
		# 葛蘭特（愛德華的舅舅）、葛爾文（克里斯的堂兄）：各帶 10% 私兵
		{"id": "grant", "name": "葛蘭特的軍團", "army": [
			["a_gale", 10], ["a_light_cav", 3], ["a_noble_cav", 5], ["a_knight", 10], ["a_heavy_knight", 12],
			["a_spearman", 13], ["a_swordsman", 11], ["a_heavy_inf", 18], ["a_archer", 10], ["a_crossbow", 8]]},
		{"id": "gerwin", "name": "葛爾文的軍團", "army": [
			["a_ironrock", 10], ["a_light_cav", 3], ["a_noble_cav", 3], ["a_knight", 13], ["a_heavy_knight", 10],
			["a_spearman", 11], ["a_swordsman", 10], ["a_heavy_inf", 22], ["a_archer", 9], ["a_crossbow", 9]]},
		# 謝弗（Leo 2026-12-31）：騎兵 35%，其中鐵岩騎士佔全軍 15%。步兵與弓弩的分法是我們先訂的：指揮型，步兵 40、弓弩 25
		{"id": "cheff", "name": "謝弗的軍團", "army": [
			["a_ironrock", 15], ["a_noble_cav", 4], ["a_knight", 8], ["a_heavy_knight", 8],
			["a_spearman", 7], ["a_swordsman", 5], ["a_heavy_inf", 28], ["a_archer", 11], ["a_crossbow", 14]]},
	],
}
