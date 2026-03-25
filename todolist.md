# Bots and Commands — 開發 TodoList

> 根據 `docs/zh/design/bots_and_commands_spec.md` 規格書產生
> 狀態：`[ ]` 待辦 | `[~]` 進行中 | `[x]` 完成

---

## 1. 專案初始化

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 1.1 | 建立 Godot 4.x 專案結構與目錄 | `project.godot`, 目錄 `scripts/`, `scenes/`, `scenes/components/`, `assets/` | 用 Godot 編輯器開啟專案 | 專案可正常開啟，無錯誤訊息 | `[x]` |
| 1.2 | 素材匯入並設定 Filter 為 Nearest | `assets/sprites/` 下所有 PNG（已在 project.godot 設定 default_texture_filter=0） | 在 Godot 中預覽素材 | 素材為像素風格、不模糊 | `[x]` |
| 1.3 | 設定 Autoload（GameManager） | `project.godot` 中 `[autoload]` 區段 | 執行遊戲，確認全域變數可存取 | `GameManager` 節點出現在場景樹頂層 | `[x]` |

---

## 2. 全域管理器

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 2.1 | 撰寫 GameManager 腳本 | `scripts/game_manager.gd` | 在任意場景中 `print(GameManager)` | 輸出非 null，全域可存取 | `[x]` |

---

## 3. 主選單

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 3.1 | 建立主選單場景與 UI 節點 | `scenes/main_menu.tscn` | 在 Godot 中開啟場景 | 看到標題 "Bots and Commands"、SpinBox、Start Game、Exit Game 按鈕 (M-01, M-02) | `[x]` |
| 3.2 | 撰寫主選單邏輯腳本 | `scripts/main_menu.gd` | 操作 SpinBox + 點擊按鈕 | SpinBox 範圍 1~2；Start 進入對應關卡 (I-01)；Exit 關閉遊戲 (I-02) | `[x]` |

---

## 4. 玩家角色

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 4.1 | 建立玩家場景（CharacterBody2D + Sprite2D） | `scenes/components/player.tscn` | 在 Godot 中開啟場景 | 看到機器人角色 Sprite | `[x]` |
| 4.2 | 撰寫玩家網格移動腳本 | `scripts/player.gd` | 呼叫 `move_to(Vector2i)` | 角色平滑移動一格（64px），`grid_position` 更新正確 (L-01, L-02) | `[x]` |

---

## 5. 指令塊系統

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 5.1 | 建立指令塊場景 | `scenes/components/command_block.tscn`（動態生成，無獨立 .tscn） | 在關卡中點擊選單 | 看到箭頭圖示 | `[x]` |
| 5.2 | 撰寫指令塊腳本（方向 enum + 拖放） | `scripts/command_block.gd` | 在關卡中點擊指令選單區域 | 生成新指令塊並跟隨滑鼠 (I-03)；四方向箭頭正確 (M-04) | `[x]` |
| 5.3 | 建立指令放置位場景 | `scenes/components/command_slot.tscn` | 在 Godot 中開啟場景 | 看到放置位底座圖示 | `[x]` |
| 5.4 | 撰寫指令放置位腳本（吸附 + 佔用） | `scripts/command_slot.gd` | 拖曳指令塊至放置位 | 空位吸附 (I-04)；放置位外釋放→刪除 (I-05)；已佔用→拒絕 (I-06)；可拖離 (I-07) | `[x]` |

---

## 6. 指示針

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 6.1 | 建立指示針場景 | `scenes/components/indicator.tscn` | 在 Godot 中開啟場景 | 看到箭頭/標記圖示 | `[x]` |

---

## 7. 收集品

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 7.1 | 建立收集品場景 | `scenes/components/collectible.tscn` | 在 Godot 中開啟場景 | 看到收集品 Sprite | `[x]` |

---

## 8. 執行引擎

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 8.1 | 撰寫執行引擎腳本 | `scripts/execution_engine.gd` | 放置指令後按 Play | 角色依序執行指令，每步 0.5 秒延遲 (L-03)；指示針隨執行移動 (M-06) | `[x]` |
| 8.2 | 實作循環執行 | `scripts/execution_engine.gd` | 放置 2 個指令→Play→等待 | 執行完最後一個後回到第一個繼續循環 (L-07) | `[x]` |
| 8.3 | 實作碰牆跳過 | `scripts/execution_engine.gd` | 設定指令朝牆壁→Play | 角色不移動，繼續下一指令 (L-04) | `[x]` |
| 8.4 | 實作出界終止重設 | `scripts/execution_engine.gd` | 設定指令使角色移出地圖→Play | 執行終止，全部重設 (L-05) | `[x]` |

---

## 9. 關卡通用邏輯

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 9.1 | 撰寫關卡基底腳本 | `scripts/level_base.gd` | — | 提供 reset_level()、按鈕信號連接、收集品管理等通用功能 | `[x]` |
| 9.2 | 收集品偵測與移除 | `scripts/level_base.gd` | 角色移動至收集品位置 | 收集品消失 (L-06) | `[x]` |
| 9.3 | 勝利判定與 Congratulations 流程 | `scripts/level_base.gd` | 收集完所有物品 | 顯示 "Congratulations!" ≥1 秒後返回主選單 (L-08, M-07) | `[x]` |
| 9.4 | Back 按鈕回主選單 | `scripts/level_base.gd` | 點擊 Back | 回到主選單 (I-08) | `[x]` |
| 9.5 | Reset 按鈕功能 | `scripts/level_base.gd` | 放置指令後點擊 Reset | 放置位清空、玩家回起點、收集品恢復 (I-09) | `[x]` |
| 9.6 | Stop 按鈕功能 | `scripts/level_base.gd` | 執行中點擊 Stop | 立即停止，所有元素回初始狀態 (I-10) | `[x]` |

---

## 10. 關卡場景

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 10.1 | 建立關卡 1 場景（節點樹 + UI） | `scenes/level_1.tscn` | 在 Godot 中開啟場景 | 含玩家、≥3 收集品 (D-01)；UI 元素齊全 (M-05)；≥5 放置位 | `[x]` |
| 10.2 | **[自動化]** 關卡自動生成（取代手動繪製） | `scripts/level_generator.gd` + `level_base.gd` `auto_generate=true` | 執行遊戲進入關卡 | 自動生成迷宮地圖；最短路徑 ≥10 步 (D-03)；console 輸出 min_steps；可通關 (D-05) | `[x]` |
| 10.3 | 建立關卡 2 場景（節點樹 + UI） | `scenes/level_2.tscn` | 在 Godot 中開啟場景 | 同 10.1 標準 (D-02)；≥5 放置位（已配置 6 個） | `[x]` |
| 10.4 | **[自動化]** 關卡 2 自動生成 | 同 10.2（每次進入關卡隨機生成不同地圖） | 執行遊戲進入關卡 2 | 同 10.2 標準 (D-04) | `[x]` |

---

## 11. 邊界情境處理

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 11.1 | 無指令按 Play 不執行 | `scripts/execution_engine.gd` — `command_list.is_empty()` 檢查 | 不放指令直接按 Play | 不執行任何動作 | `[x]` |
| 11.2 | 防止重複按 Play | `scripts/execution_engine.gd` — `if is_running: return` | 執行中快速連按 Play | 不會重複啟動 | `[x]` |
| 11.3 | 執行中鎖定 UI（禁止拖放指令） | `scripts/level_base.gd` — `_spawn_command_block()` 檢查 `GameManager.is_running` | 執行中嘗試拖動指令塊 | 無法產生新指令塊 | `[x]` |
| 11.4 | 勝利動畫期間忽略按鈕 | `scripts/level_base.gd` — 各按鈕檢查 `GameManager.is_transitioning` | Congratulations 顯示中按按鈕 | 所有按鈕無反應 | `[x]` |

---

## 12. 整合測試

| # | 任務 | 對應檔案 | 人工測試手法 | 測試標準 | 狀態 |
|---|------|---------|------------|---------|------|
| 12.1 | 完整流程測試：主選單→關卡1→通關→返回 | 全部 | 從啟動到通關完整操作 | 流程順暢無卡頓、無錯誤 | `[ ]` |
| 12.2 | 完整流程測試：主選單→關卡2→通關→返回 | 全部 | 同上 | 同上 | `[ ]` |
| 12.3 | 對照規格書 21 條評分標準逐項驗證 | 全部 | 見規格書第 5 節對照表 | 全部 21 條通過 | `[ ]` |

---

## 自動關卡生成器說明

TileMap 繪製已由 `scripts/level_generator.gd` 自動化完成，**無需手動操作**。

### 運作方式

1. `level_base.gd` 中 `@export var auto_generate: bool = true`（預設開啟）
2. 進入關卡時，`LevelGenerator` 自動：
   - 用 Randomized DFS 演算法生成迷宮
   - 程式化建立 TileSet（地板 + 牆壁 + `is_wall` Custom Data）
   - 放置玩家和 3 個收集品
   - 用 BFS + TSP 暴力搜尋驗證最短路徑 ≥ 10 步
   - 如果不滿足條件，自動重試（最多 100 次）
   - 若全部失敗，使用保底佈局
3. Console 會輸出 `[LevelGenerator] Generated level: 9x7, min_steps=XX`

### 自訂參數

在 Godot Inspector 中可調整 level 節點的 export 變數：
- `gen_width` — 地圖寬度（預設 9）
- `gen_height` — 地圖高度（預設 7）
- `gen_collectibles` — 收集品數量（預設 3）
- `auto_generate` — 設為 `false` 可改回手動繪製模式

### 若要改為手動繪製

1. 在 Inspector 中將 `auto_generate` 設為 `false`
2. 手動建立 TileSet（tile_size=32x32，Custom Data Layer "is_wall" bool）
3. 繪製地圖並確保最短路徑 ≥ 10 步

---

## 人工測試代碼對照（規格書第 7 節）

| 代碼 | 對應 TodoList 項目 |
|------|------------------|
| M-01~M-02 | 3.1 |
| M-03 | 1.2, 10.1 |
| M-04 | 5.2 |
| M-05 | 10.1, 10.3 |
| M-06 | 8.1 |
| M-07 | 9.3 |
| I-01 | 3.2 |
| I-02 | 3.2 |
| I-03 | 5.2 |
| I-04~I-07 | 5.4 |
| I-08 | 9.4 |
| I-09 | 9.5 |
| I-10 | 9.6 |
| L-01~L-02 | 4.2 |
| L-03 | 8.1 |
| L-04 | 8.3 |
| L-05 | 8.4 |
| L-06 | 9.2 |
| L-07 | 8.2 |
| L-08 | 9.3 |
| L-09 | 10.2, 10.4 |
| D-01~D-02 | 10.1, 10.3 |
| D-03~D-04 | 10.2, 10.4 |
| D-05 | 10.2, 10.4 |

---

## 已完成檔案清單

| 檔案 | 說明 |
|------|------|
| `project.godot` | 專案設定（Autoload、視窗大小、渲染設定） |
| `scripts/game_manager.gd` | 全域狀態管理 |
| `scripts/main_menu.gd` | 主選單：SpinBox 選關 + Start/Exit |
| `scripts/player.gd` | 玩家角色：網格移動、重設 |
| `scripts/command_block.gd` | 指令塊：4方向 enum、spritesheet region、拖放 |
| `scripts/command_slot.gd` | 放置位：吸附、佔用、清空 |
| `scripts/execution_engine.gd` | 執行引擎：循環、延遲、碰牆、出界 |
| `scripts/level_base.gd` | 關卡通用邏輯：按鈕、收集品、勝利流程 |
| `scenes/main_menu.tscn` | 主選單場景 |
| `scripts/level_generator.gd` | 自動關卡生成器：迷宮生成 + BFS/TSP 路徑驗證 |
| `scenes/level_1.tscn` | 關卡 1 場景（auto_generate=true 自動生成地圖） |
| `scenes/level_2.tscn` | 關卡 2 場景（auto_generate=true 自動生成地圖） |
| `scenes/components/player.tscn` | 玩家元件場景 |
| `scenes/components/collectible.tscn` | 收集品元件場景 |
| `scenes/components/indicator.tscn` | 指示針元件場景 |
| `scenes/components/command_slot.tscn` | 放置位元件場景 |
