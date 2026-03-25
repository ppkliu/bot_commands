extends Node

## 全域管理器 (Autoload)
## 管理遊戲狀態與全域變數

var is_running: bool = false
var is_transitioning: bool = false

func reset_state():
	is_running = false
	is_transitioning = false
