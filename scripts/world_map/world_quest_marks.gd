class_name WorldQuestMarks
extends Node3D
## 大地圖上任務目標頭上的「！」，旅店聽來的「？」（只有畫面）。看不到的強盜、領主也標：消息是別人給的。
## 「！」跟著目標走；「？」是打聽時的位置（WorldRumors），看得到本人就不標。

const UP := 13.0                           # 據點上面
const UP_GANG := 8.5                       # 強盜的旗子上面
const QUEST := Color(1.0, 0.82, 0.2)
const RUMOR := Color(0.65, 0.88, 1.0)
var view: Node3D                           # world_map_view.gd


func _process(_delta: float) -> void:
	var w: WorldState = view.world
	var at: Array = []                         # [位置, 字, 顏色]
	var marked := {}
	for q in w.quests["on"]:
		if q["kind"] == "bounty":
			marked[q["to"]] = true
		for p in WorldQuests.spots(w, q):
			at.append([WorldMapArt.at3(p, UP_GANG if q["kind"] == "bounty" else UP), "！", QUEST])
	for h in w.quests["heard"]:
		var p := w.party(h["id"])
		if not p.is_empty() and not marked.has(h["id"]) and (p["inside"] != "" or not view.sees(p)):
			at.append([WorldMapArt.at3(WorldRumors.spot(h), UP_GANG), "？" if WorldBandits.is_one(p) else "？" + p["name"], RUMOR])
	while get_child_count() < at.size():
		add_child(WorldMapArt.label("", 0.0, 64, QUEST))
	for i in get_child_count():
		var l := get_child(i) as Label3D
		l.visible = i < at.size()
		if l.visible:
			l.position = at[i][0]
			l.text = at[i][1]
			l.modulate = at[i][2]
			l.font_size = 64 if at[i][1].length() == 1 else 40
