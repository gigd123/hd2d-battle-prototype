# 中英雙語：文字怎麼寫

程式和資料一律寫**中文**，中文就是查表的鍵。英文放在 `en.po`，顯示時才翻；表裡沒有的句子照樣顯示中文，不會壞掉。

## 新增玩家看得到的文字

1. **固定文字**（標籤、按鈕、下拉選項、Label3D）：直接 `label.text = "開始戰鬥"`，不用包任何東西，Godot 會自己查表。
2. **要塞數字或名字的句子**：用 `Lang.t`，整句寫在一起。

   ```gdscript
   Lang.t("{win} 擊敗 {lose}，剩 {n} 人", {"win": a["name"], "lose": b["name"], "n": left})
   ```

   - 不要用 `%` 或 `+` 拼中文句子：英文語序不同，拆開就翻不了。
   - 參數是文字時也會自動查表，名字直接傳中文。
   - 數字很多的統計行可以用陣列：`Lang.t("{0} 擊殺 {1}", [name, n])`。
   - 一串名稱用 `Lang.list(names)`，中文接「、」、英文接逗號；要別的分隔符號就傳第二個參數（該符號也要在對照表裡）。
   - 小數位先處理好再傳：`{"t": "%.1f" % sec}`。
3. **把英文加進 `en.po`**，跟同一區的放一起，同一句只寫一次：

   ```
   msgid "{win} 擊敗 {lose}，剩 {n} 人"
   msgstr "{win} defeated {lose}. Men left: {n}"
   ```

   `{名稱}` 兩邊要一樣，順序可以不同。英文避開單複數（寫 `Men left: {n}`，不寫 `{n} men left`）。
4. 同一個中文在不同地方要翻成不同英文時才加 context：`Lang.t("弓", {}, "技能")`，對照表多一行 `msgctxt "技能"`。

## 不要做的事

- **不要翻資料本身**。`"name": "長槍兵"`、`"kind": "城鎮"` 這些欄位照寫中文；據點程式會拿「城鎮」「城堡」當判斷值，存檔裡也有名字。只在顯示時翻。
- 不要把 `Lang.t()` 的結果存進存檔、當字典的鍵或拿來比較。
- 不要把文字畫進圖片。
- 介面欄位不要照中文寫死寬度，英文通常比較長。
- 人名、地名、國名的英文要 Leo 定案，沒定案前先不要加。

給開發者看的文字（`print`、`push_warning`、`scripts/debug/`）不用翻；已轉完的檔案裡故意不翻的地方，行尾寫 `# i18n:off`，或用 `# i18n:off`、`# i18n:on` 各佔一行夾起來。
寫進記錄檔、不該跟著介面語言變的文字，用 `Lang.in_source(func(): return …)` 包起來。

## 檢查

```
python3 tools/i18n/check.py                          # 漏翻、寫法、各區進度，結尾 PASS／FAIL
python3 tools/i18n/check.py --todo scripts/ui/hud.gd   # 列出還沒有英文的句子，格式可直接貼進 en.po
godot --headless --path . res://scenes/lang_check.tscn # 切換語言、組合句子、字型
godot --path . -- --menu --lang=en                    # 用英文開（只影響這一次）
```

整個檔案轉完後把路徑加進 `converted.txt`，之後那個檔案漏翻就會 FAIL。還沒轉的檔案只要用到 `Lang.t`，也一定要有英文。

## 之後加日文

加 `ja.po`、在 `project.godot` 的 `locale/translations` 與 `lang.gd` 的 `LANGUAGES` 各加一項，再附日文字型（同一個漢字的日文字形不同，要在日文時換字型）。`check.py` 目前只看 `en.po`，到時要一起擴充。
