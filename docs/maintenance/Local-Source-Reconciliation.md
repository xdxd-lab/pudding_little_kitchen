# 本機來源、版本與素材整理

盤點日期：2026-12-08（Asia/Taipei）。本輪只提交文件與雜湊清冊；完整遊戲原始碼、ZIP、模型、音訊及來源照片均未加入這個文件倉庫，線上 Sites 與資料庫未更動。

## 版本對照

依使用者更正，程式碼標記與發布版號原本不同，須分開追蹤；Sites 平台版本、封存檔名與來源 commit 也不能互相替代。不能依版號大小判定來源年代或完整版本對應。

| 對象 | 已知標記 | 證據與限制 |
| --- | --- | --- |
| 本機來源快照的程式碼標記 | V64 | README 開頭、`public/index.html` 與 `public/main.js`；此為程式內標記，不能據此判定其發布版號；尚未證實是正式 V72 的完整替代來源。 |
| 封存檔名 | `pudding-little-kitchen-v91-source.zip` | 頂層為 `pudding-little-kitchen-v91/`。v91 是檔名標記；是否對應 Sites #91 尚未證實。 |
| ZIP 註解 | `edf2410f5d10eaa69c939b07508aeca4617f7b5f` | 實際讀到的來源指標，尚未定位其來源 repository 或 commit；不能稱作已證實的 GitHub／Sites commit。 |
| 正式產品 | V72 | [發布紀錄](../Patch-Note.md)；PM 於本日核對公開站點首頁回傳「布丁狗的小廚房 · V72」。 |
| Sites 平台版本 | #108 | `get_site` 回傳 active、latest_version_number=108；這項 metadata 不能取代原始碼核對。 |
| 文件所記正式來源 | V72 `3f2cbcf`；V71 `226b860` | 來自 [Development](../Development.md)。目前只取得短 SHA 記錄，未取得對應完整遊戲來源。 |
| V61 的基底來源記錄 | V60 `9362f18e07009e70850506ccb366fa373c84128e` | 本機 `STAGE_MANIFEST.md` 的歷史敘述，未取得該 commit 作獨立核對。 |
| GitHub 文件基準 | main `cadc10b48ffa9129f5acd666e303143bec5f6c39` | 文件提交；不是遊戲來源提交或 Sites 部署。 |
| 舊文件分支 | `docs/v72-release` `3d547196839fba410aa8c23b8e5c93cdf4f3123d` | 與上述 main 同 tree `f6d0e6eb202ea9106a0f104f809b1528ab5c9b6f`；PM 核對 PR #1 merged 後已刪遠端分支。此處保留歷史指標。 |

### 日期輔助證據

以下時間只協助判讀記錄先後，不直接建立來源、發布或部署的對應關係。ZIP 時間與檔案系統時間由 PM 於 2026-12-08 提供核對結果。

| 對象 | 日期證據 | 限制 |
| --- | --- | --- |
| ZIP 內 273 entries（含目錄） | DOS 時間共同為 `2026-10-10 20:03:14`，沒有時區；UT extra 為 Unix timestamp `1791676994`，換算台北時間 `2026-10-11 08:03:14+08:00` | DOS 與 UT 值分別保留，不擅自校正或視為相同時區的時間。所有 entry 共用時間可能來自封裝，不能視為逐檔實際修改時間。 |
| 本機 ZIP 檔案系統 | birth／mtime 均為台北時間 `2026-10-22 00:46:46+08:00` | 可能受下載、複製或保留 metadata 的方式影響，不代表來源修改或發布時間。 |
| V72 發布文件 | [Patch-Note](../Patch-Note.md) 日期 `2026-12-03`；文件提交 `cadc10b` 為 `2026-12-03 19:33:45+08:00` | 分別是發布文件所記日期與文件提交時間，不是已驗證的遊戲來源修改或 Sites 部署時間。 |

上述 ZIP 時間記錄在日曆上早於 V72 文件日期，但仍不能證明 ZIP 的完整來源年代、程式碼標記 V64 與發布版號 V72 的映射，或檔名 v91 等於 Sites #91。完整對應仍須原始來源、歷史提交及部署記錄交叉核對。

GitHub 已由 `xdxd-lab/pompompurin_little_kitchen` 更名為 [xdxd-lab/pudding_little_kitchen](https://github.com/xdxd-lab/pudding_little_kitchen)，repository ID 仍為 `1432084514`。PM 盤點更名前後的既有 11 筆歷史提交均為文件／介紹紀錄，未找到完整遊戲原始碼、tag 或 Release；本輪新文件提交不包含在這 11 筆內。

## 封存與完整性

- ZIP 大小：12,100,551 bytes；253 個檔案，未見 `__MACOSX/` 或 `._*` AppleDouble 檔。
- ZIP SHA256：`3c4b88593111eae4827734f61707b169cbc74c27a6a275547def273a469a6ee9`。此值只識別這個 ZIP，不代表 Sites #108 的來源。
- 剝除 ZIP 頂層後，253 個來源檔的相對路徑、大小及 SHA256 與本機來源逐項一致。初次盤點時本機另有 PM 的 `OPEN-CBK-t3x.md`；後續新增的維護報告及隔離 checkout 不屬於 ZIP。
- [Source-Manifest.json](Source-Manifest.json) 記錄完整 253 檔 metadata；[Asset-Inventory.csv](Asset-Inventory.csv) 列出其中 `public/assets/` 與 `public/vendor/` 共 44 檔。只刊登 metadata，沒有原始資產內容。
- 原始來源根目錄維持無 `.git`。本輪 Git 工作位於其內的獨立 `.maintenance/docs-checkout/`，由文件型 main 建分支，未在來源根目錄 checkout main。

## 保留、整合與清理

| 對象 | 本輪處置 | 理由／後續條件 |
| --- | --- | --- |
| V64 標記的 ZIP、253 檔來源、測試與所有原始素材 | 保留，建立 metadata 清冊 | 作可重現基準，不將它宣稱為 V72／#108 來源。 |
| 正式 V72／#108 來源 | 待取得後再整合 | 先對照程式、資料庫 migrations、配置與素材，避免未核明對應關係的來源覆蓋正式版。 |
| 語音來源 ZIP 的 01–20 WAV | 記錄與現有音檔相同，不新增重複副本 | 逐檔 SHA256 一致；相關來源位於本機 `gemini-tts/outputs/pudding-dog-game-72-latest.zip`。 |
| 同 ZIP 的 21–72 WAV | 保留於原專案，暫不匯入 | 缺逐句文字、角色／場景與正式版對照；數字 72 是語音批次名稱，不能當作遊戲 V72 證據。 |
| 五個舊 GLB | 保留 | `tests/art-core-baseline.json` 固定其 SHA256；未找到產品直接引用不等於不需要。 |
| `test.mp3` | 保留 | `native-audio.js` 的 `make('test')` 透過動態路徑引用並設定預載。 |
| 同名的其他專案圖片 | 留在原專案 | 名稱相似不證明來源或用途相同，不跨專案匯入。 |
| 隔離測試的 node_modules、dist、.sites-runtime | 可重建，留在暫存目錄 | 不列為原始素材，不提交、不公開；本輪沒有以此理由刪除任何原始檔。 |

目前選定帳號的 Sites `list_sites(include_editable=true)` 列出 9 個可列舉項目，cursor 為 null；按 title／slug 搜尋 pudding、pompompurin、little kitchen、布丁、廚房，沒有其他符合項目。此結果不涵蓋其他帳號、工作區或無權列舉的舊應用，不能證明舊 Sites 不存在。

詳細搜尋範圍、依賴線索與判讀限制見 [Asset-Analysis](Asset-Analysis.md)。沒有原始資產被列為本輪可刪項目。

## 建置與驗證

現有專案為 Node ES modules、Three.js、esbuild 與 Worker/D1/Drizzle 架構；115 個 public 檔案在 build 時嵌入 Worker。既有指令為 `npm ci`、`npm run build`、`npm test`。不要為了基線驗證執行 `db:generate` 或任何部署／線上資料庫命令。

本輪以隔離副本驗證來源快照；環境、結果與限制見 [Validation](Validation.md)。本機測試通過也不能替代正式 V72、實機或多人驗收。

## 待辦與未確定項

- [ ] 恢復 Sites 原始碼／版本歷史存取：`get_site` 可讀且顯示 #108 active，但 `list_site_versions` 回 `404 project_not_found`；PM 的 source credential 呼叫也同樣失敗。沒有透過其他憑證或通道繞過限制。取得權限後核對正式來源完整 SHA 與保存版本／部署的關係。
- [ ] 定位 ZIP 註解 SHA 的 repository 與完整 commit，交叉核對來源修改歷史、封裝記錄、發布及部署記錄，建立程式碼標記與發布版號的對照；確認檔名 v91 是否曾指 Sites #91。日期只作輔助，不能以版號大小或共用 ZIP 時間補成完整對應；查明前保持「未知」。
- [ ] 取得其他歷史版本、獨立原型、光照實驗、舊應用與工作樹的位置；目前只完成有範圍限制的名稱檢索，不宣稱已搜遍磁碟或雲端。
- [ ] 逐項補素材作者、來源／參考、使用工具、權利依據、用途、版本與 hash。CSV 中未知欄位不得靠檔名、同人聲明或「原創」描述補成已確認。
- [ ] 找回參考照片與離線 Blender source；本機 manifest 說明它們未隨 public 資產交付。
- [ ] 對照 V69–V71 北極熊語音及完整逐句文字／播放邏輯，完成逐句試聽；確認後才選擇整合額外語音。
- [ ] 補兩台實機手機、實際剪貼簿、E/Z/X 雙人同步、雙人切場景、多人碰撞與技能中斷等驗收；既有 V71 測試問題及 V72 未改多人玩法的限制仍保留。
- [ ] 以記錄好的 Python／Pillow 測試環境定位完整測試逾時，取得自然完成的完整結果（現有中止摘要另見 Validation）；不能用 build 或定向通過取代全套驗收。
- [ ] 針對隔離建置所見依賴稽核結果評估工具升級；不得以自動修復直接改動封存快照，詳見 Validation。

## 2026-12-09 待辦 1–6 追查

本節將本輪取得的證據與待驗部分分列，不將任何待辦整項標成完成。PM 於本日轉交三路 QA2 最終結果；DEV 的獨立靜態核對與 hash 驗證另見 [Asset-Analysis](Asset-Analysis.md#2026-12-09-技術線索與證據界線)。

| 待辦 | 本輪可證實事項 | 仍未知／下一步 |
| --- | --- | --- |
| 1：Sites 來源存取 | PM QA2 重查 metadata：#108 active，公開首頁標 V72；版本清單仍為 `404 project_not_found`。 | 無法讀取版本歷史與完整正式來源，不能由 active metadata 補成來源／部署 SHA。恢復權限後取得完整來源樹、lockfile、建置／hosting 配置、migrations 與部署記錄。 |
| 2：ZIP 來源指標 | PM QA2 在本文件 repo、GitHub commit 查詢／搜尋及限定 43 個可見本機 Git tree，未命中 ZIP 註解 SHA。 | 只是上述搜尋範圍的無命中，並非該 commit 不存在。仍須確認原始 repository、完整提交與封裝／部署映射；不推定 v91=Sites #91。 |
| 3：其他歷史版本／工作樹 | 上述限定 Git 搜尋擴充了已查範圍，尚未取得可驗證的另一份正式遊戲來源。 | 仍可能位於不同名稱、其他帳號／磁碟／工作區、不可見或未遍歷的 repository；不能宣稱已找齊或清完。 |
| 4：素材 provenance | GLB scene extras 留有照片檔名參照；角色 baked faces 另有來源與產生器 hash 線索。 | 內嵌文字與 hash 不能證明作者、權利或實際創作流程，不將未知欄位改成已授權。 |
| 5：照片／Blender source | PM QA2 讀到兩版 surprised 的 `reference=1000013469.jpg`、`pompompurin.glb` 的 `reference_source=1000013468.jpg`；Projects／Downloads 精確檔名搜尋未找到照片。 | 只確認內嵌參照，未取得照片實體或離線 Blender source；搜尋無命中不等於不存在。 |
| 6：北極熊語音 | PM QA2 核對本機 `gemini-tts/outputs/polar72`：72 WAV、逐句 CSV（`lines.csv`）及 manifest 對應 72/72，WAV 均可讀、單聲道 16-bit／24 kHz，與 ZIP 同名內容的 SHA 相符；`voice_reported` 全為 null。 | README 明記尚未逐句試聽；檔案／文字對應與格式可讀不等於聽審、角色身份、權利或正式 V69–V71 實際採用。需取得正式語音映射、場景／觸發條件、音檔 hash，逐句核對與試聽後才考慮整合。 |

以上追查沒有新增或公開來源程式、照片、語音或模型，也沒有修改原始素材。全套測試的舊日誌尾端另已重新核對，屬既有紀錄補正，非本輪重跑；見 [Validation](Validation.md)。

## 素材權利與發布界線

遠端 banner 為 2172×724 概念插畫，README／Credits 已標示不是實機截圖。Sanrio 非官方同人聲明不等於素材使用許可；文件倉庫的現有 Credits 也未授予額外再利用權利。GLB、PNG、WAV、MP3 的完整來源與可再散布權利尚待核實，因此本輪保留本機原始檔，公開文件只含清冊與待辦。Three.js 授權檔存在，但不能由此推定其他素材一律適用同一授權。
