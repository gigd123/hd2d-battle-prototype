extends Node
## 音效檢查：godot --headless --path . res://scenes/sound_check.tscn
## 檢查音檔都載得到、音量設定、遠近與每秒上限、所有按鈕有接按鍵聲。結尾一行 PASS／FAIL。

const NEED := {&"hit": 6, &"kill": 5, &"clang": 10, &"block": 6, &"shield_crack": 4, &"stuck": 3, &"hurt": 3, &"impact": 5,
	&"ground_slam": 3, &"whoosh": 6, &"bow": 4, &"arrow_body": 4, &"arrow_ground": 4, &"confirm": 1, &"confirm_kill": 1,
	&"gate_ram": 5, &"gate_break": 1, &"step_grass": 5, &"step_snow": 5, &"step_stone": 5, &"armor": 6, &"hoof": 6, &"whinny": 3,
	&"death": 6, &"war_cry": 2, &"roar": 2, &"horn": 1, &"din": 1, &"march": 1, &"cavalry": 1,
	&"ui_click": 1, &"ui_hover": 1, &"ui_toggle": 1}

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[sound] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	var bad: Array[String] = []
	for k in NEED:
		var v := SoundBank.variants(k)
		if v.size() != NEED[k] or v.any(func(s: AudioStream) -> bool: return s.get_length() < 0.02):
			bad.append("%s=%d" % [k, v.size()])
	chk("每種音效的檔案與變化數", bad.is_empty(), ", ".join(bad))
	var same := 0
	var last: AudioStream = null
	for i in 200:
		var s := SoundBank.pick(&"clang")
		same += 1 if s == last else 0
		last = s
	chk("不連續放同一個變化", same == 0)
	chk("沒有的音效安靜略過", SoundBank.pick(&"no_such_sound") == null)

	var keep := SoundSettings.volume(&"SFX")
	SoundSettings.set_volume(&"SFX", 0.0)
	chk("音量 0 = 靜音", AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")))
	SoundSettings.set_volume(&"SFX", 0.5)
	chk("音量 50% 約小 12 dB", absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"SFX")) + 12.04) < 0.1)
	SoundSettings.set_volume(&"SFX", keep)

	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	var v := BattleVoices.new()
	add_child(v)
	chk("太遠不出聲、也不佔名額", not v.play(&"clash", &"clang", Vector3(130, 0, 0)) and v.dropped == 0)
	var n := 0
	for i in 500:                                  # 同一瞬間 500 個士兵出手
		n += 1 if v.play(&"clash", &"clang", Vector3(5, 0, 0)) else 0
	chk("同一瞬間 500 下只放少數幾聲", n >= 1 and n <= 3, str(n))
	chk("名額用完時重要的聲音照放", v.play(&"key", &"gate_break", Vector3(80, 0, 0), 1.0, 0.0, 2.0))
	var before := v.played
	for f in 60:
		v._process(1.0 / 60.0)
		for i in 20:
			v.play(&"clash", &"clang", Vector3(5, 0, 0))
	chk("連續一秒約 10 聲", absi(v.played - before - 10) <= 2, str(v.played - before))

	var b := Button.new()
	add_child(b)
	chk("按鈕自動接上按鍵聲", b.pressed.get_connections().size() == 1 and b.mouse_entered.get_connections().size() == 1)
	remove_child(b)
	add_child(b)
	chk("按鈕重新放回不重複接", b.pressed.get_connections().size() == 1)
	print("[sound] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
