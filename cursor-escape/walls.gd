extends Node2D

var last_wave = 0
var last_mouse = Vector2.ZERO

func _physics_process(_delta):
	var main = get_parent()
	var mouse = get_global_mouse_position()

	if main.wave != last_wave:
		last_wave = main.wave
		if (main.wave - 1) % 5 == 0:
			make_walls()

	if main.running and hit_wall(last_mouse, mouse):
		main.game_over()
	last_mouse = mouse

func make_walls():
	for w in get_children():
		w.queue_free()
	var height = get_viewport_rect().size.y
	for x in [330, 560, 790]:
		var gap_top = randf_range(20, height - 220)
		add_wall(x, 0, gap_top)
		add_wall(x, gap_top + 200, height - gap_top - 200)

func add_wall(x, y, tall):
	var w = ColorRect.new()
	w.position = Vector2(x, y)
	w.size = Vector2(30, tall)
	w.color = Color.BLACK
	add_child(w)

func hit_wall(from, to):
	for i in 21:
		var point = from.lerp(to, i / 20.0)
		for w in get_children():
			if w.get_global_rect().grow(20).has_point(point):
				return true
	return false
