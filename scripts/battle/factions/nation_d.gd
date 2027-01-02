extends RefCounted
## D 斯卡德海姆王國（世界文明與軍事勢力設定 V0.2，2026-12-13；國名 2026-12-26 Leo 定案，兵種名暫定）。
## 文化參考日耳曼與凱爾特部族：部族戰士、盾牆、狂戰士。騎兵 C、步兵 S、遠程 B+。國力約大國的 80%。
## 第二輪（Leo 2026-12-13）：雙手斧兵、雙手劍兵、原本的狂戰士線拿掉；劍盾戰士分成重裝劍盾兵、狂戰士兩條線。
## 狂戰士武器每人隨機：雙手斧、雙手劍、長柄槌，或單手武器加盾（沒有狂暴）。投矛兵多一個重裝投矛兵。
## 狂戰士例外（Leo 2026-12-13 第三輪）：熟練度 110／130、體魄 8／10（生命 132／140）、近戰 7／8、投擲 6／7（狂戰士／精銳狂戰士；Leo 2026-12-28 調高、人數減少），比同階的兵高；
## 盔甲 45%／55%（Leo 2027-01-02）。每人帶 3 把投擲斧，衝鋒途中在中距離先丟。
## 所有步兵（含盾女）都帶投擲斧（Leo 2026-12-27）：一袋 5 把，投擲技能照階級自動給（TIER_RULES 的 skill：1～4 階 0／2／4／6）；
## 狂戰士、精銳狂戰士照上面的例外（6／7）。弓兵、投矛兵不是步兵線，不帶。
## 投擲斧三種（Leo 2026-12-28）：1～2 階投擲斧、3 階精製、4 階頂級，投矛照階級分三級，數值在 WeaponDefs；山貓騎士、盾女是三階，用精製。
## 投矛兵吃「投擲」技能（不吃弓術）。
## 遠程兵近身副武器（Leo 2026-12-16）：每人在 雙手斧、單手斧＋盾、單手劍＋盾、雙手劍 之中分配（比重相同，依序交錯不用亂數）；
## 拿雙手武器的多帶一袋箭（投矛手多帶一份投矛，kit 欄位 bags_add）。投矛丟完也拿同一把副武器（雙手的不帶盾）。

const BERSERKER := [
	{"weapon": "axe_ts", "w": 3, "throw": "throwing_axe_fine"},
	{"weapon": "greatsword", "w": 2, "throw": "throwing_axe_fine"},
	{"weapon": "mace_tl", "w": 2, "throw": "throwing_axe_fine"},
	{"weapon": "axe_hl", "shield": "small_shield", "w": 2, "throw": "throwing_axe_fine"},
]
## 步兵（Leo 2027-01-02）：每升一階，頭、身體、手、腳都比前一階好。狂戰士減傷輸同階重步兵、贏低一階的步兵，身體比劍盾戰士薄是刻意的
const A_INF2 := {"head": "light_helm", "body": "mail", "hands": "gloves", "legs": "boots"}                       # 42%
const A_INF3 := {"head": "helmet", "body": "heavy_pelt", "hands": "studded_gloves", "legs": "studded_greaves"}   # 53%
const A_INF4 := {"head": "great_helm", "body": "guard_mail", "hands": "gauntlets", "legs": "greaves"}            # 64%
## 遠程兵（Leo 2027-01-02）：同樣每階四個部位都變好；投矛兵要靠近才丟，比弓箭手厚
const A_JAV2 := {"head": "light_helm", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}               # 25%
const A_JAV3 := {"head": "helmet", "body": "long_mail", "hands": "studded_gloves", "legs": "boots"}              # 43%
const A_BOW2 := {"head": "thick_hood", "body": "red_tunic", "hands": "gloves", "legs": "leg_wraps"}              # 21%
const A_BOW3 := {"head": "light_helm", "body": "long_mail", "hands": "studded_gloves", "legs": "boots"}          # 41%
const A_NOBLE_CAV := {"head": "helmet", "body": "cav_mail", "hands": "studded_gloves", "legs": "studded_greaves"}   # 54%（貴族騎兵）
const A_WOLF := {"head": "helmet", "body": "wolf", "hands": "studded_gloves", "legs": "studded_greaves"}         # 45%
const A_MAIDEN := {"head": "helmet", "body": "maiden_armor", "hands": "studded_gloves", "legs": "studded_greaves"} # 53%
const ELITE_BERSERKER := [
	{"weapon": "axe_ts_fine", "w": 3, "throw": "throwing_axe_master"},
	{"weapon": "greatsword", "w": 2, "throw": "throwing_axe_master"},
	{"weapon": "mace_tl", "w": 2, "throw": "throwing_axe_master"},
	{"weapon": "axe_hl", "shield": "small_shield", "w": 2, "throw": "throwing_axe_master"},
]

## 盾女（Leo 2026-12-25）：領主希格麗德私兵裡的三階重裝步兵，獨立一條線。三種外觀混著站，兩種拿斧、一種拿劍
const SHIELDMAIDEN := [
	{"weapon": "axe_hl", "shield": "maiden_shield", "look": "s_maiden_axe", "throw": "throwing_axe_fine"},
	{"weapon": "sword", "shield": "maiden_shield", "look": "s_maiden_sword", "throw": "throwing_axe_fine"},
	{"weapon": "axe_hl", "shield": "maiden_shield", "look": "s_maiden_mask", "throw": "throwing_axe_fine"},
]

## 遠程兵近身副武器四種（第一組 = 原本的單手斧＋盾，主配置 id 不變）
const ARCHER_MIX := [
	{"weapon": "bow", "shield": "small_shield", "sidearm": "axe_hs"},
	{"weapon": "bow", "sidearm": "axe_ts", "bags_add": 1},
	{"weapon": "bow", "shield": "small_shield", "sidearm": "sword"},
	{"weapon": "bow", "sidearm": "greatsword", "bags_add": 1},
]
const ELITE_ARCHER_MIX := [
	{"weapon": "bow_strong", "shield": "small_shield", "sidearm": "axe_hs"},
	{"weapon": "bow_strong", "sidearm": "axe_ts", "bags_add": 1},
	{"weapon": "bow_strong", "shield": "small_shield", "sidearm": "sword"},
	{"weapon": "bow_strong", "sidearm": "greatsword", "bags_add": 1},
]
## 投矛手：丟完拿副武器（雙手的不帶盾）
const SKIRMISHER_MIX := [
	{"weapon": "javelin_crude", "shield": "small_shield", "sidearm": "axe_hs", "spent": {"weapon": "axe_hs", "shield": "small_shield"}},
	{"weapon": "javelin_crude", "sidearm": "axe_ts", "bags_add": 1, "spent": {"weapon": "axe_ts", "shield": "none"}},
	{"weapon": "javelin_crude", "shield": "small_shield", "sidearm": "sword", "spent": {"weapon": "sword", "shield": "small_shield"}},
	{"weapon": "javelin_crude", "sidearm": "greatsword", "bags_add": 1, "spent": {"weapon": "greatsword", "shield": "none"}},
]
const JAVELIN_MIX := [
	{"weapon": "javelin", "shield": "small_shield", "sidearm": "axe_hs", "spent": {"weapon": "axe_hl", "shield": "small_shield"}},
	{"weapon": "javelin", "sidearm": "axe_ts", "bags_add": 1, "spent": {"weapon": "axe_ts", "shield": "none"}},
	{"weapon": "javelin", "shield": "small_shield", "sidearm": "sword", "spent": {"weapon": "sword", "shield": "small_shield"}},
	{"weapon": "javelin", "sidearm": "greatsword", "bags_add": 1, "spent": {"weapon": "greatsword", "shield": "none"}},
]
const HEAVY_JAVELIN_MIX := [
	{"weapon": "javelin_fine", "shield": "large_shield", "sidearm": "axe_hl", "spent": {"weapon": "axe_hl", "shield": "large_shield"}},
	{"weapon": "javelin_fine", "sidearm": "axe_ts", "bags_add": 1, "spent": {"weapon": "axe_ts", "shield": "none"}},
	{"weapon": "javelin_fine", "shield": "large_shield", "sidearm": "sword", "spent": {"weapon": "sword", "shield": "large_shield"}},
	{"weapon": "javelin_fine", "sidearm": "greatsword", "bags_add": 1, "spent": {"weapon": "greatsword", "shield": "none"}},
]

const FACTION := {
	"id": "d",
	"name": "斯卡德海姆王國",
	"short": "斯卡德海姆",
	"desc": "步兵是全軍核心（步兵 S）：盾牆重步兵正面極硬，狂戰士負責突擊。弓與投矛不錯（遠程 B+），騎兵只有少量貴族（騎兵 C）。",
	"own_tree": true,
	"flag": {"base": Color(0.72, 0.52, 0.22), "ink": Color(0.30, 0.06, 0.06)},      # 旗面底色、家徽顏色（只管畫面）
	# 攻城時電腦留幾成爬梯步兵在城外，等城門破了再衝進去（2026-12-28；步兵佔六成、騎兵很少，全部爬梯的話城門破之前就死光）
	"siege_hold": 0.5,
	# 地形移動倍率（2026-12-18 Leo：國家 × 地形表，依兵種原屬國家；沒寫的地形照地形預設；雪地特殊兵種另算，見兵種的 snow）。
	# 鍵 = 地形（plains、hills、forest、river、snow），值 = 取代地形本身的地面倍率：foot 步兵、弓兵，cav 騎兵。目前只填雪地
	"terrain_speed": {"snow": {"foot": 0.85, "cav": 0.78}},
	"add": [
		# --- 步兵線（部族戰士起點）---
		{"id": "d_tribal", "name": "斯卡德海姆部族戰士", "look": "d_tribal", "line": "infantry", "tier": 1, "kit": {"weapon": "sword", "shield": "small_shield", "throw": "throwing_axe"}, "armor": TroopTree.A_SHOES,
			"upgrades": ["d_sword_warrior"]},
		{"id": "d_sword_warrior", "name": "斯卡德海姆劍盾戰士", "look": "d_sword_warrior", "line": "infantry", "tier": 2, "kit": {"weapon": "sword", "shield": "inf_shield", "throw": "throwing_axe"}, "armor": A_INF2,
			"upgrades": ["d_heavy_sword", "d_berserker"]},
		{"id": "d_heavy_sword", "name": "斯卡德海姆重裝劍盾兵", "look": "d_heavy_sword", "line": "infantry", "tier": 3, "kit": {"weapon": "axe_hl", "shield": "large_shield", "throw": "throwing_axe_fine"}, "armor": A_INF3,
			"tags": ["shield_advance"], "upgrades": ["d_elite_heavy"]},
		{"id": "d_elite_heavy", "name": "斯卡德海姆精銳重裝步兵", "look": "d_elite_heavy", "line": "infantry", "tier": 4, "kit": {"weapon": "axe_hl", "shield": "large_shield", "throw": "throwing_axe_master"}, "armor": A_INF4,
			"tags": ["shield_advance"], "upgrades": []},
		{"id": "d_berserker", "name": "狂戰士", "look": "d_berserker", "line": "infantry", "tier": 3, "mix": BERSERKER, "armor": A_WOLF,
			"prof_level": 110, "physique": 8, "skills": {"power": 7, "throwing": 6}, "tags": ["assault"], "upgrades": ["d_elite_berserker"]},
		{"id": "d_elite_berserker", "name": "精銳狂戰士", "look": "d_elite_berserker", "line": "infantry", "tier": 4, "mix": ELITE_BERSERKER, "armor": TroopTree.A_BERSERKER,
			"prof_level": 130, "physique": 10, "skills": {"power": 8, "throwing": 7}, "tags": ["assault"], "upgrades": []},
		# --- 盾女：獨立線，只有希格麗德的私兵有；不進國家預設軍團 ---
		{"id": "d_shieldmaiden", "name": "盾女", "look": "s_maiden_axe", "line": "infantry", "tier": 3, "start": true, "lord_only": "希格麗德",
			"mix": SHIELDMAIDEN, "armor": A_MAIDEN, "skills": {"shield": 6}, "tags": ["shield_advance"],
			"origin": "希格麗德的私兵（不從民兵開始，沒有更高階）", "upgrades": []},
		# --- 遠程線（部族投射兵起點）：近身副武器四種（見檔頭）---
		{"id": "d_skirmisher", "name": "斯卡德海姆部族投射兵", "look": "d_skirmisher", "line": "archer", "tier": 1, "armor": TroopTree.A_SHOES,
			"mix": SKIRMISHER_MIX,
			"upgrades": ["d_javelin", "d_archer"]},
		{"id": "d_javelin", "name": "斯卡德海姆投矛兵", "look": "d_javelin", "line": "archer", "tier": 2, "armor": A_JAV2,
			"mix": JAVELIN_MIX,
			"upgrades": ["d_heavy_javelin"]},
		{"id": "d_heavy_javelin", "name": "斯卡德海姆重裝投矛兵", "look": "d_heavy_javelin", "line": "archer", "tier": 3, "armor": A_JAV3,
			"mix": HEAVY_JAVELIN_MIX,
			"upgrades": []},
		{"id": "d_archer", "name": "斯卡德海姆弓箭手", "look": "d_archer", "line": "archer", "tier": 2, "mix": ARCHER_MIX, "armor": A_BOW2,
			"upgrades": ["d_elite_archer"]},
		{"id": "d_elite_archer", "name": "斯卡德海姆精銳弓箭手", "look": "d_elite_archer", "line": "archer", "tier": 3, "mix": ELITE_ARCHER_MIX,
			"armor": A_BOW3, "upgrades": []},
		# --- 騎兵線：只有一階（Leo 2026-12-24），少量貴族，直接從第 2 階起；騎兵劍＋盾、不拿騎槍。防具跟第 3 階步兵一樣厚，弱在馬與騎術（Leo 2027-01-02）---
		# 招募金錢還沒做；之後費用訂得比其他國家的第 2 階騎兵略低
		{"id": "d_clan_rider", "name": "斯卡德海姆貴族騎兵", "look": "d_light_cav", "line": "cavalry", "tier": 2, "start": true, "kit": {"weapon": "cav_sword", "shield": "cav_shield"},
			"armor": A_NOBLE_CAV, "horse": "hunter_d", "tags": ["avoid_spears"], "origin": "貴族（不從民兵開始，沒有更高階）", "upgrades": []},
		# 山貓騎士（Leo 2026-12-27）：貓爪團五位領主的私兵，D 國唯一的重騎兵。長柄單手斧＋大盾，不拿騎槍，衝近時先丟斧（兩袋 10 把，馬上丟、攻城不丟）。
		# 裝甲 62%（2026-12-27 是 60%，2027-01-02 胸甲 +2）、馬甲 25% 是 Leo 給的數字，直接寫在 over。落馬後沒丟完的斧頭照樣能丟
		{"id": "d_lynx", "name": "山貓騎士", "look": "y_d_lynx", "line": "cavalry", "tier": 3, "start": true, "lord_only": "貓爪團的領主",
			"kit": {"weapon": "lynx_axe", "shield": "cav_large", "throw": "throwing_axe_fine", "bags_add": 1, "over": {"armor_reduce": 0.62}},
			"armor": TroopTree.A_LYNX, "horse": "barded_horse_d", "tags": ["avoid_spears"], "origin": "貓爪團領主的私兵（不從民兵開始，沒有更高階）", "upgrades": []},
	],
	# 三階以上 35%（Leo 2026-12-28；全部步兵帶投擲斧之前是 56%，中間降到三成）。狂戰士 6、2 名也是 Leo 定的
	"army": [
		["d_sword_warrior", 33], ["d_heavy_sword", 15], ["d_elite_heavy", 6], ["d_berserker", 6], ["d_elite_berserker", 2],
		["d_javelin", 14], ["d_heavy_javelin", 3], ["d_archer", 14], ["d_elite_archer", 3],
		["d_clan_rider", 4],
	],
	"lord_armies": [
		# 盾女約佔三分之一（Leo 2026-12-25），其餘照國家預設軍團的比例
		{"id": "sigrid", "name": "希格麗德的私兵", "army": [
			["d_shieldmaiden", 33],
			["d_sword_warrior", 25], ["d_heavy_sword", 8], ["d_elite_heavy", 3], ["d_berserker", 4], ["d_elite_berserker", 1],
			["d_javelin", 10], ["d_heavy_javelin", 2], ["d_archer", 9], ["d_elite_archer", 2],
			["d_clan_rider", 3]]},
		# 貓爪團（Leo 2026-12-27）：五位領主各帶兩成到三成五騎兵，其中大多是山貓騎士，其餘照國家預設軍團的比例
		{"id": "lynx35", "name": "貓爪團（騎兵 35%）", "army": [
			["d_lynx", 30], ["d_clan_rider", 5],
			["d_sword_warrior", 26], ["d_heavy_sword", 8], ["d_elite_heavy", 3], ["d_berserker", 4], ["d_elite_berserker", 1],
			["d_javelin", 10], ["d_heavy_javelin", 2], ["d_archer", 10], ["d_elite_archer", 1]]},
		{"id": "lynx25", "name": "貓爪團（騎兵 25%）", "army": [
			["d_lynx", 21], ["d_clan_rider", 4],
			["d_sword_warrior", 30], ["d_heavy_sword", 8], ["d_elite_heavy", 3], ["d_berserker", 5], ["d_elite_berserker", 2],
			["d_javelin", 12], ["d_heavy_javelin", 2], ["d_archer", 11], ["d_elite_archer", 2]]},
		{"id": "lynx20", "name": "貓爪團（騎兵 20%）", "army": [
			["d_lynx", 17], ["d_clan_rider", 3],
			["d_sword_warrior", 32], ["d_heavy_sword", 10], ["d_elite_heavy", 3], ["d_berserker", 5], ["d_elite_berserker", 2],
			["d_javelin", 12], ["d_heavy_javelin", 2], ["d_archer", 12], ["d_elite_archer", 2]]},
	],
}
