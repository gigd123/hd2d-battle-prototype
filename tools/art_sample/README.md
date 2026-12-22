# HD-2D 美術樣張（看方向用，不影響遊戲）

獨立的小場景，用來挑像素大小、配色、光影。遊戲的場景、選單、數值都沒有用到這裡的東西。

**怎麼看：** 在 Godot 開 `tools/art_sample/art_sample.tscn`，按 **F6**。

| 按鍵 | 功能 |
|---|---|
| 1／2／3 | 像素大小：每公尺 16／24／32 像素（遊戲現在約 22） |
| Z／X／C | 配色：明亮鮮豔／沉穩寫實／濃郁油畫 |
| F／G／H | 光影：簡潔／標準／電影感 |
| V | 午後 → 黃昏 → 夜晚 |
| B | 小場景 ⇄ 500 對 500（左上角有 FPS 與 GPU 毫秒，可以在自己電腦量） |
| 左鍵拖曳、滾輪、方向鍵、Tab | 轉鏡頭、遠近、平移、收起說明 |

**光影三檔的內容**
- 簡潔：人物不吃光，只有腳下圓影；沒有景深與泛光。做法最接近現在的遊戲。
- 標準：人物吃光並投出影子，影子邊緣對齊像素格；輕微景深、泛光。
- 電影感：再加霧中光束、縫隙陰影、較強景深與泛光、空中光點。

**做法重點**
- 人物：`sample_rigs.gd` 沿用 `ProceduralRigs` 的骨架與動作，只換外觀 → `bake_units.tscn` 渲染高解析原稿 → `reduce_units.py` 縮成三種像素大小。每個兵種多一張法線圖，用來吃光。
- 一個兵種一個 MultiMesh，方向與動作幀在 GPU 上算，跟遊戲的大量士兵畫法相容。樣張的士兵不移動、不打仗，只用來看畫面與量繪圖負擔。
- 場景貼圖存「色階編號」，顏色在 `art_sample.gd` 的 `PALETTES`，換配色不用重畫。
- 圖都在 `art/sample/`（有 `.gdignore`，不會匯入、也不會包進匯出的遊戲）。

**重新產生圖**（需要 Python、numpy、Pillow；烘焙不能加 `--headless`）

```bash
godot --path . res://tools/art_sample/bake_units.tscn -- --out=/tmp/art_raw
python3 tools/art_sample/reduce_units.py /tmp/art_raw
python3 tools/art_sample/gen_textures.py
```

截圖：`godot --path . --resolution 1920x1080 res://tools/art_sample/art_sample.tscn -- --shots=清單.json`，格式見 `art_sample.gd` 最下面。

## 遊戲裡用的部分

Leo 2026-12-22 選定「細顆粒＋濃郁油畫＋電影感」，已套進平原野戰：人物由 `tools/sprite_baker/hd_baker.tscn` 烘到 `art/hd/`，
場景見 `scripts/world/hd_plains.gd`；`art/hd/plains/` 的貼圖就是 `art/sample/tex_32/` 套上濃郁油畫色票後的樣子。
