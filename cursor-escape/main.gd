extends Node2D

static var gap = 30
static var hit = 30

var running = false
var over = false
var choosing = false
var run = []
var runs = []
var ghosts = []
var frame = 0
var total_time = 0.0
var wave = 1
@onready var spacing = gap
@onready var reach = hit

func _ready():
	$Ghost.hide()
	for i in 8:
		add_ghost()
	$Info.text = "Click green!"

func _physics_process(delta):
	if over:
		if Input.is_key_pressed(KEY_R):
			get_tree().reload_current_scene()
		elif Input.is_key_pressed(KEY_M):
			get_tree().change_scene_to_file("res://menu.tscn")
		return

	if choosing:
		return

	var mouse = get_global_mouse_position()
	var on_start = $Start.get_global_rect().has_point(mouse)

	if not running:
		if on_start and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			running = true
			run = []
			frame = 0
		return

	run.append(mouse)
	frame += 1
	total_time += delta
	$Info.text = "Wave %d   Time %.1f" % [wave, total_time]

	var caught = false
	for i in runs.size():
		var step = frame - spacing * (i + 1)
		var g = ghosts[i]
		g.visible = step >= 0 and step < runs[i].size()
		if g.visible:
			g.position = runs[i][step]
			if not on_start and g.position.distance_to(mouse) < reach:
				caught = true

	if caught:
		game_over()
	elif $Goal.get_global_rect().has_point(mouse):
		next_wave()

func add_ghost():
	var g = $Ghost.duplicate()
	add_child(g)
	ghosts.append(g)

func hide_ghosts():
	for g in ghosts:
		g.hide()

func next_wave():
	running = false
	hide_ghosts()
	runs.push_front(run)
	if runs.size() > ghosts.size():
		runs.pop_back()
	var old = $Start.position
	$Start.position = $Goal.position
	$Goal.position = old
	wave += 1
	$Info.text = "Wave %d. Click green!" % wave
	if (wave - 1) % 5 == 0:
		pick_modifier()

func pick_modifier():
	choosing = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var mods = ["Sleepy ghosts\n(good)", "Tiny hitbox\n(good)", "+3 ghost cap\n(bad)", "Rush hour\n(bad)", "Fat hitbox\n(bad)"]
	mods.shuffle()
	var cards = Cards.new()
	add_child(cards)
	cards.setup("Pick a modifier", mods.slice(0, 3))
	var mod = mods[await cards.picked]

	if mod.begins_with("Sleepy"):
		spacing += 10
	elif mod.begins_with("Tiny"):
		reach = max(10, reach - 8)
	elif mod.begins_with("+3"):
		for i in 3:
			add_ghost()
	elif mod.begins_with("Rush"):
		spacing = max(8, spacing - 6)
	else:
		reach += 8

	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	choosing = false

func game_over():
	running = false
	over = true
	Save.write("coins", Save.read("coins", 0) + wave - 1)
	hide_ghosts()
	var screen = ColorRect.new()
	screen.color = Color(0, 0, 0, 0.85)
	screen.size = get_viewport_rect().size
	add_child(screen)
	var text = Label.new()
	text.text = "GAME OVER\nWaves survived: %d\nTime: %.1f\n\nR = retry    M = menu" % [wave - 1, total_time]
	text.size = screen.size
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", 48)
	screen.add_child(text)
