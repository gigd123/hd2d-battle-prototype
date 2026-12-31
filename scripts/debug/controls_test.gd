extends Node
## 開發用：檢查新版操作按鍵與選單（--controls-test，搭配 --per-side=N）。
## 依序：步行按住 W 的加速、跳躍、上馬後按住 W 的加速、S 勒馬、命令鍵（Y 跟隨、Z 後退、C 堅守）、
## Esc 選單三個頁面、測試功能（不重載場景的項目，最後再點一個會重載場景的項目）。結果印到主控台後結束。
## --controls-shots=資料夾：同時截圖選單（需要有畫面，headless 不能截圖）

var _shots := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--controls-shots="):
			_shots = a.get_slice("=", 1)
	_run.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, true).timeout


func _tap(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)


func _shot(name: String) -> void:
	if _shots == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(_shots)
	get_viewport().get_texture().get_image().save_png(_shots.path_join(name + ".png"))


func _run() -> void:
	await _wait(1.0)
	var bf := get_tree().current_scene as Battlefield
	var pl := bf.player
	var out: Array[String] = []
	# --- 步行：按住 W 逐漸加速 ---
	Input.action_press("move_forward")
	await _wait(0.25)
	var v1 := Vector2(pl.velocity.x, pl.velocity.z).length()
	await _wait(1.4)
	var v2 := Vector2(pl.velocity.x, pl.velocity.z).length()
	Input.action_release("move_forward")
	out.append("步行按住 W：0.25 秒 %.1f m/s → 1.65 秒 %.1f m/s（目標 5 → 8.5）" % [v1, v2])
	Input.action_press("move_back")
	await _wait(1.0)
	out.append("後退：%.1f m/s（不會加速）" % Vector2(pl.velocity.x, pl.velocity.z).length())
	Input.action_release("move_back")
	await _wait(0.5)
	# --- 跳躍 ---
	var y0 := pl.global_position.y
	await _tap("jump")
	var top := y0
	for i in 40:
		await get_tree().physics_frame
		top = maxf(top, pl.global_position.y)
	out.append("跳躍：最高 %.2f 公尺" % (top - y0))
	# --- 上馬、按住 W ---
	pl.global_position = bf.horse.global_position + Vector3(1.0, 0, 0)
	await _wait(0.1)
	out.append("靠近馬的提示：「%s」" % bf.hud._interact_lbl.text)
	await _tap("interact")
	await _wait(0.6)
	out.append("F 上馬：%s" % ("成功" if pl.is_seated() else "失敗"))
	Input.action_press("move_forward")
	var marks: Array[String] = []
	var prev := 0.0
	for t in [1.0, 2.0, 4.0, 6.0]:
		await _wait(t - prev)
		prev = t
		marks.append("%.0f 秒 %.1f" % [t, bf.horse.speed])
	Input.action_release("move_forward")
	out.append("騎馬按住 W：%s m/s（小跑 %.1f、奔馳 %.1f）" % ["、".join(marks), bf.horse.trot_speed, bf.horse.gallop_speed])
	Input.action_press("move_back")
	var t0 := Time.get_ticks_msec()
	while bf.horse.speed > 0.2 and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().physics_frame
	Input.action_release("move_back")
	out.append("S 勒馬：%.1f 秒停下" % ((Time.get_ticks_msec() - t0) / 1000.0))
	# --- 命令鍵 ---
	await _tap("order_follow")
	await _wait(0.1)
	out.append("Y：%s" % bf.hud._toast.text)
	await _tap("order_retreat")
	await _wait(0.1)
	out.append("Z：%s" % bf.hud._toast.text)
	await _tap("form_wedge")
	await _wait(0.1)
	out.append("F4：%s" % bf.hud._toast.text)
	# 騎兵下馬／上馬（M）：選騎兵按一次全隊下馬、再按一次上馬（要有騎兵的編成，例如 --setup 帶騎兵）
	await _tap("select_cav")
	await _tap("order_mount")
	await _wait(1.2)
	var bm: BattleManager = bf.battle
	var mc := bm.mount_counts(bf.player.team, BattleManager.MASK_CAV)
	out.append("M：%s　騎著馬 %d、牽著馬 %d" % [bf.hud._toast.text, mc.x, mc.y])
	await _tap("order_mount")
	await _wait(1.0)
	mc = bm.mount_counts(bf.player.team, BattleManager.MASK_CAV)
	out.append("再按 M：%s　騎著馬 %d、牽著馬 %d" % [bf.hud._toast.text, mc.x, mc.y])
	# 堅守（C）：按一次全軍堅守，再按一次解除
	await _tap("select_all")
	await _tap("order_stand")
	await _wait(0.2)
	var st_on := bm.stand_on(bf.player.team, BattleManager.MASK_ALL)
	out.append("C：%s　全部堅守=%s" % [bf.hud._toast.text, st_on])
	await _tap("order_stand")
	await _wait(0.2)
	out.append("再按 C：%s　全部堅守=%s" % [bf.hud._toast.text, bm.stand_on(bf.player.team, BattleManager.MASK_ALL)])
	await _tap("select_all")
	await _tap("group_1")
	await _wait(0.1)
	out.append("5：%s" % bf.hud._toast.text)
	await _tap("skill_1")
	await _wait(0.1)
	out.append("E：%s" % bf.hud._toast.text)
	await _tap("skill_2")
	await _wait(0.1)
	out.append("R：%s" % bf.hud._toast.text)
	# 下馬：鏡頭平視時按 F 不會下馬（沒有提示），往下看才出現「按 F 下馬」
	bf.cam_rig.pitch_deg = 30.0
	await _wait(0.1)
	await _tap("interact")
	await _wait(0.3)
	out.append("平視按 F：%s（提示「%s」）" % ["仍在馬上" if pl.mounted else "下馬了", bf.hud._interact_lbl.text])
	bf.cam_rig.pitch_deg = 60.0
	await _wait(0.1)
	out.append("往下看的提示：「%s」" % bf.hud._interact_lbl.text)
	await _tap("interact")
	await _wait(0.6)
	out.append("F 下馬：%s" % ("成功" if not pl.mounted else "失敗"))
	bf.cam_rig.pitch_deg = 35.0
	# --- 選單 ---
	await _tap("menu")
	await _wait(0.2)
	out.append("Esc 選單：%s（%s）暫停=%s" % ["開" if bf.menus.is_open() else "沒開", bf.menus._kind, get_tree().paused])
	await _shot("menu_pause")
	bf.menus._show_help_page()
	await _wait(0.2)
	await _shot("menu_help")
	await _tap("menu")
	await _wait(0.2)
	out.append("說明頁按 Esc 回到：%s" % bf.menus._kind)
	bf.menus._show_tests_page()
	await _wait(0.2)
	await _shot("menu_tests")
	# 人物技能點數頁：加 3 點體魄，看生命上限有沒有跟著變，Esc 回測試功能，再歸零
	bf.menus._show_stats_page()
	await _wait(0.2)
	var hp0: float = pl.max_hp
	for k in 3:
		GameConfig.char_stats["knight"].set_skill("physique", GameConfig.char_stats["knight"].skill("physique") + 1)
	pl.refresh_stats()
	bf.menus._show_stats_page()
	await _wait(0.2)
	await _shot("menu_stats")
	out.append("技能點數頁：%s　體魄 3 → 生命上限 %d → %d" % [bf.menus._kind, int(hp0), int(pl.max_hp)])
	await _tap("menu")
	await _wait(0.2)
	out.append("技能頁按 Esc 回到：%s" % bf.menus._kind)
	GameConfig.char_stats["knight"] = CharacterStats.from_profile("knight")
	pl.refresh_stats()
	for id in ["directions", "debug_draw", "postfx", "billboard", "hero", "wear_armor", "wear_helm", "soldier_backend", "unit_layers", "art"]:
		bf.run_test(id)
		await _wait(0.2)
	out.append("測試功能（方向數、除錯、後製、看板、英雄、士兵畫面、美術）：英雄=%s 方向=%s 畫面=%s" % [pl.hero, GameConfig.direction_mode_name(), GameConfig.backend_name()])
	bf.menus.close()
	await _wait(0.2)
	out.append("關閉選單：暫停=%s" % get_tree().paused)
	# 會重新載入場景的測試項目：從測試功能頁點按鈕，重載後不能卡在暫停（也不能報 get_tree() 為 null）
	await _tap("menu")
	await _wait(0.2)
	bf.menus._show_tests_page()
	await _wait(0.2)
	var react_was := GameConfig.reactions_enabled
	for b in bf.menus._panel.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("士兵自主反應"):
			(b as Button).pressed.emit()
			break
	await _wait(0.5)
	var nbf := get_tree().current_scene as Battlefield
	out.append("測試功能重載場景（士兵自主反應）：重載=%s 暫停=%s 選單=%s" % [
		"是" if GameConfig.reactions_enabled != react_was else "否", get_tree().paused,
		"開" if nbf and nbf.menus.is_open() else "沒開"])
	GameConfig.reactions_enabled = react_was
	print("[controls]\n  " + "\n  ".join(out))
	get_tree().quit()
