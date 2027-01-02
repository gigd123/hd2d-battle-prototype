extends RefCounted
## B 承胤帝國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名 2026-12-26 Leo 定案，兵種名暫定）。
## 文化參考多種亞洲文明融合的虛構帝國：官僚體系、邊境軍鎮、長城防線。騎兵 B+、步兵 A、遠程 A。
## 成熟均衡的軍事體系：步兵種類完整，弩特別發達，騎兵負責支援。所有線都從徵召兵（民兵）開始。
## 第二輪（Leo 2026-12-13）：長槍兵 → 重裝長槍兵（有盾）／長戟兵；長柄刀線拿掉；劍盾兵改刀盾兵 → 大盾刀兵／陌刀兵
## 2026-12-24 Leo：長戟兵拿掉（跟重裝長槍兵、陌刀兵重複；戟的圖 look_b_halberd 與武器 axe_tl 留著給之後的兵種），
## 重裝長槍兵接手反騎兵：對騎兵傷害加強（HEAVY_SPEAR_OVER）。盔甲試過 60%，B 打 A 會贏太多，Leo 決定維持 54%；2027-01-01 Leo 把步人甲調好，變 59%。
## （陌刀：雙手，範圍比大劍大、比戟小；刀比劍慢、傷害高；陌刀兵盔甲普通、以輸出為主）。遠程兵近身一律用刀，弓弩兵都帶小盾（Leo 2026-12-16）。

## 重裝長槍兵的數值覆寫：三項都只對騎兵有效（打騎兵、截停衝鋒的傷害倍率、對騎士破甲），打步兵不變。
## 比原本的長戟兵（1.6／1.6／0.35）低，因為他有大盾
const HEAVY_SPEAR_OVER := {"vs_cavalry": 1.3, "set_spear": 1.3, "cav_pierce": 0.2}

## 步兵（Leo 2027-01-01、01-02）：每升一階，頭、身體、手、腳都比前一階好
const A_FOOT2 := {"head": "light_helm", "body": "mail", "hands": "gloves", "legs": "boots"}                   # 42%
const A_BUREN := {"head": "helmet", "body": "buren", "hands": "studded_gloves", "legs": "studded_greaves"}     # 54%
const A_ELITE_BUREN := {"head": "great_helm", "body": "elite_buren", "hands": "gauntlets", "legs": "greaves"}     # 65%
const A_SHANWEN := {"head": "helmet", "body": "shanwen", "hands": "studded_gloves", "legs": "studded_greaves"} # 54%
const A_ELITE_SHANWEN := {"head": "great_helm", "body": "elite_shanwen", "hands": "gauntlets", "legs": "greaves"} # 67%
const A_MODAO := {"head": "helmet", "body": "modao", "hands": "studded_gloves", "legs": "studded_greaves"}     # 52%
const A_ELITE_MODAO := {"head": "great_helm", "body": "elite_modao", "hands": "gauntlets", "legs": "greaves"} # 65%
## 弩兵（Leo 2027-01-02：減傷每階不用差太多，第 4 階強在神臂弓）
const A_XBOW2 := {"head": "light_helm", "body": "light_scale", "hands": "gloves", "legs": "leg_wraps"}        # 30%
const A_XBOW3 := {"head": "helmet", "body": "heavy_xbow", "hands": "studded_gloves", "legs": "boots"}         # 43%
const A_XBOW4 := {"head": "great_helm", "body": "elite_xbow", "hands": "gauntlets", "legs": "studded_greaves"} # 53%
## 騎兵（Leo 2027-01-02）：每升一階，四個部位都變好
const A_CAV2L := {"head": "leather_cap", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}          # 20%（輕裝騎兵）
const A_CAV2 := {"head": "helmet", "body": "mail", "hands": "studded_gloves", "legs": "boots"}               # 46%（裝甲騎兵）
const A_MIRROR := {"head": "great_helm", "body": "mirror", "hands": "gauntlets", "legs": "greaves"}          # 64%（重騎兵）

## 鴻翼背嵬：精製札甲。減傷 2027-01-01 Leo 調高（戟衛 66 → 68%、驍騎 72 → 75%）。2026-12-27 Leo 指定生命、馬、箭數、熟練度與技能（體魄 9 = 136、8 = 132）
const A_HONGYI_FOOT := {"head": "great_helm", "body": "hongyi_foot", "hands": "gauntlets", "legs": "greaves"}
const A_HONGYI_CAV := {"head": "great_helm", "body": "hongyi_cav", "hands": "gauntlets", "legs": "greaves"}
const HONGYI_OVER := {"armor_reduce": 0.68}    # 跟四件相加一樣；領主沿用這個兵種時也要
const HONGYI_CAV_OVER := {"armor_reduce": 0.75}
const WALL_LORDS := "凌鎮嶽與長城派系的領主"

const FACTION := {
	"id": "b",
	"name": "承胤帝國",
	"short": "承胤",
	"desc": "均衡的混合軍團：步兵種類完整、弩兵強（步兵 A、遠程 A），騎兵負責偵察、側翼與支援（騎兵 B+）。",
	"own_tree": true,
	"flag": {"base": Color(0.62, 0.10, 0.07), "ink": Color(0.93, 0.72, 0.30)},      # 旗面底色、家徽顏色（只管畫面）
	# 地形移動倍率（2026-12-18 Leo：國家 × 地形表，依兵種原屬國家；沒寫的地形照地形預設；雪地特殊兵種另算，見兵種的 snow）。
	# 鍵 = 地形（plains、hills、forest、river、snow），值 = 取代地形本身的地面倍率：foot 步兵、弓兵，cav 騎兵。目前只填雪地
	"terrain_speed": {"snow": {"foot": 0.85, "cav": 0.78}},
	# 兵器外觀（Leo 2026-12-23，只換畫面、數值照舊）：武器 id → 新美術圖層（tools/sprite_baker/nation_rigs.gd 的 b_weapons）
	"weapon_art": {"dao": "hengdao", "cav_sword": "hengdao", "sword": "hengdao", "axe_tl": "ji", "ji_fine": "ji", "cav_ji": "ji", "dao_fine": "hengdao", "dao_b": "hengdao", "dao_b_fine": "hengdao"},
	"add": [
		# --- 步兵線（徵召兵起點）---
		{"id": "b_levy", "name": "承胤徵召步兵", "look": "b_levy", "line": "infantry", "tier": 1, "kit": {"weapon": "spear", "shield": "small_shield"}, "armor": TroopTree.A_STRAW,
			"upgrades": ["b_spearman", "b_dao_shield"]},
		{"id": "b_spearman", "name": "承胤長槍兵", "look": "b_spearman", "line": "infantry", "tier": 2, "kit": {"weapon": "spear", "shield": "large_shield"}, "armor": A_FOOT2,
			"upgrades": ["b_heavy_spear"]},
		{"id": "b_heavy_spear", "name": "承胤重裝長槍兵", "look": "b_heavy_spear", "line": "infantry", "tier": 3, "kit": {"weapon": "spear_b", "shield": "large_shield", "over": HEAVY_SPEAR_OVER}, "armor": A_BUREN, "upgrades": ["b_elite_spear"]},
		# 第 4 階（Leo 2026-12-27）：長槍、大盾刀、陌刀、重弩各一種。武器是第 3 階的精製版（2027-01-03 Leo），重弩改拿神臂弓（2027-01-02 Leo）；
		# 盔甲（2027-01-01）：長槍 65%、大盾刀 67%、陌刀 65%、重弩 53%（鴻翼戟衛 68%）。騎兵線刻意不做第 4 階
		{"id": "b_elite_spear", "name": "承胤精銳重裝長槍兵", "look": "b_elite_spear", "line": "infantry", "tier": 4, "kit": {"weapon": "spear_b_fine", "shield": "large_shield", "over": HEAVY_SPEAR_OVER}, "armor": A_ELITE_BUREN, "upgrades": []},
		{"id": "b_dao_shield", "name": "承胤刀盾兵", "look": "b_dao_shield", "line": "infantry", "tier": 2, "kit": {"weapon": "dao", "shield": "large_shield"}, "armor": A_FOOT2,
			"upgrades": ["b_heavy_dao", "b_modao"]},
		{"id": "b_heavy_dao", "name": "承胤大盾刀兵", "look": "b_heavy_dao", "line": "infantry", "tier": 3, "kit": {"weapon": "dao_b", "shield": "large_shield"}, "armor": A_SHANWEN, "upgrades": ["b_elite_dao"]},
		{"id": "b_elite_dao", "name": "承胤精銳大盾刀兵", "look": "b_elite_dao", "line": "infantry", "tier": 4, "kit": {"weapon": "dao_b_fine", "shield": "large_shield"}, "armor": A_ELITE_SHANWEN, "upgrades": []},
		{"id": "b_modao", "name": "承胤陌刀兵", "look": "b_modao", "line": "infantry", "tier": 3, "kit": {"weapon": "modao"}, "armor": A_MODAO, "upgrades": ["b_elite_modao"]},
		{"id": "b_elite_modao", "name": "承胤精銳陌刀兵", "look": "b_elite_modao", "line": "infantry", "tier": 4, "kit": {"weapon": "modao_fine"}, "armor": A_ELITE_MODAO, "upgrades": []},
		# --- 遠程線（徵召兵起點）：近身一律拿刀＋小盾（Leo 2026-12-16）。強弓手 2027-01-02 Leo 拿掉（沒有特點，換成弩兵戰績不變），圖 look_b_strongbow 留著 ---
		{"id": "b_levy_archer", "name": "承胤徵召弓手", "look": "b_levy_archer", "line": "archer", "tier": 1, "kit": {"weapon": "bow", "shield": "small_shield", "sidearm": "dao"}, "armor": TroopTree.A_STRAW,
			"upgrades": ["b_crossbow"]},
		{"id": "b_crossbow", "name": "承胤弩兵", "look": "b_crossbow", "line": "archer", "tier": 2, "kit": {"weapon": "crossbow_b", "shield": "small_shield", "sidearm": "dao"}, "armor": A_XBOW2,
			"tags": ["anti_armor"], "upgrades": ["b_heavy_xbow"]},
		{"id": "b_heavy_xbow", "name": "承胤重弩兵", "look": "b_heavy_xbow", "line": "archer", "tier": 3, "kit": {"weapon": "heavy_crossbow_b", "shield": "small_shield", "sidearm": "dao"}, "armor": A_XBOW3,
			"tags": ["anti_armor"], "upgrades": ["b_elite_xbow"]},
		{"id": "b_elite_xbow", "name": "承胤精銳重弩兵", "look": "b_elite_xbow", "line": "archer", "tier": 4, "kit": {"weapon": "shenbi_xbow", "shield": "small_shield", "sidearm": "dao", "bags_add": 1}, "armor": A_XBOW4, "tags": ["anti_armor"], "upgrades": []},
		# --- 騎兵線（徵召兵起點）---
		{"id": "b_levy_rider", "name": "承胤徵召騎手", "look": "b_levy_rider", "line": "cavalry", "tier": 1, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": TroopTree.A_STRAW_CAP,
			"horse": "light_horse_b_levy", "upgrades": ["b_light_cav", "b_armored_cav"]},
		{"id": "b_light_cav", "name": "承胤輕裝騎兵", "look": "b_light_cav", "line": "cavalry", "tier": 2, "kit": {"weapon": "cav_sword", "shield": "cav_small"}, "armor": A_CAV2L,
			"horse": "light_horse_b", "tags": ["skirmish"], "upgrades": []},
		{"id": "b_armored_cav", "name": "承胤裝甲騎兵", "look": "b_armored_cav", "line": "cavalry", "tier": 2, "kit": {"lance": "lance", "weapon": "cav_sword", "shield": "cav_shield"}, "armor": A_CAV2, "horse": "warhorse_b",
			"tags": ["avoid_spears"], "upgrades": ["b_elite_cav"]},
		# 騎兵線的最高階（Leo 2026-12-23，不做第 4 階）：盔甲 64%（2027-01-02 Leo，原本 58%），不搶 A 國騎士的位置；重型戰馬比一般戰馬慢一點
		{"id": "b_elite_cav", "name": "承胤重騎兵", "look": "b_elite_cav", "line": "cavalry", "tier": 3, "kit": {"lance": "lance_heavy", "weapon": "cav_sword", "shield": "cav_large"},
			"armor": A_MIRROR, "horse": "heavy_horse_b", "tags": ["avoid_spears"], "upgrades": []},
		# --- 鴻翼背嵬（Leo 2026-12-24）：獨立兵種線、直接就是頂級，只屬於孤鴻與長城派系的領主，不進一般預設軍團 ---
		# 步兵：遠用神臂弓、逼近換長戟、被貼身或在城牆上換刀盾。拿弩、拿戟時沒有盾，怕箭雨
		{"id": "b_hongyi_guard", "name": "鴻翼戟衛", "look": "b_hongyi_guard", "line": "infantry", "tier": 4, "start": true, "lord_only": WALL_LORDS,
			"kit": {"weapon": "ji_fine", "ranged": "shenbi_xbow", "close": {"weapon": "dao_fine", "shield": "inf_shield"}, "over": HONGYI_OVER}, "armor": A_HONGYI_FOOT,
			"physique": 8, "prof": {"one_hand": 100, "polearm": 110, "crossbow": 110}, "skills": {"run": 5, "shield": 6, "power": 8}, "upgrades": []},
		# 騎兵：先用硬弓射幾箭，收弓平舉騎槍衝鋒，之後換刀盾。近戰比 E 國艾森哈特重裝騎士弱一點
		{"id": "b_hongyi_rider", "name": "鴻翼驍騎", "look": "b_hongyi_rider", "line": "cavalry", "tier": 4, "start": true, "lord_only": WALL_LORDS,
			"kit": {"lance": "lance_fine", "weapon": "cav_sword", "shield": "cav_fine", "ranged": "cav_hard_bow", "over": HONGYI_CAV_OVER}, "armor": A_HONGYI_CAV,
			"horse": "royal_horse_b_hongyi", "tags": ["avoid_spears"],
			"physique": 9, "prof": {"one_hand": 120, "polearm": 120, "bow": 130},
			"skills": {"riding": 7, "archery": 7, "horse_archery": 7, "shield": 7, "power": 8}, "upgrades": []},
	],
	"army": [
		# 第 4 階共 13 人，從第 2 階的長槍兵、刀盾兵、弩兵扣（2026-12-27；第 3 階人數不變）
		["b_spearman", 8], ["b_heavy_spear", 11], ["b_elite_spear", 4], ["b_dao_shield", 4], ["b_heavy_dao", 6], ["b_elite_dao", 3], ["b_modao", 9], ["b_elite_modao", 3],
		["b_crossbow", 21], ["b_heavy_xbow", 8], ["b_elite_xbow", 3],
		["b_light_cav", 8], ["b_armored_cav", 8], ["b_elite_cav", 4],
	],
	# 領主自己的編成（選單的國家清單另外列出來；代號 "b:guhong"）。背嵬軍佔比：孤鴻 60%，長城派系其他領主 12%
	"lord_armies": [
		# size：別國帶 100 人時他帶幾人。Leo 2026-12-24：精兵多，帶 85 人（對 E 國 74 人：100 人全勝、85 人 14 勝 2 敗、80 人 6 勝 10 敗；這是背嵬 40% 時的量測）
		# Leo 2026-12-27：背嵬 40% → 60%，其中驍騎 7 成、戟衛 3 成（100 人裡 42＋18）；其他兵種照原本的比例縮
		{"id": "guhong", "name": "凌鎮嶽的軍團", "size": 85, "army": [
			["b_hongyi_guard", 18], ["b_hongyi_rider", 42],
			["b_heavy_spear", 8], ["b_heavy_dao", 8], ["b_modao", 4], ["b_crossbow", 9], ["b_heavy_xbow", 5], ["b_light_cav", 3], ["b_armored_cav", 3]]},
		{"id": "wall", "name": "長城領主的軍團", "army": [
			["b_hongyi_guard", 8], ["b_hongyi_rider", 4],
			["b_spearman", 10], ["b_heavy_spear", 11], ["b_dao_shield", 9], ["b_heavy_dao", 7], ["b_modao", 7],
			["b_crossbow", 21], ["b_heavy_xbow", 8], ["b_light_cav", 6], ["b_armored_cav", 6], ["b_elite_cav", 3]]},
		# 孤鴻的兩位親信（Leo 2026-12-25），背嵬各 20%（比長城派系其他領主多；佔比是我們先訂的）
		# 謝冬：騎兵 35%（Leo 2026-12-27，原本 40%），多是重騎，步兵當陣線
		{"id": "xiedong", "name": "謝冬的軍團", "army": [
			["b_hongyi_guard", 8], ["b_hongyi_rider", 12],
			["b_heavy_spear", 14], ["b_heavy_dao", 14], ["b_modao", 12], ["b_crossbow", 17],
			["b_light_cav", 5], ["b_armored_cav", 10], ["b_elite_cav", 8]]},
		# 許忠：弓弩為主、騎兵 25%，擅長防守
		{"id": "xuzhong", "name": "許忠的軍團", "army": [
			["b_hongyi_guard", 14], ["b_hongyi_rider", 6],
			["b_heavy_spear", 11], ["b_heavy_dao", 8], ["b_crossbow", 30], ["b_heavy_xbow", 12],
			["b_light_cav", 9], ["b_armored_cav", 7], ["b_elite_cav", 3]]},
		# 韓書（Leo 2026-12-27）：衝鋒型，步兵 50%、騎兵 30%、弓弩 20%，其中背嵬 20%（戟衛 12、驍騎 8）
		{"id": "hanshu", "name": "韓書的軍團", "army": [
			["b_hongyi_guard", 12], ["b_hongyi_rider", 8],
			["b_heavy_spear", 9], ["b_dao_shield", 7], ["b_heavy_dao", 10], ["b_modao", 12],
			["b_crossbow", 16], ["b_heavy_xbow", 4], ["b_light_cav", 5], ["b_armored_cav", 9], ["b_elite_cav", 8]]},
	],
}
