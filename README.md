# Seeded Room Dungeon

[简体中文](README.zh-CN.md) · [MIT](LICENSE) · Godot 4.3 · GDScript · Micky

Build a connected dungeon from a six-digit seed. Trace the shortest route to the boss on a full map, then watch what a player discovers one doorway at a time. The generator runs independently of the editor and scene tree.

![Seed 464123 with a seven-hop route to the boss and seed 807055 with a partially explored shrine branch](docs/preview.png)

## Try the map in Godot

1. With the full repository, import `project.godot` and press **F5**. For an existing project, install the AssetLib package or copy [addons/seeded_room_dungeon](addons/seeded_room_dungeon) into `res://addons/`.
2. Open [demo.tscn](addons/seeded_room_dungeon/demo.tscn) and press **F6**. Optionally enable **Seeded Room Dungeon** under **Project Settings → Plugins** to add **Project → Tools → Open Seeded Room Dungeon Demo**.
3. Start at `S`. Click a linked room on either map or use the arrow keys. Press **Space** to mark the current room cleared, **Z** to replay or **R** for a new seed. Type **807055** to load the second preview floor, or press **Esc** to cancel entry. The maps use only Godot draw calls.

On seed **464123**, press ↑ → → → → ↑ → to reach the boss in seven moves. Replay and press ↑ → ↓ ↓ → to find the shrine. A room that touches another on the grid may have a wall between them. Look for the corridor.

## Use the graph in a project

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

- `generate(seed_number, count)` accepts integers **100000–999999** and **4–54** rooms on a 9 × 6 grid. The default is 24 rooms. Invalid inputs return `false` and preserve the previous run. Use the same seed, count and release to replay a layout.
- `cells[id]` is a grid coordinate. `roles[id]` is one of Start, Arena, Shrine and Boss. Room 0 is Start. The boss sits at maximum breadth-first distance from Start. One other room is a shrine. Each `corridors` entry is a `Vector2i` with two room IDs. Treat these arrays as read-only.
- `neighbors(id)` returns directly linked rooms. `distances_from(id)` reports hops, with `-1` for unreachable rooms. `validate_reachability()` checks the endpoints and reachability of every room from Start.
- `fog[id]` progresses from **Unseen** to **Adjacent** when a neighbor is entered. `move_to(id)` follows one corridor and marks the destination **Visited**. `clear_current()` marks it **Cleared**, even after backtracking. `reset_fog()` returns to Start without changing the floor.

Run the repository checks with `godot --headless --path . --script tests/test_graph.gd`.

## Pick a starting point

| Feature | Seeded Room Dungeon | [DungeonForge · $9.99](https://lsk12345.itch.io/dungeonforge-godot4-roguelike-kit) |
| --- | --- | --- |
| What you run | Interactive floor plan and fog map | Playable Godot 4 dungeon crawler |
| Procedural dungeons | Room roles, corridors, distance checks and discovery state | Procedural levels explored through a roguelike run |
| Twin-stick combat | Bring your own player and encounters | Play with independent movement and aiming |
| What you get | Standalone GDScript component and F6 example | Full commercial game project template |
| Terms | MIT, including commercial use with the license notice | See the kit license on itch.io |

**[Explore DungeonForge — Godot 4 Procedural Dungeon Crawler & Twin-Stick Roguelike Kit ($9.99) ↗](https://lsk12345.itch.io/dungeonforge-godot4-roguelike-kit)**

## More playable Godot 4 kits from Micky

- [DeckForge](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit) · Roguelike deckbuilder
- [ChronoSwarm](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit) · Bullet heaven
- [TacticsForge](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit) · Turn-based tactics
- [NodeForge](https://lsk12345.itch.io/nodeforge-godot4-incremental-kit) · Incremental skill tree
