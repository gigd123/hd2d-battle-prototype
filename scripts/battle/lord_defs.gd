class_name LordDefs
## 五國國王與有名字的領主（2026-12-24）：外型、坐騎、用哪個兵種當底。名單與所在地照大地圖的五國領主；名字都是暫定。
## 外型零件在 tools/sprite_baker/lord_parts.gd，坐騎在 lord_tacks.gd，圖在 art/hd/look_l_*。設計都是暫定，等 Leo 看過。
## 數值完全等於底下的兵種（盔甲、武器、馬、熟練度），這裡只換外觀；領主自己的能力之後再定。
## 每位在 UnitDefs 多一個配置 "ld:<id>"（TroopTree.build_configs），不進兵種選單；戰鬥設定直接寫 loadout 就能放進軍隊，
## 那一隊有他的時候，電腦主將就是他（battle_morale.gd）。孤鴻的外型在 h_guhong（玩家可選的英雄），不在這張表。
##
## 國王的武器照 Leo 2026-12-24 的設定，用武器表現有的武器拼（C 國王 弓＋大劍、E 國王 劍＋盾，都沒有新武器或新數值）：
##   E 國王的重弩目前只背著（騎兵沒有裝填弩的動作）；D 國王的投擲矛也只背著（投擲斧照精銳狂戰士，會丟）。
## 大元帥、衛長風、赫洛德、希格麗德也照 Leo 2026-12-24 給的重要領主設定（取代艾德蒙、托倫、希爾達；衛長風換外型）。
##
## home = 第二批領主（2026-12-25，外型在 lord_parts_2.gd、開頭 v_）：駐守哪座第二批據點（TownLayouts.RECIPES）。這批據點還沒放上世界地圖，
##   所以不在 WorldDefs.FIVE_LORDS；放上去時照 home 填 seat、look 填 id 就會帶隊。
## troop 底子兵種；kit 用那個兵種的第幾組裝備（沒有隨機裝備的 = 0），或直接寫一組；horse 換外觀用的馬（數值跟原本那匹一樣）

const LORDS := [
	# A 騎士王國：都是重裝騎士，馬衣用自己的家色
	{"id": "a_king", "fac": "a", "name": "奧德里克", "title": "國王", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_king"},
	{"id": "a_grant", "fac": "a", "name": "葛蘭特", "title": "伯爵", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_grant"},
	{"id": "a_marshal", "fac": "a", "name": "雷恩哈特", "title": "大元帥", "troop": "a_heavy_knight", "kit": 3, "horse": "royal_horse_a_marshal"},
	{"id": "a_hesser", "fac": "a", "name": "海瑟", "title": "男爵", "troop": "a_heavy_knight", "kit": 4, "horse": "royal_horse_a_hesser"},
	{"id": "a_reynard", "fac": "a", "name": "雷納德", "title": "男爵", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_reynard"},
	{"id": "a_corwin", "fac": "a", "name": "柯文", "title": "男爵", "troop": "a_heavy_knight", "kit": 5, "horse": "royal_horse_a_corwin"},
	{"id": "a_edwin", "fac": "a", "name": "艾德溫", "title": "子爵", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_edwin"},
	{"id": "a_marcel", "fac": "a", "name": "馬塞爾", "title": "男爵", "troop": "a_crossbow", "kit": 0, "home": "a_town_port"},
	{"id": "a_gerwin", "fac": "a", "name": "葛爾文", "title": "男爵", "troop": "a_heavy_knight", "kit": 4, "horse": "royal_horse_a_gerwin", "home": "a_town_silver"},
	{"id": "a_rupert", "fac": "a", "name": "魯珀特", "title": "男爵", "troop": "a_heavy_inf", "kit": 0, "home": "a_castle_moat"},
	{"id": "a_beaumont", "fac": "a", "name": "博蒙", "title": "子爵", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_beaumont", "home": "a_castle_vine"},
	{"id": "a_deane", "fac": "a", "name": "狄恩", "title": "男爵", "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_deane", "home": "a_castle_cross"},
	{"id": "a_ashlin", "fac": "a", "name": "艾許林", "title": "男爵", "troop": "a_archer", "kit": 0, "home": "a_castle_falls"},
	{"id": "a_oswin", "fac": "a", "name": "奧斯溫", "title": "男爵", "troop": "a_spearman", "kit": 0, "home": "a_castle_coast"},
	# B 東方帝國
	{"id": "b_emperor", "fac": "b", "name": "陸承衍", "title": "皇帝", "troop": "b_elite_cav", "kit": 0, "horse": "heavy_horse_b_emperor"},
	{"id": "b_heshuo", "fac": "b", "name": "賀朔", "title": "將軍", "troop": "b_elite_cav", "kit": 0},
	{"id": "b_shenyue", "fac": "b", "name": "沈嶽", "title": "將軍", "troop": "b_hongyi_rider", "kit": 0},
	{"id": "b_cao", "fac": "b", "name": "曹令則", "title": "節度使", "troop": "b_heavy_dao", "kit": 0},
	{"id": "b_wei", "fac": "b", "name": "衛長風", "title": "將軍", "troop": "b_modao", "kit": 0},
	{"id": "b_shi", "fac": "b", "name": "石崇山", "title": "將軍", "troop": "b_heavy_spear", "kit": 0},
	{"id": "b_suheng", "fac": "b", "name": "蘇衡", "title": "太守", "troop": "b_strongbow", "kit": 0, "home": "b_town_terrace"},
	{"id": "b_fang", "fac": "b", "name": "方仲和", "title": "漕運使", "troop": "b_heavy_xbow", "kit": 0, "home": "b_town_canal"},
	{"id": "b_hanlie", "fac": "b", "name": "韓烈", "title": "將軍", "troop": "b_heavy_spear", "kit": 0, "home": "b_castle_ridge"},
	{"id": "b_zhou", "fac": "b", "name": "周巨川", "title": "都督", "troop": "b_heavy_dao", "kit": 0, "home": "b_castle_isle"},
	{"id": "b_huoyuan", "fac": "b", "name": "霍遠", "title": "將軍", "troop": "b_light_cav", "kit": 0, "home": "b_castle_desert"},
	{"id": "b_pei", "fac": "b", "name": "裴玄度", "title": "統領", "troop": "b_elite_cav", "kit": 0, "home": "b_castle_palace"},
	{"id": "b_xue", "fac": "b", "name": "薛鎮", "title": "將軍", "troop": "b_modao", "kit": 0, "home": "b_castle_lock"},
	# C 雪國
	{"id": "c_king", "fac": "c", "name": "伊瓦爾", "title": "國王", "troop": "c_noble_knight", "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_greatsword"}, "horse": "heavy_horse_c_king"},
	{"id": "c_haakon", "fac": "c", "name": "哈康", "title": "領主", "troop": "c_noble_knight", "kit": 0},
	{"id": "c_herold", "fac": "c", "name": "赫洛德", "title": "部落領袖", "troop": "c_elite_guard", "kit": {"weapon": "axe_hl", "shield": "large_shield"}},
	{"id": "c_signe", "fac": "c", "name": "西格妮", "title": "部落領主", "troop": "c_elite_guard", "kit": 0},
	{"id": "c_elin", "fac": "c", "name": "艾琳", "title": "部落領主", "troop": "c_snow_deer", "kit": 0},
	{"id": "c_rodmar", "fac": "c", "name": "羅德馬", "title": "伯爵", "troop": "c_noble_knight", "kit": 0},
	{"id": "c_ulfar", "fac": "c", "name": "烏爾法", "title": "部落領主", "troop": "c_bear", "kit": 1},
	{"id": "c_usha", "fac": "c", "name": "烏莎", "title": "部落領主", "troop": "c_ranger", "kit": 0, "home": "c_town_spring"},
	{"id": "c_adalbert", "fac": "c", "name": "阿達爾貝", "title": "伯爵", "troop": "c_noble_knight", "kit": 0, "home": "c_castle_isle"},
	{"id": "c_torben", "fac": "c", "name": "托爾本", "title": "部落領主", "troop": "c_elite_guard", "kit": 0, "home": "c_castle_cliff"},
	{"id": "c_naima", "fac": "c", "name": "奈瑪", "title": "部落領主", "troop": "c_infantry", "kit": 0, "home": "c_castle_bay"},
	{"id": "c_jorg", "fac": "c", "name": "尤爾格", "title": "部落領主", "troop": "c_reindeer_scout", "kit": 0, "home": "c_castle_ring"},
	# D 重步兵王國
	{"id": "d_chief", "fac": "d", "name": "烏洛克", "title": "國王", "troop": "d_elite_berserker", "kit": 0},
	{"id": "d_ragn", "fac": "d", "name": "拉格恩", "title": "酋長", "troop": "d_clan_rider", "kit": 0},
	{"id": "d_branka", "fac": "d", "name": "布蘭卡", "title": "酋長", "troop": "d_berserker", "kit": 3},
	{"id": "d_gorm", "fac": "d", "name": "戈爾姆", "title": "酋長", "troop": "d_elite_heavy", "kit": 0},
	{"id": "d_sigrid", "fac": "d", "name": "希格麗德", "title": "酋長", "troop": "d_elite_heavy", "kit": {"weapon": "sword_fine", "shield": "large_shield"}},
	{"id": "d_harvar", "fac": "d", "name": "哈爾瓦", "title": "酋長", "troop": "d_elite_archer", "kit": 2},
	{"id": "d_torkel", "fac": "d", "name": "托克爾", "title": "酋長", "troop": "d_heavy_javelin", "kit": 0},
	{"id": "d_halstein", "fac": "d", "name": "哈爾斯坦", "title": "酋長", "troop": "d_elite_heavy", "kit": 0, "home": "d_castle_ring"},
	{"id": "d_ingvi", "fac": "d", "name": "茵格薇", "title": "酋長", "troop": "d_sword_warrior", "kit": 0, "home": "d_castle_isle"},
	{"id": "d_eskil", "fac": "d", "name": "艾斯基爾", "title": "酋長", "troop": "d_elite_berserker", "kit": 0, "home": "d_castle_pass"},
	{"id": "d_gudmund", "fac": "d", "name": "古德蒙", "title": "親王", "troop": "d_elite_heavy", "kit": {"weapon": "sword_fine", "shield": "large_shield"}, "home": "d_castle_cape"},
	{"id": "d_runa", "fac": "d", "name": "茹娜", "title": "酋長", "troop": "d_elite_archer", "kit": 2, "home": "d_castle_falls"},
	# E 鋼鐵王國
	{"id": "e_king", "fac": "e", "name": "奧托卡", "title": "國王", "troop": "e_grand_knight", "kit": {"weapon": "cav_steel_master", "shield": "cav_steel"}, "horse": "steel_horse_king"},
	{"id": "e_matilda", "fac": "e", "name": "瑪蒂爾德", "title": "女伯爵", "troop": "e_royal_knight", "kit": 0},
	{"id": "e_konrad", "fac": "e", "name": "康拉德", "title": "伯爵", "troop": "e_royal_guard", "kit": 0},
]


static func of(fac_id: String) -> Array:
	return LORDS.filter(func(l: Dictionary) -> bool: return l["fac"] == fac_id)


static func config_id(lord_id: String) -> String:
	return "ld:" + lord_id


static func is_lord(loadout_id: String) -> bool:
	return loadout_id.begins_with("ld:")


static func full_name(l: Dictionary) -> String:
	return "%s %s" % [l["title"], l["name"]]


## 這位領主當成一個兵種時的資料：底子兵種複製一份，只留一組裝備，換外型與馬的外觀
static func troop_of(fac: Dictionary, l: Dictionary) -> Dictionary:
	var t: Dictionary = (fac["troops"][l["troop"]] as Dictionary).duplicate(true)
	t["kit"] = l["kit"] if l["kit"] is Dictionary else TroopTree.kits_of(t)[l["kit"]]
	t.erase("mix")
	t["look"] = ("v_" if l.has("home") else "l_") + str(l["id"])
	if l.has("horse"):
		t["horse"] = l["horse"]
	return t
