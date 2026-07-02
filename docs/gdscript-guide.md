# 本项目 GDScript 入门说明

这份文档只讲本项目里常见的 GDScript 用法。它不是完整语法教程，而是帮你看懂 `scripts/main.gd`。

## GDScript 是什么

GDScript 是 Godot 自带的脚本语言，写法有点像 Python。它用缩进表示代码层级。

例如：

```gdscript
func hello() -> void:
    print("Hello")
```

`print("Hello")` 前面的缩进表示它属于 `hello()` 这个函数。

## `const`：不会变的配置

`const` 用来定义常量，也就是运行时不应该改变的东西。

项目里有：

```gdscript
const TILE_SIZE := 32
const DASH_RANGE := 2
```

意思是：

- 每个格子 32 像素。
- 冲刺最多 2 格。

还有大型配置：

```gdscript
const ENEMY_TYPES := {
    ...
}
```

这保存所有敌人类型。

## `var`：会变化的变量

`var` 用来定义变量。变量会随着游戏变化。

例如：

```gdscript
var player_hp := 8
var player_attack := 2
var enemies: Array[Dictionary] = []
```

意思是：

- 玩家当前生命是 8。
- 玩家攻击力是 2。
- `enemies` 是当前层敌人列表。

## `Array`：列表

`Array` 可以理解成一排东西。

例如：

```gdscript
var enemies: Array[Dictionary] = []
```

当前层所有敌人都放在这个列表里。

遍历列表常见写法：

```gdscript
for enemy in enemies:
    print(enemy)
```

意思是：把 `enemies` 里的敌人一个个拿出来处理。

## `Dictionary`：字典

`Dictionary` 可以理解成“带名字的资料表”。

例如一个敌人可能长这样：

```gdscript
{
    "name": "黏液",
    "hp": 3,
    "attack": 1,
}
```

读取它：

```gdscript
enemy["hp"]
```

改它：

```gdscript
enemy["hp"] = enemy["hp"] - 1
```

注意：字段名字要写对。如果字典里没有这个字段，运行时可能报错。

## `Vector2i`：格子坐标

本项目是格子游戏。逻辑坐标使用 `Vector2i`。

例如：

```gdscript
Vector2i(3, 5)
```

表示第 3 列、第 5 行。

玩家位置：

```gdscript
var player_cell := Vector2i.ZERO
```

敌人位置通常也叫 `cell`。

如果要把格子坐标变成屏幕像素位置，会用：

```gdscript
_cell_to_world(cell)
```

新手要记住：移动、攻击、拾取都看格子坐标，不要直接拿像素位置判断。

## 函数 `func`

函数是一段可以重复调用的代码。

例如：

```gdscript
func _attempt_dash() -> void:
    ...
```

这是处理玩家冲刺的函数。

常见函数解释：

- `_ready()`：游戏节点准备好时运行。
- `_input(event)`：玩家按键时运行。
- `_process(delta)`：每一帧运行。
- `_attempt_dash()`：尝试冲刺。
- `_collect_item_at(cell)`：在某个格子拾取道具。
- `_refresh_hud()`：刷新右侧 HUD。

## `if`：条件判断

例子：

```gdscript
if player_hp <= 0:
    _game_over()
```

意思是：如果玩家生命小于等于 0，就进入失败流程。

也可以有 `else`：

```gdscript
if exit_open:
    print("出口已开启")
else:
    print("出口还没开")
```

## `match`：多选一判断

项目里拾取道具时用了 `match`：

```gdscript
match str(item["type"]):
    "potion":
        ...
    "coin":
        ...
```

意思是：

- 如果道具类型是 `potion`，执行药水逻辑。
- 如果道具类型是 `coin`，执行金币逻辑。

新增道具时，通常要在这种 `match` 里加一项。

## 信号 signal

信号是 Godot 里常见的通知机制。

例如 `GameData` 里有：

```gdscript
signal score_changed(new_score: int)
```

意思是：分数变化时，可以发出通知。

当前项目里很多 UI 是直接在 `main.gd` 刷新的，所以你不需要一开始就深入信号。先知道它是“通知别人发生了什么”的工具就行。

## Tween：让东西动起来

Tween 用来做简单动画。

例如角色从一个格子移动到另一个格子：

```gdscript
var tween := create_tween()
tween.tween_property(node, "position", _cell_to_world(cell), duration)
```

这只是表现动画。逻辑位置通常已经提前改好了。

重要原则：

> 先改逻辑坐标，再播放动画。

## 本项目里的玩家移动流程

玩家移动大概是这样：

1. `_input(event)` 记录玩家按了哪个方向。
2. `_process(delta)` 每帧检查是否该移动。
3. `_tick_player_movement(delta)` 判断方向和冷却。
4. `_attempt_player_step(direction)` 尝试走一格。
5. 如果目标是墙，就撞墙。
6. 如果目标是敌人，就攻击。
7. 如果目标是地面，就移动过去。
8. `_handle_player_landing()` 处理拾取、开箱、喷泉、陷阱、出口。

## 本项目里的冲刺流程

冲刺函数是：

```gdscript
_attempt_dash()
```

它会检查：

- 游戏是否正在游玩。
- 冲刺是否冷却完。
- 玩家有没有方向。
- 前方是否是墙。
- 前方是否有敌人。
- 路上是否有陷阱。

冲刺不能穿墙，也不能穿过敌人。路上有陷阱时会触发陷阱。

## 本项目里的道具拾取

拾取函数是：

```gdscript
_collect_item_at(cell)
```

它会看玩家所在格子有没有道具。

当前支持：

- `potion`：回血。
- `coin`：加分。
- `sword`：加攻击。
- `shield`：加最大生命。
- `ember`：加分，并可能触发余烬共鸣。

如果你要新增道具，通常要改这个函数。

## 本项目里的 HUD 刷新

HUD 创建在：

```gdscript
_build_hud()
```

HUD 内容刷新在：

```gdscript
_refresh_hud()
```

例如这里会显示：

- 生命。
- 攻击。
- 冲刺状态。
- 得分。
- 敌人数量。
- 陷阱、宝箱、喷泉、余烬数量。

小地图由：

```gdscript
_refresh_minimap()
```

负责重绘。

日志由：

```gdscript
_add_log(message)
```

添加。当前日志会用 `_compact_log_message()` 压缩成短文本，避免 UI 被长句撑乱。

## 常见新手错误

### 忘记逗号

字典和数组里经常需要逗号：

```gdscript
"hp": 3,
"attack": 1,
```

少逗号很容易报错。

### 字段名写错

比如写成：

```gdscript
enemy["heath"]
```

但真正字段是：

```gdscript
enemy["hp"]
```

这种错误运行时才容易出现。

### 缩进不对

GDScript 很依赖缩进。同一层级的代码要对齐。

### 改了配置但没开新游戏

有些配置只在生成新楼层时生效。如果你改了楼层配置，最好开始新游戏或重开当前层测试。

## 最推荐的学习方式

不要从头到尾硬读代码。建议这样学：

1. 搜索一个你认识的词，比如 `player_hp`。
2. 看它在哪里被设置。
3. 改一个小数值。
4. 运行游戏看变化。
5. 再继续搜索下一个词。

你会慢慢把项目拼起来。这个过程很正常。
