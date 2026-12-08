# V64 快照效能與延遲相關的有界檢視

日期：2026-12-08（Asia/Taipei）
執行者：QA3 Luna 中

## 範圍與限制

對象是本機標記 V64 的 253 檔快照副本 `/private/tmp/pudding-kitchen-recon-2026-12-08`，來源封存檔為 `pudding-little-kitchen-v91-source.zip`（SHA256 `3c4b88593111eae4827734f61707b169cbc74c27a6a275547def273a469a6ee9`）。ZIP 檔名 v91、產品內標記 V64、獨立 V72 文件與 Sites #108 不代表來源相同；本文不推定 V72 行為或效能。

所有選用模組只運算 `skill-world.js` 的 JSON 世界狀態、traversal physics、input/replay 與 presentation。沒有瀏覽器、Canvas/WebGL、網路、線上房間或D1，也沒有將 GLB、PNG、WAV、MP3 等素材載入測試、解碼、渲染或播放；來源完整性另以檔案位元組計算 hash 校驗，沒有利用素材內容執行效能場景。這些 Node 數字是本機模擬的牆鐘與 Node 程序 CPU 時間，不能換算成瀏覽器 FPS、GPU效能或實際雙人網路／技能延遲。

## 環境與定向測試

- Apple M4 Max，14 個邏輯 CPU（`os.cpus().length` 與 `os.availableParallelism()` 均為 14），36 GiB RAM；macOS/Darwin 27.2.0、arm64；Node v26.13.1。
- `tests/traversal.test.mjs`：9/9 通過，測試執行器 44.7 ms，命令約 0.08 s。
- `tests/client-prediction.test.mjs`：9/9 通過，測試執行器 155.3 ms，命令約 0.19 s。
- `tests/stage2-replay-cache.test.mjs`：11/11 通過，測試執行器 9487.0 ms，命令約 9.57 s。這組包含 replay cache、12 次跳躍、QEZX hold/release/cancel 與雙 hold 的純模擬檢查。
- 先前重建基線的 `tests/stage1-client-replay.test.mjs` 6/6 通過；本輪沒有再跑該單檔。完整 `npm test` 曾逾時且不完整，不能由這些局部結果推論整套通過。
- 每個測試命令各自設 30 秒硬上限；已知較慢的 stage2 單檔設 60 秒。均在上限內完成。

既有 `stage2-replay-cache-benchmark.mjs` 模擬 3.5/4 秒 RTT；這是壓力測試條件，不視為典型小房延遲。本輪未重跑它，也沒有以其結果作實際網路延遲估計。

## 固定狀態的本機模擬基準

原始計時在隔離副本執行；證據已從暫存目錄收存到產品專案內的持久路徑 `.maintenance/perf-evidence/2026-12-08/`，位於文件 checkout 之外，沒有加入公開 Git。該目錄包含原始 harness／raw、三份定向測試日誌、測量報告、可攜 harness、獨立驗證結果，以及 `manifest.json`／`SHA256SUMS`。原始報告保留當時版本，本文件為補充方法限制後的解讀。

| 檔案（相對持久證據目錄） | SHA256／用途 |
| --- | --- |
| `pudding-kitchen-perf-QA3-20261208.mjs` | `ea3d3b395bb586ba2e5324c554c46c0a07942dc50e3b052bf1827341211cad56`；原始歷史 harness，不再依賴其硬編碼暫存來源作重現。 |
| `pudding-kitchen-perf-QA3-20261208-raw.json` | `081a5f3ca613185e15dcf3f0b9dfdec69f46d5078fb2ae363bac72f7068311c1`；本文件原始 7 樣本表格的來源，未覆寫。 |
| `simulation-benchmark.mjs` | `da4f9d579b4ffc59dd2241fb3a72b825612b61e78493be6cb373fbba9a34a5dc`；可指定來源與輸出的便攜版。 |
| `portable-validation-raw.json` | `db5030478607d84f3854085267e3c1bea461e7ca01a442f1d0bcc1a1e334f161`；驗證便攜版的獨立新批次，不併入原表。 |

原始 harness 的 Node 執行總牆鐘約 2.32 秒，低於單命令 30 秒上限。

方法：kitchen 純物理場景；每個 case 先用新世界做 1 次暖機，再各取 7 個樣本，每個樣本都重新建立同一 roster 的世界。每個樣本模擬 10 秒遊戲時間，固定 50 ms 輸入更新；每玩家以固定正弦方向移動、`jumpSeq=floor(t/1600)`，並每 2000 ms 交替呼叫 shockwave／grip。固定起始時間、角色 roster 與命令序列，沒有隨機抽樣輸入；技能內部種子亦由固定時間與序號導出。物理步長為 8.333 ms，樣本觀察到 1200 固定步。

執行順序為 solo 全部樣本，再 duo 全部樣本；兩 case 各自暖機。每樣本用 `performance.now()` 計牆鐘、`process.cpuUsage()` 記錄整個 Node 程序的 user+system CPU 累積；它可能包含 JIT、GC 與其他 Node 執行緒工作，因此數值可能高於樣本牆鐘。這些數值只描述本次程序／工作量，不能推成每位玩家成本。雙人每個時間點的第一個玩家輸入會推進世界，第二個玩家在同一時間點輸入不會再推進；案例順序固定為先 solo 後 duo，兩個工作量也不同，不能把差值當成加入第二位玩家的因果成本。

| Case | 工作量 | 牆鐘中位數（min–max） | Node 程序 CPU 中位數（min–max） | 輸入後取樣的 `last_skill_result.ok` |
| --- | --- | ---: | ---: | --- |
| solo | 1 玩家；每樣本 200 次輸入、1200 固定物理步 | 121.27 ms（119.06–130.74） | 142.54 ms（122.09–162.62） | 35 次取樣皆為 true |
| duo | 2 玩家；每樣本 400 次輸入、1200 固定物理步 | 153.28 ms（150.16–174.45） | 156.00 ms（150.67–198.75） | 70 次取樣皆為 true |

七次重複樣本在各 case 的固定步數、所摘錄的末端玩家 x/y/z、jumpCount 與事件總數一致；這不是完整 world/event 狀態比較。`last_skill_result.ok` 是輸入後讀到的值；raw data 沒另存 skillSeq、逐事件類型、target IDs 或位移，因此不據此宣稱每次技能都命中或效果完成。靜態程式顯示 grip (`e`) 的 `ok` 路徑需要通過目標檢查與安全 pull 規劃，並進入 pull 處理；shockwave (`q`) 即使沒有目標也可能回 `ok`。取樣也不測量雙人網路延遲。每列只有 7 個樣本，報 median、min、max；沒有以小樣本估計穩定尾端 p95。兩 case 數據僅描述這兩組固定工作量，不作 solo/duo 因果成本比較；牆鐘可與 10 秒虛擬時間作此次本機工作量的描述，不能代表實際裝置遊玩、網路或正式 V72。

## 本機可重現命令與保留範圍

先決條件：持有上述本機持久證據包、原始 ZIP 及其完整 253 檔來源；公開文件倉庫本身沒有完整來源、harness 或 raw data。先核 ZIP SHA256 與 [Source-Manifest](../maintenance/Source-Manifest.json)，並在證據目錄執行 `shasum -a 256 -c SHA256SUMS`。來源可以是 ZIP 解出的隔離目錄，或經清冊核對的原專案；不能把其他版本當成本次 V64 基準。

`simulation-benchmark.mjs` 接受 `--source DIR` 或 `PUDDING_SOURCE_DIR`；預設由 harness 位置回推原專案根目錄。它接受 `--output FILE` 或 `PUDDING_OUTPUT`，未指定則輸出 JSON 至 stdout。來源可用相對或絕對路徑，不再依賴某個 `/private/tmp` 目錄。

於產品專案根目錄，先將既有 Node v26.13.1 的 bin 放入 PATH。以下使用獨立輸出檔，不覆寫封存證據；以 Python 標準函式庫設外層 30 秒硬限：

```sh
python3 - <<'PYTHON'
import subprocess
subprocess.run([
    'node', '.maintenance/perf-evidence/2026-12-08/simulation-benchmark.mjs',
    '--source', '.',
    '--output', '.maintenance/perf-evidence/reproduction-new.json'
], check=True, timeout=30)
PYTHON
```

若採另一個 ZIP 解壓目錄，將 `--source` 的值改為該路徑。在該來源目錄也可分別執行 `node --test tests/traversal.test.mjs`、`node --test tests/client-prediction.test.mjs`（外層各 30 秒），及 `node --test tests/stage2-replay-cache.test.mjs`（60 秒）。不要以此重跑整套 `npm test`。

QA3 已用便攜版指定原隔離來源、寫入獨立 `portable-validation-raw.json`：30 秒硬限內 exit 0，約 2.424 秒。輸出 schema、工作量常數、兩 case／7 樣本形狀、1200 步及摘錄狀態一致性檢查通過；它是一次獨立重現性驗收，不替代、合併或要求計時值精確等於原始表。原始 raw 未覆寫，持久包 11 項 SHA256 校驗通過，253 項來源仍符合清冊。

原始產品快照及素材未修改；本輪沒有跑完整 `npm test`、部署或推送。公開內容僅方法與摘要；本機持久證據包需要另行保留，不由公開 Git 自動備份。
