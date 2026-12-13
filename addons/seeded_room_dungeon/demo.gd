extends Control
## Micky · MIT. All positions below use a 1152 × 680 design canvas.

const Graph = preload("res://addons/seeded_room_dungeon/room_graph_generator.gd")
const CANVAS := Vector2(1152, 680)
const NEW_SEED := Rect2(922, 39, 190, 50)
const RESET := Rect2(762, 39, 144, 50)
const CLEAR := Rect2(870, 584, 242, 56)
const INK := Color("#0a1021")
const PAPER := Color("#f2f5ff")
const MUTED := Color("#a6b7d4")
const MINT := Color("#58edc1")
const ROLE_NAMES := ["Start", "Arena", "Shrine", "Boss"]
const GLYPHS := ["S", "A", "+", "B"]
const ROLE_COLORS := [MINT, Color("#8ba8ff"), Color("#ffd373"), Color("#ff788c")]
const FOG_NAMES := ["Unseen", "Adjacent", "Visited", "Cleared"]
const FOG_COLORS := [Color("#32405b"), Color("#7c91b7"), Color("#93aeff"), MINT]
const KEYS := [KEY_RIGHT, KEY_DOWN, KEY_LEFT, KEY_UP]

var graph := Graph.new()
var _hover := Vector2(-1, -1)
var _message := ""
var _digits := ""


func _ready() -> void:
	resized.connect(queue_redraw)
	_start(464123)


func _start(number: int) -> void:
	_digits = ""
	if graph.generate(number):
		_message = "Click a linked room, use arrows or type a six-digit seed."
	else:
		_message = "Check the seed and room count."
	queue_redraw()


func _scale_factor() -> float:
	return maxf(0.001, minf(size.x / CANVAS.x, size.y / CANVAS.y))


func _origin() -> Vector2:
	return (size - CANVAS * _scale_factor()) * 0.5


func _center(id: int, panel: int) -> Vector2:
	return Vector2(91 + panel * 548, 215) + Vector2(graph.cells[id]) * 53.0


func _label(value: String, x: float, y: float, px: int, tint: Color, width: float = -1.0) -> void:
	var alignment := HORIZONTAL_ALIGNMENT_LEFT if width < 0 else HORIZONTAL_ALIGNMENT_CENTER
	draw_string(ThemeDB.fallback_font, Vector2(x, y), value, alignment, width, px, tint)


func _button(area: Rect2, caption: String, tint: Color) -> void:
	var hot := area.has_point(_hover)
	draw_rect(area, tint.lightened(0.18) if hot else tint)
	_label(caption, area.position.x, area.get_center().y + 6, 17, INK, area.size.x)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	if graph.current < 0:
		return
	var factor := _scale_factor()
	draw_set_transform(_origin(), 0.0, Vector2.ONE * factor)
	_label("MICKY    /    GODOT 4", 40, 34, 14, MINT)
	_label("Seeded Room Dungeon", 38, 83, 39, PAPER)
	var code := str(graph.seed_value) if _digits.is_empty() else _digits.rpad(6, "_")
	_label("SEED   " + code, 538, 77, 23, MINT)
	_button(RESET, "Replay   [Z]", MUTED)
	_button(NEW_SEED, "New seed   [R]", MINT)
	_panel(0)
	_panel(1)
	var here := graph.current
	var status: String = ROLE_NAMES[graph.roles[here]] + "   /   " + FOG_NAMES[graph.fog[here]]
	_label(status, 40, 605, 23, PAPER)
	_label(_message, 40, 639, 17, MUTED)
	_label("%d cleared" % graph.fog.count(Graph.Fog.CLEARED), 630, 618, 20, MINT)
	_button(CLEAR, "Clear room   [Space]", Color("#ffcf78"))


func _panel(panel: int) -> void:
	var left := 40 + 548 * panel
	draw_rect(Rect2(left, 124, 524, 425), Color("#131e35"))
	var plan := panel == 0
	_label("Floor plan" if plan else "Fog of war", left + 22, 163, 23, PAPER)
	var visited := graph.fog.count(Graph.Fog.VISITED) + graph.fog.count(Graph.Fog.CLEARED)
	var tagline := "%d corridors" % graph.corridors.size() if plan else "%d / %d explored" % [visited, graph.cells.size()]
	_label(tagline, left + 343, 163, 15, MUTED, 164)
	for row in range(Graph.HEIGHT):
		for col in range(Graph.WIDTH):
			draw_circle(Vector2(left + 51 + 53 * col, 215 + 53 * row), 2, Color("#36476a"))
	for edge in graph.corridors:
		if not plan and maxi(graph.fog[edge.x], graph.fog[edge.y]) < Graph.Fog.VISITED:
			continue
		var a := _center(edge.x, panel)
		var b := _center(edge.y, panel)
		draw_line(a, b, Color("#62779f"), 7)
	for id in range(graph.cells.size()):
		if plan or graph.fog[id] != Graph.Fog.UNSEEN:
			_room(id, panel)
	for j in range(4):
		var x := left + 23 + 123 * j
		var tint: Color = ROLE_COLORS[j] if plan else FOG_COLORS[j]
		draw_rect(Rect2(x, 513, 12, 12), tint)
		_label(ROLE_NAMES[j] if plan else FOG_NAMES[j], x + 19, 525, 14, MUTED)


func _room(id: int, panel: int) -> void:
	var at := _center(id, panel)
	var box := Rect2(at - Vector2(17, 17), Vector2(34, 34))
	var role := graph.roles[id]
	var state := graph.fog[id]
	var tint: Color = ROLE_COLORS[role] if panel == 0 else FOG_COLORS[state]
	var glyph: String = GLYPHS[role]
	if panel == 1 and state == Graph.Fog.ADJACENT:
		glyph = "?"
	if id == graph.current:
		draw_rect(box.grow(5), PAPER, false, 2)
	elif box.grow(5).has_point(_hover) and graph.neighbors(graph.current).has(id):
		draw_rect(box.grow(4), MINT, false, 2)
	draw_rect(box, tint)
	_label(glyph, at.x - 17, at.y + 7, 19, INK, 34)


func _walk(id: int) -> void:
	_digits = ""
	if graph.move_to(id):
		_message = "Room %02d entered. Clear it or keep exploring." % id
	else:
		_message = "Follow a corridor from the outlined room."
	queue_redraw()


func _step(direction: int) -> void:
	var target: Vector2i = graph.cells[graph.current] + Graph.STEPS[direction]
	_walk(graph.cells.find(target))


func _action(key: int) -> void:
	if key >= KEY_0 and key <= KEY_9:
		_digits += str(key - KEY_0)
		_message = "Type six digits to load a floor. Press Esc to cancel."
		if _digits.length() == 6:
			_start(_digits.to_int())
		queue_redraw()
		return
	_digits = ""
	if key == KEY_ESCAPE:
		_message = "Seed entry canceled."
	elif key == KEY_R:
		_start(100000 + (graph.seed_value - 100000 + 104729) % 900000)
	elif key == KEY_Z:
		_start(graph.seed_value)
	elif key == KEY_SPACE:
		if graph.clear_current():
			_message = "Room cleared. Return here to check the marker."
			if graph.fog.count(Graph.Fog.CLEARED) == graph.cells.size():
				_message = "Floor cleared! Press R for a new seed."
		else:
			_message = "Already cleared. Move to another room."
	elif KEYS.has(key):
		_step(KEYS.find(key))
	queue_redraw()


func _click(point: Vector2) -> void:
	if NEW_SEED.has_point(point):
		_action(KEY_R)
	elif RESET.has_point(point):
		_action(KEY_Z)
	elif CLEAR.has_point(point):
		_action(KEY_SPACE)
	else:
		for panel in range(2):
			for id in range(graph.cells.size()):
				if panel == 1 and graph.fog[id] == Graph.Fog.UNSEEN:
					continue
				if point.distance_to(_center(id, panel)) <= 23:
					_walk(id)
					return


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_hover = (event.position - _origin()) / _scale_factor()
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_click((event.position - _origin()) / _scale_factor())
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var digit := event.keycode >= KEY_0 and event.keycode <= KEY_9
		if digit or KEYS.has(event.keycode) or event.keycode in [KEY_R, KEY_Z, KEY_SPACE, KEY_ESCAPE]:
			_action(event.keycode)
			get_viewport().set_input_as_handled()
