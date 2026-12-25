class_name TownLayouts
extends RefCounted
## 據點格局清單，與格局資料的讀法。一座據點一個檔（layouts/*.gd 的 const LAYOUT），加進 FILES 就會出現在選單。
##
## 座標是平面圖的像素（center = 世界原點、scale = 一像素幾公尺；圖的上方 = 北 = −Z），換一張平面圖照著描就能做出另一座城。
##   map 地圖邊長（公尺）；wall_h 城牆高；mound 城堡下的土丘高；bumps 地面起伏；sun 太陽水平角
##   spawn／face／horse 玩家起點、面向、馬的位置
##   paint     地面：[種類, "line", 寬（公尺）, 點] 或 [種類, "poly", 點, 濃度]；種類 dirt 泥、pave 鋪石、soil 田、straw 乾草地、grass 擦回草地；後面的蓋過前面的
##   walls     城牆：[起點, 終點, 選項]，順著走時城內在右手邊
##   parts_list 建築與道具：[零件, x, y, 轉幾度（0 = 正面朝南、90 朝東、180 朝北、−90 朝西）, 選項]；零件見 town_parts_a.gd
##   fences    圍籬：[種類, 點]
##   trees     樹：[x, y, 大小]；forest 外圍自動撒的樹
##   terraces 高平台：[多邊形, 高度]，山壁再加 Vector2(離中線多遠開始變矮, 多遠變平)；dirt_tint、grass_tint 地面色調；stream 小溪：{"pts", "w" 寬（公尺）, "depth" 深（不寫 = 1）}；wall_opt 每段城牆共用的選項；wall_walk 檢查用：從樓梯口走上城牆的路線
##   places    地點：[名稱, x, y, 備註]，走近時顯示；以後的商店、對話、任務掛在這裡
##   people    人：[外觀, 路線, 站著時的面向]；horses 拴著的馬：[x, y, 角度, 圖集（不寫 = 馬；reindeer 馴鹿、snow_deer 雪鹿）]
##   snow      true = 雪地（地面、光、樹、牆頭積雪）

const FILES := ["a_town", "a_castle", "a_village", "b_town", "b_castle", "b_village",
	"c_town", "c_castle", "c_village", "d_town", "d_castle", "d_village", "e_town", "e_castle", "e_village",
	"n_town", "n_fort", "n_camp", "o_town", "o_fort", "o_camp",
	"f_town", "f_fort", "f_camp", "m_town", "m_fort", "m_camp"] + RECIPES + VARIANTS
## 用模組拼的據點：recipes/〔編號〕.gd 的 const RECIPE，由 TownCompose 展開成同樣的格局。一國一排：城鎮、城堡、村莊
const RECIPES := ["a_town_gold", "a_town_river", "a_castle_hazel", "a_castle_north", "a_castle_bridge",
	"a_town_port", "a_town_silver", "a_castle_moat", "a_castle_vine", "a_castle_cross", "a_castle_falls", "a_castle_coast",
	"a_town_abbey", "a_castle_bend", "a_castle_hunt", "a_castle_motte", "a_village_cross", "a_village_ring", "a_village_mill", "a_village_manor",
	"b_wall_town", "b_town_craft", "b_wall_south", "b_wall_castle", "b_castle_lake",
	"b_town_terrace", "b_town_canal", "b_castle_ridge", "b_castle_isle", "b_castle_desert", "b_castle_palace", "b_castle_lock",
	"b_town_oasis", "b_castle_eight", "b_castle_sea", "b_castle_karst", "b_village_road", "b_village_court", "b_village_canal", "b_village_terrace",
	"c_town_spring", "c_castle_isle", "c_castle_cliff", "c_castle_bay", "c_castle_ring", "c_castle_steps",
	"d_castle_ring", "d_castle_isle", "d_castle_pass", "d_castle_cape", "d_castle_falls",
	"d_castle_bog", "d_castle_wood", "d_castle_ship", "d_castle_barrow", "d_castle_iron",
	"c_town_lake", "c_town_herd", "c_castle_west", "c_castle_east", "c_village_pond", "c_village_pine",
	"d_town_fjord", "d_town_cape", "d_castle_west", "d_castle_south", "d_town_hill", "d_village_fire", "d_village_shore",
	"e_town_royal", "e_town_valley", "e_castle_old", "e_castle_kin", "e_castle_gorge", "e_village_mine"]
## 用同一個村莊模板變出來的村莊：town_variants.gd 的 const V，由 TownVary 展開
const VARIANTS := [
	"a_village_ring_river", "a_village_ring_wood", "a_village_ring_hill", "a_village_lake", "a_village_wood", "a_village_hill",
	"a_village_river", "a_village_farm", "a_village_cross_lake", "a_village_cross_wood", "a_village_cross_hill", "a_village_cross_river",
	"a_village_cross_orchard", "a_village_ring_farm", "a_village_mill_wood", "a_village_mill_hill", "a_village_mill_orchard", "a_village_mill_lake",
	"a_village_manor_lake", "a_village_manor_hill", "a_village_manor_wood", "a_village_manor_river", "a_village_manor_farm",
	"b_village_court_lake", "b_village_court_wood", "b_village_court_hill", "b_village_lake", "b_village_wood", "b_village_hill",
	"b_village_orchard", "b_village_road_lake", "b_village_road_river", "b_village_road_hill", "b_village_road_wood", "b_village_road_farm",
	"b_village_court_river", "b_village_canal_lake", "b_village_canal_wood", "b_village_canal_hill", "b_village_canal_farm", "b_village_terrace_lake",
	"b_village_terrace_river", "b_village_terrace_wood", "b_village_terrace_hill", "b_village_terrace_farm",
	"c_village_lake", "c_village_wood", "c_village_hill", "c_village_river", "c_village_herd", "c_village_pond_lake",
	"c_village_pond_wood", "c_village_pond_hill", "c_village_pond_river", "c_village_pond_herd", "c_village_pine_lake", "c_village_pine_hill",
	"c_village_pine_river", "c_village_pine_herd",
	"d_village_wood", "d_village_hill", "d_village_lake", "d_village_farm", "d_village_mere", "d_village_fire_lake",
	"d_village_fire_wood", "d_village_fire_hill", "d_village_fire_river", "d_village_fire_farm", "d_village_shore_wood", "d_village_shore_hill",
	"d_village_shore_ship", "d_village_shore_farm", "d_village_shore_river",
	"e_village_lake", "e_village_mine_wood"]

static var _made := {}               # 展開過的配方


static func layout(id: String) -> Dictionary:
	if id in RECIPES or id in VARIANTS:
		if not _made.has(id):
			_made[id] = TownCompose.expand(recipe(id)) if id in RECIPES else TownVary.expand(id, TownVariants.V[id])
		return _made[id]
	return (load("res://scripts/settlement/layouts/%s.gd" % id) as GDScript).get_script_constant_map()["LAYOUT"]


static func recipe(id: String) -> Dictionary:
	return (load("res://scripts/settlement/recipes/%s.gd" % id) as GDScript).get_script_constant_map()["RECIPE"]


## 選單用的資料，不展開配方：國家名稱、種類、名稱、一句話、fight 能打哪一種仗（siege 攻城、raid 村莊戰、both 兩段式、空的 = 只能走動）
static func card(id: String) -> Dictionary:
	if id in RECIPES or id in VARIANTS:
		var v: Dictionary = recipe(id) if id in RECIPES else TownVariants.V[id]
		var r: Dictionary = v if id in RECIPES else card(v["base"])
		return {"group": r["group"] if r.has("group") else TownStyle.S[r["nation"]]["name"], "kind": r["kind"], "name": v["name"], "note": v.get("note", ""),
			"fight": r["fight"] if id in VARIANTS else _fight(r.has("ring") and not (r.get("siege", {}) is bool), r.has("raid"))}
	var l := layout(id)
	return {"group": (l["name"] as String).trim_suffix(l["kind"]), "kind": l["kind"], "name": "原版" + l["kind"], "note": "", "fight": _fight(l.has("siege"), l.has("raid"))}


static func _fight(siege: bool, raid: bool) -> String:
	return "both" if siege and raid else "siege" if siege else "raid" if raid else ""


## 平面圖座標 → 世界座標（y = 0）
static func at(lay: Dictionary, p: Vector2) -> Vector3:
	return place(lay, plan(lay, p))


## 平面圖像素 → 公尺，還沒套 "xf"
static func plan(lay: Dictionary, p: Vector2) -> Vector3:
	var q: Vector2 = (p - (lay["center"] as Vector2)) * float(lay["scale"])
	return Vector3(q.x, 0, q.y)


## 整座據點搬到別的座標：走動時沒有 "xf"；攻城戰由 SiegeLayout.town_layout() 填，把城轉到「攻方在西」的攻城座標
static func place(lay: Dictionary, p: Vector3) -> Vector3:
	return (lay["xf"] as Transform3D) * p if lay.has("xf") else p


## 平面圖上的角度（度）加上整座據點轉了幾度
static func turn(lay: Dictionary, deg: float) -> float:
	return deg + (rad_to_deg((lay["xf"] as Transform3D).basis.get_euler().y) if lay.has("xf") else 0.0)
