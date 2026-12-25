# 法律研究紀錄

長期累積的法律與授權資料。平常開發不必讀，遇到相關問題再查。規則本身在 [LEGAL_AND_IP_POLICY.md](LEGAL_AND_IP_POLICY.md)。

這份是查資料的筆記，不是律師意見。除非標明「逐字」，內容都是摘要，下決定前請打開連結看原文。

**狀態**：✅ 看過官方頁面　🟡 只看到部分內容、舊版或第三方轉述　⬜ 還沒查

**怎麼加一筆**：寫明來源、適用地區、文件日期、查核日期、摘要、對專案的影響。規定改版時不要蓋掉舊的，另加一筆並註明取代哪筆。

> 2026-12-24 這批是透過網頁讀取工具查的，部分頁面是工具保存的副本，不保證是當下最新版。上架前要全部重查。

## 01. AI 與著作權（優先）

### 01-1 ✅ 智慧局：AI 生成內容有沒有著作權
- 適用：台灣。性質：行政機關的解釋，不是法律條文，也不拘束法院。
- 來源：[電子郵件 1140522c](https://www.tipo.gov.tw/tw/copyright/692-34252.html)（2025-05-22）、[電子郵件 1141017b](https://www.tipo.gov.tw/tw/copyright/692-63403.html)（2025-10-17）、[電子郵件 1150427](https://www.tipo.gov.tw/tw/copyright/692-86740.html)（2026-04-27）。查核日：2026-12-24
- 摘要：
  - 有人類實際的創意投入、把 AI 當輔助工具，人類創作的部分可以受保護，權利原則上歸實際創作的人。
  - 完全由 AI 獨立完成、沒有人類創意投入，就沒有著作權。
  - 投入夠不夠是個案認定，有爭議由法院判斷。
  - AI 產物如果和原著作實質近似，商業使用可能侵權（1140522c）。把別人的著作丟給 AI 改作再使用，除合理使用外要先取得授權（1150427）。
- 對專案的影響：要能拿出「人決定了什麼」的紀錄，例如規格、選稿、修改意見。這些目前散在專案聊天、概念圖和 PR 裡。

### 01-2 ✅ 著作權法：保護表達，不保護概念
- 適用：台灣。來源：[著作權法](https://law.moj.gov.tw/LawClass/LawAll.aspx?PCode=J0070017)，頁面所示修正日期 2022-06-15。查核日：2026-12-24
- 第 10 條之 1（逐字）：「依本法取得之著作權，其保護僅及於該著作之表達，而不及於其所表達之思想、程序、製程、系統、操作方法、概念、原理、發現。」
- 對專案的影響：玩法和系統概念可以參考，具體的圖、模型、文字、程式碼不能照抄。

### 01-3 ✅ Anthropic 消費者條款（Claude Pro 適用）
- 適用：台灣帳號看到的一般版。來源：[Consumer Terms](https://www.anthropic.com/legal/consumer-terms)，生效日 2025-10-08。查核日：2026-12-24
- 摘要：
  - 在遵守條款的前提下，Anthropic 把它對產出的權利（「if any」，如果有的話）轉讓給使用者。
  - 不保證產出正確，也排除各種擔保。使用者不得侵害他人智慧財產權，違反時要賠償 Anthropic。
  - 沒看到一般性的商業使用禁令。只有「評估用途」的服務限個人、非商業。
  - 不得用來開發和 Anthropic 競爭的產品或服務。
  - 對話可能用於訓練模型，可在帳號設定關閉。
  - 台灣居民訂閱後 7 天內可以取消。
- 地區差異：歐洲經濟區與瑞士的版本寫明不得用於商業目的（看到的是[已被取代的 2025-09-28 版](https://www.anthropic.com/legal/archive/99fb8cc5-8a81-4f86-bd11-16ac3503419c)，現行版未查）。台灣不在那個版本的適用範圍。
- 對專案的影響：沒看到禁止用 Claude Pro 做收費遊戲的條文，但條款也不保證成果有著作權或不侵權。搬到歐洲居住或改用其他方案時要重看。

### 01-4 ✅ 概念圖生成工具：Google Gemini
- 適用：一般版條款（讀到的頁面國家標示為「Unknown Region」，台灣版沒有另外核對）。來源：[Google Terms of Service](https://policies.google.com/terms?hl=en-US)，生效日 2026-07-30。查核日：2026-12-24
- 摘要：Google 不主張擁有生成的原創內容。不得讓人誤以為 AI 產物是人做的，也不得拿產物開發機器學習模型。沒看到對產物商業使用的明文限制。
- ⬜ 條款另外指向的「生成式 AI 使用限制政策」還沒讀。
- 對專案的影響：概念圖當參考沒有問題。如果拿概念圖放宣傳，要標明是 AI 生成。

### 01-5 ✅ 概念圖生成工具：OpenAI ChatGPT
- 適用：歐洲經濟區、瑞士、英國以外的個人使用者。來源：[Terms of Use](https://openai.com/policies/row-terms-of-use/)，生效日 2026-01-01。查核日：2026-12-24
- 摘要：在法律允許範圍內，產物歸使用者，OpenAI 把它可能有的權利轉讓給使用者。產物不保證獨一無二，別人可能得到相似的結果。不得把 AI 產物說成是人做的，也不得用來開發和 OpenAI 競爭的模型。條款沒有明文寫能不能商用。
- 對專案的影響：同上。因為別人可能拿到相似的圖，更不該照圖直接複製。

## 02. 程式碼與軟體授權（優先）

### 02-1 ✅ Godot Engine
- 來源：[License](https://godotengine.org/license/)、[Complying with licenses](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)（讀的是官方文件庫的 master 原始檔）。查核日：2026-12-24
- 摘要：MIT 授權，可商用，遊戲可以用自己的授權。遊戲裡必須讓玩家看得到 Godot 的授權文字，做法可以是製作名單、授權頁或附檔案。
- Godot 內含的第三方元件也多半要附聲明。官方建議附上 `COPYRIGHT.txt`，也可以用 `Engine.get_license_text()`、`Engine.get_license_info()`、`Engine.get_copyright_info()` 直接取得。
- 對專案的影響：匯出版還沒有授權頁，上架前要做。

### 02-2 ✅ Godot 名稱與標誌
- 來源：[Trademark policy](https://godot.foundation/policies-and-procedures/trademark-policy)（2025-07-21）。查核日：2026-12-24
- 摘要：可以在開場畫面和製作名單標示用 Godot 製作。不能拿它的標誌當自己遊戲或公司的標誌，也不能暗示獲得背書。

### 02-3 ✅ godot-cpp（C++ 戰場引擎用）
- 來源：本專案鎖定版本 `27d9dd2` 的 [LICENSE.md](https://raw.githubusercontent.com/godotengine/godot-cpp/27d9dd23c83871e0619fca5dc2cddfbfd69e926a/LICENSE.md)。查核日：2026-12-24
- 摘要：MIT。散布時要附著作權聲明與授權文字。

### 02-4 ⬜ Windows 版 C++ 引擎的編譯器執行階段
- 庫裡的 Windows 檔案是用 MinGW-w64（GCC 13）編譯的，可能靜態連結了 GCC 與 MinGW 的執行階段程式。要確認連結了哪些、需不需要附聲明。

## 03. 美術與角色智慧財產權（優先）

### 03-1 🟡 「HD-2D」是 Square Enix 的註冊商標
- 適用：美國、歐盟。
- 來源（第三方商標資料站，未直接查官方登記簿）：[美國註冊第 6735199 號](https://uspto.report/TM/90590303)（2022-05-24 註冊）、[歐盟 018428147](https://www.trademarkelite.com/europe/trademark/trademark-detail/018428147/HD-2D)（2021-07-02 註冊，圖形商標）。兩者都包含電玩遊戲軟體。查核日：2026-12-24
- ⬜ 台灣和日本的註冊狀況沒查到，要到智慧局商標檢索系統查。
- 對專案的影響：畫面技術和風格可以做，但不要把「HD-2D」當遊戲名稱、商店標題、標籤或宣傳詞。

### 03-2 ✅ 商標法
- 適用：台灣。來源：[商標法](https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=J0070001)，頁面所示修正日期 2023-05-24。查核日：2026-12-24
- 摘要：在相同或類似商品使用相同或近似的註冊商標，可能構成侵權；近似或類似的情形要有致消費者混淆誤認之虞（第 68 條）。以誠實信用的方法做說明、非作為商標使用，不受拘束（第 36 條）。
- 注意：頁面註明 2022-05-04 修正的第 68 條等條文施行日未定，引用前要確認目前有效的是哪個版本。

### 03-3 ⬜ 《騎馬與砍殺》／Mount & Blade 的商標
- 還沒查。在查清楚前，一律不用在遊戲名稱、商店頁標題或宣傳標語。

### 03-4 ⬜ 正式遊戲名稱
- 名稱還沒定。定名前要查台灣、美國、歐盟的商標和 Steam 既有遊戲。

## 04. 音樂與音效授權

### 04-1 ✅ CC0 1.0
- 來源：[CC0 說明頁](https://creativecommons.org/publicdomain/zero/1.0/)。查核日：2026-12-24
- 摘要：可以商用、修改、不必署名。不影響別人的商標、專利、肖像與隱私權。提供者和 Creative Commons 都不保證上傳者真的有權利。
- 對專案的影響：來源可靠度仍然重要，要保留原始檔和下載日期。含有真人聲音的素材要多留意。

### 04-2 ✅ Kenney 三包音效
- 來源：RPG Audio、UI Audio、Impact Sounds 壓縮檔內的 License.txt，都寫明 CC0、可商用、不必署名。Leo 於 2026-12-23 下載。查核日：2026-12-24
- 壓縮檔 SHA-256：
  - `kenney_rpg-audio.zip`：`6dbeaf8544da958d8f2adcb4a4a4b76c1ade34a05f8ab9edccd327da7375f38b`
  - `kenney_ui-audio.zip`：`946fc23a63d535d693eb31b2eabb80c8c28d6351e2186b344ceb71b2cb1d5eb6`
  - `kenney_impact-sounds.zip`：`029d734af1582474edf3a694d1b0cebc97c1c152f2f39fa34d4c2bafc5de77f8`

### 04-3 ⬜ Freesound
- 還沒用。每個檔案的授權不同，只收 CC0，要逐頁確認。

## 05. Steam 商業發行

### 05-1 🟡 AI 內容問卷
- 來源：[Steamworks Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)（讀到的副本沒有日期）、[PC Gamer 2026-01-16 報導](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)。查核日：2026-12-24
- 官方頁：分成「開發時預先生成」（包含美術、程式碼、聲音等用 AI 工具協助製作的內容）和「遊戲執行中即時生成」。Valve 會用審查一般內容的標準審查，包含是否違法或侵權。
- 報導：2026 年 1 月問卷改版，重點放在隨遊戲出貨、玩家會接觸到的內容和宣傳素材，不針對幕後的效率工具。
- ⬜ 改版後的官方文字沒看到，要登入 Steamworks 後台確認。
- 對專案的影響：美術和部分音效是 AI 協助寫的程式產生的，玩家看得到也聽得到。先假設要揭露，填表時照當時的問卷據實寫。

### 05-2 ✅ 上架流程與費用
- 來源：[Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)（讀到的副本沒有日期）。查核日：2026-12-24
- 摘要：每款 100 美元。可以用個人身分，要填本名，銀行帳戶名稱要一致。需要身分與稅務驗證。前幾款遊戲付費後要等 30 天才能上架，「即將推出」頁面至少公開兩週。

### 05-3 ⬜ Steam 發行合約、退款規則、使用者協議
- 還沒查。

## 06. 公司與商業經營

### 06-1 🟡 Steam 收入的美國預扣稅
- 來源：[Taxes FAQ](https://partner.steamgames.com/doc/finance/taxfaq)（讀到的副本沒有日期）。查核日：2026-12-24
- 摘要：對美國來源的收入預扣 0% 到 30%，沒有租稅協定的國家是 30%。頁面沒有提到台灣適用哪個稅率。
- ⬜ 台灣和美國之間目前有沒有可用的減免，要查財政部或問會計師。

### 06-2 ⬜ 台灣的營業登記、所得稅、營業稅、個資、消費者保護
- 還沒查，接近上架前再處理。
