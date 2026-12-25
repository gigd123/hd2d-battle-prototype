extends Node
## 雙語打底檢查（不開畫面）：godot --headless --path . res://scenes/lang_check.tscn
## 對照表載得進來、固定文字自動換、組合句子、沒翻的留中文、中文用遊戲附的字型。結尾 PASS／FAIL。
## 漏翻與寫法檢查是另一支：python3 tools/i18n/check.py

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[lang] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	var before := Lang.current()
	var l := Label.new()
	l.text = "開始戰鬥"
	add_child(l)
	var font := l.get_theme_font("font")
	var wide := func(s: String) -> float: return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
	var fits := func(s: String) -> bool: return absf(l.get_minimum_size().x - wide.call(s)) <= 1.0

	TranslationServer.set_locale("zh_TW")
	await get_tree().process_frame
	chk("中文介面照原文", fits.call("開始戰鬥") and Lang.t("開始戰鬥") == "開始戰鬥", Lang.t("開始戰鬥"))
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	chk("固定文字自動換成英文", fits.call("Start Battle"), "寬 %.0f" % l.get_minimum_size().x)
	chk("沒翻的句子留中文", Lang.t("這句沒有英文") == "這句沒有英文")
	chk("空字串不會變成別的東西", Lang.t("{a}{b}", {"a": "", "b": 3}) == "3", Lang.t("{a}{b}", {"a": "", "b": 3}))

	var x := Translation.new()              # 只給這支檢查用的句子，不放進正式對照表
	x.locale = "en"
	x.add_message("{win} 擊敗 {lose}（{n} 人）", "{lose} lost to {win} ({n})")
	x.add_message("測試甲", "Alpha")
	x.add_message("測試弓", "Bow")
	x.add_message("測試弓", "Archery", "技能")
	TranslationServer.add_translation(x)
	var s := Lang.t("{win} 擊敗 {lose}（{n} 人）", {"win": "測試甲", "lose": "測試乙", "n": 12})
	chk("組合句子：語序、參數也查表", s == "測試乙 lost to Alpha (12)", s)
	chk("同字不同義", Lang.t("測試弓") == "Bow" and Lang.t("測試弓", {}, "技能") == "Archery")
	TranslationServer.remove_translation(x)

	var bundled: Font = load(Lang.FONT_PATH)
	chk("附的字型有中文與全形符號", Array("戰驍陌戟，：（）「」・｜★◉■▲●→×".split("")).all(func(c): return bundled.has_char(c.unicode_at(0))))
	chk("介面字型會用到它", bundled in font.fallbacks, font.get_font_name())
	TranslationServer.set_locale(before)

	# 真的按首頁的語言鈕：換成另一種語言，選單重建後文字跟著換；記錄檔檢查完還原
	var saved := FileAccess.get_file_as_bytes(Lang.PATH) if FileAccess.file_exists(Lang.PATH) else PackedByteArray()
	TranslationServer.set_locale("zh_TW")
	get_tree().current_scene = null          # 換場景時不要把自己刪掉
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	for i in 4: await get_tree().process_frame
	_lang_button().pressed.emit()
	for i in 4: await get_tree().process_frame
	var f := ConfigFile.new()
	f.load(Lang.PATH)
	chk("首頁語言鈕：換成英文並記住", Lang.current() == "en" and _lang_button().text.ends_with("English") and f.get_value("language", "locale", "") == "en")
	if saved.is_empty():
		DirAccess.remove_absolute(Lang.PATH)
	else:
		FileAccess.open(Lang.PATH, FileAccess.WRITE).store_buffer(saved)
	print("[lang] %s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)


func _lang_button() -> Button:
	for b: Button in get_tree().current_scene.find_children("*", "Button", true, false):
		if b.text.begins_with("語言"):
			return b
	return null
