extends SceneTree
## Run from the repository root with godot --headless --script tests/test_graph.gd.

const Graph = preload("res://addons/seeded_room_dungeon/room_graph_generator.gd")
const Demo = preload("res://addons/seeded_room_dungeon/demo.tscn")

var errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		errors += 1


func _run() -> void:
	var g := Graph.new()
	_check(not g.validate_reachability() and not g.move_to(0), "empty graph")
	for i in range(300):
		var number := 100000 + (i * 193939) % 900000
		var count := 4 + i % 51
		_check(g.generate(number, count), "generation %d" % number)
		var copy := Graph.new()
		_check(copy.generate(number, count), "copy")
		_check(g.cells == copy.cells and g.corridors == copy.corridors and g.roles == copy.roles, "replay")
		_check(g.cells.size() == count and g.validate_reachability(), "reachability")
		_check(g.roles.count(Graph.Role.ARENA) == count - 3, "arena count")
		_check(g.roles.count(Graph.Role.SHRINE) == 1 and g.roles[0] == Graph.Role.START, "roles")
		var hops := g.distances_from(0)
		_check(g.roles[g.boss] == Graph.Role.BOSS and hops[g.boss] == hops.max(), "boss")
		for id in range(count):
			_check(g.cells.find(g.cells[id]) == id, "unique cell")
			_check(g.fog[id] == maxi(0, 2 - hops[id]), "initial fog")
			if hops[id] > 1:
				_check(not g.move_to(id), "illegal move")
		_check(g.clear_current() and not g.clear_current(), "clear once")
		var near := g.neighbors(0)[0]
		_check(g.move_to(near) and g.fog[near] == Graph.Fog.VISITED, "entry")
		_check(g.move_to(0) and g.fog[0] == Graph.Fog.CLEARED, "return")
		g.reset_fog()
		_check(g.fog == copy.fog, "fog reset")
		g.corridors.clear()
		_check(not g.validate_reachability(), "broken graph")
	_check(g.generate(999999, 54), "upper limits")
	_check(not g.generate(1000000) and not g.generate(99999), "seed limits")
	_check(not g.generate(464123, 3) and not g.generate(464123, 55), "room limits")
	_check(g.seed_value == 999999 and g.cells.size() == 54, "atomic rejection")
	_check(g.generate(464123) and g.boss == 23 and g.corridors.size() == 24, "reference map")
	var demo = Demo.instantiate()
	root.add_child(demo)
	await process_frame
	_check(demo.graph.seed_value == 464123, "demo boot")
	demo._click(demo._center(1, 1))
	_check(demo.graph.current == 1, "mouse travel")
	demo._action(KEY_SPACE)
	_check(demo.graph.fog[1] == Graph.Fog.CLEARED, "space")
	demo._action(KEY_DOWN)
	_check(demo.graph.current == 0, "keyboard travel")
	demo._action(KEY_Z)
	_check(demo.graph.fog[1] == Graph.Fog.ADJACENT, "replay button")
	demo._click(demo.NEW_SEED.get_center())
	_check(demo.graph.seed_value == 568852, "new seed button")
	for key in [KEY_8, KEY_0, KEY_7, KEY_0, KEY_5, KEY_5]:
		demo._action(key)
	_check(demo.graph.seed_value == 807055, "typed seed")
	await process_frame
	demo.queue_free()
	print("Seeded Room Dungeon · errors = ", errors)
	quit(0 if errors == 0 else 1)
