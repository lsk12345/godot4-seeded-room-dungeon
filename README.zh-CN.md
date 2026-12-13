# Seeded Room Dungeon · 种子地牢房间图

[English](README.md) · [MIT 许可](LICENSE) · Godot 4.3 · GDScript · Micky

用六位整数种子生成连通的地牢。在完整地图上规划通往首领房的路线，再对照右侧小地图，观察玩家每过一道门能看到哪些房间。生成器可以脱离编辑器和场景树单独使用。

![左图为种子 464123 的七步首领路线，右图为种子 807055 的神龛分支探索状态](docs/preview.png)

## 在 Godot 中体验

1. 下载完整仓库后，导入 `project.godot`，按 **F5** 运行。在现有工程中，可通过 AssetLib 安装，或将 [addons/seeded_room_dungeon](addons/seeded_room_dungeon) 复制到 `res://addons/` 下。
2. 打开 [demo.tscn](addons/seeded_room_dungeon/demo.tscn)，按 **F6**。如果在「项目设置 → 插件」中启用 **Seeded Room Dungeon**，就能从「项目 → 工具 → Open Seeded Room Dungeon Demo」打开示例。
3. 从 `S` 出发，点击任一地图中走廊直连的房间，或按方向键移动。按**空格**标记当前房间已清理，按 **Z** 重玩本层，按 **R** 换种子。直接输入 **807055** 可切到预览中的第二个种子，按 **Esc** 可取消输入。两张地图都用代码绘制。

默认种子 **464123** 下，依次按 ↑ → → → → ↑ →，七步即可走到首领房。重玩时按 ↑ → ↓ ↓ →，即可找到神龛。两个房间即使紧挨着，也可能隔着墙，移动前请看清走廊。

## 接入工程

```gdscript
extends Node

const Graph = preload("res://addons/seeded_room_dungeon/room_graph_generator.gd")
var dungeon := Graph.new()

func _ready() -> void:
    if not dungeon.generate(464123, 24):
        return
    print(dungeon.validate_reachability(), dungeon.distances_from(0)[dungeon.boss])
    var next_id := dungeon.neighbors(dungeon.current)[0]
    if dungeon.move_to(next_id):
        dungeon.clear_current()
        print(dungeon.cells[next_id], dungeon.fog[next_id] == Graph.Fog.CLEARED)
```

- `generate(seed_number, count)` 接受 **100000–999999** 的整数种子，在 9 × 6 网格中生成 **4–54** 个房间，默认 24 间。非法参数返回 `false`，保留原地图。同一版本中使用相同种子和房间数即可复现布局。
- `cells[id]` 是网格坐标，`roles[id]` 对应起点 Start、战斗房 Arena、神龛 Shrine、首领房 Boss。起点编号为 0。首领房放在从起点按最短路径计算最远的位置，另设一间神龛。`corridors` 的每个 `Vector2i` 存放一对相连的房间编号。请将这些数组视作只读数据。
- `neighbors(id)` 返回走廊直连的房间。`distances_from(id)` 返回最短步数，`-1` 代表不可达。`validate_reachability()` 检查走廊端点以及从起点抵达所有房间的可行性。
- `fog[id]` 从未发现 **Unseen** 开始，玩家走进相邻房间后变为 **Adjacent**。`move_to(id)` 沿走廊移动一步，将目标标记为已到访 **Visited**。`clear_current()` 标记为已清理 **Cleared**，折返时仍然保留。`reset_fog()` 回到起点并重置迷雾，地图布局保持不变。

在完整仓库根目录运行 `godot --headless --path . --script tests/test_graph.gd` 可执行测试。

## 选择适合你的版本

| 功能 | Seeded Room Dungeon | [DungeonForge 完整版 · $9.99](https://lsk12345.itch.io/dungeonforge-godot4-roguelike-kit) |
| --- | --- | --- |
| 运行体验 | 可交互的拓扑图与迷雾小地图 | 可直接游玩的 Godot 4 地牢探索游戏 |
| 程序化地牢 | 房间类型、走廊、距离校验和探索状态 | 在一局 Roguelike 游戏中探索程序化关卡 |
| 双摇杆战斗 | 自行接入角色和战斗 | 移动和瞄准可独立控制 |
| 交付内容 | 独立 GDScript 组件与 F6 示例 | 完整商业游戏工程模板 |
| 授权 | MIT，保留许可声明即可商用 | 以 itch.io 上的模板许可为准 |

**[查看 DungeonForge — Godot 4 程序化地牢与双摇杆 Roguelike 套件（$9.99）↗](https://lsk12345.itch.io/dungeonforge-godot4-roguelike-kit)**

## Micky 的其他可玩 Godot 4 工程

- [DeckForge](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit) · Roguelike 卡组构筑
- [ChronoSwarm](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit) · 弹幕生存
- [TacticsForge](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit) · 回合制战棋
- [NodeForge](https://lsk12345.itch.io/nodeforge-godot4-incremental-kit) · 增量式技能树
