class_name WorldDefs
extends RefCounted
## 最小大地圖的固定資料與數值（2026-12-23，原型）：地形區域、據點、開局的領主。全部是佔位名稱與暫定數值，改這裡就好。
## 單位：地圖 1 單位只是抽象距離（一個據點到下一個約 60～90），時間用「小時」。

const SIZE := Vector2(240, 160)            # 地圖範圍，中心在原點（x 往東、y 對應 3D 的 z 往南）
const EDGE := 4.0                          # 離地圖邊緣至少這麼遠
const PLAYER := "player"

# --- 移動 ---
const BASE_SPEED := 4.0                    # 每小時幾單位（小部隊、純步兵、平原）
const SIZE_SLOW := 0.0015                  # 每多一人慢 0.15%，最多慢三成
const SIZE_SLOW_MAX := 0.30
const CAV_FAST := 0.30                     # 全騎兵時快三成，照比例算
## 各地形的移動倍率，順序同 BattleTerrain.Type（平原、丘陵、森林、河谷、雪地）
const TERRAIN_SPEED := [1.0, 0.75, 0.7, 0.6, 0.7]
const CONTACT := 3.0                       # 兩支軍隊多近算碰上、多近算抵達據點

# --- 補兵與傷兵 ---
const REFILL_PER_HOUR := 2.0               # 在己方據點每小時補幾人（補到原本編成）
const HEAL_FIELD := 1.0 / 72.0             # 傷兵每小時恢復的比例：野外平均 3 天
const HEAL_TOWN := 1.0 / 24.0              # 據點裡平均 1 天

const NATION_COLOR := {"a": Color(0.25, 0.45, 0.85), "b": Color(0.80, 0.24, 0.20)}

## 地形區域：先比對河，再依序比對圓形區域，都不在就是平原。r = 半徑
const RIVER := [Vector2(14, -80), Vector2(6, -52), Vector2(16, -26), Vector2(4, 0), Vector2(-8, 24), Vector2(4, 50), Vector2(-4, 80)]
const RIVER_VALLEY := 9.0                  # 離河中線多近算河谷
const RIVER_WATER := 2.6                   # 畫面上的水面半寬
const REGIONS := [
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(-44, 34), "r": 21.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(-28, 48), "r": 15.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(44, -46), "r": 20.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(66, -58), "r": 14.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(-62, -48), "r": 24.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(-36, -30), "r": 16.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(58, 42), "r": 25.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(34, 22), "r": 14.0},
]

const SETTLEMENTS := [
	{"id": "a_city", "name": "白橡城", "kind": "city", "nation": "a", "at": Vector2(-88, 14)},
	{"id": "a_castle", "name": "鷹崖堡", "kind": "castle", "nation": "a", "at": Vector2(-50, -42)},
	{"id": "b_city", "name": "臨川城", "kind": "city", "nation": "b", "at": Vector2(90, -12)},
	{"id": "b_castle", "name": "赤嶺關", "kind": "castle", "nation": "b", "at": Vector2(52, 38)},
]

## 開局的軍隊。第一筆是玩家。size = 編成人數，兵種比例用各國預設混合軍團
const PARTIES := [
	{"id": PLAYER, "name": "你", "nation": "a", "size": 80, "at": Vector2(-76, 20)},
	{"id": "a_lord1", "name": "艾德蒙伯爵", "nation": "a", "size": 75, "at": Vector2(-96, 26)},
	{"id": "a_lord2", "name": "海瑟男爵", "nation": "a", "size": 60, "at": Vector2(-42, -34)},
	{"id": "b_lord1", "name": "衛長風", "nation": "b", "size": 100, "at": Vector2(80, -2)},
	{"id": "b_lord2", "name": "沈嵐", "nation": "b", "size": 85, "at": Vector2(98, -24)},
	{"id": "b_lord3", "name": "賀朔", "nation": "b", "size": 70, "at": Vector2(44, 46)},
]


static func settlement(id: String) -> Dictionary:
	for s in SETTLEMENTS:
		if s["id"] == id:
			return s
	return {}


static func river_dist(p: Vector2) -> float:
	var best := INF
	for k in RIVER.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, RIVER[k], RIVER[k + 1])))
	return best


## 這個位置是哪種地形（BattleTerrain.Type）：決定移動速度，也決定在這裡開打時進哪種戰場
static func terrain_at(p: Vector2) -> int:
	if river_dist(p) <= RIVER_VALLEY:
		return BattleTerrain.Type.RIVER
	for r in REGIONS:
		if p.distance_to(r["at"]) <= float(r["r"]):
			return int(r["type"])
	return BattleTerrain.Type.PLAINS


static func clamp_to_map(p: Vector2) -> Vector2:
	var h := SIZE * 0.5 - Vector2(EDGE, EDGE)
	return p.clamp(-h, h)
