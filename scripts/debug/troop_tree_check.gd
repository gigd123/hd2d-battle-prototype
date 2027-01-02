extends Node
## 兵種升級樹檢查（2026-12-10）：
##   godot --headless --path . res://scenes/troop_tree_check.tscn
## 檢查：樹的結構（每條線有第 1 階、升級剛好高一階、不跨線、配置與盔甲存在）、第 1 階跟原本預設配置逐欄位相同、
## 階級帶出的熟練度與生命倍率、落馬／破盾配置帶著盔甲、國家檔覆寫（改名、刪分支連帶拿掉、加兵種、階級規則）。
## 最後印出整棵樹，結尾一行 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[troop_tree] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _count_lance(mx: PackedInt32Array) -> int:
	var n := 0
	for l in mx:
		if float(UnitDefs.get_def(l)["couch_dmg"]) > 0.0:
			n += 1
	return n


func _ready() -> void:
	var errs := TroopTree.validate()
	chk("樹的結構沒有問題", errs.is_empty(), "；".join(errs))

	# 第 1 階 = 原本的預設配置（除了 id、名字、隱藏與兵種資訊外逐欄位相同）
	var skip := ["id", "name", "hidden", "tree", "faction", "troop", "tier", "dismount", "broken", "spent"]
	for pair in [["inf_recruit", 0], ["arc_recruit", 1], ["cav_recruit", 2]]:
		var t := UnitDefs.get_def(UnitDefs.index_of(TroopTree.config_id("generic", pair[0])))
		var d := UnitDefs.get_def(UnitDefs.default_for(pair[1]))
		var diff: Array = []
		for k in d:
			if not skip.has(k) and str(t.get(k)) != str(d[k]):
				diff.append("%s %s≠%s" % [k, t.get(k), d[k]])
		chk("%s 跟原本的「%s」數值相同" % [pair[0], d["name"]], diff.is_empty(), "、".join(diff))

	# 手寫配置沒變：熟練度 0、生命 ×1、馬照舊
	var lance := UnitDefs.get_def(UnitDefs.index_of("lance"))
	chk("手寫配置 lance：生命 ×1、戰馬、熟練度 0", lance["hp_mult"] == 1.0 and lance["horse"] == "warhorse" and int(lance["prof"]["polearm"]) == 0)
	chk("手寫配置不在升級樹選單、升級樹兵種不在原本選單",
		not Array(UnitDefs.tree_options_for(0)).has(UnitDefs.index_of("spear_shield"))
		and not Array(UnitDefs.options_for(0)).has(UnitDefs.index_of("tt:generic:inf_spearman")))
	chk("resolve 接受升級樹兵種", UnitDefs.resolve("tt:generic:inf_spearman", 0) == UnitDefs.index_of("tt:generic:inf_spearman"))
	chk("resolve 拒絕別條線的升級樹兵種", UnitDefs.resolve("tt:generic:inf_spearman", 2) == UnitDefs.default_for(2))
	chk("resolve 仍拒絕隱藏配置", UnitDefs.resolve("br_spear", 0) == UnitDefs.default_for(0))

	# 階級規則
	var sp := UnitDefs.get_def(UnitDefs.index_of("tt:generic:inf_spearman"))
	chk("T2 長槍兵：熟練度 30、生命 ×1.08、盔甲 20%", int(sp["prof"]["polearm"]) == 30 and is_equal_approx(sp["hp_mult"], 1.08)
		and is_equal_approx(sp["armor_reduce"], 0.20), "%s %.2f %.2f" % [sp["prof"]["polearm"], sp["hp_mult"], sp["armor_reduce"]])
	var kn := UnitDefs.get_def(UnitDefs.index_of("tt:generic:cav_knight"))
	chk("T3 重騎兵：熟練度 60、生命 ×1.2、盔甲 54%、披甲戰馬", int(kn["prof"]["polearm"]) == 60 and is_equal_approx(kn["hp_mult"], 1.2)
		and is_equal_approx(kn["armor_reduce"], 0.54) and kn["horse"] == "barded_horse")
	# 落馬、破盾配置帶著盔甲與熟練度
	var dis := UnitDefs.get_def(kn["dismount"])
	chk("重騎兵落馬後：還是同一套盔甲與熟練度、步兵身體", dis["unit"] == 0 and is_equal_approx(dis["armor_reduce"], 0.54) and int(dis["prof"]["polearm"]) == 60,
		"%s %s" % [dis["id"], dis["name"]])
	var br := UnitDefs.get_def(kn["broken"])
	var brd := UnitDefs.get_def(br["dismount"])
	chk("重騎兵盾破 → 落馬：盔甲還在、沒有盾", is_equal_approx(brd["armor_reduce"], 0.54) and not brd["shield"] and brd["id"].begins_with("tt:generic:cav_knight@"),
		brd["id"])
	chk("手寫配置的編號沒變（升級樹接在最後）", UnitDefs.index_of("sword_pavise") == 21 and UnitDefs.index_of("tt:generic:inf_recruit") == UnitDefs.ALL.size())

	# 國家檔
	var ex := TroopTree.faction("example")
	chk("範例國讀得到", not ex.is_empty())
	if not ex.is_empty():
		chk("範例國：刪掉雙手兵，底下的大劍士也一起拿掉", not ex["troops"].has("inf_twohander") and not ex["troops"].has("inf_greatsword"))
		chk("範例國：長槍兵改名、改接特色兵", ex["troops"]["inf_spearman"]["name"] == "鐵盔長槍兵"
			and (ex["troops"]["inf_spearman"]["upgrades"] as Array).has("ex_halberd_guard"))
		var hg := UnitDefs.get_def(UnitDefs.index_of("tt:example:ex_halberd_guard"))
		chk("範例國：特色兵 禁衛長戟兵 熟練度 80（國家的階級規則）、板甲 71%", int(hg["prof"]["polearm"]) == 80 and is_equal_approx(hg["armor_reduce"], 0.71),
			"%s %.2f" % [hg["prof"]["polearm"], hg["armor_reduce"]])
		var mk := UnitDefs.get_def(UnitDefs.index_of("tt:example:arc_marksman"))
		chk("範例國：神射手弓熟練度 100（兵種覆寫）、短刀熟練度 80", int(mk["prof"]["bow"]) == 100 and int(mk["prof"]["one_hand"]) == 80)
		chk("範例國的兵種名稱前面有國名", str(hg["name"]).begins_with("範例國"))
		chk("通用樹沒被範例國改到", TroopTree.faction("generic")["troops"]["inf_spearman"]["name"] == "長槍兵")

	# A、B、D 三國（世界設定 V0.2 第一階段）
	var nats := TroopTree.nations()
	chk("五國（A、B、D、C、E）都在測試選單的國家清單", ["a", "b", "d", "c", "e"].all(func(n): return nats.any(func(f): return f["id"] == n)), str(nats.map(func(f): return f["id"])))
	for nid in nats.map(func(f): return f["id"]):      # 五國與蠻族各群
		var f := TroopTree.faction(nid)
		chk("%s 國讀得到、不含通用樹" % nid, not f.is_empty() and not f["troops"].has("inf_recruit"))
		var rows := TroopTree.army_rows(nid, 100)
		var sum := 0
		for r in rows:
			sum += int(r["count"])
		chk("%s 國混合軍團 100 人剛好分完" % nid, sum == 100, str(sum))
		var rows7 := TroopTree.army_rows(nid, 37)
		var sum7 := 0
		for r in rows7:
			sum7 += int(r["count"])
		chk("%s 國混合軍團 37 人剛好分完" % nid, sum7 == 37, str(sum7))
	# 2026-12-24 精簡：B 拿掉長戟兵、D 騎兵只剩一階（從第 2 階起）；舊設定、舊存檔的 id 換成接手的兵種
	var tb: Dictionary = TroopTree.faction("b")["troops"]
	var td: Dictionary = TroopTree.faction("d")["troops"]
	var d_cav: Array = td.keys().filter(func(k): return td[k]["line"] == "cavalry")
	chk("B 沒有長戟兵、強弓手、D 騎兵只有斯卡德海姆貴族騎兵（第 2 階起點）與貓爪團的山貓騎士", not tb.has("b_halberd") and not tb.has("b_strongbow") and d_cav == ["d_clan_rider", "d_lynx"]
		and int(td["d_clan_rider"]["tier"]) == 2, str(d_cav))
	var hs := UnitDefs.get_def(UnitDefs.index_of("tt:b:b_heavy_spear"))
	var hsb := UnitDefs.get_def(int(hs["broken"]))
	chk("B 重裝長槍兵：盔甲 54%、對騎兵加強（盾破後也是）", is_equal_approx(hs["armor_reduce"], 0.54) and float(hs["vs_cavalry"]) > 1.0
		and is_equal_approx(hsb["armor_reduce"], 0.54) and hsb["vs_cavalry"] == hs["vs_cavalry"])
	for old in TroopTree.REPLACED:
		var ni := UnitDefs.index_of(TroopTree.REPLACED[old])
		chk("舊兵種 %s 換成接手的兵種" % old, UnitDefs.index_of(old) < 0 and ni >= 0 and UnitDefs.resolve(old, int(UnitDefs.get_def(ni)["unit"])) == ni)
	var ta: Dictionary = TroopTree.faction("a")["troops"]
	chk("A 國騎士線從貴族侍從起步（不是民兵）", int(ta["a_squire"]["tier"]) == 1 and (ta["a_squire"]["upgrades"] as Array).has("a_noble_cav"))
	var royal := UnitDefs.get_def(UnitDefs.index_of("tt:a:a_heavy_knight"))
	chk("重裝騎士：第 4 階熟練度 80、盔甲 75%、皇家戰馬", int(royal["prof"]["polearm"]) == 80 and is_equal_approx(royal["armor_reduce"], 0.75) and royal["horse"] == "royal_horse_a",
		"%s %.2f %s" % [royal["prof"]["polearm"], royal["armor_reduce"], royal["horse"]])
	var hx := UnitDefs.get_def(UnitDefs.index_of("tt:b:b_heavy_xbow"))
	chk("B 國重弩兵：用 B 國的重弩、帶反重甲標籤", hx["weapon_id"] == "heavy_crossbow_b" and (hx["tags"] as Array).has("anti_armor"), "%s %s" % [hx["weapon_id"], hx["tags"]])
	var hb := WeaponDefs.by_id("heavy_crossbow_b")["troop"] as Dictionary
	var sb := WeaponDefs.by_id("shenbi_xbow")["troop"] as Dictionary
	chk("神臂弓比承胤重弩強，精銳重弩兵的矢不比重弩兵少", sb["proj_dmg"] > hb["proj_dmg"] and sb["pierce"] > hb["pierce"] and sb["shot_cd_min"] <= hb["shot_cd_min"]
		and int(UnitDefs.get_def(UnitDefs.index_of("tt:b:b_elite_xbow"))["ammo"]) >= int(hx["ammo"]))
	chk("承胤精銳重弩兵拿神臂弓，武器名沒有「東方」", UnitDefs.get_def(UnitDefs.index_of("tt:b:b_elite_xbow"))["weapon_id"] == "shenbi_xbow"
		and WeaponDefs.ALL.all(func(w): return not str(w["name"]).contains("東方")))
	# B 國第 4 階步兵與弩兵（Leo 2026-12-27）：熟練度 80、從第 3 階升上來；步兵每升一階，四個部位的盔甲都要變好（Leo 2027-01-02）；騎兵沒有第 4 階
	for q in [["b_heavy_spear", "b_elite_spear", 0.65, "polearm"], ["b_heavy_dao", "b_elite_dao", 0.67, "one_hand"], ["b_modao", "b_elite_modao", 0.65, "two_hand"], ["b_heavy_xbow", "b_elite_xbow", 0.53, "crossbow"]]:
		var e4 := UnitDefs.get_def(UnitDefs.index_of("tt:b:" + q[1]))
		chk("B 國%s：第 4 階、盔甲 %d%%、熟練度 80、由第 3 階升級" % [tb[q[1]]["name"], roundi(q[2] * 100)], int(tb[q[1]]["tier"]) == 4 and is_equal_approx(e4["armor_reduce"], q[2])
			and int(e4["prof"][q[3]]) == 80 and (tb[q[0]]["upgrades"] as Array) == [q[1]] and tb[q[1]]["look"] == q[1])
	for f in [ta, tb, TroopTree.faction("c")["troops"], td, TroopTree.faction("e")["troops"]]:
		for id in f:
			for up in f[id]["upgrades"]:
				if f[id]["line"] == f[up]["line"] and (f[id]["line"] == "infantry" and up != "d_berserker" or id in ["b_crossbow", "b_heavy_xbow", "c_archer", "c_strongbow", "d_javelin", "d_archer", "e_xbow", "e_elite_xbow", "e_heavy_xbow", "a_militia_rider", "a_squire", "a_noble_cav", "a_knight", "e_light_cav", "e_cav", "e_knight", "b_levy_rider", "b_armored_cav", "c_cav", "c_knight"]):      # 狂戰士身體變薄是刻意的
					var same := UnitDefs.ARMOR_PARTS.filter(func(p): return float(UnitDefs.ARMORS[f[up]["armor"][p]]["reduce"]) <= float(UnitDefs.ARMORS[f[id]["armor"][p]]["reduce"]))
					chk("升階，頭、身體、手、腳都變好：%s → %s" % [f[id]["name"], f[up]["name"]], same.is_empty(), "沒變好的 %s" % [same])
	# Leo 2027-01-02：所有兵種頭、身體、腳都不是 0%，第 2 階起至少有皮手套（通用樹是測試用的，不算）
	var bare := []
	for nid in ["a", "b", "c", "d", "e", "n", "o", "f", "m"]:
		var ts: Dictionary = TroopTree.faction(nid)["troops"]
		for id in ts:
			if "none" in [ts[id]["armor"]["head"], ts[id]["armor"]["body"], ts[id]["armor"]["legs"]] or int(ts[id]["tier"]) >= 2 and float(UnitDefs.ARMORS[ts[id]["armor"]["hands"]]["reduce"]) < 0.029:
				bare.append(ts[id]["name"])
	chk("五國與蠻族的兵種頭、身體、腳都有防具，第 2 階起都有手套", bare.is_empty(), str(bare))
	var ar := func(id: String) -> float: return float(UnitDefs.get_def(UnitDefs.index_of("tt:" + id))["armor_reduce"])
	chk("斯卡德海姆重步兵線的減傷：不低於伊斯卡爾、不高於承胤刀盾線", [["d_sword_warrior", "c_infantry", "b_dao_shield"], ["d_heavy_sword", "c_heavy_inf", "b_heavy_dao"], ["d_elite_heavy", "c_elite_guard", "b_elite_dao"]].all(func(q):
		return ar.call("d:" + q[0]) > ar.call("c:" + q[1]) - 0.001 and ar.call("d:" + q[0]) < ar.call("b:" + q[2]) + 0.001))
	chk("狂戰士的減傷：輸同階重步兵、贏低一階的步兵", ar.call("d:d_berserker") > ar.call("d:d_sword_warrior") and ar.call("d:d_berserker") < ar.call("d:d_heavy_sword")
		and ar.call("d:d_elite_berserker") > ar.call("d:d_heavy_sword") and ar.call("d:d_elite_berserker") < ar.call("d:d_elite_heavy"))
	chk("艾森哈特步兵同階的減傷高於承胤，王室衛士 70%", ar.call("e:e_infantry") > ar.call("b:b_dao_shield") and ar.call("e:e_heavy_inf") > ar.call("b:b_heavy_dao") and ar.call("e:e_royal_guard") > ar.call("b:b_elite_dao")
		and is_equal_approx(ar.call("e:e_royal_guard"), 0.70))
	chk("瓦爾德馬克步兵同階的減傷略低於承胤", ar.call("a:a_swordsman") < ar.call("b:b_dao_shield") and ar.call("a:a_heavy_inf") < minf(ar.call("b:b_heavy_dao"), ar.call("b:b_modao")), "%.2f %.2f" % [ar.call("a:a_swordsman"), ar.call("a:a_heavy_inf")])
	chk("B 國一般騎兵沒有第 4 階", tb.values().all(func(t): return t["line"] != "cavalry" or int(t["tier"]) < 4 or t.has("lord_only")))
	var jv := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_javelin"))
	var jsp: int = jv["spent"]
	chk("D 國投矛兵：5 支投矛（一袋）、丟完換短劍小盾（盔甲熟練度跟著走）", int(jv["ammo"]) == 5 and jsp >= 0 and UnitDefs.get_def(jsp)["unit"] == 0
		and is_equal_approx(UnitDefs.get_def(jsp)["armor_reduce"], jv["armor_reduce"]), "spent=%d" % jsp)
	var eb := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_elite_berserker"))
	chk("D 國精銳狂戰士：雙手斧、突擊標籤、沒有狂暴", eb["weapon_id"] == "axe_ts_fine" and (eb["tags"] as Array).has("assault"), "%s %s" % [eb["weapon_id"], eb["tags"]])
	# 第二輪：每人隨機武器、騎槍 ⇄ 近戰武器、技能點數
	var mx: PackedInt32Array = royal["mix"]
	chk("重裝騎士每人隨機武器：20 人一輪、帶騎槍的 13 人", mx.size() == 20 and _count_lance(mx) == 13, "%d %d" % [mx.size(), _count_lance(mx)])
	var alt := int(royal["alt"])
	chk("重裝騎士拿騎槍、另外帶劍（換過去再換回來是同一人）", float(royal["couch_dmg"]) > 0.0 and alt >= 0 and float(UnitDefs.get_def(alt)["couch_dmg"]) == 0.0
		and int(UnitDefs.get_def(alt)["alt"]) == UnitDefs.index_of("tt:a:a_heavy_knight"), UnitDefs.get_def(maxi(alt, 0))["name"])
	var rdis := UnitDefs.get_def(int(royal["dismount"]))
	chk("騎槍騎士落馬後拿劍（不是騎槍）、盔甲還在", rdis["weapon_id"] == "cav_sword" and is_equal_approx(rdis["armor_reduce"], 0.75), rdis["weapon_id"])
	var rbr := UnitDefs.get_def(int(royal["broken"]))
	chk("騎槍騎士盾破了：換武器也沒有盾", not UnitDefs.get_def(int(rbr["alt"]))["shield"] and not rbr["shield"])
	chk("重裝騎士技能：近戰 6（傷害 ×1.18）、騎術 6", is_equal_approx(float(royal["dmg_min"]), 13.0 * 1.18) and int(royal["skills"].get("riding", 0)) == 6,
		"%.2f %s" % [royal["dmg_min"], royal["skills"]])
	chk("重裝騎士熟練度：單手、雙手、長桿都是 80", int(royal["prof"]["one_hand"]) == 80 and int(royal["prof"]["two_hand"]) == 80 and int(royal["prof"]["polearm"]) == 80
		and int(royal["prof"]["bow"]) == 20)
	var mo := UnitDefs.get_def(UnitDefs.index_of("tt:b:b_modao"))
	chk("陌刀兵：只有雙手熟練度高", int(mo["prof"]["two_hand"]) == 60 and int(mo["prof"]["one_hand"]) == 20, str(mo["prof"]))
	var da := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_archer"))
	chk("D 國弓箭手：近身斧＋小盾", da["sidearm_id"] == "axe_hs" and da["shield"], "%s %s" % [da["sidearm_id"], da["shield"]])
	var bz := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_berserker"))
	var ebz := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_elite_berserker"))
	chk("狂戰士／精銳狂戰士：熟練度 110／130、體魄 8／10、近戰 7／8、投擲 6／7、盔甲 45%／55%（每種武器都是）", int(bz["prof"]["two_hand"]) == 110 and int(ebz["prof"]["two_hand"]) == 130
		and int(bz["skills"]["physique"]) == 8 and int(ebz["skills"]["physique"]) == 10 and int(bz["skills"]["power"]) == 7 and int(ebz["skills"]["power"]) == 8
		and int(bz["skills"]["throwing"]) == 6 and int(ebz["skills"]["throwing"]) == 7
		and is_equal_approx(bz["armor_reduce"], 0.45) and is_equal_approx(ebz["armor_reduce"], 0.55) and _all_armor(ebz["mix"], 0.55),
		"%s %s" % [bz["skills"], ebz["skills"]])
	chk("狂戰士帶 5 把精製投擲斧（一袋；射程 18、傷害 ×1.6×1.18）、近戰照主武器、丟完不換配置", bz["throw_id"] == "throwing_axe_fine" and int(bz["ammo"]) == 5
		and is_equal_approx(float(bz["range"]), 18.0) and is_equal_approx(float(bz["proj_dmg"]), 1.6 * 1.18) and int(bz["spent"]) == -1
		and bz["weapon_id"] == "axe_ts", "%s %s %s" % [bz["throw_id"], bz["proj_dmg"], bz["weapon_id"]])
	# D 國所有步兵（含盾女）都帶投擲斧，投擲技能照階級 0／2／4／6（Leo 2026-12-27）；狂戰士 6／7 是例外，上面查過
	# 投擲斧三種：1～2 階、3 階、4 階（Leo 2026-12-28），越高階越痛、外型不同
	var axes := ["throwing_axe", "throwing_axe", "throwing_axe_fine", "throwing_axe_master"]
	var axe_dmg := axes.map(func(a): return float(WeaponDefs.by_id(a)["troop"]["proj_dmg"]))
	chk("投擲斧三種的傷害一種比一種高、外型不同", range(2, 4).all(func(i): return axe_dmg[i] > axe_dmg[i - 1])
		and axes.map(func(a): return int(WeaponDefs.by_id(a)["troop"]["axe_art"])) == [1, 1, 2, 3], str(axe_dmg))
	for tid in td:
		if td[tid]["line"] != "infantry":
			continue
		var axe: String = axes[int(td[tid]["tier"]) - 1]
		var dd := UnitDefs.get_def(UnitDefs.index_of("tt:d:" + tid))
		var kits: Array = Array(dd["mix"]) if not (dd["mix"] as PackedInt32Array).is_empty() else [UnitDefs.index_of("tt:d:" + tid)]
		var all_axe := kits.all(func(ci: int) -> bool:
			var kd := UnitDefs.get_def(ci)
			var kb := UnitDefs.get_def(int(kd["broken"])) if int(kd["broken"]) >= 0 else kd      # 盾破了照樣有
			return kd["throw_id"] == axe and int(kd["ammo"]) == 5 and kb["throw_id"] == axe)
		var want: int = {"d_berserker": 6, "d_elite_berserker": 7}.get(tid, [0, 2, 4, 6][int(td[tid]["tier"]) - 1])
		chk("D 國步兵 %s：每種裝備都帶 5 把%s、投擲 %d" % [td[tid]["name"], WeaponDefs.by_id(axe)["name"], want], all_axe and int(dd["skills"].get("throwing", 0)) == want, str(dd["skills"]))
	# 彈藥上限（2026-12-14）：一袋箭 25、弩矢 30、投擲 5；第 3 階以上遠程兵兩袋箭或弩矢，投擲最多一袋；用完拿副武器變步兵
	var am := {}
	for id in ["bow", "tt:a:a_archer", "tt:a:a_crossbow", "tt:b:b_heavy_xbow", "tt:d:d_archer", "tt:d:d_elite_archer", "tt:d:d_heavy_javelin", "tt:generic:arc_marksman"]:
		var dd := UnitDefs.get_def(UnitDefs.index_of(id))
		am[id] = int(dd["ammo"])
		var asp: int = dd["spent"]
		chk("%s 彈藥用完有換成步兵配置" % id, asp >= 0 and int(UnitDefs.get_def(asp)["unit"]) == 0
			and is_equal_approx(UnitDefs.get_def(asp)["armor_reduce"], dd["armor_reduce"]), "spent=%d" % asp)
	chk("彈藥數：弓 25、弩 30、高階重弩 60、高階強弓 50、重裝投矛 5、通用神射手 50", am["bow"] == 25 and am["tt:a:a_archer"] == 25
		and am["tt:a:a_crossbow"] == 30 and am["tt:b:b_heavy_xbow"] == 60 and am["tt:d:d_archer"] == 25 and am["tt:d:d_elite_archer"] == 50
		and am["tt:d:d_heavy_javelin"] == 5 and am["tt:generic:arc_marksman"] == 50, str(am))
	var dab := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_elite_archer"))
	var dsp := UnitDefs.get_def(int(dab["spent"]))
	chk("D 精銳弓箭手箭用完：斧＋小盾", dsp["weapon_id"] == "axe_hs" and dsp["shield_id"] == "small_shield", "%s %s" % [dsp["weapon_id"], dsp["shield_id"]])
	var hj := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_heavy_javelin"))
	chk("重裝投矛兵吃投擲 4 點、不吃弓術（投射傷害 ×2.5×1.12）", int(hj["skills"].get("throwing", 0)) == 4 and not hj["skills"].has("archery")
		and is_equal_approx(float(hj["proj_dmg"]), 2.5 * 1.12), "%s %.3f" % [hj["skills"], hj["proj_dmg"]])
	# 遠程兵近身副武器（Leo 2026-12-16）：A 單手劍、B 刀；D 四種平均分、雙手的多一袋箭／一份投矛、不帶盾
	for id in ["tt:a:a_militia_archer", "tt:a:a_archer", "tt:a:a_crossbow"]:
		chk("%s 近身單手劍" % id, UnitDefs.get_def(UnitDefs.index_of(id))["sidearm_id"] == "sword")
	for id in ["tt:b:b_levy_archer", "tt:b:b_crossbow", "tt:b:b_heavy_xbow"]:
		var bd := UnitDefs.get_def(UnitDefs.index_of(id))
		chk("%s 近身刀＋小盾" % id, bd["sidearm_id"] == "dao" and bd["shield_id"] == "small_shield")
	for row in [["tt:d:d_archer", 25, 25], ["tt:d:d_elite_archer", 50, 25], ["tt:d:d_javelin", 5, 5], ["tt:d:d_heavy_javelin", 5, 5]]:
		var m0 := UnitDefs.get_def(UnitDefs.index_of(row[0]))
		var mm: PackedInt32Array = m0["mix"]
		var seen := {}
		var ok := mm.size() == 4
		for ci in mm:
			var dd := UnitDefs.get_def(ci)
			var two := int(WeaponDefs.by_id(dd["sidearm_id"]).get("hands", 1)) == 2
			seen[dd["sidearm_id"]] = true
			ok = ok and int(dd["ammo"]) == int(row[1]) + (int(row[2]) if two else 0) and dd["shield"] != two
			var spd := UnitDefs.get_def(int(dd["spent"]))
			ok = ok and (spd["weapon_id"] == dd["sidearm_id"] or (not two and str(spd["weapon_id"]).begins_with("axe_h")))
		chk("%s 近身四種平均分、雙手的不帶盾多一袋" % row[0], ok and seen.has("axe_ts") and seen.has("greatsword") and seen.has("sword"), str(seen.keys()))
	var t1 := UnitDefs.get_def(UnitDefs.index_of("tt:generic:inf_recruit"))
	chk("第 1 階沒有技能點數（跟原本一樣）", (t1["skills"] as Dictionary).is_empty() and float(t1["spd_mult"]) == 1.0)
	# C 伊斯卡爾王國、E 艾森哈特王國（2026-12-16）
	var tc: Dictionary = TroopTree.faction("c")["troops"]
	chk("C 雪境射手、雪熊戰士：民兵升一次（第 2 階）、沒有更高階",
		int(tc["c_ranger"]["tier"]) == 2 and (tc["c_militia_archer"]["upgrades"] as Array).has("c_ranger") and (tc["c_ranger"]["upgrades"] as Array).is_empty()
		and int(tc["c_bear"]["tier"]) == 2 and (tc["c_militia"]["upgrades"] as Array).has("c_bear") and (tc["c_bear"]["upgrades"] as Array).is_empty())
	var rg := UnitDefs.get_def(UnitDefs.index_of("tt:c:c_ranger"))
	var ca := UnitDefs.get_def(UnitDefs.index_of("tt:c:c_archer"))
	chk("雪境射手：強弓、弓熟練度比二階弓高、帶雪地適應（移動、放箭）", rg["weapon_id"] == "bow_strong" and int(rg["prof"]["bow"]) > int(ca["prof"]["bow"])
		and float(rg["snow"].get("shot", 1.0)) < 1.0 and float(rg["snow"].get("move", 1.0)) > 1.0, "%s %s" % [rg["prof"]["bow"], rg["snow"]])
	var bear := UnitDefs.get_def(UnitDefs.index_of("tt:c:c_bear"))
	chk("雪熊戰士：體魄照第 2 階（不額外加血）、雪地適應（移動、出手）、落馬／破盾配置也帶雪地適應",
		int(bear["skills"]["physique"]) == 2 and float(bear["snow"].get("atk", 1.0)) < 1.0
		and (bear["mix"] as PackedInt32Array).size() > 1 and not UnitDefs.get_def((bear["mix"] as PackedInt32Array)[1])["snow"].is_empty(), str(bear["skills"]))
	var cg := UnitDefs.get_def(UnitDefs.index_of("tt:c:c_elite_guard"))
	var de := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_elite_heavy"))
	chk("C 精銳衛士盔甲不超過 D 精銳重裝", float(cg["armor_reduce"]) < float(de["armor_reduce"]) + 0.001, "%.2f < %.2f" % [cg["armor_reduce"], de["armor_reduce"]])
	var gk := UnitDefs.get_def(UnitDefs.index_of("tt:e:e_grand_knight"))
	chk("E 艾森哈特禁衛騎士：第 5 階、盔甲 80%（上限）、鋼鐵披甲戰馬", int(gk["tier"]) == 5 and is_equal_approx(gk["armor_reduce"], 0.80) and gk["horse"] == "steel_horse",
		"%d %.2f %s" % [gk["tier"], gk["armor_reduce"], gk["horse"]])
	# 減傷上限（Leo 2027-01-02）：士兵 80%，玩家、領主、夥伴 90%
	var ek := UnitDefs.get_def(UnitDefs.index_of("ld:e_king"))
	var full := {"head": "steel_great_helm", "body": "steel_plate", "hands": "steel_gauntlets", "legs": "steel_greaves"}
	var full_sum: float = ["head", "body", "hands", "legs"].reduce(func(a, p): return a + float(UnitDefs.ARMORS[full[p]]["reduce"]), 0.0)
	chk("減傷上限：士兵都不超過 80%，穿同一套的國王可以超過、最多 90%（落馬後一樣）", range(UnitDefs.count()).all(func(i): return UnitDefs.is_hero(UnitDefs.get_def(i)["id"]) or float(UnitDefs.get_def(i)["armor_reduce"]) <= 0.8001)
		and is_equal_approx(ek["armor_reduce"], minf(full_sum, 0.9)) and is_equal_approx(UnitDefs.get_def(int(ek["dismount"]))["armor_reduce"], minf(full_sum, 0.9))
		and is_equal_approx(UnitDefs.armor_reduce({"total": 0.95}, UnitDefs.ARMOR_CAP_HERO), 0.9), "%.2f" % ek["armor_reduce"])
	# 2026-12-24 Leo：大騎士的技能、熟練度不能輸給低一階的騎兵，騎術 6 → 8，所以比 A 重裝騎士快一點點
	var gs := float(TroopDefs.HORSES[gk["horse"]].get("speed", 1.0)) * float(gk["spd_mult"])
	var rs := float(TroopDefs.HORSES[royal["horse"]].get("speed", 1.0)) * float(royal["spd_mult"])
	chk("E 艾森哈特禁衛騎士速度跟 A 重裝騎士差不多（馬速 × 騎術，快不超過 3%）", gs >= rs and gs <= rs * 1.03, "%.3f %.3f" % [gs, rs])
	var ex4 := UnitDefs.get_def(UnitDefs.index_of("tt:e:e_royal_xbow"))
	chk("E 艾森哈特王室重弩兵：弩熟練度照階級 80、沒有盾", int(ex4["prof"]["crossbow"]) == 80 and not ex4["shield"], str(ex4["prof"]))
	# 鴻翼背嵬：三種拿法互相指得到、只在領主編成裡
	for t in [["b_hongyi_guard", 0, "shenbi_xbow", "dao_fine", 20], ["b_hongyi_rider", 2, "cav_hard_bow", "", 15]]:
		var m := UnitDefs.index_of("tt:b:" + t[0])
		var d := UnitDefs.get_def(m)
		var bw := UnitDefs.get_def(int(d["ws_bow"]))
		chk("%s：主武器、弓弩配置互相指得到，箭數照設定" % d["name"], d["ws_role"] == "main" and bw["ws_role"] == "bow" and int(bw["ws_main"]) == m
			and bw["weapon_id"] == t[2] and int(bw["ammo"]) == t[4] and int(d["unit"]) == t[1], "%s %d 支" % [bw["weapon_id"], bw["ammo"]])
		if t[3] != "":
			var cl := UnitDefs.get_def(int(d["ws_close"]))
			chk("%s：貼身配置是短刀加盾，主武器沒有盾" % d["name"], cl["ws_role"] == "close" and cl["weapon_id"] == t[3] and cl["shield"] and not d["shield"] and int(cl["ws_main"]) == m)
		chk("%s：不在 B 國預設軍團" % d["name"], not TroopTree.army_rows("b", 100).any(func(r: Dictionary) -> bool: return r["loadout"] == "tt:b:" + t[0]))
	for q in [["b:guhong", 60], ["b:wall", 12]]:
		var n := 0
		var all := 0
		for r: Dictionary in TroopTree.army_rows(q[0], 100):
			all += int(r["count"])
			if String(r["loadout"]).contains("hongyi"):
				n += int(r["count"])
		chk("領主編成 %s：100 人裡背嵬 %d 人" % q, all == 100 and n == q[1], "%d／%d" % [n, all])
	# Leo 2026-12-25 指定的三位：騎兵比例（謝冬 35%、許忠 25%、愛德華 50%）與背嵬
	for q in [["b:xiedong", 35, 20], ["b:xuzhong", 25, 20], ["b:hanshu", 30, 20], ["a:edward", 50, 0], ["a:cheff", 35, 0], ["c:ttt1619", 20, 0]]:
		var sum := 0
		var cav := 0
		var elite := 0
		for r: Dictionary in TroopTree.army_rows(q[0], 100):
			sum += int(r["count"])
			cav += int(r["count"]) if int(r["unit"]) == 2 else 0
			elite += int(r["count"]) if String(r["loadout"]).contains("hongyi") else 0
		chk("領主編成 %s：100 人裡騎兵 %d 人、背嵬 %d 人" % q, sum == 100 and cav == q[1] and elite == q[2], "%d %d %d" % [sum, cav, elite])
	# Leo 2026-12-27：一階／二階／三階／四階；二階有一成換成一階。國家預設軍團本身不換，領主拿來用時才換
	for q in [["a:chris", 0.0, [10, 15, 45, 30]], ["a:edward", 0.0, [10, 25, 35, 30]], ["a:gerwin", 0.0, [10, 35, 35, 20]],
			["a:grant", 0.0, [10, 40, 28, 22]], ["a", 0.0, [0, 74, 20, 6]], ["a", TroopTree.LORD_RECRUITS, [10, 64, 20, 6]],
			["b", TroopTree.LORD_RECRUITS, [10, 39, 38, 13]], ["b:xiedong", 0.0, [10, 22, 48, 20]]]:
		var tiers := [0, 0, 0, 0]
		for r: Dictionary in TroopTree.army_rows(q[0], 100, q[1]):
			tiers[int(UnitDefs.get_def(UnitDefs.index_of(r["loadout"]))["tier"]) - 1] += int(r["count"])
		chk("%s 的兵階比例%s" % [q[0], "（領主帶的）" if q[1] > 0.0 else ""], tiers == q[2], str(tiers))
	var gu := 0
	var gh := 0
	for r: Dictionary in TroopTree.army_rows("b:guhong", TroopTree.army_size("b:guhong")):
		gu += int(r["count"])
		gh += int(r["count"]) if String(r["loadout"]).contains("hongyi") else 0
	chk("孤鴻的軍團預設 85 人、背嵬 51 人，其他編成 100 人", gu == 85 and gh == 51 and TroopTree.army_size("b") == 100 and TroopTree.army_size("b:wall") == 100, "%d／%d" % [gh, gu])
	_check_lords()
	# 盾女：三種外觀各自成一組，盾破了還是同一套；只在希格麗德的編成裡，約三分之一
	var looks := {}
	var same := true
	for k in 3:
		var sm := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_shieldmaiden" + ("" if k == 0 else "#%d" % k)))
		looks[sm["look"]] = true
		same = same and UnitDefs.get_def(int(sm["broken"]))["look"] == sm["look"] and sm["shield"]
	chk("盾女：三種外觀，盾破了外觀不變", looks.size() == 3 and same, str(looks.keys()))
	var sig := TroopTree.army_rows("d:sigrid", 100).filter(func(r: Dictionary) -> bool: return r["loadout"] == "tt:d:d_shieldmaiden")
	chk("希格麗德的私兵：盾女 33 人；不在 D 國預設軍團", sig.size() == 1 and int(sig[0]["count"]) == 33
		and not TroopTree.army_rows("d", 100).any(func(r: Dictionary) -> bool: return r["loadout"] == "tt:d:d_shieldmaiden"))
	_check_lynx()
	_check_gale_ironrock()
	_check_guhong()
	_check_hanshu()
	_check_cheff_ttt()
	_check_same_weapon()
	for nid in ["a", "b", "d", "c", "e"]:
		print(TroopTree.dump(nid))

	var far := WeaponDefs.player_indices().map(WeaponDefs.get_def).filter(func(d): return d["kind"] != "bow" and not is_equal_approx(d["reach"], d["troop"]["reach"])).map(func(d): return d["name"])
	chk("玩家與士兵同一把近戰武器，攻擊距離一樣", far.is_empty(), str(far))
	print(TroopTree.describe("generic", "inf_spearman"))
	print(TroopTree.describe("c", "c_ranger"))
	print(TroopTree.describe("e", "e_grand_knight"))
	print(TroopTree.dump("generic"))
	print(TroopTree.dump("example"))
	print("[troop_tree] %s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)


## 韓書（Leo 2026-12-27）：馬上、步戰都是雙手巨錘，遇到弓弩換單手錘加盾，盾破了不再換；騎鴻翼戰馬
func _check_hanshu() -> void:
	var m := UnitDefs.get_def(UnitDefs.index_of("ld:b_shenyue"))
	var c := UnitDefs.get_def(int(m["ws_close"]))
	var f := UnitDefs.get_def(int(m["dismount"]))
	var fc := UnitDefs.get_def(int(f["ws_close"]))
	chk("韓書：騎馬拿巨錘、換單手錘加盾，騎鴻翼戰馬", m["weapon_id"] == "cav_great_hammer" and not m["shield"] and c["weapon_id"] == "cav_mace" and c["shield"] and c["horse"] == "royal_horse_b_hongyi"
		and m["ws_cover"] and c["ws_cover"] and int(c["ws_main"]) == UnitDefs.index_of("ld:b_shenyue"), "%s %s" % [m["weapon_id"], c["weapon_id"]])
	chk("韓書：落馬後同一套，兩種拿法落馬都接得上", f["weapon_id"] == "cav_great_hammer" and fc["weapon_id"] == "cav_mace" and fc["shield"] and int(c["dismount"]) == int(f["ws_close"]) and int(fc["ws_main"]) == int(m["dismount"]), str(fc["weapon_id"]))


## 凌鎮嶽由電腦操控（Leo 2026-12-31）：血量 300、孤鴻斬加震天弓，馬上馬下都有；大地圖帶隊的是他
func _check_guhong() -> void:
	var m := UnitDefs.get_def(UnitDefs.index_of("ld:guhong"))
	var b := UnitDefs.get_def(int(m["ws_bow"]))
	var f := UnitDefs.get_def(int(m["dismount"]))
	chk("凌鎮嶽：血量 300，孤鴻斬加震天弓，落馬後同一套，騎鴻翼戰馬", is_equal_approx(float(m["hp_mult"]) * TroopDefs.BASE_HP, 300.0) and m["weapon_id"] == "cav_guhong_zhan" and b["weapon_id"] == "zhentian_bow_troop"
		and f["weapon_id"] == "cav_guhong_zhan" and UnitDefs.get_def(int(f["ws_bow"]))["weapon_id"] == "zhentian_bow_troop" and m["horse"] == "royal_horse_b_hongyi", "%s %s %s" % [m["weapon_id"], b["weapon_id"], f["weapon_id"]])
	var own := {"run": 7, "riding": 9, "archery": 10, "horse_archery": 8, "physique": 10, "shield": 10, "power": 10}
	var able := func(d: Dictionary) -> bool: return int(d["prof"]["two_hand"]) == 200 and int(d["prof"]["bow"]) == 190 and d["skills"] == own
	chk("凌鎮嶽：雙手 200、弓 190，技能照 Leo 定的，換武器、落馬都一樣", [m, b, f].all(able) and is_equal_approx(float(m["dmg_max"]), 30.0 * 1.3), str(m["skills"]))
	var set_art := BakedSpriteSet.get_set("look_h_guhong", true)
	chk("凌鎮嶽：下馬站著射箭也是自己的外型", set_art.hd_has("body", "bow_shoot") and set_art.hd_has("bow", "bow_shoot"))
	chk("五國領主都有自己的上場配置", WorldDefs.FIVE_LORDS.all(func(l: Dictionary) -> bool: return not LordDefs.by_id(l.get("look", "")).is_empty()))


## 謝弗、泰特（Leo 2026-12-31）：三種武器都用得到、斧與弩馬上馬下都有；步弓騎比例；讓位的兩位不在地圖上
func _check_cheff_ttt() -> void:
	var l := UnitDefs.get_def(UnitDefs.index_of("ld:a_cheff"))
	var m := UnitDefs.get_def(int(l["alt"]))
	var c := UnitDefs.get_def(int(m["ws_close"]))
	var f := UnitDefs.get_def(int(m["dismount"]))
	chk("謝弗：騎槍衝鋒、雙手劍、遇到弓弩換單手劍加騎兵盾，下馬也是", l["weapon_id"] == "lance_fine" and m["weapon_id"] == "cav_greatsword" and c["weapon_id"] == "cav_sword" and c["shield"] and m["ws_cover"]
		and int(c["ws_main"]) == int(l["alt"]) and f["weapon_id"] == "cav_greatsword" and UnitDefs.get_def(int(f["ws_close"]))["shield"], "%s %s %s" % [l["weapon_id"], m["weapon_id"], c["weapon_id"]])
	var t := UnitDefs.get_def(UnitDefs.index_of("ld:c_ttt1619"))
	var tf := UnitDefs.get_def(int(t["dismount"]))
	chk("泰特：騎馬拿雙手斧、帶弩，下馬也有", t["weapon_id"] == "cav_great_axe" and UnitDefs.get_def(int(t["ws_bow"]))["weapon_id"] == "cav_xbow" and int(t["unit"]) == 2
		and tf["weapon_id"] == "cav_great_axe" and UnitDefs.get_def(int(tf["ws_bow"]))["weapon_id"] == "cav_xbow", "%s %s" % [t["weapon_id"], tf["weapon_id"]])
	var n := [0, 0, 0]
	for r: Dictionary in TroopTree.army_rows("c:ttt1619", 100):
		n[int(r["unit"])] += int(r["count"])
	chk("泰特的軍團：步兵 45、弓兵 35、騎兵 20", n == [45, 35, 20], str(n))
	var p := UnitDefs.get_def(UnitDefs.index_of("ld:b_pengjichu"))
	var pm := UnitDefs.get_def(int(p["alt"]))
	var pf := UnitDefs.get_def(int(p["dismount"]))
	chk("彭季楚：馬上、下馬都帶著騎戟和騎兵大劍，沒有遠程", p["weapon_id"] == "lance_heavy" and pm["weapon_id"] == "cav_ji" and pf["weapon_id"] == "cav_ji" and [pm, pf].all(func(q: Dictionary) -> bool: return UnitDefs.get_def(int(q["ws_close"]))["weapon_id"] == "cav_greatsword" and q["ws_duo"]) and int(p.get("ws_bow", -1)) < 0 and int(pf.get("ws_bow", -1)) < 0, "%s %s %s" % [p["weapon_id"], pm["weapon_id"], pf["weapon_id"]])
	chk("世界地圖有謝弗、泰特，馬塞爾、托爾本讓位", ["a_cheff", "c_ttt1619"].all(func(k: String) -> bool: return WorldBonds.NATURE.has(k))
		and ["a_marcel", "c_torben"].all(func(k: String) -> bool: return LordDefs.by_id(k).get("reserve", false)))


## 疾風騎士、鐵岩騎士（Leo 2026-12-27）：減傷 65%／75%、馬的減傷與速度、鐵岩步戰也有弩；四份編成的私兵比例；霍巴特讓位給克里斯
func _check_gale_ironrock() -> void:
	var g := UnitDefs.get_def(UnitDefs.index_of("tt:a:a_gale"))
	var gh: Dictionary = TroopDefs.HORSES[g["horse"]]
	chk("疾風騎士：第 4 階、裝甲 65%、馬甲 32%、馬速 1.1、約三成拿雙手劍", int(g["tier"]) == 4 and is_equal_approx(g["armor_reduce"], 0.65) and gh["armor_reduce"] == 0.32 and gh["speed"] == 1.1
		and TroopTree.faction("a")["troops"]["a_gale"]["mix"].map(func(k: Dictionary) -> int: return k["w"]) == [7, 3], "%.2f %s" % [g["armor_reduce"], gh])
	var r := UnitDefs.get_def(UnitDefs.index_of("tt:a:a_ironrock"))
	var rh: Dictionary = TroopDefs.HORSES[r["horse"]]
	chk("鐵岩騎士：裝甲 77%、馬甲 38%、馬速 0.95、鐵岩錘加盾、沒有騎槍", is_equal_approx(r["armor_reduce"], 0.77) and rh["armor_reduce"] == 0.38 and rh["speed"] == 0.95
		and r["weapon_id"] == "ironrock_mace" and r["shield"] and int(r["alt"]) < 0, "%.2f %s" % [r["armor_reduce"], rh])
	var foot := UnitDefs.get_def(int(r["dismount"]))
	var fb := UnitDefs.get_def(int(foot["ws_bow"]))
	chk("鐵岩騎士：馬上一次射 2 支騎弩；下馬後先射弩再拿同一把錘", UnitDefs.get_def(int(r["ws_bow"]))["weapon_id"] == "cav_xbow" and int(r["ws_volley"]) == 2
		and foot["weapon_id"] == "ironrock_mace" and foot["shield"] and fb["weapon_id"] == "cav_xbow" and fb["ws_role"] == "bow" and int(fb["ws_main"]) == int(r["dismount"]), str(fb["weapon_id"]))
	for id in ["a_gale", "a_ironrock"]:
		chk("%s 不在 A 國預設軍團" % id, not TroopTree.army_rows("a", 100).any(func(q: Dictionary) -> bool: return q["loadout"] == "tt:a:" + id))
	for q in [["a:edward", "a_gale", 20], ["a:grant", "a_gale", 10], ["a:chris", "a_ironrock", 20], ["a:gerwin", "a_ironrock", 10], ["a:cheff", "a_ironrock", 15]]:
		var n := 0
		var all := 0
		for row: Dictionary in TroopTree.army_rows(q[0], 100):
			all += int(row["count"])
			n += int(row["count"]) if row["loadout"] == "tt:a:" + q[1] else 0
		chk("領主編成 %s：100 人裡 %s %d 人" % q, all == 100 and n == q[2], "%d／%d" % [n, all])
		chk("世界地圖有一位領主帶 %s" % q[0], WorldDefs.FIVE_LORDS.filter(func(l: Dictionary) -> bool: return str(l.get("army", "")) == q[0]).size() == 1)
	chk("稱號寫法：「鐵岩」克里斯男爵", LordDefs.full_name(LordDefs.by_id("a_chris")) == "「鐵岩」克里斯男爵", LordDefs.full_name(LordDefs.by_id("a_chris")))


## 山貓騎士與貓爪團（Leo 2026-12-27）：裝甲 62%、馬甲 25%、兩袋投擲斧（落馬後也在）；三份編成的騎兵比例
func _check_lynx() -> void:
	var m := UnitDefs.get_def(UnitDefs.index_of("tt:d:d_lynx"))
	var foot := UnitDefs.get_def(int(m["dismount"]))
	var h: Dictionary = TroopDefs.HORSES[m["horse"]]
	chk("山貓騎士：裝甲 62%、披甲戰馬 160 血 25% 減傷、大盾、投擲斧 10 把（落馬後照帶）", is_equal_approx(m["armor_reduce"], 0.62) and m["shield"] and float(h["hp"]) == 160.0
		and is_equal_approx(h["armor_reduce"], 0.25) and int(m["ammo"]) == 10 and int(foot["ammo"]) == 10 and int(foot["unit"]) == 0, "%s %s" % [m["ammo"], foot["ammo"]])
	chk("山貓騎士不在 D 國預設軍團", not TroopTree.army_rows("d", 100).any(func(r: Dictionary) -> bool: return r["loadout"] == "tt:d:d_lynx"))
	for q in [["d:lynx35", 35, 30], ["d:lynx25", 25, 21], ["d:lynx20", 20, 17]]:
		var n := [0, 0, 0]
		for r: Dictionary in TroopTree.army_rows(q[0], 100):
			n[0] += int(r["count"])
			n[1] += int(r["count"]) if int(r["unit"]) == 2 else 0
			n[2] += int(r["count"]) if r["loadout"] == "tt:d:d_lynx" else 0
		chk("領主編成 %s：100 人裡騎兵 %d 人、山貓騎士 %d 人" % q, n == [100, q[1], q[2]], str(n))
	var five := WorldDefs.FIVE_LORDS.filter(func(l: Dictionary) -> bool: return str(l.get("army", "")).begins_with("d:lynx"))
	chk("世界地圖有貓爪團的五位；讓位的領主不在地圖上、資料還在", five.size() == 5 and LordDefs.LORDS.filter(func(l: Dictionary) -> bool: return l.get("reserve", false) and l["fac"] == "d").size() == 5
		and not WorldDefs.FIVE_LORDS.any(func(l: Dictionary) -> bool: return LordDefs.by_id(l.get("look", "")).get("reserve", false)))
	chk("稱號寫法", LordDefs.full_name(LordDefs.by_id("d_bengt")) == "「山貓」本特雅爾")


## 國王與領主（LordDefs，2026-12-24）：只換外觀，數值跟底子兵種那一組裝備逐欄位相同（自己拼裝備的國王只比盔甲、熟練度、馬）；血量是 LordDefs 的 hp；圖都有烘；不在兵種選單
func _check_lords() -> void:
	var skip := ["id", "name", "tree", "look", "mix", "hp_mult"]
	var bad: Array[String] = []
	var no_art: Array[String] = []
	for l: Dictionary in LordDefs.LORDS:
		var cid := LordDefs.config_id(l["id"])
		var own_kit: bool = l["kit"] is Dictionary
		var kit := 0 if own_kit else int(l["kit"])
		var base_id := TroopTree.config_id(l["fac"], l["troop"]) + ("#%d" % kit if kit > 0 else "")
		var pairs := [[cid, base_id]]
		for c: Dictionary in UnitDefs.configs():      # 落馬、破盾、換武器的衍生配置
			if str(c["id"]).begins_with(cid + "@"):
				pairs.append([c["id"], base_id + "@" + str(c["id"]).get_slice("@", 1)])
		for p: Array in pairs:
			var a := UnitDefs.get_def(UnitDefs.index_of(p[0]))
			var b := UnitDefs.get_def(UnitDefs.index_of(base_id if own_kit else p[1]))
			if a["id"] != p[0] or (not own_kit and b["id"] != p[1]):
				bad.append("%s 找不到對應的 %s" % p)
				continue
			if not is_equal_approx(float(a["hp_mult"]) * TroopDefs.BASE_HP, float(l["hp"])):
				bad.append("%s 的血量" % p[0])
			for k: String in a:
				if skip.has(k) or (k in ["prof", "skills"] and l.has(k)) or (l.get("own", []) as Array).has(k) or (own_kit and not k in ["armor_reduce", "prof", "horse", "skills", "tier"]):
					continue
				if k == "horse":
					var ha: Dictionary = TroopDefs.HORSES.get(a[k], {}).duplicate()
					var hb: Dictionary = TroopDefs.HORSES.get(b[k], {}).duplicate()
					ha.erase("art")
					hb.erase("art")
					if ha != hb:
						bad.append("%s 的馬" % p[0])
				elif k in ["dismount", "foot_bow", "broken", "spent", "alt", "ws_main", "ws_bow", "ws_close"]:
					if (int(a[k]) < 0) != (int(b[k]) < 0):
						bad.append("%s %s" % [p[0], k])
				elif k != "ws" and p[0] == cid and k in ["faction", "troop", "tier"] and kit > 0:
					continue                            # 隨機裝備的第二組以後沒有帶兵種資訊
				elif k == "armor_reduce" and is_equal_approx(minf(float(a[k]), UnitDefs.ARMOR_CAP), float(b[k])):
					continue                            # 同一套盔甲，領主的減傷上限比士兵高（ARMOR_CAP_HERO）
				elif k != "ws" and str(a[k]) != str(b[k]):
					bad.append("%s %s：%s≠%s" % [p[0], k, a[k], b[k]])
			if not FileAccess.file_exists("res://art/hd/look_%s/%s.json" % [a["look"], a["layer"]]):
				no_art.append("%s 的 %s" % [p[0], a["layer"]])
			elif FileAccess.get_file_as_bytes("res://art/hd/look_%s/%s.png" % [a["look"], a["layer"]]).size() < 5000:
				no_art.append("%s 的 %s 是空圖" % [p[0], a["layer"]])
		var art := TroopDefs.mount_art(str(l.get("horse", "")))
		if l.has("horse") and not FileAccess.file_exists("res://art/hd/%s/sprites.json" % art):
			no_art.append(art)
		if UnitDefs.resolve(cid, int(UnitDefs.get_def(UnitDefs.index_of(cid))["unit"])) != UnitDefs.index_of(cid) \
				or Array(UnitDefs.tree_options_for(int(UnitDefs.get_def(UnitDefs.index_of(cid))["unit"]))).has(UnitDefs.index_of(cid)):
			bad.append("%s 要能指定、但不在兵種選單" % cid)
	chk("%d 位領主只換外觀與血量，其他數值跟底子兵種相同" % LordDefs.LORDS.size(), bad.is_empty(), "、".join(bad.slice(0, 12)))
	chk("領主的外型、每種武器與坐騎的圖都有", no_art.is_empty(), "、".join(no_art))
	# 境外蠻族：18 個部落各一位首領（盟主也算），部落屬於自己那一群，盟主只有一位
	var tribal := LordDefs.LORDS.filter(func(l: Dictionary) -> bool: return l.has("tribe"))
	var culture := {"n": "steppe", "o": "oasis", "f": "darkwood", "m": "ridge"}
	chk("%d 位蠻族領主的部落對得上文化群" % tribal.size(), tribal.size() == 25 and tribal.all(func(l: Dictionary) -> bool: return TribeFlags.TRIBES[l["tribe"]]["culture"] == culture[l["fac"]]))
	chk("18 個部落各有一位首領、聯盟只有一位盟主", TribeFlags.TRIBES.keys().all(func(t: String) -> bool:
			return tribal.filter(func(l: Dictionary) -> bool: return l["tribe"] == t and l["title"] in ["首領", "盟主"]).size() == 1)
		and tribal.filter(func(l: Dictionary) -> bool: return l.get("leader", false)).size() == 1)


## mix 裡每個配置（含落馬、盾破、丟完的衍生配置）盔甲都是 a
func _all_armor(mix: PackedInt32Array, a: float) -> bool:
	for k in mix:
		var d := UnitDefs.get_def(k)
		if not is_equal_approx(d["armor_reduce"], a):
			return false
		for f in ["broken", "dismount", "foot_bow", "spent"]:
			if int(d[f]) >= 0 and not is_equal_approx(UnitDefs.get_def(int(d[f]))["armor_reduce"], a):
				return false
	return true


## 騎兵下馬後武器不變（2027-01-01 Leo）：傷害、破甲、破盾、攻擊距離都相同
func _check_same_weapon() -> void:
	var bad: Array = []
	var n := 0
	for l in range(UnitDefs.ALL.size(), UnitDefs.count()):
		var d := UnitDefs.get_def(l)
		if int(d["unit"]) != 2 or str(d["id"]).begins_with("tt:generic") or str(d["id"]).begins_with("tt:example"):
			continue
		for key in ["dismount", "foot_bow"]:
			if int(d[key]) < 0 or (key == "dismount" and str(WeaponDefs.by_id(d["weapon_id"])["kind"]) == "bow") or (key == "dismount" and float(d["couch_dmg"]) > 0.0):
				continue
			var f := UnitDefs.get_def(int(d[key]))
			n += 1
			var same: bool = f["weapon_id"] == d["weapon_id"] and ["armor_pierce", "shield_dmg", "dmg_min", "dmg_max"].all(func(k: String) -> bool: return is_equal_approx(f[k], d[k]))
			if not same or (key == "dismount" and not is_equal_approx(f["reach"], d["reach"])):
				bad.append("%s→%s" % [d["id"], f["id"]])
	chk("騎兵下馬後同一把武器、傷害與距離不變（%d 組）" % n, n > 100 and bad.is_empty(), str(bad.slice(0, 6)))
