# 小廚房來源與素材盤點（2026-12-08）

## 範圍與限制

唯讀搜尋 Projects、Downloads 中名稱含 pudding、pompompurin 或 little kitchen 的路徑，搜尋深度主要為三至四層，並檢視本專案文件、素材引用與部分語音雜湊。這不是所有檔案、其他磁碟、雲端來源或版本歷史的完整盤點；未執行專案程式、實際試聽、檢查部署或素材法律授權。

## 已證實

- `~/Downloads/pudding-little-kitchen-v91-source.zip` 包含名為 `pudding-little-kitchen-v91/` 的來源樹。本地 `README.md` 開頭是 V64，`public/main.js`、`public/index.html` 也標 V64。ZIP 的 v91 命名並不能單獨證明遊戲版本。原始來源根目錄無 Git；檔案完整性與 ZIP 逐項比較由其他盤點處理。
- 遠端 `xdxd-lab/pompompurin_little_kitchen` main `cadc10b48ffa9129f5acd666e303143bec5f6c39` 與 `docs/v72-release` `3d547196839fba410aa8c23b8e5c93cdf4f3123d` 同 tree `f6d0e6eb202ea9106a0f104f809b1528ab5c9b6f`，僅文件及橫幅，並非完整遊戲程式。README、`docs/Development.md` 稱正式 V72 對應 Sites #108、來源提交 `3f2cbcf`。文件記 V72 的焦點與動態說明標題修正，以及多項手機、雙人及逐句聽音補測未完成。
- 本地 `STAGE_MANIFEST.md:3` 記錄 V61 基於正式 V60 source `9362f18e07009e70850506ccb366fa373c84128e`；同文件表示參考照片與離線 Blender 原始檔不在 public assets。此紀錄本身不證明這些來源仍可取得。
- 本地 `public/character-registry.js` 直接引用 bear `polar-bear-round-lower-v3.glb`、dog `pompompurin-egg-asterisk-v3.glb` 與兩個 faces-v42 JSON；`public/main.js` 載入 `surprised-round-v2.glb`。`public/recorded-dialogue.js` 動態列出與載入布丁狗 01–20 WAV；`public/native-audio.js` 動態載入 MP3；`public/kitchen-art-v61.js` 引用紋理目錄。因此不能以完整路徑字串搜尋判斷動態素材未被使用。
- 檢索顯示 `polar-bear-dome-v2.glb`、`polar-bear-v1.glb`、`pompompurin-round-v2.glb`、`pompompurin.glb`、`surprised.glb` 在 `tests/art-core-baseline.json` 有固定 SHA256 紀錄，未在目前搜尋到的產品程式中找到直接檔名引用；這只是直接引用搜尋結果，不是能刪除的證據。`public/native-audio.js:4` 呼叫 `this.make('test')`，第 5 行動態組成 `assets/audio/${kind}.mp3`，因此明確引用 `test.mp3`，必須保留，不是刪除候選。
- `~/Projects/gemini-tts/outputs/pudding-dog-game-72-latest.zip` 含編號 WAV。以 SHA256 比較，ZIP 內 01–20 與本專案 01–20 SHA256 逐一一致。其餘檔案尚未對照文字、正式版或權利。`tests/fixtures/recorded-dialogue-batch-11-20.json` 記 11–20 的來源雜湊及音訊資訊。README 說逐句聽寫尚未驗證。
- 搜尋亦找到許多 `plush-rescue-*` 專案目錄下 `assets/pudding-portrait.png`；名稱相似不能證明屬於本專案。沒有將其他專案的素材合併。Downloads 名稱搜尋只找到上述 v91 ZIP。
- 頁面標示「非官方同人作品 · Pompompurin © Sanrio」；`public/vendor/THREE-LICENSE.txt` 存在。README 將音樂與技能音效描述為原創合成；此描述不等同已核實全部素材的權利與轉授權。

## 推論與未知

本地資料是程式內標記 V64 的可建置來源。依使用者更正，程式碼標記與發布版號原本不同，不能由 V64／V72 的大小推斷來源年代或完整對應。ZIP 的共用 DOS／UT 時間及本機檔案系統時間，記錄上早於 2026-12-03 的 V72 發布文件，但可能反映封裝或複製，不是逐檔修改、來源提交或部署時間；日期僅作先後輔助，詳見 [版本與日期證據](Local-Source-Reconciliation.md#日期輔助證據)。缺少正式 V72 完整來源與部署記錄，不能將此快照當作完整替代品，也不能證明 ZIP v91 等於 Sites #91 或推斷所有行為差異。V72 文件記關閉說明恢復焦點；本地 `public/main.js:132` 已有關閉按鈕呼叫 `canvas.focus()`，而說明標題在本地 HTML 固定，因此需取得正式來源後逐項比較，不能只憑靜態文字判定行為相同或相異。

未知包含正式 V72 程式和資料庫遷移是否能取得、其他隱藏或更深層來源、離線 Blender／參考素材所在位置、各模型及角色音訊的完整來源與授權、ZIP 中 21–72 語音與遊戲場景的對照、正式版 V69–V71 北極熊語音來源、以及所有裝置與多人實測結果。

## 建議順序

1. 保全原始 ZIP、本機來源目錄、語音 ZIP 和可取得的舊來源；先建立來源位置、完整 SHA256、版本、權利與來源映射，保留可追溯副本。
2. 取得並核實 Sites V72 實際來源和部署對應，再與本地 V64 程式、資料庫 migration、配置和素材進行差異比較；逐項選擇整合，避免用尚未核明對應關係的來源覆蓋正式版。
3. 核對語音逐句文字、角色、場景及播放邏輯，人工抽聽乃至逐句試聽後再整合剩餘素材；模型保留原始檔、版本與生成依賴。既有未找到直接引用的舊模型仍被基線固定，保留至完整依賴及回溯需求確認。
4. 補齊創作來源、第三方授權、同人角色使用條件、音訊與圖片出處；對無法確證者標為未知。
5. 在整合後針對已知差異及 V72 文件列出的兩台實機、多人 E/Z/X、切場景、剪貼簿和語音進行驗證；未通過或未執行的測試如實記錄。

此盤點不建議刪除任何原始素材；未找到引用或檔名相似不足以建立刪除、覆寫或合併的依據。

## 補充搜尋：封存、工作樹與應用程式

2026-12-08 後續搜尋 `~/Projects/.archive`、`~/Projects/.worktrees`、`~/Downloads`，包含隱藏目錄，最多八層；比對項目名稱中的 pudding、pompompurin，或依序出現的 little 和 kitchen，略過 `.git`、`node_modules`、`.cache`、`vendor` 子樹。`.archive` 存在但未找到名稱符合項目；`.worktrees` 不存在；Downloads 僅找到上述 v91 ZIP。這不排除不同命名、超出深度、被排除路徑或其他位置的內容。

另只列出 `~/Applications` 與 `/Applications` 最多兩層的 `.app` 名稱，篩選 pudding、pompompurin、little kitchen、布丁或廚房，沒有找到符合名稱的應用程式；未開啟或讀取應用程式內容。

Projects 最多兩層的相關名稱目錄候選只有 `Pudding-Little-Kitchen`；其 `git rev-parse --is-inside-work-tree` 顯示不是 Git repository，故沒有可供查詢的候選 Git 工作樹；未對其他專案執行 `git worktree list`，也不能排除不含關鍵名稱的工作樹。原先 Projects 搜尋最多三層、Downloads 最多三層，額外以 little kitchen／v72／v91 名稱搜尋最多四層；新增範圍不代表全磁碟完整檢索。

遠端現名由 GitHub metadata 實查為 `xdxd-lab/pudding_little_kitchen`；上文 `xdxd-lab/pompompurin_little_kitchen` 為先前名稱，GitHub repository ID 同為 `1432084514`。補查時 main 仍為 `cadc10b48ffa9129f5acd666e303143bec5f6c39`。本輪公開交付範圍僅限文件 metadata，完整來源與素材不納入公開倉庫。

## 素材處置表

| 類別 | 範圍與處置 |
| --- | --- |
| 保留 | 原始 ZIP、現有遊戲源碼與素材、01–20 音檔、`test.mp3`、舊模型及固定雜湊的基線；保留可追溯來源與回復能力。 |
| 可整合 | 語音 ZIP 01–20 與現有檔案相同，可記錄共同來源與雜湊；其餘語音及版本變更須先對照正式來源、文字、場景和權利，再決定整合方式。 |
| 可刪 | 目前無任何原始資產可列為刪除候選；僅隔離的可重建 build 產物可在確認來源和回復方式後清理，尚未確認實際候選或執行刪除。 |
| 未知 | V72 完整來源、Blender 與參考圖、其他版本/工作樹、各素材權利，以及未直接引用舊模型的全部動態依賴與回溯需求。 |

## 檔內作者與工具標記

`public/vendor/THREE-LICENSE.txt` 明示 MIT License 與 Copyright © 2010–2026 three.js authors；`three.core.js`、`three.module.js` 的標頭明示 Three.js Authors／SPDX MIT，core 的 revision 為 186。清冊據此填入這兩個核心檔與授權檔的作者／授權標記，實際取得網址仍未知。addons 沒有因目錄名稱而一律推定同樣的作者或授權適用性。

八個 GLB 頂層 `asset.version` 均為 glTF 2.0，`polar-bear-round-lower-v3.glb` 的 `asset.generator` 為 `Khronos glTF Blender I/O v4.3.47`，其餘七個為 `Khronos glTF Blender I/O v5.2.40`。這些是內嵌標記，不能證明實際建模流程、作者或權利。頂層 asset 沒有 copyright、頂層 extras 缺失；未逐節點檢查 extras，也未檢查 PNG／audio 的 metadata，因此其他欄位保持未知。

## 2026-12-09 技術線索與證據界線

本輪只讀取快照程式、metadata 與既有測試日誌；未播放音訊、執行遊戲、烘焙素材或連線測試正式房間。PM QA2 的跨目錄搜尋與語音格式核對，與下列 DEV 獨立靜態證據分開列示。

- **文字與錄音支援分開判讀：** V64 標記快照的 `public/proximity-dialogue.js` 有北極熊文字對話；`public/recorded-dialogue.js:24` 則明確只匹配 `family==='pompompurin'` 的 20 句錄音，`:32` 固定布丁狗音檔路徑。`tests/recorded-dialogue.test.mjs:17,23` 也預期北極熊不匹配。這是該快照的程式與測試規格，不是本輪執行結果，也不能外推正式 V72 的支援情況。
- **正式語音引用仍缺證據：** 已保存的公開 V72 `main.js` 單檔只提供 import 與通用音訊／角色 UI 線索；沒有取得對應的完整 `kitchen-audio.js`、錄音映射、場景觸發資料及正式音檔清冊，不能用本機 polar72 批次或發布紀錄代替正式逐句引用驗證。
- **角色產物 hash 鏈：** `scripts/bake-character-faces.mjs:19–21` 將角色 GLB 的 SHA256 寫入 faces-v42 JSON 的 `sourceSha256`，並將對應 face generator 檔案與 `character-expressions.js` bytes 依序串接的 SHA256 寫入 `generatorSha256`；`scripts/validate-character-faces.mjs:5–10` 與 build 使用此規則檢查。QA3 以 Python 純 hash 獨立重算，兩角色的 character ID、source 與 generator hash 均相符。這只能檢查指定輸入與 baked metadata 一致，不能證明作者、生成時間、參考圖或授權。
- **照片名不等於照片：** PM QA2 的 GLB scene extras 結果是兩版 surprised 的 `reference=1000013469.jpg`、`pompompurin.glb` 的 `reference_source=1000013468.jpg`。這補充了先前只檢查 GLB 頂層 metadata 的範圍；Projects／Downloads 精確檔名查無照片，照片實體、原始 Blender 檔、作者與權利仍未知。
- **語音批次不等於正式採用：** PM QA2 的 polar72 CSV／manifest／WAV 72/72 與 ZIP hash 對應、格式可讀，僅證明本機批次的一致性。`voice_reported` 全 null，README 未逐句試聽；V69–V71 正式版使用哪些句子、是否同一音檔、播放時機與聲音身份仍須另驗。不公開原始台詞或音訊，不匯入或刪除素材。

可執行的下一步是：取得完整正式來源與部署對應後，以逐句 ID、角色、場景、物件／觸發條件及音檔 hash 建立映射，再逐句試聽；素材作者、參照、工具與權利依據各自補證，不以 hash 相同替代權利核實。舊測試與 hash 基線保持不動。
