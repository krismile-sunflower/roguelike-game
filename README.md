# Emberwell Roguelike 新手维护手册

这是一个用 Godot 4 制作的小型实时格子 Roguelike 游戏。你可以把它理解成一个“地牢闯关练习项目”：玩家在随机生成的地牢里移动、攻击、捡道具、躲陷阱、选择祝福，最后挑战第五层 Boss。

这份 README 不是只给玩家看的说明，而是给刚开始学 Godot 和 GDScript 的你看的入口文档。你不需要一开始就看懂所有代码，先知道“从哪里运行、从哪里改、改完怎么检查”就够了。

## 你现在应该先看什么

建议按这个顺序读：

1. 先读本文件，学会打开项目和找到主代码。
2. 再读 `docs/architecture.md`，知道项目大概怎么运转。
3. 想改数值、楼层、敌人时，读 `docs/development-guide.md`。
4. 看不懂 GDScript 语法时，读 `docs/gdscript-guide.md`。
5. 想理解为什么要这样设计游戏时，读 `docs/game-goal.md`。
6. 想找练手任务时，读 `docs/next-steps.md`。

## 如何运行项目

你需要安装 Godot 4。项目当前使用的是 Godot 4 系列，建议用 Godot 4.2 或更新版本打开。

运行步骤：

1. 打开 Godot。
2. 选择“导入项目”或“Import”。
3. 选择这个项目目录：`D:\learning\game\roguelike-game`。
4. 打开项目后，确认主场景是 `res://scenes/main.tscn`。
5. 点击右上角运行按钮。

如果一切正常，你会看到游戏主菜单。

## 当前游戏能玩什么

当前版本已经有一条完整流程：

- 5 层地牢：旧井门厅、潮湿回廊、碎骨仓库、熄火祭室、深井王座。
- 玩家可以连续移动、短冲刺、近战攻击、等待观察。
- 敌人会自动行动，有近战敌人，也有会沿直线施法的烛影侍从。
- 地图里有药水、金币、余烬碎片、短剑、盾牌、宝箱、喷泉、尖刺陷阱。
- 清掉本层敌人后，出口会开启。
- 非最终层会出现 3 选 1 的楼层祝福。
- 第五层有深井看守 Boss，半血后会加速并召唤低血游魂。
- 右侧 HUD 会显示生命、攻击、冲刺、得分、威胁摘要、小地图和日志。

## 玩家操作

- 方向键 / WASD / HJKL：移动。
- Shift：向当前方向短冲刺。
- 撞向敌人：攻击。
- Space 或 `.`：停下脚步，观察局面。
- Esc：暂停或继续。
- R：重开当前层。

注意：敌人不是回合制等待你的，它们会按自己的计时器持续行动。所以你站着不动时，危险也可能靠近。

## 最重要的文件在哪里

初学者先记住这几个文件就好：

```text
scenes/main.tscn
```

这是游戏入口场景。它很薄，真正的大部分逻辑在脚本里。

```text
scripts/main.gd
```

这是当前最重要的代码文件。地牢生成、玩家移动、敌人行动、道具、陷阱、HUD、菜单，大部分都在这里。

```text
scripts/audio_manager.gd
```

这里管理音效。

```text
scripts/particle_manager.gd
```

这里管理拾取、受伤、死亡等小粒子效果。

```text
docs/
```

这里是维护文档。你以后改项目时，应该先看这里。

## 想改一个数值，从哪里开始

大多数简单改动都在 `scripts/main.gd` 顶部。

例如：

- 想改玩家初始生命：找 `player_max_hp` 和 `_reset_run_modifiers()`。
- 想改玩家初始攻击：找 `player_attack`。
- 想改敌人生命和速度：找 `ENEMY_TYPES`。
- 想改每层敌人、陷阱、余烬数量：找 `LEVEL_DEFS`。
- 想改祝福效果：找 `REWARD_POOL` 和 `_apply_reward()`。

如果你还不熟悉这些名字，不要急。`docs/development-guide.md` 会一步步说明。

## 改完之后怎么检查

最简单的检查方式：

1. 运行游戏。
2. 从主菜单开始新探险。
3. 走几步，确认移动正常。
4. 攻击敌人，确认没有报错。
5. 捡道具、开宝箱、踩陷阱。
6. 清掉一层，确认出口和祝福正常。

如果你会用命令行，也可以运行：

```powershell
& 'C:\Users\89221\Downloads\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64_console.exe' --headless --path 'D:\learning\game\roguelike-game' --quit-after 2
```

这条命令只检查项目能不能启动，不能代替实际游玩测试。

## 素材和授权

项目使用了 Kenney 的 CC0 免费素材：

- 像素地牢图块：`assets/art/kenney_tiny-dungeon/`
- 界面和反馈音效：`assets/audio/kenney_interface-sounds/`

素材来源记录在 `assets/licenses/SOURCES.md`。不要随便删除或改错这个文件，因为以后发布游戏时需要知道素材来源和许可证。

## 给初学者的一句话

不要一上来就试图完全看懂 `main.gd`。更好的方式是：先改一个小数值，运行看看变化；再改一个敌人数量，运行看看变化；慢慢你就会知道每段代码负责什么。
