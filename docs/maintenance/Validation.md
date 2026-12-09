# 來源快照可重現性驗證

驗證日期：2026-12-08，Asia/Taipei。對象是 [Source-Manifest](Source-Manifest.json) 的 253 檔快照，ZIP SHA256 為 `3c4b88593111eae4827734f61707b169cbc74c27a6a275547def273a469a6ee9`；不是正式 V72／Sites #108 的原始碼驗證。

## 環境與方法

- QA3 使用隔離副本 `/private/tmp/pudding-kitchen-recon-2026-12-08`，只複製原始 ZIP 內 253 檔；沒有在原始碼根目錄安裝或建置。
- 既有 runtime：Node v26.13.1（Darwin arm64），npm 11.20.0。這是本次實際環境，不宣稱是原始來源使用或支援的 Node 版本。
- 初次 `npm ci` 遇預設 cache 的 EPERM，另一次 lifecycle 找不到 node；改用暫存 cache 並將既有 Node bin 加入 PATH 後成功，新增 17 個套件。沒有因此升級 dependencies 或改 package-lock。
- `npm run build` 通過，回報 115 個同源 assets，約 0.40 秒；產物及 `.sites-runtime` 只寫入隔離副本。
- 沒有執行 `db:generate`、部署、發布、線上房間／D1 操作、素材改寫或依賴自動修復。

重現時先從原始 ZIP 建立隔離目錄，記錄 Node/npm 版本，設定其 PATH 與可寫暫存 cache，再依序執行 `npm ci`、`npm run build`、`npm test`。對逾時測試另加外層程序的硬性時間上限，不因逾時就修改封存來源。

## 測試結果

| 執行項目 | 結果 | 限制／證據 |
| --- | --- | --- |
| 原始環境 `npm test` | 逾時、未完成；約 10 分鐘後 SIGINT 停止 | glob 共 74 個 `*.test.mjs`；當時先讀到局部 340 通過、1 失敗，尚無摘要。2026-12-09 重讀同一日誌尾端：561 tests、550 pass、1 fail、10 cancelled、0 skipped／todo、0 suites，duration 609047.18075 ms。這是中止後輸出的摘要，不是自然完成或全套通過；詳見下節。 |
| `tests/stage1-client-replay.test.mjs` | 6/6 通過，exit 0，約 0.18 秒 | 隔離單檔、外層 60 秒上限。 |
| `tests/stage2-replay-cache.test.mjs` | 11/11 通過，exit 0，約 9.55 秒 | 隔離單檔、外層 60 秒上限。 |
| `tests/scene-art.test.mjs`，原始 Python 環境 | 0/1 通過，exit 1，約 0.24 秒 | 外層 150 秒上限，沒有碰到 timeout；環境缺少 `PIL`。 |
| `tests/scene-art.test.mjs`，隔離 Pillow 環境 | 1/1 通過，exit 0，約 2.73 秒 | `/usr/bin/python3` 3.9.6 建立的暫存 venv，安裝 Pillow 11.3.0；外層 150 秒上限。 |

美術測試的子程序 `tests/scene-art-check.mjs` 經 `tests/art-image-decode.mjs` 呼叫 `python3`，需要 `from PIL import Image`。初次錯誤為 `ModuleNotFoundError: No module named 'PIL'`，後續伴隨 `spawnSync python3 EPIPE`，最後 `scene-art.test.mjs:6` 的子程序 status 斷言失敗。這能確認初次環境缺件，不能當作已確認的美術產品缺陷。

`npm ci` 不會安裝 Python 的 Pillow；來源 README／STAGE_MANIFEST 沒有記載這項測試先決條件。本輪用 `/usr/bin/python3` 3.9.6 於 `/private/tmp/pudding-kitchen-recon-python` 建立 venv，僅在該處安裝 Pillow 11.3.0，將 venv bin 加入測試程序 PATH；同一 Node／來源副本重跑美術單檔後 1/1 通過。這是測試環境修補，沒有修改產品來源或 package-lock，也沒有因此重跑或宣告整套測試通過。

重現該單檔時，可使用既有 Python 建立獨立 venv，在 venv 安裝 `Pillow==11.3.0`，記錄實際 Python／Pillow 版本，再以 venv 的 Python PATH 與上述 Node 執行 `node --test tests/scene-art.test.mjs`，外層加 150 秒硬性上限。原始環境失敗與補依賴後通過應分別保留。

### 2026-12-09 既有日誌補正（未重跑）

先前「最後可見通過名稱是 stage1、無最終摘要」反映停止前的局部輸出，不能當作尾端完整內容。QA3 本輪重讀原始檔，確認共有 751 行、75,911 bytes，mtime 台北 `2026-12-08 23:09:52.291+08:00`；第 646–653 行是上述摘要。依原執行 QA3 的停止紀錄，約 10 分鐘時送出 SIGINT 後才輸出此尾端；檔案 mtime 與約 609 秒的總時長可作輔助，但日誌未保存精確發訊時間、外層 shell exit code 或各項 signal 欄位，不能僅由 mtime 回推精確停止時刻。

其中 1 fail 是前述 `scene-art.test.mjs` 的缺 Pillow 環境失敗。另 10 cancelled 對應以下測試檔；尾端均顯示 `Promise resolution is still pending but the event loop has already resolved`，檔案耗時約 603–608 秒：

- `stage1-client-transport.test.mjs`
- `stage3-immediate-priority.test.mjs`
- `stage3-transport-priority.test.mjs`
- `stage59-initial-join-clock.test.mjs`
- `stage6-async-transport.test.mjs`
- `stage9-join-recovery.test.mjs`
- `stage9-room-capacity.test.mjs`
- `transport.test.mjs`
- `v59-initial-join-input-safety.test.mjs`
- `v63-character-admission.test.mjs`

上述均在 `tests/` 下。這十項是該次被中止、未完成的檔案項目，不是十個已定位的產品缺陷；也不代表每個檔案內未執行的測試數已知。整套停滯根因仍未定位，不能由輸出順序或缺 Pillow 推定。補 Pillow 後的單檔通過仍是另一筆驗證，沒有將它代入舊全套結果或宣稱整套通過。未更動測試來取得通過結果。

原始日誌保留於本機：`/private/tmp/pudding-kitchen-recon-2026-12-08-test.log`；定向日誌為同前綴的 `-stage1-client-replay.log`、`-stage2-replay-cache.log`、`-scene-art.log`；補依賴後的日誌為同前綴的 `-pillow-install.log`、`-scene-art-pillow.log`。暫存路徑只作當次診斷指標，非永久或公開附件。

本輪另將同一原始日誌保全於專案根目錄下 `.maintenance/followup-evidence/2026-12-09/original-suite-interrupted.log`，SHA256：`e5973c56d133792f6e0ec3018418f4691452f10aff0f6ca57cf392a3822a4a57`。此路徑以本機 ZIP 所在專案為基準；不是本文件 Git checkout 內的檔案，公開文件倉庫不附原始日誌。持有本機 evidence 者可用 `shasum -a 256` 核對，再讀第 646–653 行摘要與其後錯誤區塊；這是重查既有紀錄，不是重新執行測試的命令。

## 依賴稽核

本次 `npm audit --json` 列 5 個依賴節點：4 moderate、1 high。它們涉及下列兩個公告及其傳遞依賴，並非五個獨立漏洞。這些項目位於此快照的 dev dependency graph；這個標記本身不能證明正式部署一定包含或不包含漏洞程式。

| 項目 | 本次鎖定版本／影響範圍 | 公告與限制 |
| --- | --- | --- |
| 直接 dev dependency `drizzle-orm` | 0.44.7；公告列 `<0.45.2`，0.45.2 修補 | [GHSA-gpj5-g38j-94v9](https://github.com/advisories/GHSA-gpj5-g38j-94v9)：不可信輸入用於 SQL identifier／alias 構建時的注入問題。是否存在可觸發路徑仍須檢查實際正式來源。 |
| 巢狀 `esbuild` | 0.18.20；公告列 `<=0.24.2`，0.25.0 修補 | [GHSA-67mh-4wv8-2f99](https://github.com/advisories/GHSA-67mh-4wv8-2f99)：開發伺服器 CORS 問題。不能據此推定線上 Worker 已受影響或已受攻擊。 |
| 傳遞節點 | `@esbuild-kit/core-utils` 3.3.2 → `@esbuild-kit/esm-loader` 2.6.5 → `drizzle-kit` 0.31.8 | 稽核中的其他三個 moderate 節點，沿巢狀 esbuild 的依賴鏈傳遞。 |

頂層建置用 `esbuild` 為 0.25.11，不在上述 esbuild 公告的版本範圍。`db/schema.ts` 引入 ORM、`drizzle.config.ts` 引入 drizzle-kit，`scripts/build.mjs` 使用頂層 esbuild；這些是快照靜態依賴線索，正式 V72 的可達性仍未知。

後續應在可追溯的來源維護分支評估工具升級並重跑建置與回歸，不用 `npm audit fix` 改寫封存快照。本輪沒有升級套件。

## 文件與來源完整性

QA3 已核對：JSON 共 253 項，與 ZIP 及本機來源的相對路徑、大小、SHA256 一致；CSV 共 44 列且無重複，各列 path／size／hash 對應 JSON。原始來源檔未更動。

本輪新增內容限文件與 metadata。文件倉庫原有的概念 banner 保留，沒有新增遊戲 GLB／PNG／WAV／MP3 或完整原始碼。最終文件連結、diff 與 commit 驗證另在交付時核對。

## 尚未驗證

尚未完成整套測試驗證或定位其逾時根因；未完成正式 V72／#108 來源比對、實機 WebGL／手機、兩個實體裝置的多人同步、實際剪貼簿、語音逐句試聽及所有素材權利核實。建置通過或局部測試通過均不能替代這些項目。

## 2026-12-09 唯讀完整性複核

QA3 重算 Source-Manifest 的 253 個本機來源檔大小與 SHA256，無不符；持久效能 evidence 包的 `SHA256SUMS` 11/11 通過。另以 Python 純讀取／hash 計算，兩角色 faces-v42 JSON 的 character ID、GLB `sourceSha256` 與 face generator + expressions 串接的 `generatorSha256` 均匹配。這些是檔案與 metadata 完整性檢查，沒有執行遊戲、烘焙或播放素材，也不是新的產品／全套測試通過證據。
