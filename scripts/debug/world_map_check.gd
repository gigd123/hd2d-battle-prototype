extends SceneTree
## 大地圖檢查（不開畫面）：
##   godot --headless --path . -s res://scripts/debug/world_map_check.gd
## 檢查：走遍四個據點與四個角落、地形速度、進城補兵、傷兵恢復、追上軍隊、存檔讀檔後狀態相同且接著跑也相同。結尾 PASS／FAIL。

const TMP := "user://world_map_check.json"
var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_map] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


## 跑到玩家停下（或進據點）為止，回傳花了幾小時；跑太久回傳 -1
func _travel(w: WorldState) -> float:
	var t0 := w.ticks
	while w.player()["go"]["kind"] != "":
		w.tick()
		if w.ticks - t0 > 200.0 / WorldState.TICK:
			return -1.0
	return (w.ticks - t0) * WorldState.TICK


func _init() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	chk("玩家開局 80 人", WorldState.count(me, "n") == 80 and w.parties.size() == 6)
	var far := WorldDefs.SIZE * 0.5
	for c in [Vector2(-far.x, -far.y), Vector2(far.x, -far.y), Vector2(far.x, far.y), Vector2(-far.x, far.y)]:
		w.go_point(WorldDefs.PLAYER, c)
		var h := _travel(w)
		chk("走到角落 %s" % c, h > 0.0 and me["pos"].is_equal_approx(WorldDefs.clamp_to_map(c)), "%.1f 小時" % h)
	for s in WorldDefs.SETTLEMENTS:
		w.go_town(WorldDefs.PLAYER, s["id"])
		var h := _travel(w)
		var own: bool = s["nation"] == "a"
		chk("走到%s（%s）" % [s["name"], "進城" if own else "敵方，停在城外"], h > 0.0 and (me["inside"] == s["id"]) == own, "%.1f 小時" % h)
	# 五種區域都有出現的地形、速度倍率有套用
	me["inside"] = ""
	me["pos"] = Vector2(-80, 60)
	var plain := WorldState.speed(me)
	for r in [[Vector2(-44, 34), BattleTerrain.Type.FOREST], [Vector2(-62, -48), BattleTerrain.Type.HILLS], [Vector2(4, 0), BattleTerrain.Type.RIVER]]:
		me["pos"] = r[0]
		chk("%s的速度" % BattleTerrain.TYPE_NAMES[r[1]], WorldDefs.terrain_at(r[0]) == r[1] and is_equal_approx(WorldState.speed(me), plain * WorldDefs.TERRAIN_SPEED[r[1]]))
	# 補兵與傷兵
	for r in me["troops"]:
		var lost := int(r["n"]) / 2
		r["n"] -= lost
		r["w"] = lost / 2
	var n0 := WorldState.count(me, "n")
	var w0 := WorldState.count(me, "w")
	for i in int(12.0 / WorldState.TICK):
		w.tick()
	chk("野外不補兵、傷兵慢慢好", WorldState.count(me, "n") > n0 and WorldState.count(me, "n") + WorldState.count(me, "w") == n0 + w0)
	w.go_town(WorldDefs.PLAYER, "a_city")
	_travel(w)
	var t0 := w.ticks
	while WorldState.count(me, "n") < 80 and w.ticks - t0 < 400.0 / WorldState.TICK:
		w.tick()
	var same := true
	for r in me["troops"]:
		same = same and r["n"] == r["cap"] and r["w"] == 0
	chk("進城補回原本編成，沒有超過", same, "%.0f 小時" % ((w.ticks - t0) * WorldState.TICK))
	# 追軍隊
	w.events.clear()
	w.go_party("b_lord1", "b_lord2")
	w.go_party(WorldDefs.PLAYER, "b_lord1")
	_travel(w)
	var met := false
	for e in w.events:
		met = met or (e["kind"] == "meet" and e["party"] == WorldDefs.PLAYER and e["id"] == "b_lord1")
	chk("追上移動中的軍隊", met and me["pos"].distance_to(w.party("b_lord1")["pos"]) <= WorldDefs.CONTACT + 0.5)
	# 存讀檔：走到一半、有傷兵時存
	w.go_town(WorldDefs.PLAYER, "a_castle")
	me["troops"][0]["n"] -= 3
	me["troops"][0]["w"] += 3
	for i in 137:
		w.tick()
	chk("存檔", w.save_json(TMP))
	var v := WorldState.load_json(TMP)
	chk("讀檔後狀態相同", v != null and v.to_dict() == w.to_dict())
	if v != null:
		for i in 3000:
			w.tick()
			v.tick()
		chk("讀檔後再跑 150 小時仍相同", v.to_dict() == w.to_dict() and w.player()["inside"] == "a_castle")
	chk("壞檔回傳 null", WorldState.from_dict({"version": 1, "ticks": 0, "parties": []}) == null)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))
	print("[world_map] ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
