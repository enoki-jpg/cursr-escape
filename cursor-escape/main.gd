extends Node2D

var running = false
var run = []
var runs = []
var ghosts = []
var frame = 0
var time = 0.0
var level = 1
var gap = 30
var hit = 30

func _ready():
	$Ghost.hide()
	for i in 8:
		var g = $Ghost.duplicate()
		add_child(g)
		ghosts.append(g)
	$Info.text = "Keys 1 2 3 = difficulty. Click green!"

func _physics_process(delta):
	var mouse = get_global_mouse_position()
	var on_start = $Start.get_global_rect().has_point(mouse)

	if not running:
		if Input.is_key_pressed(KEY_1):
			gap = 60
			hit = 20
			$Info.text = "EASY"
		if Input.is_key_pressed(KEY_2):
			gap = 30
			hit = 30
			$Info.text = "NORMAL"
		if Input.is_key_pressed(KEY_3):
			gap = 12
			hit = 40
			$Info.text = "HARD"
		if on_start and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			running = true
			run = []
			frame = 0
			time = 0.0
		return

	run.append(mouse)
	frame += 1
	time += delta
	$Info.text = "Level %d   Time %.1f" % [level, time]

	var caught = false
	for i in runs.size():
		var step = frame - gap * (i + 1)
		var g = ghosts[i]
		g.visible = step >= 0 and step < runs[i].size()
		if g.visible:
			g.position = runs[i][step]
			if not on_start and g.position.distance_to(mouse) < hit:
				caught = true

	if caught:
		end_run("CAUGHT! Click green")
	elif $Goal.get_global_rect().has_point(mouse):
		runs.push_front(run)
		if runs.size() > 8:
			runs.pop_back()
		var old = $Start.position
		$Start.position = $Goal.position
		$Goal.position = old
		end_run("Beat level %d in %.1fs! Click green" % [level, time])
		level += 1

func end_run(message):
	running = false
	for g in ghosts:
		g.hide()
	$Info.text = message
