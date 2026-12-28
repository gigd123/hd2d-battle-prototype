class_name InputBindings
extends RefCounted
## 預設按鍵配置（唯一一份）。遊戲程式只認動作名稱（例如 "skill_1"），不認實際按鍵；
## 之後做「自訂按鍵」時只要改 InputMap 並存檔，技能、角色、指揮程式都不用動。
##
## 每一筆：id = 動作名稱、label = 說明文字（空字串 = 不列在說明裡）、group = 說明分組、
## keys = 鍵盤按鍵（physical keycode）、mouse = 滑鼠按鍵。
## 按鍵操作說明畫面直接讀 InputMap，所以改鍵後說明也會跟著變。

const GROUPS := ["個人操作", "部隊選擇", "陣型", "部隊命令"]

const DEFAULTS := [
	# --- 個人操作 ---
	{"id": "move_forward", "label": "向前移動（按住逐漸加速，不需要衝刺鍵）", "group": "個人操作", "keys": [KEY_W, KEY_UP]},
	{"id": "move_left", "label": "向左移動", "group": "個人操作", "keys": [KEY_A, KEY_LEFT]},
	{"id": "move_right", "label": "向右移動", "group": "個人操作", "keys": [KEY_D, KEY_RIGHT]},
	{"id": "move_back", "label": "後退（騎馬時是勒馬急停）", "group": "個人操作", "keys": [KEY_S, KEY_DOWN]},
	{"id": "interact", "label": "互動：靠近馬匹時上馬（敵方的空馬也能騎）；騎馬時鏡頭往下看才能下馬", "group": "個人操作", "keys": [KEY_F]},
	{"id": "jump", "label": "跳躍（步行時）", "group": "個人操作", "keys": [KEY_SPACE]},
	{"id": "attack", "label": "攻擊（按住蓄力，放開攻擊；弓：按住拉弓、放開射出）", "group": "個人操作", "mouse": [MOUSE_BUTTON_LEFT]},
	{"id": "block", "label": "舉盾／格擋（按住）", "group": "個人操作", "mouse": [MOUSE_BUTTON_RIGHT]},
	{"id": "switch_weapon", "label": "切換武器（循環攜帶的武器）", "group": "個人操作", "keys": [KEY_Q]},
	{"id": "skill_1", "label": "主動技能 1（戰吼／重整號令）", "group": "個人操作", "keys": [KEY_E]},
	{"id": "skill_2", "label": "主動技能 2（猛擊：武器砸地、前方扇形擊退，限近戰武器，戰士型）", "group": "個人操作", "keys": [KEY_R]},
	{"id": "skill_3", "label": "主動技能 3（預留）", "group": "個人操作", "keys": [KEY_T]},
	{"id": "aim_view", "label": "弓箭瞄準視角（肩後 ⇄ 第一人稱）", "group": "個人操作", "mouse": [MOUSE_BUTTON_MIDDLE]},
	{"id": "zoom_in", "label": "鏡頭拉近", "group": "個人操作", "mouse": [MOUSE_BUTTON_WHEEL_UP]},
	{"id": "zoom_out", "label": "鏡頭拉遠", "group": "個人操作", "mouse": [MOUSE_BUTTON_WHEEL_DOWN]},
	{"id": "spectate", "label": "觀戰鏡頭", "group": "個人操作", "keys": [KEY_V]},
	{"id": "show_markers", "label": "敵我標記（點一下開／關，按住暫時顯示：▼ 我方、◆ 敵方）", "group": "個人操作", "keys": [KEY_TAB]},
	{"id": "menu", "label": "選單（暫停、按鍵說明、測試功能）", "group": "個人操作", "keys": [KEY_ESCAPE]},
	# --- 部隊選擇（Ctrl＋數字 加選）---
	{"id": "select_all", "label": "全軍", "group": "部隊選擇", "keys": [KEY_1]},
	{"id": "select_inf", "label": "步兵（Ctrl 加選）", "group": "部隊選擇", "keys": [KEY_2]},
	{"id": "select_arc", "label": "弓兵（Ctrl 加選）", "group": "部隊選擇", "keys": [KEY_3]},
	{"id": "select_cav", "label": "騎兵（Ctrl 加選）", "group": "部隊選擇", "keys": [KEY_4]},
	{"id": "group_1", "label": "自訂編隊 1（預留）", "group": "部隊選擇", "keys": [KEY_5]},
	{"id": "group_2", "label": "自訂編隊 2（預留）", "group": "部隊選擇", "keys": [KEY_6]},
	{"id": "group_3", "label": "自訂編隊 3（預留）", "group": "部隊選擇", "keys": [KEY_7]},
	{"id": "group_4", "label": "自訂編隊 4（預留）", "group": "部隊選擇", "keys": [KEY_8]},
	{"id": "group_5", "label": "自訂編隊 5（預留）", "group": "部隊選擇", "keys": [KEY_9]},
	{"id": "group_6", "label": "自訂編隊 6（預留）", "group": "部隊選擇", "keys": [KEY_0]},
	# --- 陣型 ---
	{"id": "form_line", "label": "橫列", "group": "陣型", "keys": [KEY_F1]},
	{"id": "form_tight", "label": "密集", "group": "陣型", "keys": [KEY_F2]},
	{"id": "form_loose", "label": "鬆散", "group": "陣型", "keys": [KEY_F3]},
	{"id": "form_wedge", "label": "楔形", "group": "陣型", "keys": [KEY_F4]},
	{"id": "form_shieldwall", "label": "盾牆（只限有盾的步兵）", "group": "陣型", "keys": [KEY_F5]},
	{"id": "toggle_keep", "label": "保持陣型 開／關", "group": "陣型", "keys": [KEY_F6]},
	# --- 部隊命令 ---
	{"id": "order_charge", "label": "衝鋒", "group": "部隊命令", "keys": [KEY_G]},
	{"id": "order_hold", "label": "在此集結", "group": "部隊命令", "keys": [KEY_H]},
	{"id": "order_stand", "label": "堅守：就地守住陣地，只打衝到身邊的敵人、不衝出去追擊（再按一次解除，換別的命令也會解除）", "group": "部隊命令", "keys": [KEY_C]},
	{"id": "order_follow", "label": "跟隨我", "group": "部隊命令", "keys": [KEY_Y]},
	{"id": "order_move", "label": "移動到準心位置", "group": "部隊命令", "keys": [KEY_B]},
	{"id": "order_advance", "label": "前進 15 公尺", "group": "部隊命令", "keys": [KEY_X]},
	{"id": "order_retreat", "label": "後退 15 公尺", "group": "部隊命令", "keys": [KEY_Z]},
	{"id": "order_attack", "label": "攻擊準心附近的敵方小隊", "group": "部隊命令", "keys": [KEY_N]},
	{"id": "order_mount", "label": "騎兵下馬／上馬（選取的部隊有人騎馬就下馬，都下馬了就上馬；城牆、雲梯上不能上馬）", "group": "部隊命令", "keys": [KEY_M]},
]

const MOUSE_NAMES := {
	MOUSE_BUTTON_LEFT: "滑鼠左鍵", MOUSE_BUTTON_RIGHT: "滑鼠右鍵", MOUSE_BUTTON_MIDDLE: "滑鼠中鍵",
	MOUSE_BUTTON_WHEEL_UP: "滾輪上", MOUSE_BUTTON_WHEEL_DOWN: "滾輪下",
}


## 套用預設按鍵（清掉動作原本的按鍵再加上預設）。之後的自訂按鍵存檔會在這之後覆蓋。
static func apply_defaults() -> void:
	for d: Dictionary in DEFAULTS:
		var id: StringName = d["id"]
		if InputMap.has_action(id):
			InputMap.action_erase_events(id)
		else:
			InputMap.add_action(id)
		for k in d.get("keys", []):
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(id, ev)
		for b in d.get("mouse", []):
			var mb := InputEventMouseButton.new()
			mb.button_index = b
			InputMap.action_add_event(id, mb)


## 動作目前綁定的按鍵文字（讀 InputMap，改鍵後也正確）；只列第一個主要按鍵，方向鍵等備用鍵略過
static func key_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return ""
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var k := (ev as InputEventKey).physical_keycode
			if k in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT] and InputMap.action_get_events(action).size() > 1:
				continue
			return "Esc" if k == KEY_ESCAPE else OS.get_keycode_string(k)
		if ev is InputEventMouseButton:
			return MOUSE_NAMES.get((ev as InputEventMouseButton).button_index, "滑鼠按鍵")
	return ""


## 某一組的說明列：[[按鍵, 說明], ...]
static func help_rows(group: String) -> Array:
	var out: Array = []
	for d: Dictionary in DEFAULTS:
		if d["id"] == "skill_1" and not BattleSetup.morale_on:
			continue            # 戰吼、重整號令只有士氣效果，士氣隱藏時不列
		if d["group"] == group and d["label"] != "":
			out.append([key_text(d["id"]), d["label"]])
	if group == "個人操作":
		out.append(["滑鼠移動", "轉動鏡頭與面向"])
	return out
