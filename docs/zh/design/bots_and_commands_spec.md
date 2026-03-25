# Bots and Commands — Godot 專案規格書

> **專案名稱：** Bots and Commands（機器人與指令）
> **引擎：** Godot 4.x
> **類型：** 2D 網格制俯瞰視角程式邏輯遊戲
> **文件版本：** 1.0
> **最後更新：** 2026-03-25

---

## 目錄

1. [專案概述](#1-專案概述)
2. [素材資源規範](#2-素材資源規範)
3. [場景結構與節點架構](#3-場景結構與節點架構)
4. [功能模組規格](#4-功能模組規格)
   - 4.1 [主選單 (Main Menu)](#41-主選單-main-menu)
   - 4.2 [關卡通用系統](#42-關卡通用系統)
   - 4.3 [指令塊系統](#43-指令塊系統)
   - 4.4 [執行引擎](#44-執行引擎)
   - 4.5 [碰撞與勝利邏輯](#45-碰撞與勝利邏輯)
5. [評分標準對照表](#5-評分標準對照表)
6. [自動化驗證策略（程式機制保證）](#6-自動化驗證策略程式機制保證)
7. [人工測試清單](#7-人工測試清單)
8. [關卡設計約束](#8-關卡設計約束)
9. [已知邊界情境與處理](#9-已知邊界情境與處理)

---

## 1. 專案概述

本遊戲為一款 2D 俯瞰視角的網格制益智遊戲。玩家透過拖放「指令塊」來編排角色的行動序列，控制角色在網格地圖上移動並收集物品。遊戲包含一個主選單與兩個獨立關卡。

### 核心遊戲流程

```
主選單 → 選擇關卡(1 or 2) → 進入關卡 → 排列指令塊 → 按下 Play →
角色依序執行指令 → 收集物品 → 全部收集 → 顯示 Congratulations! → 返回主選單
```

---

## 2. 素材資源規範

使用官方提供的美術資源包（Google Drive 下載），包含以下素材：

| 素材類型 | 說明 | 用途 |
|---------|------|------|
| 玩家角色 (Player) | 機器人角色 Sprite | 網格上移動的角色 |
| 指令塊 (Command Blocks) | 四方向箭頭圖示（東/南/西/北） | UI 拖放元素 |
| 收集品 (Collectibles) | 可收集物品 Sprite | 關卡目標物 |
| 指令放置位 (Command Slots) | 放置指令的底座圖示 | UI 中指令排列區 |
| 地板瓷磚 (Floor Tiles) | 地板貼圖 | 網格地圖可行走區域 |
| 牆壁 (Walls) | 牆壁貼圖 | 網格地圖障礙物 |
| 指示針 (Indicator) | 箭頭或標記圖示 | 標示當前執行的指令 |

### 素材整合要求

- 所有素材匯入 `res://assets/` 目錄，依類型分子資料夾
- Sprite 的 `Filter` 設為 `Nearest`（像素風格不模糊）
- 網格尺寸統一（建議 64×64 或依素材實際尺寸對齊）

---

## 3. 場景結構與節點架構

### 3.1 專案場景清單

```
res://
├── scenes/
│   ├── main_menu.tscn          # 主選單場景
│   ├── level_1.tscn            # 關卡 1
│   ├── level_2.tscn            # 關卡 2
│   └── components/
│       ├── command_block.tscn  # 指令塊（可實例化）
│       ├── command_slot.tscn   # 指令放置位
│       ├── player.tscn         # 玩家角色
│       ├── collectible.tscn    # 收集品
│       └── indicator.tscn      # 指示針
├── scripts/
│   ├── main_menu.gd
│   ├── level_base.gd           # 關卡通用邏輯（基底類別）
│   ├── command_block.gd
│   ├── command_slot.gd
│   ├── player.gd
│   ├── execution_engine.gd     # 指令執行引擎
│   └── game_manager.gd         # 全域管理器（Autoload）
└── assets/
    ├── sprites/
    ├── ui/
    └── tiles/
```

### 3.2 關卡場景節點樹（範例）

```
Level (Node2D)
├── TileMap                      # 網格地圖（地板+牆壁）
├── Player (CharacterBody2D)     # 玩家角色
├── Collectibles (Node2D)        # 收集品容器
│   ├── Collectible_1
│   ├── Collectible_2
│   └── Collectible_3
├── UI (CanvasLayer)
│   ├── TopBar (HBoxContainer)
│   │   ├── BackButton
│   │   ├── ResetButton
│   │   ├── PlayButton
│   │   └── StopButton
│   ├── CommandPalette (HBoxContainer)   # 指令塊選單（4方向）
│   │   ├── CmdNorth
│   │   ├── CmdEast
│   │   ├── CmdSouth
│   │   └── CmdWest
│   ├── CommandSlots (HBoxContainer)     # 指令放置位
│   │   ├── Slot_1
│   │   ├── Slot_2
│   │   ├── Slot_3
│   │   ├── Slot_4
│   │   └── Slot_5
│   ├── Indicator                        # 指示針
│   └── CongratulationsLabel (Label)     # 勝利文字（預設隱藏）
└── ExecutionEngine (Node)               # 執行引擎
```

---

## 4. 功能模組規格

### 4.1 主選單 (Main Menu)

#### 介面元素

| 元素 | 節點類型 | 規格 |
|------|---------|------|
| 遊戲標題 | `Label` | 文字為 `"Bots and Commands"`，置中顯示 |
| 數值選取框 | `SpinBox` | `min_value = 1`、`max_value = 2`、`step = 1`、`value = 1` |
| Start Game 按鈕 | `Button` | 文字為 `"Start Game"` |
| Exit Game 按鈕 | `Button` | 文字為 `"Exit Game"` |

#### 邏輯規格

```gdscript
# Start Game 按鈕點擊
func _on_start_pressed():
    var level = spin_box.value  # 1 或 2
    get_tree().change_scene_to_file("res://scenes/level_%d.tscn" % level)

# Exit Game 按鈕點擊
func _on_exit_pressed():
    get_tree().quit()
```

#### 程式機制保證

- **SpinBox 範圍限制：** 透過設定 `min_value=1` 和 `max_value=2`，在程式層級就不可能輸入超出範圍的值。無需額外驗證。
- **場景切換：** 使用 `change_scene_to_file()` 確保正確載入對應關卡。

---

### 4.2 關卡通用系統

#### 按鈕功能

| 按鈕 | 行為 |
|------|------|
| Back | 呼叫 `get_tree().change_scene_to_file("res://scenes/main_menu.tscn")` |
| Reset | 重設所有指令塊放置位為空、玩家回到起始位、收集品恢復、停止執行 |
| Play | 啟動執行引擎，開始依序執行指令 |
| Stop | 立即終止執行，所有元素重設回初始狀態 |

#### 重設邏輯（Reset / Stop 共用）

```gdscript
func reset_level():
    # 1. 停止執行引擎
    execution_engine.stop()
    # 2. 玩家回到初始位置
    player.position = player_start_position
    # 3. 恢復所有收集品
    for c in collectibles:
        c.visible = true
        c.set_active(true)
    # 4. 清空所有指令放置位（僅 Reset 時）
    for slot in command_slots:
        slot.clear()
    # 5. 重設指示針
    indicator.hide()
    collected_count = 0
```

---

### 4.3 指令塊系統

#### 4.3.1 指令塊類型

| 方向 | 對應網格移動向量 | 素材 |
|------|----------------|------|
| 北 (North) | `Vector2i(0, -1)` | 向上箭頭 |
| 東 (East)  | `Vector2i(1, 0)`  | 向右箭頭 |
| 南 (South) | `Vector2i(0, 1)`  | 向下箭頭 |
| 西 (West)  | `Vector2i(-1, 0)` | 向左箭頭 |

#### 4.3.2 拖放流程狀態機

```
[指令選單區域] --左鍵按下--> [生成新指令塊，進入拖曳狀態]
       |
  [拖曳中：指令塊跟隨滑鼠]
       |
  --左鍵放開-->  判斷放開位置
       |                    |
  [在空放置位上方]     [不在任何放置位上方]
       |                    |
  [吸附至該放置位]      [刪除指令塊]
```

#### 4.3.3 吸附（Snap）機制

```gdscript
func _on_block_released(block: CommandBlock):
    var target_slot: CommandSlot = find_nearest_empty_slot(block.global_position)
    if target_slot and is_overlapping(block, target_slot):
        # 吸附至放置位
        block.global_position = target_slot.global_position
        target_slot.attached_block = block
        block.current_slot = target_slot
    else:
        # 不在放置位上 → 刪除
        block.queue_free()
```

#### 4.3.4 從放置位拖出

```gdscript
func _on_slot_block_drag_start(block: CommandBlock):
    # 解除放置位綁定
    block.current_slot.attached_block = null
    block.current_slot = null
    # 進入拖曳狀態
    block.start_drag()
```

#### 程式機制保證

- 指令塊生成只能透過點擊指令選單區域，限定了來源
- 放置位使用 `Area2D` 碰撞偵測，只有重疊時才能吸附
- 每個放置位設有 `attached_block` 屬性，非空時拒絕新塊吸附（保證一個位置一個塊）

---

### 4.4 執行引擎

#### 核心執行邏輯

```gdscript
var current_index: int = 0
var is_running: bool = false
var command_list: Array[CommandBlock] = []

func start_execution():
    command_list = get_ordered_commands()  # 由左至右收集非空放置位的指令
    if command_list.is_empty():
        return
    is_running = true
    current_index = 0
    execute_next()

func execute_next():
    if not is_running:
        return

    # 更新指示針位置
    indicator.show()
    indicator.global_position = command_list[current_index].global_position

    var direction: Vector2i = command_list[current_index].direction
    var target_cell = player.grid_position + direction

    # 碰撞檢查
    if is_wall(target_cell):
        # 牆壁 → 跳過此指令，不移動
        advance_to_next()
    elif is_out_of_bounds(target_cell):
        # 超出邊界 → 立即終止，全部重設
        terminate_and_reset()
    else:
        # 正常移動
        player.move_to(target_cell)
        check_collectible(target_cell)
        advance_to_next()

func advance_to_next():
    # 檢查是否已收集全部
    if all_collected():
        show_congratulations()
        return
    # 0.5 秒延遲後執行下一指令
    await get_tree().create_timer(0.5).timeout
    current_index = (current_index + 1) % command_list.size()  # 循環
    execute_next()

func terminate_and_reset():
    is_running = false
    reset_level()
```

#### 程式機制保證

- **循環邏輯：** 使用 `%` 取餘數運算，數學上保證執行完最後一個指令後回到索引 0
- **0.5 秒延遲：** 使用 `create_timer(0.5)` 搭配 `await`，由引擎計時器保證精確度
- **指示針同步：** 每次 `execute_next()` 開頭即更新位置，邏輯上不可能漏更新
- **牆壁跳過：** `is_wall()` 查詢 TileMap 資料，碰牆時直接跳至 `advance_to_next()`，角色不移動
- **邊界終止：** `is_out_of_bounds()` 檢查目標格是否在地圖範圍外，一旦為真立即呼叫 `terminate_and_reset()`

---

### 4.5 碰撞與勝利邏輯

#### 收集品偵測

```gdscript
func check_collectible(cell: Vector2i):
    for c in collectibles:
        if c.is_active and c.grid_position == cell:
            c.collect()  # 隱藏並標記為已收集
            collected_count += 1

func all_collected() -> bool:
    return collected_count >= total_collectibles
```

#### 勝利流程

```gdscript
func show_congratulations():
    is_running = false
    indicator.hide()
    congratulations_label.text = "Congratulations!"
    congratulations_label.visible = true
    await get_tree().create_timer(1.0).timeout  # 至少顯示 1 秒
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
```

#### 程式機制保證

- **收集判定：** 基於格座標比對（整數比較），不依賴物理碰撞，無浮點誤差問題
- **勝利判定：** `collected_count >= total_collectibles` 以計數器判斷，不可能遺漏
- **顯示時間：** `create_timer(1.0)` 搭配 `await` 確保至少 1 秒後才切場景
- **自動返回：** 勝利流程最後強制呼叫 `change_scene_to_file()`，邏輯上一定會回主選單

---

## 5. 評分標準對照表

下表將每條評分標準對應至具體實作方式，並標注驗證方式（程式保證 / 人工測試）。

| 編號 | 評分標準 | 實作方式 | 驗證方式 |
|------|---------|---------|---------|
| 1 | 遊戲為 2D 形式 | 使用 Godot 2D 節點（Node2D、Sprite2D 等） | **程式保證**：場景架構全部基於 2D 節點 |
| 2 | 包含主選單與兩個關卡 | 三個獨立場景檔：`main_menu.tscn`、`level_1.tscn`、`level_2.tscn` | **程式保證**：場景檔案存在即符合 |
| 3 | 主選單標題、SpinBox、Start/Exit 按鈕 | 見 [4.1 節](#41-主選單-main-menu) UI 配置 | **人工測試**：目視確認 UI 文字與排版 |
| 4 | SpinBox 輸入 1~2 並進入對應關卡 | SpinBox `min=1, max=2`；按鈕連接 `change_scene` | **程式保證**：SpinBox 範圍限制 + **人工測試**：實際操作確認 |
| 5 | Exit Game 關閉遊戲 | `get_tree().quit()` | **人工測試**：點擊後確認視窗關閉 |
| 6 | 四種指令塊（東南西北） | 四個預設方向的 CommandBlock 場景/資源 | **程式保證**：enum 定義四方向 + **人工測試**：確認箭頭圖示正確 |
| 7 | 每關有玩家、牆壁、地板、≥3 收集品 | 關卡場景包含對應節點 | **人工測試**：開啟場景確認元素數量 |
| 8 | UI 佈局（Back/Reset/Play/Stop、選單、放置位、指示針） | 見 [3.2 節](#32-關卡場景節點樹範例) 節點樹 | **人工測試**：目視確認所有 UI 元素存在 |
| 9 | Back 按鈕回主選單 | `change_scene_to_file("res://scenes/main_menu.tscn")` | **程式保證**：信號連接固定場景路徑 |
| 10 | 點擊選單生成指令塊 + 拖曳 | 見 [4.3 節](#43-指令塊系統) 拖放流程 | **人工測試**：操作生成與拖曳手感 |
| 11 | 吸附至空位 / 非空位則刪除 | `find_nearest_empty_slot()` + `queue_free()` | **程式保證**：碰撞偵測邏輯 + **人工測試**：多種放置情境 |
| 12 | 可從放置位拖離指令塊 | 見 [4.3.4 節](#434-從放置位拖出) | **人工測試**：操作拖離再重新放置 |
| 13 | Play 執行 + 左至右 + 指示針 + 循環 | 見 [4.4 節](#44-執行引擎) 執行邏輯 | **程式保證**：`%` 運算循環 + **人工測試**：觀察指示針動態 |
| 14 | 指令塊移動角色一格 | `player.grid_position + direction` | **程式保證**：向量加法 |
| 15 | 指令間 0.5 秒延遲 | `create_timer(0.5)` | **程式保證**：計時器控制 |
| 16 | 碰牆跳過指令 | `is_wall()` → `advance_to_next()` | **程式保證**：條件分支 + **人工測試**：面對牆壁觀察行為 |
| 17 | 出界或 Stop → 終止並重設 | `is_out_of_bounds()` → `terminate_and_reset()` | **程式保證**：邊界檢查 + **人工測試**：故意設定出界指令 |
| 18 | 碰觸收集品即移除 | `check_collectible()` → `c.collect()` | **程式保證**：格座標比對 |
| 19 | 至少需 10 次移動收集全部 | 關卡地圖設計控制 | **人工測試**：計算最短路徑驗證 ≥ 10 步 |
| 20 | 每關至少 5 個放置位 | 場景中放置 ≥ 5 個 CommandSlot 節點 | **程式保證**：場景結構 + **人工測試**：目視計數 |
| 21 | 全收集 → Congratulations! ≥ 1 秒 → 回主選單 | `create_timer(1.0)` → `change_scene` | **程式保證**：計時器 + 場景切換 + **人工測試**：觀察流程 |

---

## 6. 自動化驗證策略（程式機制保證）

以下機制透過程式架構本身即可保證符合規格，不需要額外人工介入：

### 6.1 結構性保證

| 保證項目 | 機制 |
|---------|------|
| 2D 遊戲 | 全場景使用 Node2D 體系，不含 Node3D |
| 場景數量 | 專案包含 3 個場景檔，由檔案系統保證 |
| SpinBox 範圍 | `min_value` / `max_value` 屬性限制 |
| 四方向指令 | `enum Direction { NORTH, EAST, SOUTH, WEST }` 僅定義四值 |
| 放置位數量 | 場景編輯時配置 ≥ 5 個 Slot 節點 |

### 6.2 邏輯性保證

| 保證項目 | 機制 |
|---------|------|
| 循環執行 | `current_index = (current_index + 1) % command_list.size()` |
| 0.5 秒延遲 | `await get_tree().create_timer(0.5).timeout` |
| 牆壁跳過 | `if is_wall(target): advance_to_next()` 不呼叫 `move_to()` |
| 邊界終止 | `if is_out_of_bounds(target): terminate_and_reset()` |
| 收集判定 | 整數格座標比對，消除浮點誤差 |
| 勝利顯示 ≥ 1 秒 | `await create_timer(1.0).timeout` 阻塞後才切場景 |
| 勝利後返回主選單 | `show_congratulations()` 尾端強制 `change_scene` |
| 吸附機制 | `Area2D.overlaps_area()` 偵測 + 設定 `global_position` |
| 指令塊刪除 | 非放置位釋放 → `queue_free()` 強制銷毀節點 |
| Stop 重設 | `terminate_and_reset()` 統一呼叫 `reset_level()` |

### 6.3 建議的單元測試

可使用 GDScript 或 GdUnit4 框架撰寫自動測試：

```gdscript
# test_execution_engine.gd

func test_cycle_wraps_around():
    engine.command_list = [cmd_north, cmd_east, cmd_south]
    engine.current_index = 2
    engine.advance_index()
    assert_eq(engine.current_index, 0)  # 應回到 0

func test_wall_blocks_movement():
    player.grid_position = Vector2i(2, 2)
    # (2, 1) 是牆壁
    var moved = engine.try_move(Vector2i(0, -1))
    assert_false(moved)
    assert_eq(player.grid_position, Vector2i(2, 2))  # 未移動

func test_out_of_bounds_terminates():
    player.grid_position = Vector2i(0, 0)
    engine.try_move(Vector2i(-1, 0))  # 向西出界
    assert_false(engine.is_running)

func test_collect_item():
    var c = collectible_at(Vector2i(3, 3))
    engine.check_collectible(Vector2i(3, 3))
    assert_false(c.is_active)
    assert_eq(engine.collected_count, 1)

func test_all_collected_triggers_win():
    engine.collected_count = engine.total_collectibles
    assert_true(engine.all_collected())
```

---

## 7. 人工測試清單

以下項目必須由人工操作與觀察來驗證，無法僅靠程式碼保證：

### 7.1 視覺與 UI 測試

| 測試編號 | 測試項目 | 步驟 | 預期結果 | 對應評分標準 |
|---------|---------|------|---------|-------------|
| M-01 | 主選單標題顯示 | 啟動遊戲 | 看到 "Bots and Commands" 標題，文字清晰可讀 | #3 |
| M-02 | 主選單 UI 佈局 | 啟動遊戲 | SpinBox、Start Game、Exit Game 按鈕皆可見且排版合理 | #3 |
| M-03 | 素材正確載入 | 進入任一關卡 | 玩家角色、牆壁、地板、收集品使用官方提供素材，非佔位圖 | #7 |
| M-04 | 指令塊箭頭方向 | 觀察四種指令塊 | 東/南/西/北箭頭方向正確、圖示清晰可辨 | #6 |
| M-05 | 關卡 UI 完整性 | 進入任一關卡 | Back、Reset、Play、Stop 按鈕、指令選單、放置位（≥5）、指示針皆可見 | #8, #20 |
| M-06 | 指示針動態 | 執行指令序列 | 指示針隨執行進度移動至當前指令塊下方/上方 | #13 |
| M-07 | Congratulations 顯示 | 收集完所有物品 | 文字 "Congratulations!" 明顯可見，至少 1 秒後畫面切換 | #21 |

### 7.2 互動與操作測試

| 測試編號 | 測試項目 | 步驟 | 預期結果 | 對應評分標準 |
|---------|---------|------|---------|-------------|
| I-01 | SpinBox 選關 | 設為 1 → Start；設為 2 → Start | 分別進入關卡 1 和關卡 2 | #4 |
| I-02 | Exit Game | 點擊 Exit Game | 遊戲視窗關閉 | #5 |
| I-03 | 生成指令塊 | 在指令選單區域點擊左鍵 | 出現新指令塊並跟隨滑鼠 | #10 |
| I-04 | 拖曳至空位吸附 | 拖曳指令塊至空的放置位上方放開 | 指令塊對齊吸附至放置位中心 | #11 |
| I-05 | 放置位外釋放 | 拖曳指令塊至放置位外放開 | 指令塊消失（被刪除） | #11 |
| I-06 | 已佔用放置位 | 拖曳新指令塊至已有指令的放置位 | 不吸附（維持原塊），新塊被刪除或退回 | #11 |
| I-07 | 拖離放置位 | 對已放置的指令塊按住左鍵拖動 | 指令塊離開放置位，可重新拖放 | #12 |
| I-08 | Back 按鈕 | 在關卡中點擊 Back | 回到主選單 | #9 |
| I-09 | Reset 按鈕 | 放置指令後點擊 Reset | 所有放置位清空、玩家回起點、收集品恢復 | #8 |
| I-10 | Stop 按鈕 | 執行中點擊 Stop | 立即停止，所有元素回到初始狀態 | #17 |

### 7.3 遊戲邏輯測試

| 測試編號 | 測試項目 | 步驟 | 預期結果 | 對應評分標準 |
|---------|---------|------|---------|-------------|
| L-01 | 方向正確性 | 放置北指令 → Play | 角色向上移動一格 | #14 |
| L-02 | 方向正確性 | 分別測試東/南/西 | 角色分別向右/下/左移動一格 | #14 |
| L-03 | 移動延遲 | 觀察連續兩步之間 | 感覺約 0.5 秒間隔（可用碼錶輔助） | #15 |
| L-04 | 碰牆跳過 | 設定指令朝牆壁 → Play | 角色不移動，繼續執行下一指令 | #16 |
| L-05 | 出界終止 | 設定指令使角色移出地圖 | 執行立即終止，全部重設 | #17 |
| L-06 | 收集品移除 | 角色移動至收集品位置 | 收集品消失 | #18 |
| L-07 | 循環執行 | 放置 2 個指令 → Play → 等待 | 執行完第 2 個後回到第 1 個繼續 | #13 |
| L-08 | 勝利流程 | 收集完所有 3 個物品 | 顯示 Congratulations! → 自動回主選單 | #21 |
| L-09 | 最少 10 步 | 嘗試最短路徑收集全部 | 計數移動步數 ≥ 10 | #19 |

### 7.4 關卡設計驗證

| 測試編號 | 測試項目 | 方法 | 預期結果 | 對應評分標準 |
|---------|---------|------|---------|-------------|
| D-01 | 關卡 1 收集品數量 | 數場景中 Collectible 節點 | ≥ 3 | #7 |
| D-02 | 關卡 2 收集品數量 | 同上 | ≥ 3 | #7 |
| D-03 | 關卡 1 最短路徑 | 在紙上/工具上規劃最優路徑 | ≥ 10 步 | #19 |
| D-04 | 關卡 2 最短路徑 | 同上 | ≥ 10 步 | #19 |
| D-05 | 關卡可通關 | 實際遊玩測試 | 存在至少一種指令組合可收集全部物品 | 綜合 |

---

## 8. 關卡設計約束

為確保評分標準 #19（至少 10 次移動）得到滿足，關卡設計須遵循以下原則：

### 設計準則

1. **收集品分散放置：** 三個收集品之間的曼哈頓距離總和應 ≥ 10
2. **利用牆壁增加路徑長度：** 在直線路徑上設置牆壁，迫使玩家繞路
3. **起始位置遠離收集品：** 玩家起始格與最近收集品的距離 ≥ 3 格

### 關卡 1 建議佈局（示意）

```
  0 1 2 3 4 5 6
0 W W W W W W W
1 W . . . W . W
2 W . P . W C W
3 W . . . . . W
4 W W W . W W W
5 W C . . . C W
6 W W W W W W W

P = 玩家起始位置
C = 收集品
W = 牆壁
. = 地板

最短路徑分析：
P(2,2) → C(5,2): 需繞過牆壁，約 6 步
C(5,2) → C(1,5): 約 5 步
C(1,5) → C(5,5): 4 步
總計 ≥ 15 步 ✓（滿足 ≥ 10）
```

### 關卡 2 建議佈局

設計不同形狀的迷宮，確保路徑複雜度更高，提供不同的遊戲體驗。

---

## 9. 已知邊界情境與處理

| 情境 | 預期處理 | 實作方式 |
|------|---------|---------|
| 無指令即按 Play | 不執行任何動作 | `if command_list.is_empty(): return` |
| 所有指令都朝牆壁 | 永遠跳過但持續循環 | 正常循環，角色不移動（不會卡死） |
| 放置位已滿時拖入新指令 | 新指令被刪除 | `find_nearest_empty_slot()` 返回 null → `queue_free()` |
| 執行中按 Reset | 同 Stop → 終止並重設 | Reset 內含 `execution_engine.stop()` |
| 執行中拖動指令塊 | 建議：執行中鎖定 UI 操作 | `if is_running: return` 於拖放事件開頭 |
| 快速連按 Play | 防止重複啟動 | `if is_running: return` 於 `start_execution()` 開頭 |
| 勝利動畫期間按按鈕 | 忽略操作 | 勝利期間設 `is_transitioning = true`，所有按鈕檢查此旗標 |
| 收集品與玩家重疊起始 | 開局即收集 | 建議設計避免此情況；或在 `_ready()` 檢查初始位置 |

---

> **文件結束。** 本規格書涵蓋所有 21 條評分標準的實作方式與驗證策略。程式機制保證的部分透過正確的架構設計與邏輯判斷即可達成；人工測試的部分需由開發者或 QA 人員按照測試清單逐項執行確認。
