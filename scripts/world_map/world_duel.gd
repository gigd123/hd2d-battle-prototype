class_name WorldDuel
extends WorldBattle
## 單挑（2026-12-28，最小版）：平地上玩家一個人對一位名將，用自己身上的武器與馬。誰先倒下誰輸，不會死、不會被俘、不影響部隊。
## 借大地圖與戰場的接口（WorldBattle）：玩家是藍軍、我方沒有士兵；分勝負的規則在 BattleManager.duel。

const TOUGH := 1.2                         # 對手的血量 = 他自己的 hp（WorldCompanions）× 這個；電腦主將另外 × 2（BattleMorale.LORD_HP），祁照野約 420
const STYLE := "charger"

var foe := ""


static func challenge(w: WorldState, id: String) -> WorldDuel:
	var b := WorldDuel.new()
	b.world = w
	b.foe = id
	b.us = [w.player()]
	var row := WorldCompanions.guest_row(w, id, TOUGH)
	b.them = [{"id": "duel", "name": WorldCompanions.def(id)["name"], "nation": WorldCompanions.def(id)["nation"], "pos": w.player()["pos"], "troops": []}]
	b.setup = make_setup(w, b.us, b.them)
	b.setup.armies = [[], [row]]
	b.setup.terrain_type = BattleTerrain.Type.PLAINS
	b.setup.layout = FieldLayout.CLASSIC
	b.setup.formation = false
	b.setup.hero_style = ["", STYLE]           # 有風格才有英雄 AI；單挑時怎麼打在 BattleHeroAI.pre_decide
	b.setup.ai_mode[1] = BattleSetup.AiMode.CHARGE
	return b


func _close(how: End, _res: BattleResult) -> void:
	done = true
	end = End.WIN if how == End.WIN else End.LOSE
	var who: String = WorldCompanions.def(foe)["name"]
	if won():
		world.mates["won"].append(foe)
		report = [Lang.t("單挑勝利：{0}", [who])]
		report.append(WorldCompanions.words(foe, "join"))
		if WorldCompanions.hire(world, foe):
			report.append(Lang.t("{0}加入了你的隊伍（按 P 看夥伴）", [who]))
	else:
		world.mates["retry"][foe] = world.ticks + int(WorldCompanions.RETRY_DAYS * 24.0 / WorldState.TICK)
		report = [Lang.t("單挑落敗：{0}", [who]), Lang.t("「還差一點。{0} 天後再來找我。」", [int(WorldCompanions.RETRY_DAYS)])]
	WorldCompanions.sync(world)
	if can_save:
		world.save_json(WorldState.save_path())
