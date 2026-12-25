extends Node
## 介面語言（Autoload 名稱：Lang）。寫法規則見 i18n/README.md。
##
## 程式和資料裡一律寫中文，i18n/en.po 是中英對照表，顯示時才翻；表裡沒有的句子照樣顯示中文。
## - 固定文字：直接 label.text = "開始戰鬥"，Godot 會自動查表，不用包。
## - 有數字、名字要塞進去的句子：Lang.t("{win} 擊敗 {lose}", {"win": a, "lose": b})，不要用 % 或 + 拼。
## 啟動參數 --lang=en｜zh_TW：只影響這一次，不改存檔（截圖、檢查用）。

const PATH := "user://language.cfg"
const SOURCE := "zh_TW"
## 選單上的順序。名稱用各自的語言寫，不翻譯
const LANGUAGES := {"zh_TW": "繁體中文", "en": "English"}
const FONT_PATH := "res://fonts/NotoSansTC-Regular.otf"


func _ready() -> void:
	# 英文、數字照原本的預設字型，它沒有的字（中文、全形符號）改用附在遊戲裡的，不靠玩家電腦的字型
	# （執行時才載入：剛拉下新版、編輯器還沒匯入字型時，preload 會讓整支腳本編不過）
	ThemeDB.fallback_font.fallbacks = [load(FONT_PATH)]
	var code := SOURCE                 # 英文還沒翻完，第一次開先用中文，不看系統語言
	var f := ConfigFile.new()
	if f.load(PATH) == OK:
		code = str(f.get_value("language", "locale", SOURCE))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			code = a.trim_prefix("--lang=")
	TranslationServer.set_locale(code if LANGUAGES.has(code) else SOURCE)


func current() -> String:
	return TranslationServer.get_locale()


## 換語言並記住。固定文字會自己換；用 t() 組好的句子要重建畫面才會換
func use(code: String) -> void:
	TranslationServer.set_locale(code)
	var f := ConfigFile.new()
	f.set_value("language", "locale", code)
	f.save(PATH)


## 查表，再把 {名稱} 換成 args 裡的值；值是文字時也會先查表（兵種、人名直接傳中文就好）。
## 同一個中文在不同地方要翻成不同英文時才用 context（對照表的 msgctxt）。
func t(text: String, args := {}, context := "") -> String:
	var out := str(TranslationServer.translate(text, context))
	if args.is_empty():
		return out
	var vals := {}
	for k in args:
		vals[k] = str(TranslationServer.translate(args[k])) if args[k] is String and args[k] != "" else args[k]
	return out.format(vals)
