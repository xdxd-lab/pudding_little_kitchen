# V64 快照效能與雙人延遲：靜態分析

> 2026-12-10 補記：本研究保留原調查時點與 V64 快照的量測範圍。其後已取得 Sites #108／V72 來源與平台歷史，並核實封存快照對應 #91；以下「尚未取得」敘述是當時限制，現況見 [來源整理](../maintenance/Local-Source-Reconciliation.md)。本研究尚未以正式 V72 重做效能或實機量測。

2026-12-08。對象為本機 V64 標記來源；本附錄由 QA4 做靜態判讀，沒有執行產品、載入或渲染素材、連線或進行實機／網路量測；QA3 的純程式測試與 CPU 基準另見 [研究摘要](Performance-Study-2026-12-08.md)。所有時間常數為程式排程或上限，不是實際速度承諾。正式 V72 的證據含 GitHub 文件與留存的公開主程式單檔（細節見末節）：[開發紀錄](../Development.md) 記多人架構重做暫緩、V71 既有多人碰撞/技能中斷及舊版/語音測試問題，V72 未改多人玩法；無 V72 完整來源，以下實作分析不得外推至正式版。

## 已讀到的資料路徑

1. 輸入處理記錄 intent、命令序號及 queue，priority 請求推動傳輸。單人直接模擬；連線路徑已有本地預測與技能預覽。預覽、HUD 與權威成功是不同事件，技能可能被拒絕。
2. 傳輸至少距上次發送 100ms，priority 可使用第二條 HTTP flight，上限兩條；前台成功後等待 `max(75,250−roundTripMs)` ms，背景等待 3000ms。另有 8 秒請求中止、429 回退 350ms 與失敗退避。排程與事件迴圈可延長等待，不能當作固定延遲；觀測 RTT 也包括服務端與解析工作。
3. 服務端驗證後讀取世界與 roster、執行 timeline、序列化並條件式提交 D1 CAS。有競爭時重讀重試；命令受場景／角色／連線 epoch、序號、不可變重複、容量與速率檢查保護，burst 64、每秒 40 token。重播及序列化負載仍是待驗假說。
4. 一般權威快照走 worker，初始、scope 邊界與恢復可同步 reconcile。worker 每次預算 6ms、最多 256 單位，另有 5 秒 deadline、原子 commit 與 fallback。單位不一定可中斷，6ms 不是總等待或硬上限。ACK、拒絕與 HUD 投影須分別觀測。
5. 對端還需等待自己的 poll、回覆、協調與 frame。畫面優先採已顯示世界，缺玩家時才走快照 interpolation fallback；其目標偏移 250ms 不代表每個技能固定增加相同延遲。
6. 物理固定步為 120Hz；一般 catchup 3000ms，有效 held skill 可用 5000ms，單次最多 601 ticks 且有休眠快路徑。單人每幀亦處理 UI、場景、技能與 render，是否昂貴需 profile。每 250ms 留存的 frame cost sample 不是每幀全量分布。

## 可觀測量與優先次序

1. 在獨立本機與可控離線測試環境，用不含素材的模擬/網路替身記錄三場景、空閒、移動、Q/E/Z/X及高物件互動：frame interval p50/p95/p99、simulation/presentation/effect/render CPU（若僅純程式測試則 render 不測）、長任務、GC/alloc、physics ticks、物件量。現有 `frameCosts`、`renderMetrics` 是線索而非完整端到端/畫面呈現證據。接受條件：同場景、同動作和硬體下量測可重複、有基準分布；只在語義不變時採候選優化，不能只憑理論宣稱改善。
2. 單一技能以同一 command/skill seq 記 intent→record→send→HTTP receive→worker commit→HUD DOM→下一個 animation frame 的分布，以及 authority event、成功/拒絕、重複事件與回溯量。現有技能診斷已含本地時間戳、RTT、server metrics、replay 與 correction 線索。下一個 animation frame 僅可作繪製機會，非光子顯示時間；需要實機高幀率拍攝或適當測試設備才可量實際輸入到顯示。接受條件：各段時間與失敗率可區分，與記錄的時鐘/事件含義一致；預覽、權威與對端事件分開報告。
3. 兩端模擬固定與波動 RTT、抖動、重排、遺失及同時技能，量送出等待、RTT、server CAS 嘗試/重試、模擬及 D1時間（如有 metrics）、HTTP→commit wall/main time、對端採樣相位與事件觀察；worker 的 wall/main 資料與 reconcile 指標各自含義不同，不將主執行緒耗時冒充 worker 總 CPU。接受條件：p50/p95/p99 與樣本數、衝突率、命令與 authority 一致性、目標/事件不重複、scene/role/connection epoch 變化和斷線重連均保持正確；無預定數字目標前不可承諾改善幅度。
4. 如整體延遲由發送等待主導，再以可重播 traces 比較現行100ms間隔與實驗設定；同時量 request rate、電池/網路、CAS 衝突、D1 成本和429。禁止僅調低間隔而破壞 lease、空間步進、命令順序與資源上限。

## 架構選項：待測而非預先決定

| 選項 | 潛在收益 | 代價與限制 |
| --- | --- | --- |
| 維持短輪詢 + urgent | 沿用已實作的權威與重試；優先動作可避開單個普通 flight | 受排程、兩端 poll 相位、RTT、CAS 衝突限制；增加頻率增加流量與成本。 |
| intent 優先 / 預測 | 立即局部反饋，對慢 RTT 特別有感 | 預覽不是成功；要處理拒絕、重複、回滾、場景/角色/重連 scope 和按住/放開。現版已有此路徑，先量測。 |
| DO 或 WebSocket 推送/權威循序器 | 可減少對端等下次 poll、協調同房消息；若服務端按房間排序可能減少 D1 寫競爭 | 需評估部署、連線上限/生命周期、服務成本、斷線恢復、持久性及房間隔離；WebSocket 本身不消除 RTT、排隊、CPU 或需權威判斷，DO 不自動保證既有語義。 |

任何實驗保留 command identity 和 immutable duplicate 檢查、ACK及排序、場景/角色/connection epoch fencing、authoritative CAS 或等效序列化和持久機制、限額、回放視窗、失敗恢復與兩人一致性；先建立可重複回歸再比較，避免以局部反應變快掩蓋權威結果變差。

## 未知

V72 完整程式/依賴與部署、真實客戶端及網路 latency、真實兩台手機、WebGL/GPU 帶寬與畫面、D1 地區與每段 CPU/成本均未知。本附錄沒有執行測試或素材渲染；本附錄提出的效能瓶頸皆假說，必須取得可核對正式來源與安全的獨立測試環境後量測。

## Cloudflare 方案能力與 Sites 適用性

Cloudflare 官方文件說明 Worker 與 Durable Object 可以充當 WebSocket 端點，DO 可協調多個客戶端；休眠 API 可維持連線，但休眠時記憶體狀態重設，需明確恢復狀態，生命週期變動也可能斷線。參見 [WebSocket 與 hibernation](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) 及 [DO lifecycle](https://developers.cloudflare.com/durable-objects/concepts/durable-object-lifecycle/)。[官方限制](https://developers.cloudflare.com/durable-objects/platform/limits/) 另列資源與方案限制，實際適用須按當時帳戶與方案核對。

上述僅為 Cloudflare 平台一般能力；目前 Sites 專案是否允許 DO 部署、綁定與 WebSocket 升級仍未知。需先驗證 Sites 部署/綁定可行性，未確證則不選為本專案可落地方案；不得由一般 Cloudflare 文件推斷 Sites 已支援。

## V72 公開主程式單檔：有界比對

證據分三類：V64 標記來源快照、V72 發布／驗證文件，以及留存的公開主程式單檔。公開首頁回應正常且標示 V72；此處僅作靜態比對，沒有執行腳本或測效能。V64 快照與完整研究證據另行非公開保留；V72 完整來源尚未取得，公開摘要不能替代完整來源。本次刪減不會移除既有 Git 歷史。

- 單檔可見 `recordControls`、`publishControls`、`requestSkill` 的 command/priority 呼叫與預覽架構保持相同，`receiveWorld`/sync/worker enqueue、`SkillTiming` 呼叫與逐幀 frame-cost 紀錄亦有相同程式段。這不能證明 import 的 傳輸、replay、HUD、physics、server 模組 或其 poll 常數相同；不能將本報告 V64 的100ms、250ms或CAS細節視為已證實 V72 行為。
- `requestJump` 刪去先前對 bansho 執行 `finishHeldSkill(true,'bansho')`；`stepSimulation` 同樣刪去移動時取消 bansho 的條件。兩處是此單檔實際差異，不足以確定最終 server/其他模組的技能語義。
- 新增 training 模式及其每幀 `tickTraining`，一般單人路徑仍呼叫 `advanceWorld`；部分模組載入標記由 V63 變更為 V71，不等同取得或比較這些模組內容。
- 關閉 help 的 focus 移入 `help(false)`，只有先前開啟且 intro 未開啟時 `canvas.focus({preventScroll:true})`；V64 關閉按鈕曾直接 focus。場景變換時設定 `#help-title` 為場景名加操作說明；此靜態觀察呼應 V72 修正紀錄，未執行瀏覽器驗證。
- 單檔的 `updateRemote` 仍優先 displayedWorld，否則呼叫 interpolation；fallback 函式的實際內容仍未取得。公開單檔不能證明全部 served imports、server、build 或 D1 狀態與 V64 相同，也不能代表 V72 的完整原始碼或效能測量。

## 跨時鐘量測限制

client A 和 client B 的 `performance.now()` 各有自己的 origin，server 的 `Date.now()`／`performance.now()` 亦屬不同時鐘；即使以 room、command/skill sequence 關聯，也不能直接相減得出跨機延遲。各端先在各自的 clock domain 內量 duration。若要估算 A→B 端到端，需明確建立時鐘同步或 offset 估計、回報誤差及路徑不對稱等限制，或以共同外部設備拍攝量測；不得把不同 origin 的 raw timestamps 直接相減。

V64 診斷的 sendWait/arrivalMs 由同一 client local 時間相減；`ageAtPlaybackMs` 是 replay target time 與 authority event time 的差，並非跨機物理傳輸時間。服務端階段計時採該端 performance clock，`timerMode` 會標記不同計時模式，部分模式下 simulationMs 為 null。時鐘校準使用客戶端送收與 server 收發四個時間戳估計 offset、扣除服務端工作並選較低 RTT 樣本，屬帶有網路對稱性等誤差的估計，不是證明跨機時鐘完全同步。未見本次檢查的 skill-timing duration 把兩個 client raw performance.now 直接相減；未全面審計所有時鐘計算。
