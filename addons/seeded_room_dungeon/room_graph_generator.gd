class_name RoomGraphGenerator
extends RefCounted
## Micky · MIT. Room IDs index the parallel cells, roles and fog arrays.
## Treat topology as read-only. Each corridor holds two room IDs (x, y).

enum Role { START, ARENA, SHRINE, BOSS }
enum Fog { UNSEEN, ADJACENT, VISITED, CLEARED }

const WIDTH := 9
const HEIGHT := 6
const STEPS := [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var seed_value: int = 0
var cells: Array[Vector2i] = []
var roles: Array[int] = []
var corridors: Array[Vector2i] = []
var fog: Array[int] = []
var current: int = -1
var boss: int = -1
var _state: int = 1


## Invalid requests leave the previous run untouched.
func generate(seed_number: int, count: int = 24) -> bool:
	if seed_number < 100000 or seed_number > 999999 or count < 4 or count > WIDTH * HEIGHT:
		return false
	seed_value = seed_number
	_state = seed_number
	cells.clear()
	roles.clear()
	corridors.clear()
	var occupied: Dictionary = {}
	var frontier: Array[Vector2i] = []
	_add_cell(Vector2i(3, 2), occupied, frontier)
	while cells.size() < count:
		# Frontier entries store a source ID and a direction index.
		var link: Vector2i = frontier.pop_at(_pick(frontier.size()))
		var target: Vector2i = cells[link.x] + STEPS[link.y]
		if occupied.has(target):
			continue
		corridors.append(Vector2i(link.x, cells.size()))
		_add_cell(target, occupied, frontier)

	# Only look right and down so each optional loop is considered once.
	for a in range(count):
		for step in [Vector2i.RIGHT, Vector2i.DOWN]:
			var b: int = occupied.get(cells[a] + step, -1)
			if b == -1:
				continue
			var edge := Vector2i(mini(a, b), maxi(a, b))
			if not corridors.has(edge) and _pick(4) == 0:
				corridors.append(edge)

	var hops := distances_from(0)
	roles.resize(count)
	roles.fill(Role.ARENA)
	roles[0] = Role.START
	boss = hops.find(hops.max())
	roles[boss] = Role.BOSS
	var shrine := 1 + _pick(count - 2)
	if shrine >= boss:
		shrine += 1
	roles[shrine] = Role.SHRINE
	reset_fog()
	return validate_reachability()


func _add_cell(cell: Vector2i, occupied: Dictionary, frontier: Array[Vector2i]) -> void:
	var index := cells.size()
	occupied[cell] = index
	cells.append(cell)
	for d in range(STEPS.size()):
		var next: Vector2i = cell + STEPS[d]
		if next.x >= 0 and next.x < WIDTH and next.y >= 0 and next.y < HEIGHT:
			if not occupied.has(next):
				frontier.append(Vector2i(index, d))


# Park–Miller with an isolated state. No global random stream or unordered iteration.
func _pick(limit: int) -> int:
	_state = (_state * 48271) % 2147483647
	return _state % limit


func neighbors(id: int) -> Array[int]:
	var result: Array[int] = []
	if id < 0 or id >= cells.size():
		return result
	for edge in corridors:
		if edge.x == id:
			result.append(edge.y)
		elif edge.y == id:
			result.append(edge.x)
	return result


## Breadth-first distances in corridor hops. -1 marks unreachable rooms.
func distances_from(source: int) -> Array[int]:
	var hops: Array[int] = []
	hops.resize(cells.size())
	hops.fill(-1)
	if source < 0 or source >= cells.size():
		return hops
	var queue: Array[int] = [source]
	hops[source] = 0
	var cursor := 0
	while cursor < queue.size():
		var here := queue[cursor]
		cursor += 1
		for other in neighbors(here):
			if other >= 0 and other < cells.size() and hops[other] == -1:
				hops[other] = hops[here] + 1
				queue.append(other)
	return hops


func validate_reachability() -> bool:
	if cells.is_empty() or boss < 1 or boss >= cells.size():
		return false
	for edge in corridors:
		if edge.x < 0 or edge.y >= cells.size() or edge.x >= edge.y:
			return false
		if not STEPS.has(cells[edge.x] - cells[edge.y]):
			return false
	return not distances_from(0).has(-1)


func reset_fog() -> void:
	fog.resize(cells.size())
	fog.fill(Fog.UNSEEN)
	current = -1
	if not cells.is_empty():
		_enter(0)


## Only a direct corridor permits movement. Revisits preserve cleared rooms.
func move_to(id: int) -> bool:
	if not neighbors(current).has(id):
		return false
	_enter(id)
	return true


func _enter(id: int) -> void:
	current = id
	if fog[id] != Fog.CLEARED:
		fog[id] = Fog.VISITED
	for other in neighbors(id):
		if fog[other] == Fog.UNSEEN:
			fog[other] = Fog.ADJACENT


func clear_current() -> bool:
	if current < 0 or fog[current] != Fog.VISITED:
		return false
	fog[current] = Fog.CLEARED
	return true
