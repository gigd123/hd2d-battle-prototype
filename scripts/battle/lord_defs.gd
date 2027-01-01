class_name LordDefs
## 五國國王與有名字的領主（2026-12-24）：外型、坐騎、用哪個兵種當底。名單與所在地照大地圖的五國領主；名字都是暫定。
## 外型零件在 tools/sprite_baker/lord_parts.gd，坐騎在 lord_tacks.gd，圖在 art/hd/look_l_*。設計都是暫定，等 Leo 看過。
## 數值等於底下的兵種（盔甲、武器、馬、熟練度），這裡只換外觀與血量；領主自己的能力之後再定。
## hp = 上戰場時自己的血量（馬另外算），野戰、街道、攻城都一樣（Leo 2026-12-31）：先照底子兵種（100 × 體魄）的 2 倍算好填進來，
##   要調哪一位就直接改他那一格。換底子兵種時血量不會自己變。
## 每位在 UnitDefs 多一個配置 "ld:<id>"（TroopTree.build_configs），不進兵種選單；戰鬥設定直接寫 loadout 就能放進軍隊，
## 那一隊有他的時候，電腦主將就是他（battle_morale.gd）。凌鎮嶽的外型跟玩家可選的英雄同一個模型（h_guhong）。
##
## 國王的武器照 Leo 2026-12-24 的設定，用武器表現有的武器拼（C 國王 弓＋大劍、E 國王 劍＋盾，都沒有新武器或新數值）：
##   E 國王的重弩目前只背著（騎兵沒有裝填弩的動作）；D 國王的投擲矛也只背著（投擲斧照精銳狂戰士，會丟）。
## 大元帥、衛長風、赫洛德、希格麗德也照 Leo 2026-12-24 給的重要領主設定（取代艾德蒙、托倫、希爾達；衛長風換外型）。
##
## look = 補齊 77 位的領主（2026-12-25，外型在 lord_parts_3.gd、開頭 w_）：還沒決定駐守哪裡，也還沒放上世界地圖。
##   village = 只有村莊、沒有城的小領主（平時在村裡，國王召集才出來；帶兵量照 Leo 2026-12-25 給的各國表，比城堡領主少）。
## 愛德華、謝冬、許忠是 Leo 2026-12-25 指定的：謝冬、許忠是孤鴻的親信（帶鴻翼背嵬），謝冬馬上用開山斧、許忠帶刀與藏在背後的騎弩；
##   三位都有自己的部隊編成（國家檔 lord_armies：a:edward、b:xiedong、b:xuzhong）。
## tribe = 境外蠻族的 25 位領主（2026-12-25，外型在 lord_parts_4.gd、開頭 x_）：屬於 18 個部落（TribeFlags.TRIBES）的哪一個，每個部落一位首領。
##   leader = 蠻族聯盟的盟主（只有一位，鐵角部的莫拉戈，暫定）。還沒放上世界地圖。
## home = 第二批領主（2026-12-25，外型在 lord_parts_2.gd、開頭 v_）：駐守哪座第二批據點（TownLayouts.RECIPES）。這批據點還沒放上世界地圖，
##   所以不在 WorldDefs.FIVE_LORDS；放上去時照 home 填 seat、look 填 id 就會帶隊。
## epithet = 稱號（Leo 2026-12-27，寫成「山貓」本特）；reserve = 讓位的領主，不在世界地圖，留著以後用。
## prof、skills = 自己的武器熟練度與技能點數，只寫跟底子兵種不同的（目前只有凌鎮嶽）。血量仍看 hp，體魄不會再加上去。
## own = 哪幾項數值不照底子兵種（只有「小馬」馬格努斯的馬、「蠻牛」福爾克的重甲）。
## D 國領主的頭銜是雅爾（男女同，國王除外）；只有一座村的小領主是頭人，貓爪團的托爾瓦例外，也稱雅爾。
## troop 底子兵種；kit 用那個兵種的第幾組裝備（沒有隨機裝備的 = 0），或直接寫一組；horse 換外觀用的馬（數值跟原本那匹一樣）

const LORDS := [
	# A 瓦爾德馬克王國：都是重裝騎士，馬衣用自己的家色
	{"id": "a_king", "fac": "a", "name": "奧德里克", "title": "國王", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_king"},
	{"id": "a_grant", "fac": "a", "name": "葛蘭特", "title": "伯爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_grant"},
	{"id": "a_marshal", "fac": "a", "name": "雷恩哈特", "title": "大元帥", "hp": 256, "troop": "a_heavy_knight", "kit": 3, "horse": "royal_horse_a_marshal"},
	{"id": "a_hesser", "fac": "a", "name": "海瑟", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 4, "horse": "royal_horse_a_hesser"},
	{"id": "a_reynard", "fac": "a", "name": "雷納德", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_reynard"},
	{"id": "a_corwin", "fac": "a", "name": "柯文", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 5, "horse": "royal_horse_a_corwin"},
	{"id": "a_edwin", "fac": "a", "name": "艾德溫", "title": "子爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_edwin"},
	{"id": "a_marcel", "fac": "a", "name": "馬塞爾", "title": "男爵", "hp": 216, "troop": "a_crossbow", "kit": 0, "home": "a_town_port", "reserve": true},
	{"id": "a_gerwin", "fac": "a", "name": "葛爾文", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 4, "horse": "royal_horse_a_gerwin", "home": "a_town_silver"},
	{"id": "a_rupert", "fac": "a", "name": "魯珀特", "title": "男爵", "hp": 240, "troop": "a_heavy_inf", "kit": 0, "home": "a_castle_moat"},
	{"id": "a_beaumont", "fac": "a", "name": "博蒙", "title": "子爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_beaumont", "home": "a_castle_vine"},
	{"id": "a_deane", "fac": "a", "name": "狄恩", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_deane", "home": "a_castle_cross"},
	{"id": "a_ashlin", "fac": "a", "name": "艾許林", "title": "男爵", "hp": 216, "troop": "a_archer", "kit": 0, "home": "a_castle_falls"},
	{"id": "a_oswin", "fac": "a", "name": "奧斯溫", "title": "男爵", "hp": 216, "troop": "a_spearman", "kit": 0, "home": "a_castle_coast"},
	{"id": "a_hobart", "fac": "a", "name": "霍巴特", "title": "子爵", "hp": 256, "troop": "a_heavy_knight", "kit": 0, "horse": "royal_horse_a_hobart", "look": "w_a_hobart", "reserve": true},
	{"id": "a_clement", "fac": "a", "name": "克萊門", "title": "子爵", "hp": 240, "troop": "a_heavy_inf", "kit": 0, "look": "w_a_clement"},
	{"id": "a_durand", "fac": "a", "name": "杜蘭", "title": "男爵", "hp": 256, "troop": "a_heavy_knight", "kit": 5, "horse": "royal_horse_a_durand", "look": "w_a_durand"},
	{"id": "a_edward", "fac": "a", "name": "愛德華", "epithet": "「疾風」", "title": "男爵", "hp": 256, "troop": "a_gale", "kit": 0, "horse": "gale_horse_edward", "look": "w_a_edward"},
	# 克里斯（Leo 2026-12-27）：30 到 35 歲，正直、冷靜，跟愛德華交情不錯；葛爾文的堂弟，鐵岩鎧甲用的是銀脈城的礦。中等的指揮、不錯的個人作戰能力
	{"id": "a_chris", "fac": "a", "name": "克里斯", "epithet": "「鐵岩」", "title": "男爵", "hp": 256, "troop": "a_ironrock", "kit": 0, "look": "k_a_chris"},
	# 謝弗（Leo 2026-12-31）：將近四十歲，務實冷靜，指揮型；跟愛德華、克里斯交好。武器中規中矩：騎槍衝鋒，之後用雙手劍，遇到弓弩換單手劍加騎兵盾
	{"id": "a_cheff", "fac": "a", "name": "謝弗", "title": "子爵", "hp": 256, "troop": "a_heavy_knight",
		"kit": {"lance": "lance_fine", "weapon": "cav_greatsword", "cover": {"weapon": "cav_sword", "shield": "cav_fine"}}, "horse": "royal_horse_a_cheff", "look": "z_a_cheff"},
	{"id": "a_alban", "fac": "a", "name": "奧爾本", "title": "騎士", "hp": 216, "troop": "a_swordsman", "kit": 0, "look": "w_a_alban", "village": true},
	{"id": "a_tobin", "fac": "a", "name": "托賓", "title": "騎士", "hp": 200, "troop": "a_squire", "kit": 0, "look": "w_a_tobin", "village": true},
	{"id": "a_jerome", "fac": "a", "name": "傑洛姆", "title": "騎士", "hp": 216, "troop": "a_light_cav", "kit": 0, "look": "w_a_jerome", "village": true},
	{"id": "a_wilbur", "fac": "a", "name": "威伯", "title": "莊園主", "hp": 216, "troop": "a_spearman", "kit": 0, "look": "w_a_wilbur", "village": true},
	{"id": "a_glenn", "fac": "a", "name": "葛倫", "title": "莊園主", "hp": 216, "troop": "a_crossbow", "kit": 0, "look": "w_a_glenn", "village": true},
	# B 承胤帝國
	{"id": "b_emperor", "fac": "b", "name": "陸承衍", "title": "皇帝", "hp": 240, "troop": "b_elite_cav", "kit": 0, "horse": "heavy_horse_b_emperor"},
	{"id": "b_heshuo", "fac": "b", "name": "賀朔", "title": "將軍", "hp": 240, "troop": "b_elite_cav", "kit": 0},
	# 凌鎮嶽（Leo 2026-12-31）：血量 300，用玩家操控的那個模型、孤鴻斬與震天弓。代號不加 b_，大地圖的性格、交情、統率、城主房間早就用 guhong
	{"id": "guhong", "fac": "b", "name": "凌鎮嶽", "epithet": "「孤鴻」", "title": "將軍", "hp": 300, "troop": "b_hongyi_rider",
		"kit": {"weapon": "cav_guhong_zhan", "ranged": "zhentian_bow_troop", "over": {"armor_reduce": 0.75}}, "look": "h_guhong",
		"prof": {"two_hand": 200, "bow": 190},
		"skills": {"power": 10, "shield": 10, "run": 7, "riding": 9, "physique": 10, "horse_archery": 8, "archery": 10}},      # 熟練度、技能也是 Leo 2026-12-31 定
	# 韓書（Leo 2026-12-27；原本叫沈淵，代號不改）：務實，會為國家著想但不死忠；主和、主戰兩派都不受重用，到長城才成為凌鎮嶽的親信。
	# 衝鋒型：馬上、步戰都用雙手巨錘，遇到弓弩改拿單手錘加盾
	{"id": "b_shenyue", "fac": "b", "name": "韓書", "title": "將軍", "hp": 272, "troop": "b_hongyi_rider",
		"kit": {"weapon": "cav_great_hammer", "cover": {"weapon": "cav_mace", "shield": "cav_fine"}, "over": {"armor_reduce": 0.75}}},
	{"id": "b_cao", "fac": "b", "name": "曹令則", "title": "節度使", "hp": 240, "troop": "b_heavy_dao", "kit": 0},
	{"id": "b_wei", "fac": "b", "name": "衛長風", "title": "將軍", "hp": 240, "troop": "b_modao", "kit": 0},
	{"id": "b_shi", "fac": "b", "name": "石崇山", "title": "將軍", "hp": 240, "troop": "b_heavy_spear", "kit": 0},
	{"id": "b_suheng", "fac": "b", "name": "蘇衡", "title": "太守", "hp": 216, "troop": "b_strongbow", "kit": 0, "home": "b_town_terrace"},
	{"id": "b_fang", "fac": "b", "name": "方仲和", "title": "漕運使", "hp": 240, "troop": "b_heavy_xbow", "kit": 0, "home": "b_town_canal"},
	{"id": "b_hanlie", "fac": "b", "name": "韓烈", "title": "將軍", "hp": 240, "troop": "b_heavy_spear", "kit": 0, "home": "b_castle_ridge"},
	{"id": "b_zhou", "fac": "b", "name": "周巨川", "title": "都督", "hp": 240, "troop": "b_heavy_dao", "kit": 0, "home": "b_castle_isle"},
	{"id": "b_huoyuan", "fac": "b", "name": "霍遠", "title": "將軍", "hp": 216, "troop": "b_light_cav", "kit": 0, "home": "b_castle_desert"},
	{"id": "b_pei", "fac": "b", "name": "裴玄度", "title": "統領", "hp": 240, "troop": "b_elite_cav", "kit": 0, "home": "b_castle_palace"},
	{"id": "b_xue", "fac": "b", "name": "薛鎮", "title": "將軍", "hp": 240, "troop": "b_modao", "kit": 0, "home": "b_castle_lock"},
	{"id": "b_gu", "fac": "b", "name": "顧行遠", "title": "刺史", "hp": 216, "troop": "b_dao_shield", "kit": 0, "look": "w_b_gu"},
	{"id": "b_qin", "fac": "b", "name": "秦牧野", "title": "將軍", "hp": 240, "troop": "b_elite_cav", "kit": 0, "look": "w_b_qin"},
	{"id": "b_xiedong", "fac": "b", "name": "謝冬", "title": "將軍", "hp": 272, "troop": "b_hongyi_rider", "kit": {"weapon": "cav_great_axe", "over": {"armor_reduce": 0.75}}, "horse": "royal_horse_b_xiedong", "look": "w_b_xiedong"},
	{"id": "b_xuzhong", "fac": "b", "name": "許忠", "title": "將軍", "hp": 272, "troop": "b_hongyi_rider", "kit": {"weapon": "cav_sword", "shield": "cav_fine", "ranged": "cav_xbow", "over": {"armor_reduce": 0.75}}, "look": "w_b_xuzhong"},
	{"id": "b_tian", "fac": "b", "name": "田大成", "title": "莊主", "hp": 216, "troop": "b_spearman", "kit": 0, "look": "w_b_tian", "village": true},
	{"id": "b_du", "fac": "b", "name": "杜九", "title": "寨主", "hp": 216, "troop": "b_light_cav", "kit": 0, "look": "w_b_du", "village": true},
	# 彭季楚（Leo 2026-12-31）：可招募的夥伴（WorldCompanions），還不是領主；先放在這裡，之後分封就能直接用。
	# 馬上用戟（平舉衝鋒、掄砍都是同一把），另外帶騎兵大劍，馬上步戰都由 AI 換，不帶遠程武器
	{"id": "b_pengjichu", "fac": "b", "name": "彭季楚", "title": "游俠", "hp": 240, "troop": "b_elite_cav", "kit": {"lance": "lance_heavy", "weapon": "cav_ji", "second": "cav_greatsword"}, "look": "z_b_pengjichu", "reserve": true},
	# C 伊斯卡爾王國
	{"id": "c_king", "fac": "c", "name": "伊瓦爾", "title": "國王", "hp": 256, "troop": "c_noble_knight", "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_greatsword", "over": {"armor_reduce": 0.67}}, "horse": "heavy_horse_c_king"},
	{"id": "c_haakon", "fac": "c", "name": "哈康", "title": "領主", "hp": 256, "troop": "c_noble_knight", "kit": 0},
	{"id": "c_herold", "fac": "c", "name": "赫洛德", "title": "部落領袖", "hp": 256, "troop": "c_elite_guard", "kit": {"weapon": "axe_hl", "shield": "large_shield"}},
	{"id": "c_signe", "fac": "c", "name": "西格妮", "title": "部落領主", "hp": 256, "troop": "c_elite_guard", "kit": 0},
	{"id": "c_elin", "fac": "c", "name": "艾琳", "title": "部落領主", "hp": 240, "troop": "c_snow_deer", "kit": 0},
	{"id": "c_rodmar", "fac": "c", "name": "羅德馬", "title": "伯爵", "hp": 256, "troop": "c_noble_knight", "kit": 0},
	{"id": "c_ulfar", "fac": "c", "name": "烏爾法", "title": "部落領主", "hp": 216, "troop": "c_bear", "kit": 1},
	{"id": "c_usha", "fac": "c", "name": "烏莎", "title": "部落領主", "hp": 216, "troop": "c_ranger", "kit": 0, "home": "c_town_spring"},
	{"id": "c_adalbert", "fac": "c", "name": "阿達爾貝", "title": "伯爵", "hp": 256, "troop": "c_noble_knight", "kit": 0, "home": "c_castle_isle"},
	{"id": "c_torben", "fac": "c", "name": "托爾本", "title": "男爵", "hp": 256, "troop": "c_elite_guard", "kit": 0, "home": "c_castle_cliff", "reserve": true},
	{"id": "c_naima", "fac": "c", "name": "奈瑪", "title": "部落領主", "hp": 216, "troop": "c_infantry", "kit": 0, "home": "c_castle_bay"},
	{"id": "c_jorg", "fac": "c", "name": "尤爾格", "title": "男爵", "hp": 240, "troop": "c_knight", "kit": 0, "home": "c_castle_ring"},
	# 泰特（Leo 2026-12-31）：務實溫厚的胖大貴族，跟雪境部落的領主也處得來。騎馬拿雙手斧，遠的時候先射弩
	{"id": "c_ttt1619", "fac": "c", "name": "泰特", "title": "男爵", "hp": 256, "troop": "c_noble_knight",
		"kit": {"weapon": "cav_great_axe", "ranged": "cav_xbow", "foot_ranged": "cav_xbow", "over": {"armor_reduce": 0.67}}, "look": "z_c_ttt1619"},
	{"id": "c_anselm", "fac": "c", "name": "安塞姆", "title": "騎士", "hp": 200, "troop": "c_light_cav", "kit": 0, "look": "w_c_anselm", "village": true},
	{"id": "c_tibor", "fac": "c", "name": "提伯", "title": "騎士", "hp": 216, "troop": "c_cav", "kit": 0, "look": "w_c_tibor", "village": true},
	{"id": "c_herbert", "fac": "c", "name": "赫伯", "title": "騎士", "hp": 240, "troop": "c_heavy_inf", "kit": 1, "look": "w_c_herbert", "village": true},
	# D 斯卡德海姆王國
	{"id": "d_chief", "fac": "d", "name": "烏洛克", "title": "國王", "hp": 280, "troop": "d_elite_berserker", "kit": 0},
	{"id": "d_branka", "fac": "d", "name": "布蘭卡", "title": "雅爾", "hp": 264, "troop": "d_berserker", "kit": 3},
	{"id": "d_gorm", "fac": "d", "name": "戈爾姆", "title": "雅爾", "hp": 256, "troop": "d_elite_heavy", "kit": 0},
	{"id": "d_sigrid", "fac": "d", "name": "希格麗德", "title": "雅爾", "hp": 256, "troop": "d_elite_heavy", "kit": {"weapon": "sword_fine", "shield": "large_shield"}},
	{"id": "d_harvar", "fac": "d", "name": "哈爾瓦", "title": "雅爾", "hp": 240, "troop": "d_elite_archer", "kit": 2},
	{"id": "d_halstein", "fac": "d", "name": "哈爾斯坦", "title": "雅爾", "hp": 256, "troop": "d_elite_heavy", "kit": 0, "home": "d_castle_ring"},
	{"id": "d_ingvi", "fac": "d", "name": "茵格薇", "title": "雅爾", "hp": 216, "troop": "d_sword_warrior", "kit": 0, "home": "d_castle_isle"},
	{"id": "d_runa", "fac": "d", "name": "茹娜", "title": "雅爾", "hp": 240, "troop": "d_elite_archer", "kit": 2, "home": "d_castle_falls"},
	{"id": "d_oddny", "fac": "d", "name": "歐妮", "title": "頭人", "hp": 240, "troop": "d_heavy_javelin", "kit": 0, "look": "w_d_oddny", "village": true},
	# 貓爪團（Leo 2026-12-27）：以本特為首的五位領主，私兵是山貓騎士。外型在 lynx_parts.gd
	{"id": "d_bengt", "fac": "d", "name": "本特", "epithet": "「山貓」", "title": "雅爾", "hp": 240, "troop": "d_lynx", "kit": {"weapon": "cav_sword", "shield": "cav_fine", "ranged": "cav_xbow", "over": {"armor_reduce": 0.60}}, "look": "y_d_bengt"},
	{"id": "d_jorn", "fac": "d", "name": "尤恩", "epithet": "「睡熊」", "title": "雅爾", "hp": 240, "troop": "d_heavy_javelin", "kit": 0, "look": "y_d_jorn"},
	{"id": "d_magnus", "fac": "d", "name": "馬格努斯", "epithet": "「小馬」", "title": "雅爾", "hp": 240, "troop": "d_lynx", "kit": {"weapon": "horse_bow_fine", "sidearm": "cav_greatsword", "over": {"armor_reduce": 0.60}}, "horse": "folke_horse", "look": "y_d_magnus", "own": ["horse"]},
	{"id": "d_folke", "fac": "d", "name": "福爾克", "epithet": "「蠻牛」", "title": "雅爾", "hp": 280, "troop": "d_elite_berserker", "kit": {"weapon": "axe_ts_fine", "throw": "throwing_axe_master", "over": {"armor_reduce": 0.65}}, "look": "y_d_folke", "own": ["armor_reduce"]},
	{"id": "d_torvald", "fac": "d", "name": "托爾瓦", "epithet": "「金雞」", "title": "雅爾", "hp": 240, "troop": "d_lynx", "kit": {"weapon": "cav_axe", "shield": "cav_large", "over": {"armor_reduce": 0.60}}, "look": "y_d_torvald", "village": true},
	# 2026-12-27 讓位給貓爪團的五位：不在世界地圖上，資料與外型留著，以後可能當 NPC（Leo）
	{"id": "d_ragn", "fac": "d", "name": "拉格恩", "title": "雅爾", "hp": 216, "troop": "d_clan_rider", "kit": 0, "reserve": true},
	{"id": "d_torkel", "fac": "d", "name": "托克爾", "title": "雅爾", "hp": 240, "troop": "d_heavy_javelin", "kit": 0, "reserve": true},
	{"id": "d_eskil", "fac": "d", "name": "艾斯基爾", "title": "雅爾", "hp": 280, "troop": "d_elite_berserker", "kit": 0, "home": "d_castle_pass", "reserve": true},
	{"id": "d_gudmund", "fac": "d", "name": "古德蒙", "title": "雅爾", "hp": 256, "troop": "d_elite_heavy", "kit": {"weapon": "sword_fine", "shield": "large_shield"}, "home": "d_castle_cape", "reserve": true},
	{"id": "d_sven", "fac": "d", "name": "斯文", "title": "頭人", "hp": 240, "troop": "d_heavy_sword", "kit": 0, "look": "w_d_sven", "village": true, "reserve": true},
	# E 艾森哈特王國
	{"id": "e_king", "fac": "e", "name": "奧托卡", "title": "國王", "hp": 264, "troop": "e_grand_knight", "kit": {"weapon": "cav_steel_master", "shield": "cav_steel"}, "horse": "steel_horse_king"},
	{"id": "e_matilda", "fac": "e", "name": "瑪蒂爾德", "title": "女伯爵", "hp": 256, "troop": "e_royal_knight", "kit": 0},
	{"id": "e_konrad", "fac": "e", "name": "康拉德", "title": "伯爵", "hp": 256, "troop": "e_royal_guard", "kit": 0},
	{"id": "e_rudolf", "fac": "e", "name": "魯道夫", "title": "男爵", "hp": 240, "troop": "e_heavy_inf", "kit": 0, "look": "w_e_rudolf"},
	{"id": "e_greta", "fac": "e", "name": "葛蕾塔", "title": "騎士", "hp": 216, "troop": "e_elite_xbow", "kit": 0, "look": "w_e_greta", "village": true},
	# 境外蠻族：蒼原遊牧
	{"id": "n_talhan", "fac": "n", "name": "塔勒罕", "title": "首領", "hp": 264, "troop": "n_hawkeye", "kit": 0, "look": "x_n_talhan", "tribe": "cangying"},   # 蒼鷹部
	{"id": "n_sulana", "fac": "n", "name": "蘇蘭娜", "title": "神射手", "hp": 240, "troop": "n_swift", "kit": 0, "look": "x_n_sulana", "tribe": "cangying"},   # 蒼鷹部
	{"id": "n_durgan", "fac": "n", "name": "杜爾干", "title": "首領", "hp": 240, "troop": "n_heavy_lancer", "kit": 0, "look": "x_n_durgan", "tribe": "zhuri"},   # 逐日部
	{"id": "n_haruk", "fac": "n", "name": "哈魯克", "title": "首領", "hp": 256, "troop": "n_darkmane", "kit": 0, "look": "x_n_haruk", "tribe": "xuanzong"},   # 玄鬃部
	{"id": "n_okule", "fac": "n", "name": "奧庫勒", "title": "勇士", "hp": 240, "troop": "n_heavy_lancer", "kit": 0, "look": "x_n_okule", "tribe": "xuanzong"},   # 玄鬃部
	{"id": "n_sakai", "fac": "n", "name": "薩凱", "title": "首領", "hp": 240, "troop": "n_swift", "kit": 0, "look": "x_n_sakai", "tribe": "fengya"},   # 風牙部
	{"id": "n_shatun", "fac": "n", "name": "沙圖恩", "title": "首領", "hp": 240, "troop": "n_heavy_archer", "kit": 0, "look": "x_n_shatun", "tribe": "chixian"},   # 赤弦部
	# 境外蠻族：赤日綠洲
	{"id": "o_fazan", "fac": "o", "name": "法贊恩", "title": "首領", "hp": 256, "troop": "o_iron_cav", "kit": 0, "look": "x_o_fazan", "tribe": "jinyue"},   # 金月部
	{"id": "o_kasil", "fac": "o", "name": "卡西爾", "title": "貴族", "hp": 216, "troop": "o_scimitar_cav", "kit": 0, "look": "x_o_kasil", "tribe": "jinyue"},   # 金月部
	{"id": "o_rasad", "fac": "o", "name": "拉薩德", "title": "首領", "hp": 240, "troop": "o_scale_cav", "kit": 0, "look": "x_o_rasad", "tribe": "chishi"},   # 赤獅部
	{"id": "o_zahid", "fac": "o", "name": "札希德", "title": "勇士", "hp": 216, "troop": "o_scimitar", "kit": 0, "look": "x_o_zahid", "tribe": "chishi"},   # 赤獅部
	{"id": "o_yasmin", "fac": "o", "name": "雅絲敏", "title": "首領", "hp": 240, "troop": "o_pavise_xbow", "kit": 0, "look": "x_o_yasmin", "tribe": "baiyao"},   # 白曜部
	{"id": "o_nadim", "fac": "o", "name": "納蒂姆", "title": "首領", "hp": 216, "troop": "o_scimitar_cav", "kit": 0, "look": "x_o_nadim", "tribe": "heisha"},   # 黑砂部
	{"id": "o_bahru", "fac": "o", "name": "巴赫魯", "title": "首領", "hp": 240, "troop": "o_glaive", "kit": 0, "look": "x_o_bahru", "tribe": "tongri"},   # 銅日部
	# 境外蠻族：黑林鐵騎
	{"id": "f_moragh", "fac": "f", "name": "莫拉戈", "title": "盟主", "hp": 264, "troop": "f_iron_horn", "kit": 0, "horse": "royal_horse_f_moragh", "look": "x_f_moragh", "tribe": "tiejiao", "leader": true},   # 鐵角部
	{"id": "f_ulmar", "fac": "f", "name": "烏爾瑪", "title": "勇士", "hp": 240, "troop": "f_heavy_mace", "kit": 0, "look": "x_f_ulmar", "tribe": "tiejiao"},   # 鐵角部
	{"id": "f_borvik", "fac": "f", "name": "博爾維", "title": "首領", "hp": 216, "troop": "f_archer", "kit": 0, "look": "x_f_borvik", "tribe": "wumu"},   # 烏木部
	{"id": "f_selka", "fac": "f", "name": "瑟爾卡", "title": "首領", "hp": 256, "troop": "f_frost_guard", "kit": 0, "look": "x_f_selka", "tribe": "shuangren"},   # 霜刃部
	{"id": "f_dragan", "fac": "f", "name": "德拉干", "title": "首領", "hp": 240, "troop": "f_heavy_cav", "kit": 0, "look": "x_f_dragan", "tribe": "chiti"},   # 赤蹄部
	# 境外蠻族：裂海山嶺
	{"id": "m_kiern", "fac": "m", "name": "基恩塔", "title": "首領", "hp": 240, "troop": "m_assault", "kit": 0, "look": "x_m_kiern", "tribe": "duanya"},   # 斷崖部
	{"id": "m_toran", "fac": "m", "name": "托蘭", "title": "守將", "hp": 240, "troop": "m_pass_guard", "kit": 0, "look": "x_m_toran", "tribe": "duanya"},   # 斷崖部
	{"id": "m_maren", "fac": "m", "name": "瑪芮恩", "title": "首領", "hp": 240, "troop": "m_assault", "kit": 0, "look": "x_m_maren", "tribe": "chaoren"},   # 潮刃部
	{"id": "m_brannoc", "fac": "m", "name": "布蘭諾", "title": "勇士", "hp": 216, "troop": "m_light_inf", "kit": 0, "look": "x_m_brannoc", "tribe": "chaoren"},   # 潮刃部
	{"id": "m_corvan", "fac": "m", "name": "柯爾凡", "title": "首領", "hp": 264, "troop": "m_falcon", "kit": 0, "look": "x_m_corvan", "tribe": "huisun"},   # 灰隼部
	{"id": "m_sythis", "fac": "m", "name": "西提司", "title": "首領", "hp": 256, "troop": "m_serpent", "kit": 0, "look": "x_m_sythis", "tribe": "sheying"},   # 蛇影部
]


static func of(fac_id: String) -> Array:
	return LORDS.filter(func(l: Dictionary) -> bool: return l["fac"] == fac_id)


static func config_id(lord_id: String) -> String:
	return "ld:" + lord_id


static func is_lord(loadout_id: String) -> bool:
	return loadout_id.begins_with("ld:")


## 頭銜接在名字後面的（Leo 2026-12-27：中文的雅爾放後面，跟世界地圖的「葛蘭特伯爵」同一種寫法）；其他的（國王、將軍……）照舊放前面
const TITLE_AFTER := ["雅爾", "頭人", "伯爵", "女伯爵", "子爵", "男爵", "騎士"]


static func full_name(l: Dictionary) -> String:
	var who: String = l.get("epithet", "") + l["name"]
	return who + l["title"] if l["title"] in TITLE_AFTER else "%s %s" % [l["title"], who]


## 這位領主當成一個兵種時的資料：底子兵種複製一份，只留一組裝備，換外型與馬的外觀
static func troop_of(fac: Dictionary, l: Dictionary) -> Dictionary:
	var t: Dictionary = (fac["troops"][l["troop"]] as Dictionary).duplicate(true)
	t["kit"] = l["kit"] if l["kit"] is Dictionary else TroopTree.kits_of(t)[l["kit"]]
	t.erase("mix")
	t["look"] = _look(l)
	var body: String = fac.get("lord_body", {}).get(t["armor"]["body"], "")
	if body != "":
		t["armor"]["body"] = body
	if l.has("horse"):
		t["horse"] = l["horse"]
	return t


## 算能力用的兵種資料：底子兵種的全部裝備（熟練度照整個兵種算），加上領主自己的熟練度與技能
static func stats_troop(fac: Dictionary, l: Dictionary) -> Dictionary:
	var t: Dictionary = (fac["troops"][l["troop"]] as Dictionary).duplicate(true)
	for k in ["prof", "skills"]:
		if l.has(k):
			t[k] = (t.get(k, {}) as Dictionary).merged(l[k], true)
	return t


static func _look(l: Dictionary) -> String:
	return l.get("look", ("v_" if l.has("home") else "l_") + str(l["id"]))


static func by_id(id: String) -> Dictionary:
	for l: Dictionary in LORDS:
		if l["id"] == id:
			return l
	return {}


## 領主下馬站著的圖集名稱（大廳裡用）；凌鎮嶽用玩家英雄不戴盔的圖
static func look_set(id: String) -> String:
	return HeroDefs.HERO["art_bare"] if id == "guhong" else "look_" + _look(by_id(id))
