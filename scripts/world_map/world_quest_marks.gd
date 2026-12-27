class_name WorldQuestMarks
extends Node3D
## 大地圖上任務目標頭上的「！」（只有畫面）。看不到的強盜、領主也標：消息是託你的人給的。

const UP := 13.0                           # 據點上面
const UP_GANG := 8.5                       # 強盜的旗子上面
var view: Node3D                           # world_map_view.gd


func _process(_delta: float) -> void:
	var at: Array = []
	for q in view.world.quests["on"]:
		for p in WorldQuests.spots(view.world, q):
			at.append(WorldMapArt.at3(p, UP_GANG if q["kind"] == "bounty" else UP))
	while get_child_count() < at.size():
		add_child(WorldMapArt.label("！", 0.0, 64, Color(1.0, 0.82, 0.2)))
	for i in get_child_count():
		var l := get_child(i) as Label3D
		l.visible = i < at.size()
		if l.visible:
			l.position = at[i]
