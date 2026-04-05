# Godot 4 2D RTS 选择与移动系统（GDScript）

这个示例实现了你要求的三个核心功能：

1. **左键框选单位**（小范围点击会自动变成单点选择）。
2. **右键下达移动命令**（已选中单位会分散到目标点周围，避免完全重叠）。
3. **鼠标移到屏幕边缘推动视角**（也支持 WASD 辅助移动镜头）。

> 目前使用 `Polygon2D + Line2D + ColorRect` 作为占位视觉资源，不依赖外部贴图。

---

## 一、场景与组件结构

```text
Main (Node2D)
├── Ground (ColorRect)                         # 地面占位
├── Camera2D (Camera2D + CameraController.gd) # 边缘滚屏摄像机
├── Units (Node2D)
│   ├── UnitA (Unit.tscn)
│   ├── UnitB (Unit.tscn)
│   ├── ...
└── UI (CanvasLayer)
    └── SelectionBox (Control + SelectionBox.gd)
```

`Unit.tscn` 结构：

```text
Unit (CharacterBody2D + Unit.gd)
├── Body (Polygon2D)              # 单位占位图形
├── SelectionRing (Line2D)        # 被选中时显示
└── CollisionShape2D (CircleShape2D)
```

---

## 二、信号设计与连接方式

### 1) Unit -> Main

- `Unit.gd` 定义信号：
  - `selected_changed(unit: Unit, is_selected: bool)`

在 `Main.gd` 的 `_ready()` 中自动遍历 `units` 组并连接：

- `unit.selected_changed.connect(_on_unit_selected_changed)`

用途：后续可用于 UI（例如显示选中数量、头像栏、状态栏）。

### 2) Main 对外广播

- `Main.gd` 定义信号：
  - `move_command_issued(units: Array[Unit], destination: Vector2)`

当右键下达指令后发出，便于后续挂接：

- 音效管理器（播放指令音效）
- 小地图系统（显示移动箭头）
- 网络同步层（广播指令）

> 当前 demo 内没有额外挂接者，但信号已预留。

---

## 三、输入与逻辑流程

### 左键选择

- 按下左键：`SelectionBox.begin_selection(start)`
- 拖拽中：`SelectionBox.update_selection(current)`
- 松开左键：
  - 若拖拽距离小于阈值 -> 单点选择
  - 否则 -> 框选（屏幕矩形覆盖到的单位全部选中）

### 右键移动

- 若存在已选单位：
  - 使用目标点 + 环形偏移给每个单位分配不同终点
  - 调用 `unit.issue_move_command(target)`

### 边缘滚屏

`CameraController.gd` 每帧检测鼠标是否贴近视口边缘：

- 左/右边缘 -> X 方向移动
- 上/下边缘 -> Y 方向移动
- 位置最后会 clamp 到 `world_rect` 范围内

---

## 四、运行步骤（Godot 4.2+）

1. 用 Godot 打开 `godot_rts_demo/project.godot`。
2. 直接运行项目（主场景已配置为 `res://scenes/Main.tscn`）。
3. 操作方式：
   - **左键拖拽**：框选
   - **左键点按**：单选
   - **右键**：移动
   - **鼠标移至边缘 / WASD**：移动视角

---

## 五、后续可扩展点

- 加入导航网格（`NavigationRegion2D` + `NavigationAgent2D`）实现避障。
- 编队算法从“环形”升级为“矩形阵列/扇形阵列”。
- 增加 Shift 多选、Ctrl 编队分组。
- 在 `Unit` 中加入状态机（Idle/Move/Attack）。
