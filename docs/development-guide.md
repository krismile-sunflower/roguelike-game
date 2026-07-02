# 我想改东西该怎么做

这份文档是给初学者的“动手指南”。它不会假设你已经很懂 Godot 或 GDScript。你可以照着这里一步一步改。

## 改之前先做两件事

### 1. 先确认游戏能运行

打开 Godot，运行 `res://scenes/main.tscn`。如果原本就跑不起来，不要急着改代码，先解决启动问题。

### 2. 一次只改一个小东西

新手最容易犯的错是一次改很多地方。建议这样做：

1. 改一个数值。
2. 保存。
3. 运行游戏。
4. 确认变化。
5. 再改下一个。

这样出错时你才知道问题来自哪里。

## 如何改玩家初始生命

目标：让玩家开局更耐打。

文件：

```text
scripts/main.gd
```

搜索：

```gdscript
var player_hp := 8
var player_max_hp := 8
```

还有 `_reset_run_modifiers()` 里的：

```gdscript
player_max_hp = 8
player_hp = player_max_hp
```

如果你想让玩家开局 10 点生命，需要把这些 8 改成 10。

测试：

1. 开始新探险。
2. 看右侧 HUD 的生命是否显示 `10 / 10`。
3. 被敌人打一下，确认生命正常减少。

## 如何改玩家初始攻击

文件：

```text
scripts/main.gd
```

搜索：

```gdscript
var player_attack := 2
```

还要看 `_reset_run_modifiers()` 里：

```gdscript
player_attack = 2
```

如果改成 3，玩家攻击会更高。

测试：

1. 开始新探险。
2. 看 HUD 攻击显示是否变化。
3. 撞敌人攻击，确认伤害日志正常。

## 如何改某一层的敌人数量

文件：

```text
scripts/main.gd
```

搜索：

```gdscript
const LEVEL_DEFS := [
```

每一层都有一段类似：

```gdscript
"enemy_groups": [
    {"type": "slime", "count": 3},
    {"type": "bat", "count": 1},
],
```

意思是：

- `type`：敌人类型。
- `count`：数量。

如果你想第一层多 2 只黏液，就把：

```gdscript
{"type": "slime", "count": 3}
```

改成：

```gdscript
{"type": "slime", "count": 5}
```

测试：

1. 开始新游戏。
2. 看 HUD 的敌人数量是否变多。
3. 清完敌人后确认出口仍然能开启。

## 如何改陷阱数量

陷阱数量也在 `LEVEL_DEFS` 里。

搜索：

```gdscript
"traps":
```

例如：

```gdscript
"traps": 2,
```

意思是这一层会尝试放 2 个尖刺陷阱。

如果你想让第二层更危险，可以改成：

```gdscript
"traps": 4,
```

测试：

1. 进入对应楼层。
2. 看 HUD 的“陷阱”数量。
3. 踩一次陷阱，确认会扣血并变暗。

## 如何改余烬碎片数量

余烬碎片数量也在 `LEVEL_DEFS` 里。

搜索：

```gdscript
"embers":
```

例如：

```gdscript
"embers": 3,
```

如果你改成 5，这一层会有更多余烬碎片。

测试：

1. 进入对应楼层。
2. 看 HUD 的“余烬”数量变化。
3. 收集 3 个，确认会触发共鸣。

## 如何改敌人属性

文件：

```text
scripts/main.gd
```

搜索：

```gdscript
const ENEMY_TYPES := {
```

一个敌人配置大概长这样：

```gdscript
"slime": {
    "name": "黏液",
    "hp": 3,
    "attack": 1,
    "score": 18,
    "texture": "slime",
    "role": "slow",
    "awareness": 5,
    "move_interval": 0.68,
    "attack_interval": 1.10,
},
```

字段解释：

- `name`：显示给玩家看的名字。
- `hp`：生命。
- `attack`：攻击力。
- `score`：击杀后给多少分。
- `texture`：使用哪张贴图。
- `role`：这个敌人的定位。
- `awareness`：感知范围，越大越容易发现玩家。
- `move_interval`：移动间隔，越小移动越快。
- `attack_interval`：攻击间隔，越小攻击越频繁。

测试：

1. 改一个字段，例如 `hp`。
2. 运行游戏。
3. 攻击这个敌人，确认强度变化。

## 如何新增一个简单敌人

新手建议先复制已有敌人，再改名字和数值。

步骤：

1. 在 `ENEMY_TYPES` 里复制一段敌人配置。
2. 改 key，比如 `"red_slime"`。
3. 改 `name`、`hp`、`attack`、`score`。
4. `texture` 先复用已有贴图，比如 `"slime"`。
5. 在某一层的 `enemy_groups` 里加入：

```gdscript
{"type": "red_slime", "count": 2}
```

测试：

1. 进入这一层。
2. 看敌人数量是否增加。
3. 击杀新敌人，确认没有报错。

如果你要给它新贴图，需要先在 `TEXTURE_PATHS` 里注册贴图键。

## 如何新增一个简单道具

新道具比改敌人复杂一点。建议你先看懂已有的药水、金币、余烬。

相关位置：

- `TEXTURE_PATHS`：注册贴图。
- `_make_item()`：创建道具数据。
- `_collect_item_at()`：写拾取效果。
- `_populate_level()`：决定在哪一层生成。
- `_refresh_minimap()`：决定小地图上显示什么颜色。

最简单的练习：

1. 先不要加新贴图，复用金币贴图。
2. 在 `_collect_item_at()` 里新增一种 `type`。
3. 拾取后只加分或回血。
4. 确认能生成、能拾取、不会报错。

## 如何新增一层

新手不建议一开始就新增第六层，因为这会牵涉 Boss、胜利判断、保存进度和文档同步。

如果你要做：

1. 在 `LEVEL_DEFS` 最后复制一层。
2. 改 `title`、`goal`、`room_count`。
3. 改 `enemy_groups`、`potions`、`coins`、`embers`、`traps`。
4. 如果不是最终层，`reward_count` 通常是 3。
5. 如果它变成最终层，要检查 `_complete_current_level()` 的胜利判断。

测试：

1. 从第一层一路打到新增层。
2. 确认每层祝福和存档都正常。
3. 确认最终胜利流程没有提前或延后。

## 如何改 HUD

HUD 创建在：

```gdscript
_build_hud()
```

HUD 刷新在：

```gdscript
_refresh_hud()
```

简单理解：

- `_build_hud()` 决定文字和面板放在哪里。
- `_refresh_hud()` 决定文字内容显示什么。

如果你只是想改显示文字，优先看 `_refresh_hud()`。

如果你想改位置、字号、颜色，才看 `_build_hud()`。

测试：

1. 运行游戏。
2. 看主界面右侧 HUD 是否对齐。
3. 捡道具、受伤、清敌，确认数值会刷新。

## 如何排查常见错误

### 游戏打开时报 Parse Error

通常是语法写错了，比如：

- 少了逗号。
- 少了括号。
- 字符串引号没闭合。
- 缩进不对。

先看 Godot 报错里指出的文件和行号。

### 游戏运行时报 Invalid get index

通常是你访问了一个字典里不存在的字段。

例如你写了：

```gdscript
enemy["speed"]
```

但敌人字典里没有 `"speed"`。

### 新图片不显示

检查：

1. 文件是否真的在 `assets/` 里。
2. `TEXTURE_PATHS` 路径是否写对。
3. 逻辑里引用的是不是贴图 key，而不是随便写的名字。

### 改了数量但游戏里没变化

可能原因：

- 你没有开始新游戏，而是继续了旧进度。
- 你改错了楼层。
- 随机生成位置和你想象的不一样。
- 保存后没有重新运行。

## 推荐学习顺序

1. 改玩家生命。
2. 改第一层敌人数量。
3. 改第二层陷阱数量。
4. 改一个敌人的生命和速度。
5. 新增一个复用贴图的敌人。
6. 新增一个简单祝福。
7. 新增一个简单道具。

一步一步来，别急。能稳定改小东西，比一次写一大堆更重要。
