class_name WorldUpgrade
extends RefCounted
## 玩家的士兵升階（2026-12-27，只有五國地圖）：打仗累積經驗，夠了再花錢升成下一階的兵種。數值都在最上面，全部暫定。
## 能升成什麼直接讀兵種樹（TroopTree 每個兵種的 upgrades），這裡不寫兵種名字：樹改了，升級路線就跟著變。
##
## 經驗記在玩家名冊的每一列：r["xp"] = 這一列全部人合起來的經驗（整數，沒有 = 0）。士兵不分個人，
## 所以「可以升幾個」＝ 合計 ÷ 一個人要的。戰場上少掉的人，經驗留給活下來的同袍；
## 遣散、餓走、被俘帶不走的人，照人數比例帶走（WorldEco.trim）。
## 領主不用這個：他們照舊免費補兵。

# --- 一個人升一階要多少經驗：第 1→2、2→3、3→4、4→5 階 ---
const NEED := [15, 40, 90, 180]
# --- 一場給多少：對方每倒下一個給 CharacterStats.kill_xp（看他的階級，跟人物經驗同一張表），我方全體上場的人平分，打輸也有 ---
const SHARE := 1.0
# --- 升一階的錢 ＝ 兩階徵兵價的差 × COST：升上來跟直接徵一樣貴，只是高階的徵不到。騎兵一樣是步兵的 3 倍 ---
const COST := 1.0


## 從這個兵種升一階，一個人要多少經驗；最高階 = 0
static func need(loadout: String) -> int:
	var t := WorldEco.tier(loadout)
	return NEED[t - 1] if t <= NEED.size() else 0


## 可以升成哪些兵種（配置 id）。領主私兵、稀有兵種不行
static func options(loadout: String) -> Array:
	var fac := TroopTree.faction(loadout.get_slice(":", 1))
	var troop: Dictionary = fac["troops"].get(loadout.get_slice(":", 2), {})
	return troop.get("upgrades", []).filter(func(id):
		var d: Dictionary = fac["troops"][id]
		return not d.has("lord_only") and not d.get("rare", false)).map(func(id): return TroopTree.config_id(fac["id"], id))


static func price(from: String, to: String) -> int:
	return maxi(roundi((WorldEco.hire_price(to) - WorldEco.hire_price(from)) * COST), 0)


## 名冊這一列有幾個人經驗夠了；傷兵要先養好
static func ready(r: Dictionary) -> int:
	var one := need(r["loadout"])
	return mini(int(r.get("xp", 0)) / one, int(r["n"])) if one > 0 and not options(r["loadout"]).is_empty() else 0


static func ready_all(p: Dictionary) -> int:
	var sum := 0
	for r in p["troops"]:
		sum += ready(r)
	return sum


## 升 n 個人；經驗、錢不夠就少升。回傳實際升了幾人
static func upgrade(w: WorldState, from: String, to: String, n: int) -> int:
	if not to in options(from):
		return 0
	var me := w.player()
	for r in me["troops"]:
		if r["loadout"] != from:
			continue
		var cost := price(from, to)
		n = mini(n, ready(r))
		if cost > 0:
			n = mini(n, int(w.eco["gold"]) / cost)
		if n <= 0:
			return 0
		w.eco["gold"] -= n * cost
		r["xp"] = int(r["xp"]) - n * need(from)
		r["n"] -= n
		r["cap"] -= n                          # 人數與編成一起減：升走的人不算「走了」，剩下的人經驗不變
		WorldEco._add(me, to, n)
		WorldEco.trim(me)
		return n
	return 0


# ---------------------------------------------------------------------------
# 戰後（WorldBattle）
# ---------------------------------------------------------------------------
## 這一場每個人分到多少經驗
static func per_head(res: BattleResult) -> float:
	var sum := 0.0
	for e in res.sides[1]:
		sum += int(e["dead"]) * CharacterStats.kill_xp(WorldEco.tier(e["loadout"]))
	return sum * SHARE / maxf(res.total(0, "start"), 1.0)


## 傷亡寫回名冊之後，活下來的人（含傷兵）每人加 each。最多存到全部的人都能升一階。回傳戰報那一行，沒有就是空的
static func drill(p: Dictionary, each: float) -> String:
	for r in p["troops"]:
		var men := int(r["n"]) + int(r["w"])
		r["xp"] = mini(int(r.get("xp", 0)) + roundi(each * men), men * need(r["loadout"]))
	if roundi(each) <= 0 or p["troops"].is_empty():
		return ""
	var k := ready_all(p)
	return Lang.t("士兵經驗：每人 +{0}", [roundi(each)]) + (Lang.t("，{0} 人可以升級（按 U）", [k]) if k > 0 else "")
