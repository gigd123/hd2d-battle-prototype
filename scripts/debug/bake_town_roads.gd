extends Node
## 五國地圖的據點之間走過去多遠，先算好存成 art/world/five_nations_roads.json（領主攻城、騷擾用）。
## 改了地圖或據點位置（bake_five_nations.py）之後要重跑：
##   godot --headless --path . res://scenes/bake_town_roads.tscn


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var g := WorldDefs.grid
	var all := WorldDefs.settlements
	var out := {}
	for s in all:
		out[s["id"]] = []
	for i in all.size():
		for j in range(i + 1, all.size()):
			var from := WorldState.gate(all[i])
			var cost := snappedf(g.path_cost(from, g.find_path(from, WorldState.gate(all[j]))), 0.1)
			out[all[i]["id"]].append([cost, all[j]["id"]])
			out[all[j]["id"]].append([cost, all[i]["id"]])
	for id in out:
		out[id].sort()
		out[id] = out[id].map(func(e): return [e[1], e[0]])
	var f := FileAccess.open(WorldGrid.DIR + WorldDefs.map + "_roads.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("據點 %d 座" % out.size())
	get_tree().quit()
