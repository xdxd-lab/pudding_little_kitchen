# 單人效能與雙人技能延遲研究

研究日期：2026-12-08（Asia/Taipei）。結論是先建立可關聯的分段觀測與同裝置基準，再決定優化哪一段；本輪沒有證明正式 V72 的效能瓶頸，也沒有實作或承諾任何加速效果。

本輪只讀產品來源與文件。QA3 在隔離副本執行有界的純程式測試與物理基準；QA4 靜態分析延遲路徑與方法限制。沒有修改產品、部署、連線線上房間、操作 D1 或載入／使用 GLB、PNG、音訊等素材。沒有重跑先前逾時的完整測試。

## 證據來源分開記錄

| 證據 | 可支持的結論 | 不能支持的結論 |
| --- | --- | --- |
| V64 標記的完整 ZIP 快照 | 253 檔可核對來源、純程式執行與靜態實作分析；版本及 hash 見 [封存清冊](../maintenance/Local-Source-Reconciliation.md) | 不能推定正式 V72／Sites #108 的模組、伺服器、效能或全部技能語義相同。 |
| GitHub V72 文件 | [Development](../Development.md) 記正式 V72／#108、多人架構重做暫緩、既有問題與未完成的實機／多人驗收 | 文件中的「未改多人玩法」不是程式完全一致的證明。 |
| PM 留存的公開部署 `main.js` 單檔 | 可核對單檔 hash 與部分呼叫／變更；詳見 [靜態比對](Latency-Architecture-2026-12-08.md) | 缺 imports、server、build 與正式來源完整 SHA，不能代替完整 V72 來源，也不是效能測量。 |

公開主程式 artifact 大小 86,150 bytes，SHA256 `94069e8e8bf8191ba14422f3e2f3dd371236e9af4ca94e8c50bec8cf94809260`；PM 記首頁 HTTP 200、15,001 bytes，script 為 `./main.js?v=V72-support-release`。本輪只讀留存檔，沒有執行它；單次下載時間不作效能基準。V72 單檔可見 training 的逐幀 tick 及部分技能取消條件變更，更不能直接沿用 V64 基準當正式版數字。本文不公開該 JS 原檔。

## 本輪有界結果

詳細環境、方法、逐組結果與本機重現指標見 [Pure-Simulation-Measurements](Pure-Simulation-Measurements-2026-12-08.md)。下表是每樣本推進 10 秒虛擬時間的整批執行時間，不是每幀成本或實際遊戲延遲。

| 純 kitchen 模擬 | 每樣本輸入／物理步數 | 7 樣本牆鐘 median（min–max） | Node 程序 CPU median（min–max） |
| --- | --- | --- | --- |
| solo，1 玩家 | 200 次／1200 步 | 121.27 ms（119.06–130.74） | 142.54 ms（122.09–162.62） |
| duo，2 玩家 | 400 次／1200 步 | 153.28 ms（150.16–174.45） | 156.00 ms（150.67–198.75） |

每 case 先做 1 次暖機，solo 全部樣本後才執行 duo。程序 CPU 含該 Node 程序 user＋system 時間，可包含多執行緒／JIT／GC，可能大於牆鐘；它不是單一主執行緒成本。兩組工作量不同且未交錯執行，不將差值作因果歸因。7 樣本只報 median／min／max，沒有估計穩定 p95／p99。

重複樣本的固定步數、摘錄角色最終 x/y/z/jumpCount 與事件數量一致；不是完整世界或事件內容的等價驗證。所記最後技能結果 `last_skill_result.ok` 在 solo 35/35、duo 70/70 為真，但未單獨保存結果 seq／目標／事件明細或位移，不宣稱所有效果均完成。Q 可在空目標時成功；技能結果與實際網路延遲不同。

`traversal` 9/9、`client-prediction` 9/9、`stage2-replay-cache` 11/11 的有界純程式測試通過。這些是局部回歸；先前整套測試逾時且未完成的狀態仍保留。這些數字沒有測瀏覽器 FPS、渲染、GPU、實際對端、D1 或正式 V72。

## 將技能延遲拆成可量的階段

```mermaid
flowchart LR
  A[輸入與 command seq] --> B[本地預覽／預測]
  A --> C[發送等待與 HTTP]
  C --> D[伺服器模擬與權威提交]
  D --> E[回應與 reconcile]
  E --> F[本端 HUD／下一個繪製機會]
  D --> G[對端取得快照]
  G --> H[對端 reconcile／畫面]
```

本地預覽、權威確認與對端看見是不同觀測終點。V64 已有 priority 請求、本地預測與技能診斷；先量現有路徑，不將「加入預測」當尚未實作的解法。100ms 最短發送間隔、回應後的輪詢排程、worker 6ms 切片預算及 interpolation fallback 都是程式條件，不能相加成固定技能延遲。具體來源路徑、適用分支與限制見 [Latency-Architecture](Latency-Architecture-2026-12-08.md)。

同一 command／skill seq 用來關聯各段資料；client A、server、client B 的 `performance.now()` 有不同時鐘原點，不能直接相減。各段 duration 在其時鐘域內量；跨機時間需同步／offset 估計與誤差，或共用外部設備。replay timeline 的事件年齡也不是跨網傳輸延遲。

## 可驗證的優先順序

| 優先 | 下一項工作 | 觀測量與通過條件 | 本輪限制／風險 |
| --- | --- | --- | --- |
| 先決條件 | 取得可核對的正式 V72 完整來源與獨立測試環境 | 核對來源完整 SHA、部署版本、import/server/config；分離測試房間和正式資料 | Sites 原始碼 API 仍有 404 存取問題；目前只有單檔，不可直接改正式版。 |
| P1：單人基準 | 分開 simulation、UI/診斷序列化、presentation、render | 同裝置／場景／操作的重複 traces，frame interval、CPU、long task、GC、ticks／物件量；先建立分布與可重現工作量 | 本輪只有純 kitchen 物理；沒有素材、三場景畫面或實機資料，不能選定渲染／物理為瓶頸。 |
| P1：技能分段 | 同 seq 量輸入→send→response→commit→本端／對端呈現 | preview、成功、拒絕及對端事件分列；量各段等待、重試與修正，時鐘含義明確，足量樣本後才估尾端分布 | 目前沒有真實房間、D1/CAS 耗時或兩台裝置的 trace。 |
| P2：可控網路實驗 | 用離線替身重播延遲、抖動、遺失、重排、同時 Q/E/Z/X、切場景與重連 | command/ACK/epoch 一致；事件不重複，按住／放開及拒絕不漏；記失敗率、修正量與各段耗時 | V64 局部模擬通過不能代替正式多人驗收；既有 3.5/4 秒 RTT benchmark 僅壓力情境，本輪未重跑。 |
| P2：條件式調度實驗 | 只有 trace 顯示發送等待主導時，才在隔離分支比較排程設定 | 配對測量延遲分布、request rate、429、CAS 衝突、D1 用量與耗電；語義回歸全保留 | 更短間隔可能放大競爭與成本；不承諾改善幅度，也不直接改常數。 |
| P3：條件式架構原型 | 只有對端 poll 相位／同房競爭仍主導，才評估推送或按房排序 | 先確認 Sites 支援，再比較重連、房間隔離、持久性、成本及端到端 trace | WebSocket 不消除 RTT／權威判斷；DO／WS 在 Cloudflare 的一般能力不等於本 Sites 專案可部署。V72 文件暫緩架構重做。 |

候選優化必須保留命令 identity、immutable duplicate 檢查、ACK／排序、scene／role／connection epoch fencing、權威 CAS 或等效序列化、資源上限與失敗恢復。局部反應更快但權威結果、拒絕處理或雙端一致性變差，不算通過。

## 結果界線

本輪產出是可追溯的局部基準與驗證計畫，沒有改產品或證明優化成功。完整 V72 來源、實機／WebGL／GPU、兩台手機與真實網路、D1 地區／成本、功耗和長時間穩定性仍待驗證。原始來源／素材保留；純程式 harness、raw samples 與日誌已收存於本機持久路徑 `.maintenance/perf-evidence/2026-12-08/`（文件 checkout 外），附 manifest／SHA256SUMS；便攜 harness 的獨立有界驗收與使用條件見測量文件，不公開產品程式或完整世界資料。
