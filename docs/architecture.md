# 小白版架构导览

这份文档解释项目是怎么组织的。你不需要一开始就懂所有 Godot 概念，先把它当成一张地图：以后迷路了，就回来看这里。

## 先认识几个 Godot 词

### 场景 Scene

Godot 里的“场景”不是只指游戏地图，也可以是一整个界面、一个角色、一个按钮组合。

本项目主场景是：

```text
scenes/main.tscn
```

你运行游戏时，Godot 会先打开这个场景。

### 节点 Node

节点是 Godot 里组成游戏的基本积木。角色、图片、按钮、音效播放器、UI 面板，都可以是节点。

比如：

- `Node2D`：2D 游戏里常用的节点。
- `Sprite2D`：显示图片。
- `Label`：显示文字。
- `Button`：按钮。
- `CanvasLayer`：常用来放 UI。

### 脚本 Script

脚本就是控制节点行为的代码。本项目脚本使用 GDScript，文件后缀是 `.gd`。

当前最重要的脚本是：

```text
scripts/main.gd
```

它挂在主场景上，负责大部分游戏逻辑。

### AutoLoad

AutoLoad 是 Godot 的“全局脚本”。你可以把它理解成一直存在的工具箱。

项目里的 AutoLoad 有：

- `GameData`：保存分数、生命、当前层数等数据。
- `GameState`：记录现在是在菜单、游玩、暂停还是完成状态。
- `AudioManager`：播放音效。
- `ParticleManager`：播放简单粒子效果。
- `SaveManager`：保存继续游戏进度和最高分。

## 游戏启动后发生了什么

运行项目后，Godot 会打开 `scenes/main.tscn`，然后执行 `scripts/main.gd`。

大致流程是：

1. `_ready()` 运行。
2. 加载图片资源。
3. 创建背景、地图层、角色层、UI 层。
4. 创建主菜单。
5. 玩家点击“开始新探险”。
6. 游戏生成第一层地牢。
7. 玩家开始移动、攻击、拾取。

你可以把 `_ready()` 理解成“游戏刚打开时要做的准备工作”。

## 当前主循环

游戏的核心循环是：

```text
主菜单
-> 生成地牢
-> 玩家移动/冲刺/攻击/拾取
-> 敌人自动行动
-> 清掉所有敌人
-> 出口开启
-> 选择楼层祝福
-> 进入下一层
-> 最终 Boss / 胜利 / 失败
```

对应到代码，大部分都在 `scripts/main.gd`。

## `main.gd` 里大概有哪些部分

你打开 `scripts/main.gd` 时，会看到很多代码。不要慌，可以按区域理解。

### 顶部常量配置

这里放游戏规则和数据：

- `TEXTURE_PATHS`：图片路径。
- `ENEMY_TYPES`：敌人属性。
- `LEVEL_DEFS`：每一层放什么。
- `REWARD_POOL`：祝福池。

如果你只是想改敌人数量、楼层配置、陷阱数量，通常先看这里。

### 运行时变量

例如：

- `player_hp`：玩家当前生命。
- `player_attack`：玩家攻击力。
- `enemies`：当前层所有敌人。
- `items`：当前层所有可拾取物。
- `traps`：当前层所有陷阱。

这些变量会随着游戏运行不断变化。

### 场景和 UI 创建

相关函数包括：

- `_build_scene()`
- `_build_hud()`
- `_build_menu()`
- `_build_reward_layer()`

这些函数负责创建画面上的地图、HUD、菜单、祝福面板。

### 地牢生成

相关函数包括：

- `_generate_dungeon()`
- `_populate_level()`
- `_render_level()`

简单理解：

- `_generate_dungeon()` 负责挖房间和走廊。
- `_populate_level()` 负责往地图里放敌人、道具、陷阱。
- `_render_level()` 负责把地图画出来。

### 玩家行动

相关函数包括：

- `_input(event)`
- `_tick_player_movement(delta)`
- `_attempt_player_step(direction)`
- `_attempt_dash()`
- `_handle_player_landing()`

玩家按键、移动、冲刺、踩到东西，主要在这些函数里处理。

### 敌人行动

相关函数包括：

- `_tick_enemies(delta)`
- `_run_single_enemy(enemy)`
- `_enemy_attack_player(enemy)`
- `_enemy_ranged_attack_player(enemy)`
- `_trigger_boss_phase(enemy)`

敌人追玩家、攻击玩家、远程施法、Boss 半血变强，都在这里。

### 道具和互动物

相关函数包括：

- `_collect_item_at(cell)`：拾取药水、金币、余烬、装备。
- `_open_chest_at(cell)`：打开宝箱。
- `_use_fountain_at(cell)`：使用喷泉。
- `_trigger_trap_at(cell)`：触发陷阱。

## 为什么现在很多东西都在 `main.gd`

这是一个学习项目。把逻辑集中在一个文件里，有一个好处：初学者容易搜索，容易看到完整流程。

坏处是：文件会越来越长，后期维护会变难。

以后可以慢慢拆成：

- 地图生成脚本。
- 敌人和战斗脚本。
- 道具和互动物脚本。
- HUD/UI 脚本。
- 楼层配置资源。

但现在不用急着拆。先学会小范围修改，再考虑重构。

## 你最常用的修改入口

如果你想做这些事：

- 改敌人生命：看 `ENEMY_TYPES`。
- 改每层有几个敌人：看 `LEVEL_DEFS`。
- 改祝福效果：看 `REWARD_POOL` 和 `_apply_reward()`。
- 改 HUD 显示：看 `_build_hud()` 和 `_refresh_hud()`。
- 改小地图：看 `_refresh_minimap()`。
- 改陷阱效果：看 `_trigger_trap_at()`。

记住：先搜索名字，再小改，再运行测试。不要一次改太多。
